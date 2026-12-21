import XCTest
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif
@testable import VoiceML

/// Wire coverage for the request fields added in canonical OpenAPI 0.9.11.
final class Canonical0911Tests: XCTestCase {
    private static let accountSid = "AC" + String(repeating: "f", count: 32)
    private static let callSid = "CA" + String(repeating: "2", count: 32)
    private static let conferenceSid = "CF" + String(repeating: "3", count: 32)
    private static let messageSid = "SM" + String(repeating: "4", count: 32)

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

    private func enqueueJSON(_ object: [String: Any] = [:], status: Int = 200) {
        MockResponses.shared.enqueue(.init(
            statusCode: status,
            body: try! JSONSerialization.data(withJSONObject: object),
            headers: ["Content-Type": "application/json"]
        ))
    }

    private func form(_ data: Data) -> [String: String] {
        var result: [String: String] = [:]
        for pair in String(decoding: data, as: UTF8.self).split(separator: "&") {
            let parts = pair.split(separator: "=", maxSplits: 1, omittingEmptySubsequences: false)
            guard parts.count == 2 else { continue }
            let decode: (Substring) -> String = {
                String($0).replacingOccurrences(of: "+", with: " ").removingPercentEncoding ?? String($0)
            }
            result[decode(parts[0])] = decode(parts[1])
        }
        return result
    }

    private var lastRequest: MockResponses.CapturedRequest {
        MockResponses.shared.captured.last!
    }

    func testUpdateCallSendsTimeLimit() async throws {
        let client = try makeClient()
        enqueueJSON(["sid": Self.callSid, "account_sid": Self.accountSid, "status": "in-progress"])
        _ = try await client.calls.update(callSid: Self.callSid, body: .init(timeLimit: 90))
        let request = lastRequest
        XCTAssertEqual(request.method, "POST")
        XCTAssertTrue(request.url.path.hasSuffix("/Calls/\(Self.callSid).json"))
        XCTAssertEqual(form(request.body)["TimeLimit"], "90")
    }

    func testCreateParticipantSendsByoc() async throws {
        let client = try makeClient()
        enqueueJSON(["call_sid": Self.callSid, "conference_sid": Self.conferenceSid, "status": "queued"], status: 201)
        _ = try await client.conferences.createParticipant(
            conferenceSid: Self.conferenceSid,
            body: .init(
                from: "+14155550100",
                to: "+14155550101",
                byoc: "BY0123456789abcdef0123456789abcdef"
            )
        )
        let request = lastRequest
        XCTAssertTrue(request.url.path.hasSuffix("/Conferences/\(Self.conferenceSid)/Participants.json"))
        let fields = form(request.body)
        XCTAssertEqual(fields["From"], "+14155550100")
        XCTAssertEqual(fields["To"], "+14155550101")
        XCTAssertEqual(fields["Byoc"], "BY0123456789abcdef0123456789abcdef")
    }

    func testCreateFeedbackSendsRequiredOutcome() async throws {
        let client = try makeClient()
        enqueueJSON([
            "account_sid": Self.accountSid,
            "message_sid": Self.messageSid,
            "outcome": "unconfirmed",
            "date_created": "Mon, 17 Oct 2026 12:00:00 +0000",
            "date_updated": "Mon, 17 Oct 2026 12:00:00 +0000",
            "uri": "/2010-04-01/Accounts/\(Self.accountSid)/Messages/\(Self.messageSid)/Feedback.json",
        ])
        let feedback = try await client.messages.createFeedback(
            sid: Self.messageSid,
            .init(outcome: "unconfirmed")
        )
        XCTAssertTrue(lastRequest.url.path.hasSuffix("/Messages/\(Self.messageSid)/Feedback.json"))
        XCTAssertEqual(form(lastRequest.body)["Outcome"], "unconfirmed")
        XCTAssertEqual(feedback.outcome, "unconfirmed")
    }
}
