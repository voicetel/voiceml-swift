import XCTest
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif
@testable import VoiceML

/// Wire coverage for the request and response changes in canonical OpenAPI 0.9.8.
final class Canonical098Tests: XCTestCase {
    private static let accountSid = "AC" + String(repeating: "f", count: 32)
    private static let conferenceSid = "CF" + String(repeating: "3", count: 32)
    private static let callSid = "CA" + String(repeating: "2", count: 32)
    private static let recordingSid = "RE" + String(repeating: "4", count: 32)
    private static let serviceSid = "MG" + String(repeating: "b", count: 32)
    private static let applicationSid = "AP" + String(repeating: "a", count: 32)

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

    private func query(_ url: URL) -> [String: String] {
        let items = URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems ?? []
        return Dictionary(items.map { ($0.name, $0.value ?? "") }, uniquingKeysWith: { first, _ in first })
    }

    private var lastRequest: MockResponses.CapturedRequest {
        MockResponses.shared.captured.last!
    }

    // MARK: - Conferences

    func testConferenceUpdateSendsAnnouncementWithoutStatus() async throws {
        let client = try makeClient()
        enqueueJSON(["sid": Self.conferenceSid])
        _ = try await client.conferences.update(
            conferenceSid: Self.conferenceSid,
            body: .init(announceUrl: "https://example.com/announce", announceMethod: .get)
        )
        let request = lastRequest
        XCTAssertEqual(request.method, "POST")
        XCTAssertTrue(request.url.path.hasSuffix("/Conferences/\(Self.conferenceSid).json"))
        XCTAssertEqual(form(request.body), [
            "AnnounceUrl": "https://example.com/announce",
            "AnnounceMethod": "GET",
        ])

        enqueueJSON(["sid": Self.conferenceSid])
        _ = try await client.conferences.update(
            conferenceSid: Self.conferenceSid,
            body: .init(status: "completed")
        )
        XCTAssertEqual(form(lastRequest.body), ["Status": "completed"])

        enqueueJSON(["sid": Self.conferenceSid])
        _ = try await client.conferences.end(conferenceSid: Self.conferenceSid)
        XCTAssertEqual(form(lastRequest.body), ["Status": "completed"])
    }

    func testParticipantUpdateSendsAnnounceHoldAndExitFields() async throws {
        let client = try makeClient()
        enqueueJSON(["call_sid": Self.callSid])
        _ = try await client.conferences.updateParticipant(
            conferenceSid: Self.conferenceSid,
            callSid: Self.callSid,
            body: .init(
                hold: true,
                announceUrl: "https://example.com/a",
                announceMethod: .get,
                holdUrl: "https://example.com/h",
                holdMethod: .post,
                beepOnExit: false,
                endConferenceOnExit: true
            )
        )
        XCTAssertEqual(form(lastRequest.body), [
            "Hold": "true",
            "AnnounceUrl": "https://example.com/a",
            "AnnounceMethod": "GET",
            "HoldUrl": "https://example.com/h",
            "HoldMethod": "POST",
            "BeepOnExit": "false",
            "EndConferenceOnExit": "true",
        ])
    }

