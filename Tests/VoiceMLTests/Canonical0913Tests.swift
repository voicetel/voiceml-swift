import XCTest
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif
@testable import VoiceML

/// Wire and fixture coverage for canonical OpenAPI 0.9.13.
final class Canonical0913Tests: XCTestCase {
    private static let accountSid = "AC" + String(repeating: "f", count: 32)
    private static let credentialListSid = "CL" + String(repeating: "8", count: 32)
    private static let credentialSid = "CR" + String(repeating: "3", count: 32)
    private static let provisionCodeSid = "PG" + String(repeating: "7", count: 32)
    private static let path = "/2010-04-01/Accounts/\(accountSid)/SIP/CredentialLists/"
        + "\(credentialListSid)/Credentials/\(credentialSid)/ProvisionCodes.json"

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

    private func enqueueProvisionCode() {
        let body: [String: Any] = [
            "sid": Self.provisionCodeSid,
            "code": "AB12-CD34",
            "expires_at": "2027-01-21T10:00:00Z",
        ]
        MockResponses.shared.enqueue(.init(
            statusCode: 201,
            body: try! JSONSerialization.data(withJSONObject: body),
            headers: ["Content-Type": "application/json"]
        ))
    }

    func testCreateProvisionCodeUsesCanonicalRequestAndDecodesResponse() async throws {
        let client = try makeClient()
        enqueueProvisionCode()

        let code = try await client.sip.credentialLists.createProvisionCode(
            credentialListSid: Self.credentialListSid,
            sid: Self.credentialSid,
            .init(domain: "acme"),
            idempotencyKey: "mint-1"
        )

        let request = try XCTUnwrap(MockResponses.shared.captured.last)
        XCTAssertEqual(request.method, "POST")
        XCTAssertEqual(request.url.absoluteString, "https://voiceml.voicetel.com\(Self.path)")
        XCTAssertEqual(String(decoding: request.body, as: UTF8.self), "Domain=acme")
        XCTAssertEqual(request.headers["Idempotency-Key"], "mint-1")
        XCTAssertEqual(code.sid, Self.provisionCodeSid)
        XCTAssertEqual(code.code, "AB12-CD34")
        XCTAssertEqual(code.expiresAt, "2027-01-21T10:00:00Z")
    }

    func testCreateProvisionCodeAcceptsFullDomain() async throws {
        let client = try makeClient()
        enqueueProvisionCode()

        _ = try await client.sip.credentialLists.createProvisionCode(
            credentialListSid: Self.credentialListSid,
            sid: Self.credentialSid,
            .init(domain: "acme.vml.voice.tel")
        )

        let request = try XCTUnwrap(MockResponses.shared.captured.last)
        XCTAssertEqual(request.url.path, Self.path)
        XCTAssertEqual(String(decoding: request.body, as: UTF8.self), "Domain=acme.vml.voice.tel")
        XCTAssertNil(request.headers["Idempotency-Key"])
    }

    func testVendoredFixtureDeclaresProvisionCodeOperation() throws {
        let fixture = URL(fileURLWithPath: #filePath, isDirectory: false)
            .deletingLastPathComponent()
            .appendingPathComponent("Fixtures/voiceml-openapi.json")
        let spec = try JSONSerialization.jsonObject(with: Data(contentsOf: fixture)) as! [String: Any]
        let info = spec["info"] as! [String: Any]
        XCTAssertEqual(info["version"] as? String, "0.9.13")
        XCTAssertEqual(info["version"] as? String, voiceMLVersion)

        let paths = spec["paths"] as! [String: Any]
        XCTAssertEqual(paths.count, 198)
        var operationCount = 0
        for path in paths.values {
            let item = path as! [String: Any]
            for method in ["get", "post", "put", "delete", "patch"] where item[method] != nil {
                operationCount += 1
            }
        }
        XCTAssertEqual(operationCount, 350)

        let template = "/2010-04-01/Accounts/{AccountSid}/SIP/CredentialLists/{CredentialListSid}/Credentials/{Sid}/ProvisionCodes.json"
        let path = try XCTUnwrap(paths[template] as? [String: Any])
        let operation = try XCTUnwrap(path["post"] as? [String: Any])
        XCTAssertEqual(operation["operationId"] as? String, "sip_credentials.provision_codes.create")
        let requestBody = try XCTUnwrap(operation["requestBody"] as? [String: Any])
        XCTAssertEqual(requestBody["required"] as? Bool, true)
        let content = try XCTUnwrap(requestBody["content"] as? [String: Any])
        let formContent = try XCTUnwrap(content["application/x-www-form-urlencoded"] as? [String: Any])
        let formSchema = try XCTUnwrap(formContent["schema"] as? [String: Any])
        let formProperties = try XCTUnwrap(formSchema["properties"] as? [String: Any])
        let domain = try XCTUnwrap(formProperties["Domain"] as? [String: Any])
        XCTAssertEqual(domain["type"] as? String, "string")

        let responses = try XCTUnwrap(operation["responses"] as? [String: Any])
        let created = try XCTUnwrap(responses["201"] as? [String: Any])
        let responseContent = try XCTUnwrap(created["content"] as? [String: Any])
        let json = try XCTUnwrap(responseContent["application/json"] as? [String: Any])
        let responseSchema = try XCTUnwrap(json["schema"] as? [String: Any])
        XCTAssertEqual(responseSchema["$ref"] as? String, "#/components/schemas/SipProvisionCode")
        let parameters = try XCTUnwrap(operation["parameters"] as? [[String: Any]])
        XCTAssertEqual(parameters.first?["$ref"] as? String, "#/components/parameters/IdempotencyKey")

        let components = spec["components"] as! [String: Any]
        let schemas = components["schemas"] as! [String: Any]
        let schema = try XCTUnwrap(schemas["SipProvisionCode"] as? [String: Any])
        XCTAssertEqual(schema["required"] as? [String], ["sid", "code", "expires_at"])
        let properties = try XCTUnwrap(schema["properties"] as? [String: Any])
        let sid = try XCTUnwrap(properties["sid"] as? [String: Any])
        let code = try XCTUnwrap(properties["code"] as? [String: Any])
        let expiresAt = try XCTUnwrap(properties["expires_at"] as? [String: Any])
        XCTAssertEqual(sid["pattern"] as? String, "^PG[0-9a-f]{32}$")
        XCTAssertEqual(code["pattern"] as? String, "^[A-HJ-NP-Z2-9]{4}-[A-HJ-NP-Z2-9]{4}$")
        XCTAssertEqual(expiresAt["format"] as? String, "date-time")
    }
}
