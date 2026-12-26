import XCTest
import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif
@testable import VoiceML

/// Wire and fixture coverage for OpenAPI 0.9.22 SIP Domain MessageWaiting.
final class Canonical0922Tests: XCTestCase {
    private static let accountSid = "AC" + String(repeating: "a", count: 32)
    private static let domainSid = "SD" + String(repeating: "1", count: 32)
    private static let username = "alice.1"
    private static let path = "/2010-04-01/Accounts/\(accountSid)/SIP/Domains/\(domainSid)/MessageWaiting/\(username).json"

    override func setUp() {
        super.setUp()
        MockResponses.shared.reset()
        TransportBackoffOverride.maxMillis = 1
    }

    private func makeClient() throws -> VoiceMLClient {
        let configuration = URLSessionConfiguration.ephemeral
        configuration.protocolClasses = [MockURLProtocol.self]
        return try VoiceMLClient(
            accountSid: Self.accountSid,
            apiKey: "test-key",
            maxRetries: 0,
            session: URLSession(configuration: configuration)
        )
    }

    private func payloadJSON(username: String = Canonical0922Tests.username) -> [String: Any] {
        [
            "account_sid": Self.accountSid,
            "domain_sid": Self.domainSid,
            "username": username,
            "new_messages": 3,
            "old_messages": 1,
            "messages_waiting": true,
            "date_updated": "Sat, 26 Dec 2026 12:00:00 +0000",
            "uri": "/2010-04-01/Accounts/\(Self.accountSid)/SIP/Domains/\(Self.domainSid)/MessageWaiting/\(username).json",
        ]
    }

    private func enqueueJSON(status: Int, object: Any) throws {
        MockResponses.shared.enqueue(.init(
            statusCode: status,
            body: try JSONSerialization.data(withJSONObject: object),
            headers: ["Content-Type": "application/json"]
        ))
    }

    func testFetchDecodesCountsAndUsesExactRoute() async throws {
        let client = try makeClient()
        try enqueueJSON(status: 200, object: payloadJSON())

        let counts = try await client.sip.domains.fetchMessageWaiting(
            domainSid: Self.domainSid, username: Self.username)

        XCTAssertEqual(counts.accountSid, Self.accountSid)
        XCTAssertEqual(counts.domainSid, Self.domainSid)
        XCTAssertEqual(counts.username, Self.username)
        XCTAssertEqual(counts.newMessages, 3)
        XCTAssertEqual(counts.oldMessages, 1)
        XCTAssertEqual(counts.messagesWaiting, true)
        XCTAssertEqual(counts.dateUpdated, "Sat, 26 Dec 2026 12:00:00 +0000")
        XCTAssertEqual(counts.uri, Self.path)

        let req = try XCTUnwrap(MockResponses.shared.captured.last)
        XCTAssertEqual(req.method, "GET")
        XCTAssertEqual(req.url.absoluteString, "https://voiceml.voicetel.com\(Self.path)")
        XCTAssertNil(URLComponents(url: req.url, resolvingAgainstBaseURL: false)?.percentEncodedQuery)
        XCTAssertTrue(req.body.isEmpty)
        XCTAssertNil(req.headers["Idempotency-Key"])
    }

    func testUpdatePostsTypedFormOmitsUnsetFieldsAndSkipsIdempotencyKey() async throws {
        let client = try makeClient()
        try enqueueJSON(status: 201, object: payloadJSON())
        try enqueueJSON(status: 200, object: payloadJSON())

        let created = try await VoiceMLClient.withIdempotencyKey("not-declared-here") {
            try await client.sip.domains.updateMessageWaiting(
                domainSid: Self.domainSid,
                username: Self.username,
                .init(newMessages: 3, oldMessages: 1)
            )
        }
        let updated = try await VoiceMLClient.withIdempotencyKey("not-declared-here") {
            try await client.sip.domains.updateMessageWaiting(
                domainSid: Self.domainSid,
                username: Self.username,
                .init(oldMessages: 0)
            )
        }

        XCTAssertEqual(created.newMessages, 3)
        XCTAssertEqual(updated.messagesWaiting, true)
        let captured = MockResponses.shared.captured
        XCTAssertEqual(captured.count, 2)
        XCTAssertEqual(captured.map(\.method), ["POST", "POST"])
        XCTAssertEqual(captured.map(\.url.absoluteString), [
            "https://voiceml.voicetel.com\(Self.path)",
            "https://voiceml.voicetel.com\(Self.path)",
        ])
        XCTAssertEqual(String(decoding: captured[0].body, as: UTF8.self), "NewMessages=3&OldMessages=1")
        XCTAssertEqual(String(decoding: captured[1].body, as: UTF8.self), "OldMessages=0")
        XCTAssertEqual(captured[0].headers["Content-Type"], "application/x-www-form-urlencoded")
        XCTAssertTrue(captured.allSatisfy { $0.headers["Idempotency-Key"] == nil })
    }

