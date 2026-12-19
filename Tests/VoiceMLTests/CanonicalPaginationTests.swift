import XCTest
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif
@testable import VoiceML

final class CanonicalPaginationTests: XCTestCase {
    private struct WirePage: Decodable {
        let values: [String]
        let meta: V1Meta
    }

    private struct Fixture {
        let product: String
        let canonicalHost: String
        let configuredOrigin: String
        let path: String
        let query: String
    }

    private static let accountSid = "AC" + String(repeating: "d", count: 32)
    private static let apiKey = "pagination-test-key"

    override func setUp() {
        super.setUp()
        MockResponses.shared.reset()
        TransportBackoffOverride.maxMillis = 1
    }

    private func makeClient() throws -> VoiceMLClient {
        let cfg = URLSessionConfiguration.ephemeral
        cfg.protocolClasses = [MockURLProtocol.self]
        return try VoiceMLClient(
            accountSid: Self.accountSid,
            apiKey: Self.apiKey,
            maxRetries: 0,
            session: URLSession(configuration: cfg)
        )
    }

    private func enqueuePage(nextPageURL: String?, value: String) {
        let meta: [String: Any] = [
            "page": value == "first" ? 0 : 1,
            "page_size": 1,
            "next_page_url": nextPageURL.map { $0 as Any } ?? NSNull(),
        ]
        let data = try! JSONSerialization.data(withJSONObject: [
            "values": [value],
            "meta": meta,
        ])
        MockResponses.shared.enqueue(.init(
            statusCode: 200,
            body: data,
            headers: ["Content-Type": "application/json"]
        ))
    }

    private func pages(for product: String, in client: VoiceMLClient) -> PageClient {
        switch product {
        case "voice": return client.voiceV1.pages
        case "monitor": return client.monitorAlerts.pages
        case "pricing": return client.pricing.pages
        case "messaging": return client.messagingV1.pages
        case "conversations": return client.conversationsV1.pages
        default: fatalError("unknown fixture product")
        }
    }

    func testCanonicalProductNextPageURLsProduceRealSecondRequests() async throws {
        let fixtures = [
            Fixture(
                product: "voice",
                canonicalHost: "voice.twilio.com",
                configuredOrigin: "https://voiceml.voicetel.com",
                path: "/v1/ConnectionPolicies",
                query: "PageSize=1&PageToken=PANY123&Page=1"
            ),
            Fixture(
                product: "monitor",
                canonicalHost: "monitor.twilio.com",
                configuredOrigin: "https://voiceml.voicetel.com",
                path: "/v1/Alerts",
                query: "PageSize=1&PageToken=PTalert123&Page=1"
            ),
            Fixture(
                product: "pricing",
                canonicalHost: "pricing.twilio.com",
                configuredOrigin: "https://voiceml.voicetel.com",
                path: "/v1/Voice/Countries",
                query: "PageSize=1&PageToken=DNUS&Page=1"
            ),
            Fixture(
                product: "messaging",
                canonicalHost: "messaging.twilio.com",
                configuredOrigin: "https://messaging.voicetel.com",
                path: "/v1/Services",
                query: "PageSize=1&PageToken=PTMG123&Page=1"
            ),
            Fixture(
                product: "conversations",
                canonicalHost: "conversations.twilio.com",
                configuredOrigin: "https://conversations.voicetel.com",
                path: "/v1/Conversations",
                query: "PageSize=1&PageToken=PTeyJvcmRlciI6bnVsbH0%3D&Page=1"
            ),
        ]
        let client = try makeClient()
        let expectedAuth = "Basic " + Data("\(Self.accountSid):\(Self.apiKey)".utf8).base64EncodedString()

        for fixture in fixtures {
            MockResponses.shared.reset()
            let canonical = "https://\(fixture.canonicalHost)\(fixture.path)?\(fixture.query)"
            enqueuePage(nextPageURL: canonical, value: "first")
            enqueuePage(nextPageURL: nil, value: "second")

            let pageClient = pages(for: fixture.product, in: client)
            let first: WirePage = try await pageClient.fetch(URL(
                string: fixture.configuredOrigin + fixture.path
            )!)
            let second: WirePage? = try await pageClient.fetchNextPage(from: first.meta)

            XCTAssertEqual(first.values, ["first"], fixture.product)
            XCTAssertEqual(try XCTUnwrap(second).values, ["second"], fixture.product)
            let captured = MockResponses.shared.captured
            XCTAssertEqual(captured.count, 2, fixture.product)
            XCTAssertEqual(
                captured[1].url.absoluteString,
                "\(fixture.configuredOrigin)\(fixture.path)?\(fixture.query)",
                fixture.product
            )
            XCTAssertEqual(captured[1].url.host, URL(string: fixture.configuredOrigin)?.host)
            XCTAssertEqual(captured[1].headers["Authorization"], expectedAuth, fixture.product)
        }
    }

    func testMessagingAndConversationsRejectEachOthersCanonicalLinks() async throws {
        let client = try makeClient()
        let fixtures = [
            (product: "messaging", origin: "https://messaging.voicetel.com", nextHost: "conversations.twilio.com"),
            (product: "conversations", origin: "https://conversations.voicetel.com", nextHost: "messaging.twilio.com"),
        ]

        for fixture in fixtures {
            MockResponses.shared.reset()
            enqueuePage(
                nextPageURL: "https://\(fixture.nextHost)/v1/Services?PageSize=1&PageToken=PTwrong&Page=1",
                value: "first"
            )
            let first: WirePage = try await pages(for: fixture.product, in: client).fetch(URL(
                string: fixture.origin + "/v1/Services"
            )!)

            do {
                let _: WirePage? = try await pages(for: fixture.product, in: client).fetchNextPage(from: first.meta)
                XCTFail("expected cross-product refusal", file: #filePath, line: #line)
            } catch {
                XCTAssertTrue(error is ConfigurationError, "\(error)")
            }
            XCTAssertEqual(MockResponses.shared.captured.count, 1, "no cross-product request may be sent")
        }
    }

    func testUnknownAndMalformedCanonicalOriginsAreRefusedBeforeSending() async throws {
        let client = try makeClient()
        let hostileURLs = [
            "https://evil.example.com/v1/ConnectionPolicies?PageToken=PANY123",
            "http://voice.twilio.com/v1/ConnectionPolicies?PageToken=PANY123",
            "https://voice.twilio.com:444/v1/ConnectionPolicies?PageToken=PANY123",
            "https://attacker@voice.twilio.com/v1/ConnectionPolicies?PageToken=PANY123",
            "https://voice.twilio.com.evil.example.com/v1/ConnectionPolicies?PageToken=PANY123",
        ]

        for raw in hostileURLs {
            MockResponses.shared.reset()
            enqueuePage(nextPageURL: raw, value: "first")
            let first: WirePage = try await client.voiceV1.pages.fetch(URL(
                string: "https://voiceml.voicetel.com/v1/ConnectionPolicies"
            )!)

            do {
                let _: WirePage? = try await client.voiceV1.pages.fetchNextPage(from: first.meta)
                XCTFail("expected refusal for \(raw)")
            } catch {
                XCTAssertTrue(error is ConfigurationError, "\(error)")
            }
            XCTAssertEqual(MockResponses.shared.captured.count, 1, "no hostile request may be sent: \(raw)")
        }
    }
}