    func testParticipantCreateSendsRecordingDetectionAndWaitFields() async throws {
        let client = try makeClient()
        enqueueJSON(["call_sid": Self.callSid], status: 201)
        _ = try await client.conferences.createParticipant(
            conferenceSid: Self.conferenceSid,
            body: .init(
                from: "+14155550102",
                to: "+14155550100",
                beep: "onEnter",
                waitUrl: "",
                waitMethod: .get,
                maxParticipants: 10,
                record: true,
                recordingChannels: "dual",
                recordingTrack: "inbound",
                recordingStatusCallback: "https://example.com/rec",
                recordingStatusCallbackMethod: .get,
                trim: "do-not-trim",
                conferenceRecord: "record-from-start",
                conferenceTrim: "trim-silence",
                conferenceRecordingStatusCallback: "https://example.com/crec",
                conferenceRecordingStatusCallbackMethod: .post,
                conferenceRecordingStatusCallbackEvent: ["in-progress", "completed"],
                machineDetection: "DetectMessageEnd",
                machineDetectionTimeout: 20,
                machineDetectionSpeechThreshold: 2000,
                machineDetectionSpeechEndThreshold: 1000,
                machineDetectionSilenceTimeout: 4000,
                amdStatusCallback: "https://example.com/amd",
                amdStatusCallbackMethod: .get
            )
        )
        let pairs = formPairs(lastRequest.body)
        XCTAssertEqual(
            pairs.filter { $0.0 == "ConferenceRecordingStatusCallbackEvent" }.map(\.1),
            ["in-progress", "completed"]
        )
        let fields = form(lastRequest.body)
        XCTAssertEqual(fields, [
            "From": "+14155550102",
            "To": "+14155550100",
            "Beep": "onEnter",
            "WaitUrl": "",
            "WaitMethod": "GET",
            "MaxParticipants": "10",
            "Record": "true",
            "RecordingChannels": "dual",
            "RecordingTrack": "inbound",
            "RecordingStatusCallback": "https://example.com/rec",
            "RecordingStatusCallbackMethod": "GET",
            "Trim": "do-not-trim",
            "ConferenceRecord": "record-from-start",
            "ConferenceTrim": "trim-silence",
            "ConferenceRecordingStatusCallback": "https://example.com/crec",
            "ConferenceRecordingStatusCallbackMethod": "POST",
            "ConferenceRecordingStatusCallbackEvent": "in-progress",
            "MachineDetection": "DetectMessageEnd",
            "MachineDetectionTimeout": "20",
            "MachineDetectionSpeechThreshold": "2000",
            "MachineDetectionSpeechEndThreshold": "1000",
            "MachineDetectionSilenceTimeout": "4000",
            "AmdStatusCallback": "https://example.com/amd",
            "AmdStatusCallbackMethod": "GET",
        ])
    }

    // MARK: - IncomingPhoneNumbers

    func testIncomingPhoneNumberCreatesAndUpdateSendCallerIdLookup() async throws {
        let client = try makeClient()
        enqueueJSON(["sid": "PN1"], status: 201)
        _ = try await client.incomingPhoneNumbers.create(.init(
            phoneNumber: "+14155550100",
            voiceCallerIdLookup: true
        ))
        XCTAssertEqual(form(lastRequest.body), [
            "PhoneNumber": "+14155550100",
            "VoiceCallerIdLookup": "true",
        ])

        enqueueJSON(["sid": "PN1"])
        _ = try await client.incomingPhoneNumbers.update("PN1", .init(voiceCallerIdLookup: false))
        XCTAssertEqual(form(lastRequest.body), ["VoiceCallerIdLookup": "false"])
    }

    func testTypedIncomingPhoneNumberCreatesSendTheFullRoutingBody() async throws {
        let client = try makeClient()
        let body = CreateTypedIncomingPhoneNumberParams(
            phoneNumber: "+14155550100",
            voiceUrl: "https://example.com/v",
            voiceMethod: .get,
            voiceFallbackUrl: "https://example.com/vf",
            voiceFallbackMethod: .post,
            smsUrl: "https://example.com/s",
            smsMethod: .post,
            smsFallbackUrl: "https://example.com/sf",
            smsFallbackMethod: .get,
            smsApplicationSid: Self.applicationSid,
            voiceApplicationSid: Self.applicationSid,
            statusCallback: "https://example.com/cb",
            statusCallbackMethod: .get,
            voiceCallerIdLookup: true
        )
        let expected = [
            "PhoneNumber": "+14155550100",
            "VoiceUrl": "https://example.com/v",
            "VoiceMethod": "GET",
            "VoiceFallbackUrl": "https://example.com/vf",
            "VoiceFallbackMethod": "POST",
            "SmsUrl": "https://example.com/s",
            "SmsMethod": "POST",
            "SmsFallbackUrl": "https://example.com/sf",
            "SmsFallbackMethod": "GET",
            "SmsApplicationSid": Self.applicationSid,
            "VoiceApplicationSid": Self.applicationSid,
            "StatusCallback": "https://example.com/cb",
            "StatusCallbackMethod": "GET",
            "VoiceCallerIdLookup": "true",
        ]
        for (kind, create) in [
            ("Local", { try await client.incomingPhoneNumbers.createLocal(body) }),
            ("Mobile", { try await client.incomingPhoneNumbers.createMobile(body) }),
            ("TollFree", { try await client.incomingPhoneNumbers.createTollFree(body) }),
        ] as [(String, () async throws -> IncomingPhoneNumber)] {
            enqueueJSON(["sid": "PN1"], status: 201)
            _ = try await create()
            XCTAssertTrue(lastRequest.url.path.hasSuffix("/IncomingPhoneNumbers/\(kind).json"), kind)
            XCTAssertEqual(form(lastRequest.body), expected, kind)
        }
    }

    // MARK: - Extensions and media

