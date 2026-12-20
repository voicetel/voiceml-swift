import XCTest
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif
@testable import VoiceML

final class Canonical096Tests: XCTestCase {
    private static let accountSid = "AC" + String(repeating: "f", count: 32)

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
            apiKey: "contract-key",
            maxRetries: 0,
            session: URLSession(configuration: configuration)
        )
    }

    private func enqueueJSON(_ object: [String: Any], status: Int) {
        MockResponses.shared.enqueue(.init(
            statusCode: status,
            body: try! JSONSerialization.data(withJSONObject: object),
            headers: ["Content-Type": "application/json"]
        ))
    }

    private func formFields(_ data: Data) -> [String: String] {
        var result: [String: String] = [:]
        let body = String(decoding: data, as: UTF8.self)
        for pair in body.split(separator: "&") {
            let parts = pair.split(separator: "=", maxSplits: 1, omittingEmptySubsequences: false)
            guard parts.count == 2 else { continue }
            let name = String(parts[0]).removingPercentEncoding ?? String(parts[0])
            let value = String(parts[1]).removingPercentEncoding ?? String(parts[1])
            result[name] = value
        }
        return result
    }

    func testCanonicalResponseFieldsAndNullabilityDecode() throws {
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase

        let call = try decoder.decode(Call.self, from: Data("""
        {"sid":"CA1","account_sid":"AC1","status":"completed","stir_verstat":"TN-Validation-Passed-A"}
        """.utf8))
        XCTAssertEqual(call.stirVerstat, "TN-Validation-Passed-A")

        let domain = try decoder.decode(SipDomain.self, from: Data("""
        {"sid":"SD1","transfer_caller_id":"from-transferor","transfer_mode":"sip-only"}
        """.utf8))
        XCTAssertEqual(domain.transferCallerId?.rawValue, "from-transferor")
        XCTAssertEqual(domain.transferMode?.rawValue, "sip-only")

        let payment = try decoder.decode(CallPayment.self, from: Data("""
        {"sid":null,"account_sid":null,"call_sid":null,"date_created":null,"date_updated":null,"uri":null}
        """.utf8))
        XCTAssertNil(payment.sid)
        XCTAssertNil(payment.accountSid)
        XCTAssertNil(payment.callSid)
        XCTAssertNil(payment.dateCreated)
        XCTAssertNil(payment.dateUpdated)
        XCTAssertNil(payment.uri)

        let conference = try decoder.decode(Conference.self, from: Data("""
        {"sid":"CF1","reason_conference_ended":null}
        """.utf8))
        XCTAssertNil(conference.reasonConferenceEnded)
    }

    func testNewKeySecretIsRedacted() {
        let key = NewKey(
            sid: "SKaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa",
            friendlyName: "signing",
            dateCreated: "yesterday",
            dateUpdated: "today",
            secret: "do-not-print-this-secret"
        )

        let children = Mirror(reflecting: key).children
        XCTAssertTrue(children.allSatisfy { !String(describing: $0.value).contains("do-not-print-this-secret") })
        XCTAssertEqual(children.first { $0.label == "secret" }.map { String(describing: $0.value) }, "<redacted>")
        XCTAssertFalse(key.debugDescription.contains("do-not-print-this-secret"))
        XCTAssertFalse(String(reflecting: key).contains("do-not-print-this-secret"))
    }

    func testKeyIdempotencyHeaders() async throws {
        let keySid = "SK" + String(repeating: "a", count: 32)
        enqueueJSON([
            "sid": keySid,
            "friendly_name": "signing",
            "date_created": "yesterday",
            "date_updated": "today",
            "secret": "secret",
        ], status: 201)
        enqueueJSON([
            "sid": keySid,
            "friendly_name": "signing-2",
            "date_created": "yesterday",
            "date_updated": "today",
        ], status: 200)
        let client = try makeClient()

        _ = try await client.keys.create(
            .init(friendlyName: "signing"),
            idempotencyKey: "create-header"
        )
        _ = try await client.keys.update(
            sid: keySid,
            .init(friendlyName: "signing-2"),
            idempotencyKey: "update-header"
        )

        let captured = MockResponses.shared.captured
        XCTAssertEqual(captured.count, 2)
        XCTAssertEqual(captured[0].headers["Idempotency-Key"], "create-header")
        XCTAssertEqual(captured[1].headers["Idempotency-Key"], "update-header")
    }

    func testUserDefinedMessageUsesCanonicalContentField() async throws {
        let callSid = "CA" + String(repeating: "1", count: 32)
        enqueueJSON([
            "sid": "KX" + String(repeating: "1", count: 32),
            "account_sid": Self.accountSid,
            "call_sid": callSid,
            "date_created": "Wed, 18 Dec 2019 20:02:01 +0000",
        ], status: 201)
        let client = try makeClient()

        let message = try await client.calls.sendUserDefinedMessage(
            callSid: callSid,
            payload: ["hello": "world"],
            idempotencyKey: "dedup-1",
            idempotencyKeyHeader: "dedup-header-1"
        )
        XCTAssertEqual(message.callSid, callSid)

        let request = MockResponses.shared.captured[0]
        XCTAssertEqual(request.headers["Idempotency-Key"], "dedup-header-1")
        XCTAssertEqual(request.method, "POST")
        XCTAssertEqual(
            request.url.path,
            "/2010-04-01/Accounts/\(Self.accountSid)/Calls/\(callSid)/UserDefinedMessages.json"
        )
        let form = formFields(request.body)
        XCTAssertEqual(form["IdempotencyKey"], "dedup-1")
        let content = try XCTUnwrap(form["Content"])
        let object = try XCTUnwrap(
            try JSONSerialization.jsonObject(with: Data(content.utf8)) as? [String: String]
        )
        XCTAssertEqual(object, ["hello": "world"])
        XCTAssertNil(form["hello"])
    }

    func testUserDefinedMessageAcceptsSerializedNestedContent() async throws {
        let callSid = "CA" + String(repeating: "4", count: 32)
        enqueueJSON([
            "sid": "KX" + String(repeating: "4", count: 32),
            "account_sid": Self.accountSid,
            "call_sid": callSid,
            "date_created": "Wed, 18 Dec 2019 20:02:01 +0000",
        ], status: 201)
        let client = try makeClient()
        let content = "{\"hello\":{\"nested\":[1,true]}}"

        _ = try await client.calls.sendUserDefinedMessage(
            callSid: callSid,
            content: content,
            idempotencyKey: "dedup-nested"
        )

        let form = formFields(MockResponses.shared.captured[0].body)
        XCTAssertEqual(form["Content"], content)
        XCTAssertEqual(form["IdempotencyKey"], "dedup-nested")
    }

    func testUserDefinedMessageSubscriptionWireShape() async throws {
        let callSid = "CA" + String(repeating: "2", count: 32)
        let subscriptionSid = "ZY" + String(repeating: "3", count: 32)
        enqueueJSON([
            "sid": subscriptionSid,
            "account_sid": Self.accountSid,
            "call_sid": callSid,
            "date_created": "Wed, 18 Dec 2019 20:02:01 +0000",
            "uri": "/subscription",
        ], status: 201)
        let client = try makeClient()

        let subscription = try await client.calls.createUserDefinedMessageSubscription(
            callSid: callSid,
            .init(
                callback: "https://example.com/udm",
                idempotencyKey: "dedup-2",
                method: .post
            ),
            idempotencyKeyHeader: "dedup-header-2"
        )

        XCTAssertEqual(subscription.sid, subscriptionSid)
        XCTAssertEqual(subscription.callSid, callSid)
        let request = MockResponses.shared.captured[0]
        XCTAssertEqual(request.headers["Idempotency-Key"], "dedup-header-2")
        XCTAssertEqual(
            request.url.path,
            "/2010-04-01/Accounts/\(Self.accountSid)/Calls/\(callSid)/UserDefinedMessageSubscriptions.json"
        )
        let form = formFields(request.body)
        XCTAssertEqual(form["Callback"], "https://example.com/udm")
        XCTAssertEqual(form["IdempotencyKey"], "dedup-2")
        XCTAssertEqual(form["Method"], "POST")
    }
}
