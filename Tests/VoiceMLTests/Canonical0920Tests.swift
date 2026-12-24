import XCTest
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif
@testable import VoiceML

/// Wire and fixture coverage for SIP provisioning-code revocation.
final class Canonical0920Tests: XCTestCase {
    private static let accountSid = "AC" + String(repeating: "f", count: 32)
    private static let credentialListSid = "CL" + String(repeating: "8", count: 32)
    private static let credentialSid = "CR" + String(repeating: "3", count: 32)
    private static let provisionCodeSid = "PG" + String(repeating: "7", count: 32)
    private static let path = "/2010-04-01/Accounts/\(accountSid)/SIP/CredentialLists/"
        + "\(credentialListSid)/Credentials/\(credentialSid)/ProvisionCodes/\(provisionCodeSid).json"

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

    func testDeleteProvisionCodeUsesCanonicalRequestWithoutBody() async throws {
        let client = try makeClient()
        MockResponses.shared.enqueue(.init(statusCode: 204, body: Data(), headers: [:]))

        try await client.sip.credentialLists.deleteProvisionCode(
            credentialListSid: Self.credentialListSid,
            sid: Self.credentialSid,
            provisionCodeSid: Self.provisionCodeSid
        )

        let request = try XCTUnwrap(MockResponses.shared.captured.last)
        XCTAssertEqual(request.method, "DELETE")
        XCTAssertEqual(request.url.absoluteString, "https://voiceml.voicetel.com\(Self.path)")
        XCTAssertTrue(request.body.isEmpty)
        XCTAssertNil(request.headers["Content-Type"])
        XCTAssertNil(request.headers["Idempotency-Key"])
    }

    func testDeleteProvisionCodeMapsCanonicalNotFound() async throws {
        let client = try makeClient()
        let body: [String: Any] = [
            "code": 20404,
            "message": "The requested resource was not found",
            "more_info": "https://voicetel.com/docs/api/v0.9/errors/20404",
            "status": 404,
        ]
        MockResponses.shared.enqueue(.init(
            statusCode: 404,
            body: try JSONSerialization.data(withJSONObject: body),
            headers: ["Content-Type": "application/json"]
        ))

        do {
            try await client.sip.credentialLists.deleteProvisionCode(
                credentialListSid: Self.credentialListSid,
                sid: Self.credentialSid,
                provisionCodeSid: Self.provisionCodeSid
            )
            XCTFail("expected not-found error")
        } catch let error as NotFoundError {
            XCTAssertEqual(error.statusCode, 404)
            XCTAssertEqual(error.code, 20404)
            XCTAssertEqual(error.message, "The requested resource was not found")
        } catch {
            XCTFail("wrong error type: \(error)")
        }
    }

    func testVendoredFixtureDeclaresProvisionCodeDeleteOperation() throws {
        let fixture = URL(fileURLWithPath: #filePath, isDirectory: false)
            .deletingLastPathComponent()
            .appendingPathComponent("Fixtures/voiceml-openapi.json")
        let spec = try JSONSerialization.jsonObject(with: Data(contentsOf: fixture)) as! [String: Any]
        let info = spec["info"] as! [String: Any]
        XCTAssertEqual(info["version"] as? String, "0.9.20")
        XCTAssertEqual(info["version"] as? String, voiceMLVersion)

        let paths = spec["paths"] as! [String: Any]
        let template = "/2010-04-01/Accounts/{AccountSid}/SIP/CredentialLists/{CredentialListSid}/Credentials/{Sid}/ProvisionCodes/{ProvisionCodeSid}.json"
        let path = try XCTUnwrap(paths[template] as? [String: Any])
        let operation = try XCTUnwrap(path["delete"] as? [String: Any])
        XCTAssertEqual(operation["operationId"] as? String, "sip_credentials.provision_codes.delete")
        XCTAssertNil(operation["requestBody"])

        let responses = try XCTUnwrap(operation["responses"] as? [String: Any])
        XCTAssertEqual(Set(responses.keys), ["204", "401", "404", "429", "500", "503"])
        let deleted = try XCTUnwrap(responses["204"] as? [String: Any])
        XCTAssertEqual(deleted["description"] as? String, "Provisioning activation code revoked.")
        XCTAssertNil(deleted["content"])

        let parameters = try XCTUnwrap(path["parameters"] as? [[String: Any]])
        XCTAssertEqual(parameters.map { $0["$ref"] as? String }, [
            "#/components/parameters/AccountSid",
            "#/components/parameters/SipParentCredentialListSid",
            "#/components/parameters/SipCredentialSid",
            "#/components/parameters/SipProvisionCodeSid",
        ])
    }
}
