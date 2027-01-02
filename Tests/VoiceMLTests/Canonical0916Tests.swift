import XCTest
import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif
@testable import VoiceML

/// Focused wire and schema coverage for OpenAPI 0.9.14 through 0.9.21.
final class Canonical0916Tests: XCTestCase {
    private static let accountSid = "AC" + String(repeating: "0", count: 31) + "1"
    private static let conversationSid = "CH" + String(repeating: "1", count: 32)
    private static let messageSid = "IM" + String(repeating: "2", count: 32)
    private static let serviceSid = "IS" + String(repeating: "3", count: 32)
    private static let userSid = "US" + String(repeating: "4", count: 32)
    private static let webhookSid = "WH" + String(repeating: "5", count: 32)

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

    private func enqueueJSON(_ body: [String: Any], status: Int = 200) {
        MockResponses.shared.enqueue(.init(
            statusCode: status,
            body: try! JSONSerialization.data(withJSONObject: body),
            headers: ["Content-Type": "application/json"]
        ))
    }

    private func form(_ data: Data) -> [String: [String]] {
        var result: [String: [String]] = [:]
        for pair in String(decoding: data, as: UTF8.self).split(separator: "&", omittingEmptySubsequences: true) {
            let parts = pair.split(separator: "=", maxSplits: 1, omittingEmptySubsequences: false)
            let key = String(parts[0]).removingPercentEncoding ?? String(parts[0])
            let value = parts.count > 1
                ? (String(parts[1]).removingPercentEncoding ?? String(parts[1])) : ""
            result[key, default: []].append(value)
        }
        return result
    }

    func testAccountChannelMetadataFetchUsesTypedResponse() async throws {
        let client = try makeClient()
        let url = "https://conversations.voicetel.com/v1/Conversations/\(Self.conversationSid)/Messages/\(Self.messageSid)/ChannelMetadata"
        enqueueJSON([
            "conversation_sid": Self.conversationSid,
            "message_sid": Self.messageSid,
            "type": "whatsapp",
            "data": ["message_status": "read"],
            "url": url,
        ])

        let metadata = try await client.conversationsV1.conversations
            .messages(conversationSid: Self.conversationSid)
            .channelMetadata(messageSid: Self.messageSid)

        let request = try XCTUnwrap(MockResponses.shared.captured.last)
        XCTAssertEqual(request.method, "GET")
        XCTAssertEqual(request.url.absoluteString, url)
        XCTAssertEqual(metadata.conversationSid, Self.conversationSid)
        XCTAssertEqual(metadata.messageSid, Self.messageSid)
        XCTAssertEqual(metadata.type, "whatsapp")
        XCTAssertEqual(metadata.url, url)
        guard case .string("read")? = metadata.data?["message_status"] else {
            return XCTFail("Expected channel metadata data.message_status")
        }
    }

    func testServiceChannelMetadataFetchDecodesNullChatFields() async throws {
        let client = try makeClient()
        enqueueJSON([
            "conversation_sid": Self.conversationSid,
            "message_sid": Self.messageSid,
            "type": NSNull(),
            "data": NSNull(),
            "url": NSNull(),
        ])

        let metadata = try await client.conversationsV1.services.scope(chatServiceSid: Self.serviceSid)
            .conversations.messages(conversationSid: Self.conversationSid)
            .channelMetadata(messageSid: Self.messageSid)

        let request = try XCTUnwrap(MockResponses.shared.captured.last)
        XCTAssertEqual(request.method, "GET")
        XCTAssertEqual(request.url.host, "conversations.voicetel.com")
        XCTAssertEqual(
            request.url.path,
            "/v1/Services/\(Self.serviceSid)/Conversations/\(Self.conversationSid)/Messages/\(Self.messageSid)/ChannelMetadata"
        )
        XCTAssertNil(metadata.type)
        XCTAssertNil(metadata.data)
        XCTAssertNil(metadata.url)
    }

