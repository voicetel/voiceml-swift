import XCTest
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif
@testable import VoiceML

/// Wire and fixture coverage for the previous canonical release.
final class Canonical0912Tests: XCTestCase {
    private static let accountSid = "AC" + String(repeating: "f", count: 32)
    private static let callSid = "CA" + String(repeating: "2", count: 32)
    private static let archiveDate = "2026-12-21"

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

    func testArchivedCallDeleteUsesCanonicalVoiceV1Path() async throws {
        let client = try makeClient()
        MockResponses.shared.enqueue(.init(statusCode: 204, body: Data(), headers: [:]))

        try await client.voiceV1.archives.delete(date: Self.archiveDate, sid: Self.callSid)

        let request = MockResponses.shared.captured.last!
        XCTAssertEqual(request.method, "DELETE")
        XCTAssertEqual(
            request.url.absoluteString,
            "https://voiceml.voicetel.com/v1/Archives/\(Self.archiveDate)/Calls/\(Self.callSid)"
        )
        XCTAssertTrue(request.body.isEmpty)
    }

    func testVendoredFixtureDeclaresArchivedCallOperation() throws {
        let fixture = URL(fileURLWithPath: #filePath, isDirectory: false)
            .deletingLastPathComponent()
            .appendingPathComponent("Fixtures/voiceml-openapi.json")
        let spec = try JSONSerialization.jsonObject(with: Data(contentsOf: fixture)) as! [String: Any]
        let info = spec["info"] as! [String: Any]
        XCTAssertEqual(info["version"] as? String, "0.9.22")

        let paths = spec["paths"] as! [String: Any]
        let path = paths["/v1/Archives/{Date}/Calls/{Sid}"] as! [String: Any]
        let delete = path["delete"] as! [String: Any]
        XCTAssertEqual(delete["operationId"] as? String, "voice.v1.archives.delete")
        XCTAssertEqual(delete["tags"] as? [String], ["VoiceV1ArchivedCall"])
        XCTAssertNotNil((delete["responses"] as? [String: Any])?["204"])
        let parameters = path["parameters"] as! [[String: Any]]
        XCTAssertEqual(parameters.map { $0["name"] as? String }, ["Date", "Sid"])

        let tags = spec["tags"] as! [[String: Any]]
        XCTAssertTrue(tags.contains { $0["name"] as? String == "VoiceV1ArchivedCall" })
        let groups = spec["x-tagGroups"] as! [[String: Any]]
        let group = try XCTUnwrap(groups.first { $0["name"] as? String == "Voice v1 — Archived Calls" })
        XCTAssertEqual(group["tags"] as? [String], ["VoiceV1ArchivedCall", "VoiceV1ExportDay"])
    }

    func testExportDaysListAndFetch() async throws {
        let client = try makeClient()
        let body: [String: Any] = [
            "days": [[
                "create_date": "Mon, 21 Dec 2026 12:00:00 +0000",
                "day": Self.archiveDate,
                "friendly_name": "calls",
                "redirect_to": "https://s3.example.com/calls-day.gz",
                "resource_type": "calls",
                "size": 123,
            ]],
            "meta": ["page": 0, "page_size": 50],
        ]
        MockResponses.shared.enqueue(.init(
            statusCode: 200,
            body: try! JSONSerialization.data(withJSONObject: body),
            headers: ["Content-Type": "application/json"]
        ))

        let page = try await client.voiceV1.exportDays.list()
        XCTAssertEqual(page.days.count, 1)
        XCTAssertEqual(page.days[0].day, Self.archiveDate)
        XCTAssertEqual(page.days[0].resourceType, "calls")
        XCTAssertEqual(page.days[0].size, 123)
        let listRequest = MockResponses.shared.captured[0]
        XCTAssertEqual(listRequest.method, "GET")
        XCTAssertEqual(listRequest.url.absoluteString, "https://voiceml.voicetel.com/v1/Exports/Calls/Days")
        XCTAssertNil(listRequest.url.query)

        MockResponses.shared.enqueue(.init(
            statusCode: 302,
            body: Data(),
            headers: ["Location": "https://s3.example.com/calls-day.gz?sig=1"]
        ))
        MockResponses.shared.enqueue(.init(
            statusCode: 200,
            body: Data("gzip-json-lines".utf8),
            headers: ["Content-Type": "application/gzip"]
        ))
        let (data, response) = try await client.voiceV1.exportDays.fetch(day: Self.archiveDate)
        XCTAssertEqual(String(decoding: data, as: UTF8.self), "gzip-json-lines")
        XCTAssertEqual(response.statusCode, 200)

        let requests = MockResponses.shared.captured
        XCTAssertEqual(requests.count, 3)
        XCTAssertEqual(requests[1].method, "GET")
        XCTAssertEqual(requests[1].url.path, "/v1/Exports/Calls/Days/\(Self.archiveDate)")
        XCTAssertNotNil(requests[1].headers["Authorization"])
        XCTAssertEqual(requests[2].url.host, "s3.example.com")
        XCTAssertNil(requests[2].headers["Authorization"])
    }

    func testVendoredFixtureDeclaresExportDayOperations() throws {
        let fixture = URL(fileURLWithPath: #filePath, isDirectory: false)
            .deletingLastPathComponent()
            .appendingPathComponent("Fixtures/voiceml-openapi.json")
        let spec = try JSONSerialization.jsonObject(with: Data(contentsOf: fixture)) as! [String: Any]
        let paths = spec["paths"] as! [String: Any]
        let listPath = paths["/v1/Exports/Calls/Days"] as! [String: Any]
        let fetchPath = paths["/v1/Exports/Calls/Days/{Day}"] as! [String: Any]
        let list = listPath["get"] as! [String: Any]
        let fetch = fetchPath["get"] as! [String: Any]
        XCTAssertEqual(list["operationId"] as? String, "voice.v1.exportDays.list")
        XCTAssertEqual(fetch["operationId"] as? String, "voice.v1.exportDays.fetch")
        XCTAssertEqual(list["tags"] as? [String], ["VoiceV1ExportDay"])
        XCTAssertEqual(fetch["tags"] as? [String], ["VoiceV1ExportDay"])
        XCTAssertNotNil((fetch["responses"] as? [String: Any])?["302"])
        let parameters = fetchPath["parameters"] as! [[String: Any]]
        XCTAssertEqual(parameters.map { $0["name"] as? String }, ["Day"])

        let tags = spec["tags"] as! [[String: Any]]
        XCTAssertTrue(tags.contains { $0["name"] as? String == "VoiceV1ExportDay" })
        let groups = spec["x-tagGroups"] as! [[String: Any]]
        let group = try XCTUnwrap(groups.first { $0["name"] as? String == "Voice v1 — Archived Calls" })
        XCTAssertEqual(group["tags"] as? [String], ["VoiceV1ArchivedCall", "VoiceV1ExportDay"])

        let components = spec["components"] as! [String: Any]
        let schemas = components["schemas"] as! [String: Any]
        XCTAssertNotNil(schemas["VoiceV1ExportDay"])
        XCTAssertNotNil(schemas["VoiceV1ExportDayList"])

        var operationCount = 0
        for path in paths.values {
            let item = path as! [String: Any]
            for method in ["get", "post", "put", "delete", "patch"] where item[method] != nil {
                operationCount += 1
            }
        }
        XCTAssertEqual(paths.count, 205)
        XCTAssertEqual(operationCount, 364)
    }
}
