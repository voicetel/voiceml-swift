import XCTest
import Foundation
@testable import VoiceML

/// Fixture and decoding coverage for the canonical OpenAPI 0.9.25 nullable
/// service webhook configuration method.
final class Canonical0925Tests: XCTestCase {
    func testServiceWebhookConfigurationMethodAllowsNull() throws {
        let url = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .appendingPathComponent("Fixtures/voiceml-openapi.json")
        let spec = try JSONSerialization.jsonObject(with: Data(contentsOf: url)) as! [String: Any]
        XCTAssertEqual((spec["info"] as? [String: Any])?["version"] as? String, "0.9.25")
        XCTAssertEqual(voiceMLVersion, "0.9.25")

        let components = try XCTUnwrap(spec["components"] as? [String: Any])
        let schemas = try XCTUnwrap(components["schemas"] as? [String: Any])
        let schema = try XCTUnwrap(schemas["ConversationsV1ServiceWebhookConfiguration"] as? [String: Any])
        let properties = try XCTUnwrap(schema["properties"] as? [String: Any])
        let method = try XCTUnwrap(properties["method"] as? [String: Any])
        XCTAssertEqual(method["type"] as? [String], ["string", "null"])

        let values = try XCTUnwrap(method["enum"] as? [Any])
        XCTAssertEqual(values.count, 3)
        XCTAssertEqual(values[0] as? String, "GET")
        XCTAssertEqual(values[1] as? String, "POST")
        XCTAssertTrue(values[2] is NSNull)

        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        let configuration = try decoder.decode(
            ConversationsV1ServiceWebhookConfiguration.self,
            from: Data(#"{"method":null}"#.utf8)
        )
        XCTAssertNil(configuration.method)
    }
}
