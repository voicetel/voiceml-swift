import XCTest
import Foundation
@testable import VoiceML

/// Fixture coverage for the canonical OpenAPI 0.9.24 Balance correction.
final class Canonical0924Tests: XCTestCase {
    func testBalanceFieldDescriptionsMatchCanonical0924() throws {
        let url = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .appendingPathComponent("Fixtures/voiceml-openapi.json")
        let spec = try JSONSerialization.jsonObject(with: Data(contentsOf: url)) as! [String: Any]
        XCTAssertEqual((spec["info"] as? [String: Any])?["version"] as? String, "0.9.25")
        XCTAssertEqual(voiceMLVersion, "0.9.25")

        let paths = try XCTUnwrap(spec["paths"] as? [String: Any])
        let balancePath = try XCTUnwrap(paths["/2010-04-01/Accounts/{AccountSid}/Balance.json"] as? [String: Any])
        let get = try XCTUnwrap(balancePath["get"] as? [String: Any])
        let responses = try XCTUnwrap(get["responses"] as? [String: Any])
        let response = try XCTUnwrap(responses["200"] as? [String: Any])
        let content = try XCTUnwrap(response["content"] as? [String: Any])
        let json = try XCTUnwrap(content["application/json"] as? [String: Any])
        let schema = try XCTUnwrap(json["schema"] as? [String: Any])
        let properties = try XCTUnwrap(schema["properties"] as? [String: Any])
        let balance = try XCTUnwrap(properties["balance"] as? [String: Any])
        let currency = try XCTUnwrap(properties["currency"] as? [String: Any])

        XCTAssertEqual(balance["description"] as? String, "The balance of the Account, in units specified by the currency. Live from carrier billing when the billing bridge answers; otherwise the fallback stub value 0.00.")
        XCTAssertEqual(currency["description"] as? String, "The units of currency for the account balance. Live from carrier billing when the billing bridge answers; otherwise the fallback stub value USD.")
    }
}