    func testAccountUpdateSendsRetentionBackupEnabled() async throws {
        let client = try makeClient()
        enqueueJSON(["sid": Self.accountSid])
        _ = try await client.accounts.update(sid: Self.accountSid, .init(retentionBackupEnabled: true))
        XCTAssertEqual(form(lastRequest.body), ["RetentionBackupEnabled": "true"])
    }

    func testMessagingServiceCreateAndUpdateSendAdvancedOptOut() async throws {
        let client = try makeClient()
        enqueueJSON(["sid": Self.serviceSid], status: 201)
        _ = try await client.messagingV1.services.create(.init(friendlyName: "svc", advancedOptOut: true))
        XCTAssertEqual(lastRequest.url.host, "messaging.voicetel.com")
        XCTAssertEqual(form(lastRequest.body), ["FriendlyName": "svc", "AdvancedOptOut": "true"])

        enqueueJSON(["sid": Self.serviceSid])
        _ = try await client.messagingV1.services.update(sid: Self.serviceSid, .init(advancedOptOut: false))
        XCTAssertEqual(form(lastRequest.body), ["AdvancedOptOut": "false"])
    }

    func testRecordingAudioSendsRequestedChannels() async throws {
        let client = try makeClient()
        MockResponses.shared.enqueue(.init(statusCode: 200, body: Data("RIFF".utf8), headers: ["Content-Type": "audio/x-wav"]))
        let audio = try await client.recordings.getAudio(recordingSid: Self.recordingSid, requestedChannels: 1)
        XCTAssertEqual(audio.body, Data("RIFF".utf8))
        XCTAssertTrue(lastRequest.url.path.hasSuffix("/Recordings/\(Self.recordingSid).wav"))
        XCTAssertEqual(query(lastRequest.url), ["RequestedChannels": "1"])

        MockResponses.shared.enqueue(.init(statusCode: 200, body: Data("RIFF".utf8), headers: ["Content-Type": "audio/x-wav"]))
        _ = try await client.recordings.getAudio(recordingSid: Self.recordingSid)
        XCTAssertNil(lastRequest.url.query)
    }

    // MARK: - Page / PageToken

    func testV1ListsSendPageAndPageToken() async throws {
        let client = try makeClient()
        let meta: [String: Any] = ["page": 2, "page_size": 5, "next_page_url": NSNull()]
        let expected = ["PageSize": "5", "Page": "2", "PageToken": "PT1"]

        enqueueJSON(["ip_records": [], "meta": meta])
        _ = try await client.voiceV1.ipRecords.list(.init(pageSize: 5, page: 2, pageToken: "PT1"))
        XCTAssertEqual(query(lastRequest.url), expected)

        enqueueJSON(["countries": [], "meta": meta])
        _ = try await client.pricing.v2.trunking.countries.list(.init(pageSize: 5, page: 2, pageToken: "PT1"))
        XCTAssertEqual(query(lastRequest.url), expected)

        enqueueJSON(["alerts": [], "meta": meta])
        _ = try await client.monitorAlerts.list(.init(pageSize: 5, page: 2, pageToken: "PT1"))
        XCTAssertEqual(query(lastRequest.url), expected)

        enqueueJSON(["conversations": [], "meta": meta])
        _ = try await client.conversationsV1.participantConversations.list(
            .init(identity: "alice", pageSize: 5, page: 2, pageToken: "PT1")
        )
        XCTAssertEqual(query(lastRequest.url), expected.merging(["Identity": "alice"]) { $1 })

        enqueueJSON(["bindings": [], "meta": meta])
        _ = try await client.conversationsV1.services.scope(chatServiceSid: Self.serviceSid).bindings.list(
            .init(bindingType: ["apn", "gcm"], pageSize: 5, page: 2, pageToken: "PT1")
        )
        XCTAssertEqual(query(lastRequest.url), expected.merging(["BindingType": "apn"]) { $1 })

        enqueueJSON(["conversations": [], "meta": meta])
        _ = try await client.conversationsV1.services.scope(chatServiceSid: Self.serviceSid).participantConversations.list(
            .init(address: "+14155550100", pageSize: 5, page: 2, pageToken: "PT1")
        )
        XCTAssertEqual(query(lastRequest.url), expected.merging(["Address": "+14155550100"]) { $1 })

        enqueueJSON(["ip_records": [], "meta": meta])
        _ = try await client.voiceV1.ipRecords.list()
        XCTAssertNil(lastRequest.url.query)
    }

    // MARK: - Responses