    func testServiceUserConversationFetchUpdateAndDelete() async throws {
        let client = try makeClient()
        let response: [String: Any] = [
            "account_sid": Self.accountSid,
            "chat_service_sid": Self.serviceSid,
            "conversation_sid": Self.conversationSid,
            "user_sid": Self.userSid,
            "conversation_state": "active",
            "notification_level": "default",
            "last_read_message_index": 41,
        ]
        var updated = response
        updated["notification_level"] = "muted"
        updated["last_read_message_index"] = 42
        enqueueJSON(response)
        enqueueJSON(updated)
        MockResponses.shared.enqueue(.init(statusCode: 204, body: Data(), headers: [:]))

        let conversations = client.conversationsV1.services.scope(chatServiceSid: Self.serviceSid)
            .users.conversations(userSid: Self.userSid)
        let fetched = try await conversations.fetch(conversationSid: Self.conversationSid)
        let modified = try await conversations.update(
            conversationSid: Self.conversationSid,
            .init(
                notificationLevel: "muted",
                lastReadMessageIndex: 42,
                lastReadTimestamp: "2026-12-22T12:00:00Z"
            )
        )
        try await conversations.delete(conversationSid: Self.conversationSid)

        let requests = MockResponses.shared.captured
        XCTAssertEqual(requests.map(\.method), ["GET", "POST", "DELETE"])
        let path = "/v1/Services/\(Self.serviceSid)/Users/\(Self.userSid)/Conversations/\(Self.conversationSid)"
        XCTAssertEqual(requests.map { $0.url.path }, [path, path, path])
        XCTAssertEqual(requests.map { $0.url.host }, Array(repeating: "conversations.voicetel.com", count: 3))
        XCTAssertEqual(fetched.conversationState, "active")
        XCTAssertEqual(fetched.lastReadMessageIndex, 41)
        XCTAssertEqual(modified.notificationLevel, "muted")
        XCTAssertEqual(modified.lastReadMessageIndex, 42)
        XCTAssertEqual(form(requests[1].body), [
            "NotificationLevel": ["muted"],
            "LastReadMessageIndex": ["42"],
            "LastReadTimestamp": ["2026-12-22T12:00:00Z"],
        ])
    }

    func testAccountWebhookCreateAndUpdateEncodeNewConfigurationFields() async throws {
        let client = try makeClient()
        enqueueJSON([:], status: 201)
        enqueueJSON([:])
        let webhooks = client.conversationsV1.conversations.webhooks(conversationSid: Self.conversationSid)

        _ = try await webhooks.create(.init(
            target: "webhook",
            configurationReplayAfter: 30,
            configurationFilters: ["onMessageAdded", "onMessageUpdated"],
            configurationTriggers: ["hello", "help"]
        ))
        _ = try await webhooks.update(webhookSid: Self.webhookSid, .init(
            configurationReplayAfter: 0,
            configurationFilters: ["onMessageRemoved"],
            configurationTriggers: ["goodbye"]
        ))

        let requests = MockResponses.shared.captured
        XCTAssertEqual(form(requests[0].body), [
            "Target": ["webhook"],
            "Configuration.ReplayAfter": ["30"],
            "Configuration.Filters": ["onMessageAdded", "onMessageUpdated"],
            "Configuration.Triggers": ["hello", "help"],
        ])
        XCTAssertEqual(form(requests[1].body), [
            "Configuration.ReplayAfter": ["0"],
            "Configuration.Filters": ["onMessageRemoved"],
            "Configuration.Triggers": ["goodbye"],
        ])
        XCTAssertEqual(
            requests[1].url.path,
            "/v1/Conversations/\(Self.conversationSid)/Webhooks/\(Self.webhookSid)"
        )
    }

    func testServiceWebhookCreateAndUpdateEncodeNewConfigurationFields() async throws {
        let client = try makeClient()
        enqueueJSON([:], status: 201)
        enqueueJSON([:])
        let webhooks = client.conversationsV1.services.scope(chatServiceSid: Self.serviceSid)
            .conversations.webhooks(conversationSid: Self.conversationSid)

        _ = try await webhooks.create(.init(
            target: "trigger",
            configurationReplayAfter: 15,
            configurationFilters: ["onMessageAdded"],
            configurationTriggers: ["start", "stop"]
        ))
        _ = try await webhooks.update(webhookSid: Self.webhookSid, .init(
            configurationReplayAfter: 5,
            configurationFilters: ["onMessageUpdated"],
            configurationTriggers: ["restart"]
        ))

        let requests = MockResponses.shared.captured
        let created = form(requests[0].body)
        let modified = form(requests[1].body)
        XCTAssertEqual(created["Configuration.ReplayAfter"], ["15"])
        XCTAssertEqual(created["Configuration.Filters"], ["onMessageAdded"])
        XCTAssertEqual(created["Configuration.Triggers"], ["start", "stop"])
        XCTAssertEqual(modified["Configuration.ReplayAfter"], ["5"])
        XCTAssertEqual(modified["Configuration.Filters"], ["onMessageUpdated"])
        XCTAssertEqual(modified["Configuration.Triggers"], ["restart"])
        XCTAssertEqual(
            requests[1].url.path,
            "/v1/Services/\(Self.serviceSid)/Conversations/\(Self.conversationSid)/Webhooks/\(Self.webhookSid)"
        )
    }