    func testRecordingSettingsUpdateAlsoSkipsIdempotencyKey() async throws {
        let client = try makeClient()
        try enqueueJSON(status: 200, object: ["mode": "do-not-record", "trim": "trim-silence"])

        let recording = try await VoiceMLClient.withIdempotencyKey("not-declared-here") {
            try await client.sip.domains.updateRecording(
                domainSid: Self.domainSid,
                .init(mode: .doNotRecord, trim: .trimSilence)
            )
        }

        XCTAssertEqual(recording.mode, .doNotRecord)
        let req = try XCTUnwrap(MockResponses.shared.captured.last)
        XCTAssertEqual(req.method, "POST")
        XCTAssertEqual(req.url.absoluteString, "https://voiceml.voicetel.com/2010-04-01/Accounts/"
            + "\(Self.accountSid)/SIP/Domains/\(Self.domainSid)/Recording.json")
        XCTAssertEqual(String(decoding: req.body, as: UTF8.self), "Mode=do-not-record&Trim=trim-silence")
        XCTAssertNil(req.headers["Idempotency-Key"])
    }

    func testDeleteSendsBodylessDeleteAndUsernameIsPercentEncoded() async throws {
        let client = try makeClient()
        MockResponses.shared.enqueue(.init(statusCode: 204, body: Data(), headers: [:]))

        try await client.sip.domains.deleteMessageWaiting(domainSid: Self.domainSid, username: "alice+1")

        let req = try XCTUnwrap(MockResponses.shared.captured.last)
        XCTAssertEqual(req.method, "DELETE")
        XCTAssertEqual(req.url.absoluteString, "https://voiceml.voicetel.com/2010-04-01/Accounts/"
            + "\(Self.accountSid)/SIP/Domains/\(Self.domainSid)/MessageWaiting/alice%2B1.json")
        XCTAssertTrue(req.body.isEmpty)
        XCTAssertNil(req.headers["Content-Type"])
    }

    func testUnknownUserMapsCanonicalNotFoundError() async throws {
        let client = try makeClient()
        try enqueueJSON(status: 404, object: [
            "code": 20404,
            "message": "The requested resource was not found",
            "more_info": "https://www.twilio.com/docs/errors/20404",
            "status": 404,
        ])

        do {
            _ = try await client.sip.domains.fetchMessageWaiting(
                domainSid: Self.domainSid, username: Self.username)
            XCTFail("expected NotFoundError")
        } catch let error as NotFoundError {
            XCTAssertEqual(error.statusCode, 404)
            XCTAssertEqual(error.code, 20404)
        } catch {
            XCTFail("wrong error type: \(error)")
        }
    }

    func testVendoredFixtureDeclaresMessageWaitingOperationsAndModel() throws {
        let url = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .appendingPathComponent("Fixtures/voiceml-openapi.json")
        let spec = try JSONSerialization.jsonObject(with: Data(contentsOf: url)) as! [String: Any]
        XCTAssertEqual((spec["info"] as? [String: Any])?["version"] as? String, "0.9.22")
        XCTAssertEqual(voiceMLVersion, "0.9.22")

        let paths = try XCTUnwrap(spec["paths"] as? [String: Any])
        XCTAssertEqual(paths.count, 205)
        var operationCount = 0
        for path in paths.values {
            let item = path as! [String: Any]
            for method in ["get", "post", "put", "delete", "patch"] where item[method] != nil {
                operationCount += 1
            }
        }
        XCTAssertEqual(operationCount, 364)

        let template = "/2010-04-01/Accounts/{AccountSid}/SIP/Domains/{DomainSid}/MessageWaiting/{Username}.json"
        let path = try XCTUnwrap(paths[template] as? [String: Any])
        let get = try XCTUnwrap(path["get"] as? [String: Any])
        let post = try XCTUnwrap(path["post"] as? [String: Any])
        let delete = try XCTUnwrap(path["delete"] as? [String: Any])
        XCTAssertEqual(get["operationId"] as? String, "sip_message_waiting.fetch")
        XCTAssertEqual(post["operationId"] as? String, "sip_message_waiting.update")
        XCTAssertEqual(delete["operationId"] as? String, "sip_message_waiting.delete")

        let requestBody = try XCTUnwrap(post["requestBody"] as? [String: Any])
        let content = try XCTUnwrap(requestBody["content"] as? [String: Any])
        let form = try XCTUnwrap(content["application/x-www-form-urlencoded"] as? [String: Any])
        let schema = try XCTUnwrap(form["schema"] as? [String: Any])
        let properties = try XCTUnwrap(schema["properties"] as? [String: Any])
        XCTAssertEqual(Set(properties.keys), ["NewMessages", "OldMessages"])

        let components = try XCTUnwrap(spec["components"] as? [String: Any])
        let schemas = try XCTUnwrap(components["schemas"] as? [String: Any])
        let model = try XCTUnwrap(schemas["SipMessageWaiting"] as? [String: Any])
        XCTAssertEqual(model["required"] as? [String], [
            "account_sid", "domain_sid", "username", "new_messages",
            "old_messages", "messages_waiting", "date_updated", "uri",
        ])
        let modelProperties = try XCTUnwrap(model["properties"] as? [String: Any])
        XCTAssertEqual(Set(modelProperties.keys), Set(model["required"] as! [String]))
        XCTAssertEqual((get["responses"] as? [String: Any])?["200"] != nil, true)
        XCTAssertEqual((delete["responses"] as? [String: Any])?["204"] != nil, true)
    }
}