    func testApplicationDecodesPublicApplicationConnectEnabled() throws {
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        let enabled = try decoder.decode(Application.self, from: Data("""
        {"sid":"AP1","public_application_connect_enabled":true}
        """.utf8))
        XCTAssertEqual(enabled.publicApplicationConnectEnabled, true)
        let unset = try decoder.decode(Application.self, from: Data("""
        {"sid":"AP1","public_application_connect_enabled":null}
        """.utf8))
        XCTAssertNil(unset.publicApplicationConnectEnabled)
    }

    func testPricingPhoneNumberCountryWithNoDataDecodesAllNull() async throws {
        let client = try makeClient()
        enqueueJSON([
            "country": NSNull(),
            "iso_country": NSNull(),
            "phone_number_prices": NSNull(),
            "price_unit": NSNull(),
            "url": NSNull(),
        ])
        let country = try await client.pricing.v1.phoneNumbers.countries.fetch("ZZ")
        XCTAssertNil(country.country)
        XCTAssertNil(country.isoCountry)
        XCTAssertNil(country.phoneNumberPrices)
        XCTAssertNil(country.priceUnit)
        XCTAssertNil(country.url)
    }

    // MARK: - Idempotency-Key

    func testIdempotencyKeyRidesOnPostsInsideTheScopeOnly() async throws {
        let client = try makeClient()

        enqueueJSON(["sid": "QU1"], status: 201)
        _ = try await VoiceMLClient.withIdempotencyKey("order-1") {
            try await client.queues.create(.init(friendlyName: "q"))
        }
        XCTAssertEqual(lastRequest.method, "POST")
        XCTAssertEqual(lastRequest.headers["Idempotency-Key"], "order-1")

        enqueueJSON(["sid": "QU1"])
        enqueueJSON()
        try await VoiceMLClient.withIdempotencyKey("order-2") {
            _ = try await client.queues.get("QU1")
            try await client.queues.delete("QU1")
        }
        let captured = MockResponses.shared.captured.suffix(2)
        XCTAssertEqual(captured.map(\.method), ["GET", "DELETE"])
        XCTAssertTrue(captured.allSatisfy { $0.headers["Idempotency-Key"] == nil })

        enqueueJSON(["sid": "QU1"], status: 201)
        _ = try await client.queues.create(.init(friendlyName: "q"))
        XCTAssertNil(lastRequest.headers["Idempotency-Key"])
    }

    func testIdempotencyKeyNestedScopeAndExplicitHeaderWin() async throws {
        let client = try makeClient()
        enqueueJSON(["sid": "QU1"], status: 201)
        enqueueJSON(["sid": "UM1"], status: 201)
        enqueueJSON(["sid": "QU1"], status: 201)
        try await VoiceMLClient.withIdempotencyKey("outer") {
            _ = try await VoiceMLClient.withIdempotencyKey("inner") {
                try await client.queues.create(.init(friendlyName: "q"))
            }
            XCTAssertEqual(MockResponses.shared.captured.last?.headers["Idempotency-Key"], "inner")
            _ = try await client.calls.sendUserDefinedMessage(
                callSid: Self.callSid,
                content: "{}",
                idempotencyKeyHeader: "explicit"
            )
            XCTAssertEqual(MockResponses.shared.captured.last?.headers["Idempotency-Key"], "explicit")
            _ = try await client.queues.create(.init(friendlyName: "q"))
            XCTAssertEqual(MockResponses.shared.captured.last?.headers["Idempotency-Key"], "outer")
        }
    }

    func testEmptyIdempotencyKeyIsRefusedBeforeTheOperationRuns() async throws {
        var ran = false
        do {
            try await VoiceMLClient.withIdempotencyKey("") { ran = true }
            XCTFail("expected ConfigurationError")
        } catch is ConfigurationError {
            XCTAssertFalse(ran)
        }
        XCTAssertTrue(MockResponses.shared.captured.isEmpty)
    }

    // MARK: - Fixture

    func testVendoredFixtureIsCanonicalCurrent() throws {
        let fixture = URL(fileURLWithPath: #filePath, isDirectory: false)
            .deletingLastPathComponent()
            .appendingPathComponent("Fixtures/voiceml-openapi.json")
        let spec = try JSONSerialization.jsonObject(with: Data(contentsOf: fixture)) as! [String: Any]
        let info = spec["info"] as! [String: Any]
        XCTAssertEqual(info["version"] as? String, "0.9.19")
        XCTAssertEqual(info["version"] as? String, voiceMLVersion)
    }
}
