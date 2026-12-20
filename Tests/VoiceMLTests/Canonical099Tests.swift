import XCTest
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif
@testable import VoiceML

/// Wire coverage for the request and response changes in canonical OpenAPI 0.9.9.
final class Canonical099Tests: XCTestCase {
    private static let accountSid = "AC" + String(repeating: "f", count: 32)
    private static let callSid = "CA" + String(repeating: "2", count: 32)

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

    /// Form pairs in wire order, so repeated keys stay visible.
    private func formPairs(_ data: Data) -> [(String, String)] {
        String(decoding: data, as: UTF8.self).split(separator: "&").compactMap { pair in
            let parts = pair.split(separator: "=", maxSplits: 1, omittingEmptySubsequences: false)
            guard parts.count == 2 else { return nil }
            let decode: (Substring) -> String = {
                String($0).replacingOccurrences(of: "+", with: " ").removingPercentEncoding ?? String($0)
            }
            return (decode(parts[0]), decode(parts[1]))
        }
    }

    private func form(_ data: Data) -> [String: String] {
        Dictionary(formPairs(data), uniquingKeysWith: { first, _ in first })
    }

    private var lastRequest: MockResponses.CapturedRequest {
        MockResponses.shared.captured.last!
    }

    // MARK: - Recording-create Trim

    func testStartRecordingSendsTrim() async throws {
        let client = try makeClient()
        enqueueJSON(["sid": "RE" + String(repeating: "4", count: 32)])
        _ = try await client.calls.startRecording(
            callSid: Self.callSid,
            body: .init(trim: "do-not-trim")
        )
        let request = lastRequest
        XCTAssertEqual(request.method, "POST")
        XCTAssertTrue(request.url.path.hasSuffix("/Calls/\(Self.callSid)/Recordings.json"))
        XCTAssertEqual(form(request.body)["Trim"], "do-not-trim")
    }

    func testStartRecordingSendsTrimSilenceSpellingVerbatim() async throws {
        // The REST field is an open string: any spelling is forwarded verbatim.
        let client = try makeClient()
        enqueueJSON(["sid": "RE" + String(repeating: "4", count: 32)])
        _ = try await client.calls.startRecording(
            callSid: Self.callSid,
            body: .init(trim: "trim-silence")
        )
        XCTAssertEqual(form(lastRequest.body)["Trim"], "trim-silence")
    }

    func testStartRecordingOmitsTrimWhenUnset() async throws {
        let client = try makeClient()
        enqueueJSON(["sid": "RE" + String(repeating: "4", count: 32)])
        _ = try await client.calls.startRecording(callSid: Self.callSid)
        XCTAssertFalse(formPairs(lastRequest.body).contains { $0.0 == "Trim" })
    }

    // MARK: - Fixture

    func testVendoredFixtureDeclaresRecordingCreateTrim() throws {
        let fixture = URL(fileURLWithPath: #filePath, isDirectory: false)
            .deletingLastPathComponent()
            .appendingPathComponent("Fixtures/voiceml-openapi.json")
        let spec = try JSONSerialization.jsonObject(with: Data(contentsOf: fixture)) as! [String: Any]
        let paths = spec["paths"] as! [String: Any]
        let callRecordings = paths["/2010-04-01/Accounts/{AccountSid}/Calls/{CallSid}/Recordings.json"] as! [String: Any]
        let post = callRecordings["post"] as! [String: Any]
        let requestBody = post["requestBody"] as! [String: Any]
        let content = requestBody["content"] as! [String: Any]
        let formContent = content["application/x-www-form-urlencoded"] as! [String: Any]
        let schema = formContent["schema"] as! [String: Any]
        let props = schema["properties"] as! [String: Any]
        let trim = props["Trim"] as! [String: Any]
        XCTAssertEqual(trim["default"] as? String, "do-not-trim")
        XCTAssertEqual(trim["type"] as? String, "string")
        XCTAssertNil(trim["enum"], "recording-create Trim is an open string, not an enum")
    }
}