    func testBothReceiptModelsDecodeNullStatus() throws {
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        let data = Data(#"{"status":null,"error_code":0}"#.utf8)

        let account = try decoder.decode(ConversationsV1ConversationMessageReceipt.self, from: data)
        let service = try decoder.decode(ConversationsV1ServiceConversationMessageReceipt.self, from: data)

        XCTAssertNil(account.status)
        XCTAssertNil(service.status)
    }

    func testConfigAddressListDecodesRequiredAddressConfigurations() async throws {
        let client = try makeClient()
        let addressSid = "IG" + String(repeating: "6", count: 32)
        enqueueJSON([
            "address_configurations": [[
                "sid": addressSid,
                "type": "sms",
                "address": "+14155550100",
            ]],
            "meta": ["page": 0, "page_size": 50],
        ])

        let list = try await client.conversationsV1.configuration.addresses.list()

        XCTAssertEqual(list.addressConfigurations.count, 1)
        XCTAssertEqual(list.addressConfigurations.first?.sid, addressSid)
    }

    func testVendoredSpecDeclaresAllCurrentContracts() throws {
        let fixture = URL(fileURLWithPath: #filePath, isDirectory: false)
            .deletingLastPathComponent()
            .appendingPathComponent("Fixtures/voiceml-openapi.json")
        let data = try Data(contentsOf: fixture)
        let raw = String(decoding: data, as: UTF8.self)
        XCTAssertFalse(raw.contains("__VOICEML_BASE_URL__"))
        XCTAssertTrue(raw.utf8.allSatisfy { $0 < 0x80 })
        let spec = try JSONSerialization.jsonObject(with: data) as! [String: Any]
        let info = spec["info"] as! [String: Any]
        XCTAssertEqual(info["version"] as? String, "0.9.25")
        XCTAssertEqual(info["version"] as? String, voiceMLVersion)
        XCTAssertEqual((info["contact"] as? [String: Any])?["url"] as? String, "https://voiceml.voicetel.com")
        XCTAssertEqual(((spec["servers"] as? [[String: Any]])?.first)?["url"] as? String, "https://voiceml.voicetel.com")

        let paths = spec["paths"] as! [String: Any]
        XCTAssertEqual(paths.count, 207)
        var operationCount = 0
        var idempotencyOperationCount = 0
        for value in paths.values {
            let item = value as! [String: Any]
            for method in ["get", "post", "put", "delete", "patch"] {
                guard let operation = item[method] as? [String: Any] else { continue }
                operationCount += 1
                let parameters = operation["parameters"] as? [[String: Any]] ?? []
                if parameters.contains(where: { $0["$ref"] as? String == "#/components/parameters/IdempotencyKey" }) {
                    idempotencyOperationCount += 1
                }
            }
        }
        XCTAssertEqual(operationCount, 366)
        XCTAssertEqual(idempotencyOperationCount, 55)

        let accountMetadata = try XCTUnwrap(paths["/v1/Conversations/{ConversationSid}/Messages/{MessageSid}/ChannelMetadata"] as? [String: Any])
        let accountGet = try XCTUnwrap(accountMetadata["get"] as? [String: Any])
        XCTAssertEqual(accountGet["operationId"] as? String, "conversations.v1.conversations.messages.channelMetadata.fetch")
        let accountResponses = try XCTUnwrap(accountGet["responses"] as? [String: Any])
        let accountOK = try XCTUnwrap(accountResponses["200"] as? [String: Any])
        let accountContent = try XCTUnwrap(accountOK["content"] as? [String: Any])
        let accountJSON = try XCTUnwrap(accountContent["application/json"] as? [String: Any])
        XCTAssertEqual((accountJSON["schema"] as? [String: Any])?["$ref"] as? String, "#/components/schemas/ConversationsV1ConversationMessageChannelMetadata")

        let serviceMetadata = try XCTUnwrap(paths["/v1/Services/{ChatServiceSid}/Conversations/{ConversationSid}/Messages/{MessageSid}/ChannelMetadata"] as? [String: Any])
        XCTAssertEqual((serviceMetadata["get"] as? [String: Any])?["operationId"] as? String, "conversations.v1.services.conversations.messages.channelMetadata.fetch")

        let userConversation = try XCTUnwrap(paths["/v1/Services/{ChatServiceSid}/Users/{UserSid}/Conversations/{ConversationSid}"] as? [String: Any])
        XCTAssertEqual((userConversation["get"] as? [String: Any])?["operationId"] as? String, "conversations.v1.services.users.userConversations.fetch")
        XCTAssertEqual((userConversation["delete"] as? [String: Any])?["operationId"] as? String, "conversations.v1.services.users.userConversations.delete")
        let update = try XCTUnwrap(userConversation["post"] as? [String: Any])
        XCTAssertEqual(update["operationId"] as? String, "conversations.v1.services.users.userConversations.update")
        let requestBody = try XCTUnwrap(update["requestBody"] as? [String: Any])
        let content = try XCTUnwrap(requestBody["content"] as? [String: Any])
        let formContent = try XCTUnwrap(content["application/x-www-form-urlencoded"] as? [String: Any])
        let formSchema = try XCTUnwrap(formContent["schema"] as? [String: Any])
        let formProperties = try XCTUnwrap(formSchema["properties"] as? [String: Any])
        XCTAssertEqual((formProperties["LastReadMessageIndex"] as? [String: Any])?["type"] as? String, "integer")
        XCTAssertEqual((formProperties["LastReadTimestamp"] as? [String: Any])?["type"] as? String, "string")
        XCTAssertEqual((formProperties["NotificationLevel"] as? [String: Any])?["enum"] as? [String], ["default", "muted"])

        for template in [
            "/v1/Conversations/{ConversationSid}/Webhooks",
            "/v1/Conversations/{ConversationSid}/Webhooks/{WebhookSid}",
            "/v1/Services/{ChatServiceSid}/Conversations/{ConversationSid}/Webhooks",
            "/v1/Services/{ChatServiceSid}/Conversations/{ConversationSid}/Webhooks/{WebhookSid}",
        ] {
            let path = try XCTUnwrap(paths[template] as? [String: Any])
            let operation = try XCTUnwrap(path["post"] as? [String: Any])
            let body = try XCTUnwrap(operation["requestBody"] as? [String: Any])
            let bodyContent = try XCTUnwrap(body["content"] as? [String: Any])
            let urlencoded = try XCTUnwrap(bodyContent["application/x-www-form-urlencoded"] as? [String: Any])
            let schema = try XCTUnwrap(urlencoded["schema"] as? [String: Any])
            let properties = try XCTUnwrap(schema["properties"] as? [String: Any])
            for field in ["Configuration.Filters", "Configuration.Triggers"] {
                let property = try XCTUnwrap(properties[field] as? [String: Any])
                XCTAssertEqual(property["type"] as? String, "array")
                XCTAssertEqual((property["items"] as? [String: Any])?["type"] as? String, "string")
            }
            XCTAssertEqual((properties["Configuration.ReplayAfter"] as? [String: Any])?["type"] as? String, "integer")
        }

        let components = spec["components"] as! [String: Any]
        let schemas = components["schemas"] as! [String: Any]
        for name in ["ConversationsV1ConversationMessageReceipt", "ConversationsV1ServiceConversationMessageReceipt"] {
            let schema = try XCTUnwrap(schemas[name] as? [String: Any])
            let properties = try XCTUnwrap(schema["properties"] as? [String: Any])
            let status = try XCTUnwrap(properties["status"] as? [String: Any])
            XCTAssertEqual(status["type"] as? [String], ["string", "null"])
            let values = try XCTUnwrap(status["enum"] as? [Any])
            XCTAssertTrue(values.contains { $0 is NSNull })
        }
        let addressList = try XCTUnwrap(schemas["ConversationsV1ConfigAddressList"] as? [String: Any])
        XCTAssertEqual(addressList["required"] as? [String], ["address_configurations", "meta"])
        let addressProperties = try XCTUnwrap(addressList["properties"] as? [String: Any])
        XCTAssertNotNil(addressProperties["address_configurations"])
        XCTAssertNil(addressProperties["addresses"])
    }
}
