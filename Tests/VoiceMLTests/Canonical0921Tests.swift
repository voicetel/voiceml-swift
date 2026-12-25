import XCTest
import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif
@testable import VoiceML

/// Wire and fixture coverage for OpenAPI 0.9.21 Voice v2 Recording Configurations.
final class Canonical0921Tests: XCTestCase {
    private static let accountSid = "AC" + String(repeating: "a", count: 32)
    private static let configId = "voice_recordingconfiguration_01manqhpqnfa38k84en03gqd4b"
    private static let root = "/v2/Configurations/Recording"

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

    private func payloadJSON() -> [String: Any] {
        [
            "account_sid": Self.accountSid,
            "configuration": [
                "callRecordingStatusCallback": ["events": ["completed"], "method": "POST", "url": "https://example.com/cb"],
                "compositionPolicy": ["channels": "mono", "track": NSNull(), "trim": "do-not-trim"],
                "conferenceRecordingStatusCallback": NSNull(),
                "configurationType": "Recording",
                "features": NSNull(),
                "mediaTransformations": NSNull(),
            ],
            "date_created": "2026-12-25T04:32:00Z",
            "date_updated": "2026-12-25T04:32:00Z",
            "description": "desc",
            "id": Self.configId,
            "unique_name": "my_cfg",
        ]
    }

    private func enqueueJSON(status: Int, object: Any) throws {
        MockResponses.shared.enqueue(.init(
            statusCode: status,
            body: try JSONSerialization.data(withJSONObject: object),
            headers: ["Content-Type": "application/json"]
        ))
    }

    func testCreateSendsJSONBodyWithoutSuffixAndDecodes() async throws {
        let client = try makeClient()
        try enqueueJSON(status: 201, object: payloadJSON())

        let out = try await client.voiceV2RecordingConfigurations.create(.init(
            configuration: .init(
                compositionPolicy: .init(channels: "mono"),
                configurationType: "Recording"
            ),
            description: "desc",
            uniqueName: "my_cfg"
        ))

        let req = try XCTUnwrap(MockResponses.shared.captured.last)
        XCTAssertEqual(req.method, "POST")
        XCTAssertEqual(req.url.absoluteString, "https://voiceml.voicetel.com\(Self.root)")
        XCTAssertTrue(req.headers["Content-Type"]?.contains("application/json") == true)
        XCTAssertNil(req.headers["Idempotency-Key"])
        let body = try XCTUnwrap(try JSONSerialization.jsonObject(with: req.body) as? [String: Any])
        XCTAssertEqual(Set(body.keys), ["configuration", "description", "unique_name"])
        XCTAssertEqual(body["unique_name"] as? String, "my_cfg")
        let conf = try XCTUnwrap(body["configuration"] as? [String: Any])
        XCTAssertEqual(conf["configurationType"] as? String, "Recording")
        XCTAssertNil(body["uniqueName"])

        XCTAssertEqual(out.id, Self.configId)
        XCTAssertEqual(out.uniqueName, "my_cfg")
        XCTAssertEqual(out.accountSid, Self.accountSid)
        XCTAssertEqual(out.configuration?.configurationType, "Recording")
        XCTAssertEqual(out.configuration?.compositionPolicy?.channels, "mono")
        XCTAssertEqual(out.configuration?.compositionPolicy?.trim, "do-not-trim")
        XCTAssertEqual(out.configuration?.callRecordingStatusCallback?.method, "POST")
    }

    func testCreateOmitsNilOptionalFields() async throws {
        let client = try makeClient()
        try enqueueJSON(status: 201, object: payloadJSON())

        _ = try await client.voiceV2RecordingConfigurations.create(.init(
            configuration: .init(configurationType: "Recording")
        ))

        let req = try XCTUnwrap(MockResponses.shared.captured.last)
        let body = try XCTUnwrap(try JSONSerialization.jsonObject(with: req.body) as? [String: Any])
        XCTAssertEqual(Set(body.keys), ["configuration"])
    }

    func testFetchByIdOrUniqueNameUsesExactItemPath() async throws {
        let client = try makeClient()
        try enqueueJSON(status: 200, object: payloadJSON())
        try enqueueJSON(status: 200, object: payloadJSON())

        _ = try await client.voiceV2RecordingConfigurations.fetch(idOrUniqueName: Self.configId)
        _ = try await client.voiceV2RecordingConfigurations.fetch(idOrUniqueName: "my_cfg")

        let captured = MockResponses.shared.captured
        XCTAssertEqual(captured.count, 2)
        XCTAssertEqual(captured[0].method, "GET")
        XCTAssertEqual(captured[0].url.absoluteString, "https://voiceml.voicetel.com\(Self.root)/\(Self.configId)")
        XCTAssertEqual(captured[1].url.absoluteString, "https://voiceml.voicetel.com\(Self.root)/my_cfg")
        XCTAssertTrue(captured[1].body.isEmpty)
    }

    func testListSendsCamelCaseQueryAndDecodesContentMeta() async throws {
        let client = try makeClient()
        let page: [String: Any] = [
            "content": [payloadJSON()],
            "meta": [
                "direct_token": true,
                "list_key": "content",
                "next_token": "tok2",
                "page_size": 1,
                "previous_token": "",
            ],
        ]
        try enqueueJSON(status: 200, object: page)

        let out = try await client.voiceV2RecordingConfigurations.list(pageSize: 1, pageToken: "tok prev")

        let req = try XCTUnwrap(MockResponses.shared.captured.last)
        XCTAssertEqual(req.method, "GET")
        let comps = try XCTUnwrap(URLComponents(url: req.url, resolvingAgainstBaseURL: false))
        XCTAssertEqual(comps.path, Self.root)
        var q: [String: String] = [:]
        for item in comps.queryItems ?? [] {
            if let v = item.value { q[item.name] = v }
        }
        XCTAssertEqual(q, ["pageSize": "1", "pageToken": "tok prev"])
        XCTAssertEqual(out.content.count, 1)
        XCTAssertEqual(out.content.first?.id, Self.configId)
        XCTAssertEqual(out.meta?.nextToken, "tok2")
        XCTAssertEqual(out.meta?.pageSize, 1)
        XCTAssertEqual(out.meta?.directToken, true)

        try enqueueJSON(status: 200, object: page)
        _ = try await client.voiceV2RecordingConfigurations.list()
        let emptyQ = MockResponses.shared.captured.last?.url
        XCTAssertNil(emptyQ.flatMap { URLComponents(url: $0, resolvingAgainstBaseURL: false)?.percentEncodedQuery })
    }

    func testUpdateSendsPutJSONAndDeleteSendsBodylessDelete() async throws {
        let client = try makeClient()
        try enqueueJSON(status: 200, object: payloadJSON())
        MockResponses.shared.enqueue(.init(statusCode: 204, body: Data(), headers: [:]))

        let updated = try await client.voiceV2RecordingConfigurations.update(
            id: Self.configId,
            .init(configuration: .init(configurationType: "Recording"))
        )
        XCTAssertEqual(updated.id, Self.configId)

        try await client.voiceV2RecordingConfigurations.delete(id: Self.configId)

        let captured = MockResponses.shared.captured
        XCTAssertEqual(captured.count, 2)
        let put = captured[0]
        XCTAssertEqual(put.method, "PUT")
        XCTAssertEqual(put.url.absoluteString, "https://voiceml.voicetel.com\(Self.root)/\(Self.configId)")
        let putBody = try XCTUnwrap(try JSONSerialization.jsonObject(with: put.body) as? [String: Any])
        XCTAssertEqual(putBody["configuration"] as? [String: String], ["configurationType": "Recording"])

        let del = captured[1]
        XCTAssertEqual(del.method, "DELETE")
        XCTAssertEqual(del.url.absoluteString, "https://voiceml.voicetel.com\(Self.root)/\(Self.configId)")
        XCTAssertTrue(del.body.isEmpty)
    }

    func testUnknownIdMapsCanonical46004Error() async throws {
        let client = try makeClient()
        try enqueueJSON(status: 404, object: [
            "code": 46004,
            "message": "Recording: Configuration not found in account",
            "more_info": "https://www.twilio.com/docs/errors/46004",
            "status": 404,
        ])

        do {
            _ = try await client.voiceV2RecordingConfigurations.fetch(idOrUniqueName: "missing")
            XCTFail("expected NotFoundError")
        } catch let error as NotFoundError {
            XCTAssertEqual(error.statusCode, 404)
            XCTAssertEqual(error.code, 46004)
        } catch {
            XCTFail("wrong error type: \(error)")
        }
    }

    func testVendoredFixtureDeclaresAllFiveRecordingConfigurationOperations() throws {
        let url = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .appendingPathComponent("Fixtures/voiceml-openapi.json")
        let spec = try JSONSerialization.jsonObject(with: Data(contentsOf: url)) as! [String: Any]
        XCTAssertEqual((spec["info"] as? [String: Any])?["version"] as? String, "0.9.21")
        XCTAssertEqual(voiceMLVersion, "0.9.21")

        let paths = try XCTUnwrap(spec["paths"] as? [String: Any])
        XCTAssertEqual(paths.count, 204)
        let col = try XCTUnwrap(paths[Self.root] as? [String: Any])
        let item = try XCTUnwrap(paths["\(Self.root)/{IdOrUniqueName}"] as? [String: Any])
        XCTAssertEqual((col["get"] as? [String: Any])?["operationId"] as? String, "voice.v2.recordingConfigurations.list")
        XCTAssertEqual((col["post"] as? [String: Any])?["operationId"] as? String, "voice.v2.recordingConfigurations.create")
        XCTAssertEqual((item["get"] as? [String: Any])?["operationId"] as? String, "voice.v2.recordingConfigurations.fetch")
        XCTAssertEqual((item["put"] as? [String: Any])?["operationId"] as? String, "voice.v2.recordingConfigurations.update")
        XCTAssertEqual((item["delete"] as? [String: Any])?["operationId"] as? String, "voice.v2.recordingConfigurations.delete")
    }
}
