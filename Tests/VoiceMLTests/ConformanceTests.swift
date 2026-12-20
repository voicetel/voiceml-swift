import XCTest
@testable import VoiceML

// Twilio response-shape conformance tests (#330 Phase C). Mirrors the
// Go (voiceml-go-sdk@d6ac75c), Python (voiceml-python-sdk), TypeScript
// (voiceml-node-sdk@a11b0a1), Java (voiceml-java-sdk@9178659), C#
// (voiceml-csharp-sdk@087679f), PHP (voiceml-php-sdk@4267511), and Ruby
// (voiceml-ruby-sdk@203e555) harnesses: load all 229 canonical Twilio
// response examples from callBroadcast's
// cmd/twilio-conformance-fixtures, decode each into the matching SDK
// model via JSONDecoder, assert key fields. The exact origin/master corpus is
// vendored under Fixtures/Conformance; VOICEML_CONFORMANCE_FIXTURES can override
// it with another read-only export. No operation is skipped.
//
// Strictness: Codable + JSONDecoder throws on type mismatch, missing
// required (non-optional) properties, and unknown enum values — same
// shape as Go's json.Unmarshal strictness, Pydantic strict mode, and
// the Java Jackson harness. Required-field enforcement is the
// XCTAssertFalse on isEmpty post-decode.
//
// Run:
//
//   VOICEML_CONFORMANCE_FIXTURES=/path/to/callBroadcast/cmd/twilio-conformance-fixtures/fixtures \
//     swift test --filter ConformanceTests
final class ConformanceTests: XCTestCase {

    private static let fixturesEnv = "VOICEML_CONFORMANCE_FIXTURES"

    private struct ConformanceEntry: Decodable {
        let resource: String
        let method: String
        let status: String
        let operationId: String
        let exampleName: String
        let path: String
        let file: String
        let headers: [String: String]?

        enum CodingKeys: String, CodingKey {
            case resource, method, status, path, file, headers
            case operationId = "operation_id"
            case exampleName = "example_name"
        }
    }

    private struct ErrorExpectation: Sendable {
        let status: Int
        let code: Int
        let message: String
        let moreInfo: String
        let headers: [String: String]
    }

    private struct ErrorBody: Decodable {
        let code: Int
        let message: String
        let moreInfo: String
        let status: Int
    }

    // Every canonical error response has an explicit expectation. Unknown
    // errors fail closed instead of entering the successful Codable switch.
    private static let errorFixtures: [String: ErrorExpectation] = [
        "ListCall/validationAfterSid": ErrorExpectation(
            status: 400,
            code: 20001,
            message: "The CallSid you supplied for AfterSid is invalid: garbage",
            moreInfo: "https://www.twilio.com/docs/errors/20001",
            headers: ["Content-Type": "application/json;charset=utf-8"]
        ),
        "ListCall/authenticationMissing": ErrorExpectation(
            status: 401,
            code: 20003,
            message: "Authentication Error - No credentials provided",
            moreInfo: "https://www.twilio.com/docs/errors/20003",
            headers: [
                "Content-Type": "application/json",
                "WWW-Authenticate": "Basic realm=\"Twilio API\"",
                "X-Twilio-Error-Code": "20003",
            ]
        ),
        "CreateParticipant/conflictWhisperParticipantMissing": ErrorExpectation(
            status: 409,
            code: 16028,
            message: "Participant to be whispered is not present in the conference",
            moreInfo: "https://www.twilio.com/docs/errors/16028",
            headers: ["Content-Type": "application/json;charset=utf-8"]
        ),
        "voice.v1.ipRecords.create/authorizationClaimRefused": ErrorExpectation(
            status: 403,
            code: 20003,
            message: "Not authorized to claim the specified IP address or CIDR block",
            moreInfo: "https://www.twilio.com/docs/errors/20003",
            headers: ["Content-Type": "application/json;charset=utf-8"]
        ),
        "FetchRecording/notFound": ErrorExpectation(
            status: 404,
            code: 20404,
            message: "The requested resource /2010-04-01/Accounts/<account>/Recordings/<RE#1>.json was not found",
            moreInfo: "https://www.twilio.com/docs/errors/20404",
            headers: ["Content-Type": "application/json;charset=utf-8"]
        ),
    ]

    private func makeDecoder() -> JSONDecoder {
        let d = JSONDecoder()
        d.keyDecodingStrategy = .convertFromSnakeCase
        return d
    }

    func testTwilioFixtureConformance() throws {
        let root: String
        if let configured = ProcessInfo.processInfo.environment[Self.fixturesEnv], !configured.isEmpty {
            root = configured
        } else {
            root = URL(fileURLWithPath: #filePath, isDirectory: false)
                .deletingLastPathComponent()
                .appendingPathComponent("Fixtures/Conformance")
                .path
        }
        let rootURL = URL(fileURLWithPath: root)
        let indexURL = rootURL.appendingPathComponent("index.json")
        guard FileManager.default.fileExists(atPath: indexURL.path) else {
            XCTFail("index.json missing at \(indexURL.path)")
            return
        }

        // index.json uses snake_case keys for the entry metadata.
        let indexDecoder = JSONDecoder()
        indexDecoder.keyDecodingStrategy = .useDefaultKeys
        let indexData = try Data(contentsOf: indexURL)
        let entries = try indexDecoder.decode([ConformanceEntry].self, from: indexData)
        XCTAssertEqual(entries.count, 229, "the complete origin/master fixture index must be present")
        let successCount = entries.filter { (Int($0.status) ?? 0) < 400 }.count
        XCTAssertEqual(successCount, 224, "every successful origin/master fixture must be present")
        let errorCount = entries.filter { (Int($0.status) ?? 0) >= 400 }.count
        guard errorCount == Self.errorFixtures.count else {
            XCTFail("error fixture count = \(errorCount), want \(Self.errorFixtures.count) explicit expectations")
            return
        }

        let decoder = makeDecoder()

        for entry in entries {
            let isError = (Int(entry.status) ?? 0) >= 400
            let fixtureURL = rootURL.appendingPathComponent(entry.file)
            let body: Data
            do {
                body = try Data(contentsOf: fixtureURL)
            } catch {
                XCTFail("\(entry.operationId)/\(entry.exampleName): read fixture failed: \(error)")
                continue
            }
            if isError {
                do {
                    try runError(entry: entry, body: body)
                } catch {
                    XCTFail("\(entry.operationId)/\(entry.exampleName): \(error)")
                }
                continue
            }
            do {
                try runOne(opId: entry.operationId, exampleName: entry.exampleName, body: body, decoder: decoder)
            } catch {
                XCTFail("\(entry.operationId)/\(entry.exampleName): \(error)")
            }
        }
    }

    private func runError(entry: ConformanceEntry, body: Data) throws {
        let key = "\(entry.operationId)/\(entry.exampleName)"
        guard let expected = Self.errorFixtures[key] else {
            throw NSError(
                domain: "ConformanceTests",
                code: 1,
                userInfo: [NSLocalizedDescriptionKey: "no error expectation mapped for \(key)"]
            )
        }

        XCTAssertEqual(Int(entry.status), expected.status, "\(key): HTTP status")
        XCTAssertEqual(entry.headers ?? [:], expected.headers, "\(key): semantic headers")
        let object = try JSONSerialization.jsonObject(with: body) as? [String: Any] ?? [:]
        XCTAssertEqual(object.count, 4, "\(key): error envelope field count")

        let parsed = try makeDecoder().decode(ErrorBody.self, from: body)
        XCTAssertEqual(parsed.status, expected.status, "\(key): body status")
        XCTAssertEqual(parsed.code, expected.code, "\(key): error code")
        XCTAssertEqual(parsed.message, expected.message, "\(key): error message")
        XCTAssertEqual(parsed.moreInfo, expected.moreInfo, "\(key): more_info")
    }

    private func runOne(opId: String, exampleName: String, body: Data, decoder: JSONDecoder) throws {
        let label = "\(opId)/\(exampleName)"

        switch opId {
        case "CreateCall", "FetchCall", "UpdateCall":
            let v = try decoder.decode(Call.self, from: body)
            XCTAssertFalse(v.sid?.isEmpty ?? true, "\(label): Call.sid")
            XCTAssertFalse(v.accountSid?.isEmpty ?? true, "\(label): Call.account_sid")

        case "ListCall":
            let v = try decoder.decode(CallList.self, from: body)
            XCTAssertFalse((v.uri ?? "").isEmpty, "\(label): CallList.uri")

        case "FetchConference", "UpdateConference":
            let v = try decoder.decode(Conference.self, from: body)
            XCTAssertFalse(v.sid?.isEmpty ?? true, "\(label): Conference.sid")
            XCTAssertFalse(v.accountSid?.isEmpty ?? true, "\(label): Conference.account_sid")

        case "ListConference":
            let v = try decoder.decode(ConferenceList.self, from: body)
            XCTAssertFalse((v.uri ?? "").isEmpty, "\(label): ConferenceList.uri")

        case "CreateParticipant", "FetchParticipant", "UpdateParticipant":
            let v = try decoder.decode(Participant.self, from: body)
            XCTAssertFalse(v.callSid?.isEmpty ?? true, "\(label): Participant.call_sid")
            XCTAssertFalse(v.conferenceSid?.isEmpty ?? true, "\(label): Participant.conference_sid")

        case "ListParticipant":
            let v = try decoder.decode(ParticipantList.self, from: body)
            XCTAssertFalse((v.uri ?? "").isEmpty, "\(label): ParticipantList.uri")

        case "CreateQueue", "FetchQueue", "UpdateQueue":
            let v = try decoder.decode(Queue.self, from: body)
            XCTAssertFalse(v.sid?.isEmpty ?? true, "\(label): Queue.sid")
            XCTAssertFalse(v.accountSid?.isEmpty ?? true, "\(label): Queue.account_sid")

        case "ListQueue":
            let v = try decoder.decode(QueueList.self, from: body)
            XCTAssertFalse((v.uri ?? "").isEmpty, "\(label): QueueList.uri")

        case "FetchMember", "UpdateMember":
            let v = try decoder.decode(QueueMember.self, from: body)
            XCTAssertFalse(v.callSid?.isEmpty ?? true, "\(label): QueueMember.call_sid")

        case "ListMember":
            let v = try decoder.decode(QueueMemberList.self, from: body)
            XCTAssertFalse((v.uri ?? "").isEmpty, "\(label): QueueMemberList.uri")

        case "CreateApplication", "FetchApplication", "UpdateApplication":
            let v = try decoder.decode(Application.self, from: body)
            XCTAssertFalse(v.sid?.isEmpty ?? true, "\(label): Application.sid")
            XCTAssertFalse(v.accountSid?.isEmpty ?? true, "\(label): Application.account_sid")

        case "ListApplication":
            let v = try decoder.decode(ApplicationList.self, from: body)
            XCTAssertFalse((v.uri ?? "").isEmpty, "\(label): ApplicationList.uri")

        case "CreateCallRecording", "FetchCallRecording", "UpdateCallRecording",
             "FetchRecording", "FetchConferenceRecording", "UpdateConferenceRecording":
            let v = try decoder.decode(Recording.self, from: body)
            XCTAssertFalse(v.sid?.isEmpty ?? true, "\(label): Recording.sid")
            XCTAssertFalse(v.accountSid?.isEmpty ?? true, "\(label): Recording.account_sid")

        case "ListCallRecording", "ListRecording", "ListConferenceRecording":
            let v = try decoder.decode(RecordingList.self, from: body)
            XCTAssertFalse((v.uri ?? "").isEmpty, "\(label): RecordingList.uri")

        case "CreateIncomingPhoneNumber",
             "CreateIncomingPhoneNumberLocal",
             "CreateIncomingPhoneNumberMobile",
             "CreateIncomingPhoneNumberTollFree",
             "FetchIncomingPhoneNumber",
             "UpdateIncomingPhoneNumber":
            let v = try decoder.decode(IncomingPhoneNumber.self, from: body)
            XCTAssertFalse(v.sid?.isEmpty ?? true, "\(label): IncomingPhoneNumber.sid")
            XCTAssertFalse(v.accountSid?.isEmpty ?? true, "\(label): IncomingPhoneNumber.account_sid")

        case "ListIncomingPhoneNumber",
             "ListIncomingPhoneNumberLocal",
             "ListIncomingPhoneNumberMobile",
             "ListIncomingPhoneNumberTollFree":
            let v = try decoder.decode(IncomingPhoneNumberList.self, from: body)
            XCTAssertFalse((v.uri ?? "").isEmpty, "\(label): IncomingPhoneNumberList.uri")

        // Stream / SiprecSession / CallTranscription Create/Update fixtures
        // don't emit api_version. The three structs declare it `apiVersion:
        // String?` (mirrors the TS SDK's fix-forward at voiceml-node-sdk@a11b0a1)
        // so the missing field decodes to nil instead of throwing keyNotFound.
        // sid/account_sid/call_sid asserted here; api_version not enforced.
        case "CreateStream", "UpdateStream":
            // Disambiguate against Foundation.Stream (an unrelated abstract class).
            let v = try decoder.decode(VoiceML.Stream.self, from: body)
            XCTAssertFalse(v.sid?.isEmpty ?? true, "\(label): Stream.sid")
            XCTAssertFalse(v.accountSid?.isEmpty ?? true, "\(label): Stream.account_sid")
            XCTAssertFalse(v.callSid?.isEmpty ?? true, "\(label): Stream.call_sid")

        case "CreateSiprec", "UpdateSiprec":
            let v = try decoder.decode(SiprecSession.self, from: body)
            XCTAssertFalse(v.sid?.isEmpty ?? true, "\(label): SiprecSession.sid")
            XCTAssertFalse(v.accountSid?.isEmpty ?? true, "\(label): SiprecSession.account_sid")
            XCTAssertFalse(v.callSid?.isEmpty ?? true, "\(label): SiprecSession.call_sid")

        case "CreateRealtimeTranscription", "UpdateRealtimeTranscription":
            let v = try decoder.decode(CallTranscription.self, from: body)
            XCTAssertFalse(v.sid?.isEmpty ?? true, "\(label): CallTranscription.sid")
            XCTAssertFalse(v.accountSid?.isEmpty ?? true, "\(label): CallTranscription.account_sid")
            XCTAssertFalse(v.callSid?.isEmpty ?? true, "\(label): CallTranscription.call_sid")

        // Account/Balance/Payments/OutgoingCallerIds/Media/RecordingTranscriptions/
        // SIP-Auth mappings: modelled here for fixture-driven conformance —
        // the SDK doesn't surface these as first-class resource clients yet,
        // but the Codable shapes ensure we don't ship drifted models when
        // they are wired up.
        case "FetchAccount", "UpdateAccount":
            let v = try decoder.decode(Account.self, from: body)
            XCTAssertFalse(v.sid?.isEmpty ?? true, "\(label): Account.sid")
            XCTAssertFalse(v.ownerAccountSid?.isEmpty ?? true, "\(label): Account.owner_account_sid")

        case "FetchBalance":
            let v = try decoder.decode(Balance.self, from: body)
            XCTAssertFalse(v.accountSid?.isEmpty ?? true, "\(label): Balance.account_sid")
            XCTAssertFalse(v.currency?.isEmpty ?? true, "\(label): Balance.currency")

        case "CreatePayments", "UpdatePayments":
            let v = try decoder.decode(CallPayment.self, from: body)
            XCTAssertFalse(v.sid?.isEmpty ?? true, "\(label): CallPayment.sid")
            XCTAssertFalse(v.accountSid?.isEmpty ?? true, "\(label): CallPayment.account_sid")
            XCTAssertFalse(v.callSid?.isEmpty ?? true, "\(label): CallPayment.call_sid")

        case "FetchOutgoingCallerId", "UpdateOutgoingCallerId":
            let v = try decoder.decode(OutgoingCallerId.self, from: body)
            XCTAssertFalse(v.sid?.isEmpty ?? true, "\(label): OutgoingCallerId.sid")
            XCTAssertFalse(v.accountSid?.isEmpty ?? true, "\(label): OutgoingCallerId.account_sid")

        case "ListOutgoingCallerId":
            let v = try decoder.decode(OutgoingCallerIdList.self, from: body)
            XCTAssertFalse((v.uri ?? "").isEmpty, "\(label): OutgoingCallerIdList.uri")

        case "CreateValidationRequest":
            // ValidationRequest has no sid (Twilio returns a verification
            // code instead). Assert account_sid + validation_code.
            let v = try decoder.decode(ValidationRequest.self, from: body)
            XCTAssertFalse(v.accountSid?.isEmpty ?? true, "\(label): ValidationRequest.account_sid")
            XCTAssertFalse(v.validationCode?.isEmpty ?? true, "\(label): ValidationRequest.validation_code")

        case "FetchMedia":
            let v = try decoder.decode(Media.self, from: body)
            XCTAssertFalse(v.sid?.isEmpty ?? true, "\(label): Media.sid")
            XCTAssertFalse(v.accountSid?.isEmpty ?? true, "\(label): Media.account_sid")

        case "ListMedia":
            let v = try decoder.decode(MediaList.self, from: body)
            XCTAssertFalse((v.uri ?? "").isEmpty, "\(label): MediaList.uri")

        case "FetchRecordingTranscription", "FetchTranscription":
            let v = try decoder.decode(RecordingTranscription.self, from: body)
            XCTAssertFalse(v.sid?.isEmpty ?? true, "\(label): RecordingTranscription.sid")
            XCTAssertFalse(v.accountSid?.isEmpty ?? true, "\(label): RecordingTranscription.account_sid")
            XCTAssertFalse(v.recordingSid?.isEmpty ?? true, "\(label): RecordingTranscription.recording_sid")

        case "ListRecordingTranscription", "ListTranscription":
            let v = try decoder.decode(RecordingTranscriptionList.self, from: body)
            XCTAssertFalse((v.uri ?? "").isEmpty, "\(label): RecordingTranscriptionList.uri")

        // SIP — Domains
        case "CreateSipDomain", "FetchSipDomain", "UpdateSipDomain":
            let v = try decoder.decode(SipDomain.self, from: body)
            XCTAssertFalse(v.sid?.isEmpty ?? true, "\(label): SipDomain.sid")
            XCTAssertFalse(v.accountSid?.isEmpty ?? true, "\(label): SipDomain.account_sid")

        case "ListSipDomain":
            let v = try decoder.decode(SipDomainList.self, from: body)
            XCTAssertFalse((v.uri ?? "").isEmpty, "\(label): SipDomainList.uri")

        // SIP — Credentials
        case "CreateSipCredential", "FetchSipCredential", "UpdateSipCredential":
            let v = try decoder.decode(SipCredential.self, from: body)
            XCTAssertFalse(v.sid?.isEmpty ?? true, "\(label): SipCredential.sid")
            XCTAssertFalse(v.accountSid?.isEmpty ?? true, "\(label): SipCredential.account_sid")

        case "ListSipCredential":
            let v = try decoder.decode(SipCredentialListPage.self, from: body)
            XCTAssertFalse((v.uri ?? "").isEmpty, "\(label): SipCredentialListPage.uri")

        // SIP — CredentialLists
        case "CreateSipCredentialList", "FetchSipCredentialList", "UpdateSipCredentialList":
            let v = try decoder.decode(SipCredentialList.self, from: body)
            XCTAssertFalse(v.sid?.isEmpty ?? true, "\(label): SipCredentialList.sid")
            XCTAssertFalse(v.accountSid?.isEmpty ?? true, "\(label): SipCredentialList.account_sid")

        case "ListSipCredentialList":
            let v = try decoder.decode(SipCredentialListList.self, from: body)
            XCTAssertFalse((v.uri ?? "").isEmpty, "\(label): SipCredentialListList.uri")

        // SIP — IpAccessControlLists
        case "CreateSipIpAccessControlList", "FetchSipIpAccessControlList", "UpdateSipIpAccessControlList":
            let v = try decoder.decode(SipIpAccessControlList.self, from: body)
            XCTAssertFalse(v.sid?.isEmpty ?? true, "\(label): SipIpAccessControlList.sid")
            XCTAssertFalse(v.accountSid?.isEmpty ?? true, "\(label): SipIpAccessControlList.account_sid")

        case "ListSipIpAccessControlList":
            let v = try decoder.decode(SipIpAccessControlListList.self, from: body)
            XCTAssertFalse((v.uri ?? "").isEmpty, "\(label): SipIpAccessControlListList.uri")

        // SIP — IpAddresses (members of an IpAccessControlList)
        case "CreateSipIpAddress", "FetchSipIpAddress", "UpdateSipIpAddress":
            let v = try decoder.decode(SipIpAddress.self, from: body)
            XCTAssertFalse(v.sid?.isEmpty ?? true, "\(label): SipIpAddress.sid")
            XCTAssertFalse(v.accountSid?.isEmpty ?? true, "\(label): SipIpAddress.account_sid")

        case "ListSipIpAddress":
            let v = try decoder.decode(SipIpAddressList.self, from: body)
            XCTAssertFalse((v.uri ?? "").isEmpty, "\(label): SipIpAddressList.uri")

        // SIP — Domain-scoped mappings (carry uri + domain_sid)
        case "CreateSipCredentialListMapping", "FetchSipCredentialListMapping",
             "CreateSipIpAccessControlListMapping", "FetchSipIpAccessControlListMapping":
            let v = try decoder.decode(SipDomainMapping.self, from: body)
            XCTAssertFalse(v.sid?.isEmpty ?? true, "\(label): SipDomainMapping.sid")
            XCTAssertFalse(v.accountSid?.isEmpty ?? true, "\(label): SipDomainMapping.account_sid")

        case "ListSipCredentialListMapping":
            let v = try decoder.decode(SipCredentialListMappingList.self, from: body)
            XCTAssertFalse((v.uri ?? "").isEmpty, "\(label): SipCredentialListMappingList.uri")

        case "ListSipIpAccessControlListMapping":
            let v = try decoder.decode(SipIpAccessControlListMappingList.self, from: body)
            XCTAssertFalse((v.uri ?? "").isEmpty, "\(label): SipIpAccessControlListMappingList.uri")

        // SIP — Auth subresource mappings (no uri, no domain_sid)
        case "CreateSipAuthCallsCredentialListMapping", "FetchSipAuthCallsCredentialListMapping",
             "CreateSipAuthCallsIpAccessControlListMapping", "FetchSipAuthCallsIpAccessControlListMapping",
             "CreateSipAuthRegistrationsCredentialListMapping", "FetchSipAuthRegistrationsCredentialListMapping":
            let v = try decoder.decode(SipAuthMapping.self, from: body)
            XCTAssertFalse(v.sid?.isEmpty ?? true, "\(label): SipAuthMapping.sid")
            XCTAssertFalse(v.accountSid?.isEmpty ?? true, "\(label): SipAuthMapping.account_sid")

        case "ListSipAuthCallsCredentialListMapping",
             "ListSipAuthCallsIpAccessControlListMapping",
             "ListSipAuthRegistrationsCredentialListMapping":
            let v = try decoder.decode(SipAuthMappingList.self, from: body)
            XCTAssertTrue(v.pageSize > 0, "\(label): SipAuthMappingList.page_size")
            XCTAssertFalse((v.uri ?? "").isEmpty, "\(label): SipAuthMappingList.uri")

        case "CreateUserDefinedMessage":
            let v = try decoder.decode(UserDefinedMessage.self, from: body)
            XCTAssertFalse(v.sid?.isEmpty ?? true, "\(label): UserDefinedMessage.sid")
            XCTAssertFalse(v.accountSid?.isEmpty ?? true, "\(label): UserDefinedMessage.account_sid")
            XCTAssertFalse(v.callSid?.isEmpty ?? true, "\(label): UserDefinedMessage.call_sid")
            XCTAssertFalse(v.dateCreated?.isEmpty ?? true, "\(label): UserDefinedMessage.date_created")

        case "FetchCallNotification", "FetchNotification":
            let v = try decoder.decode(Notification.self, from: body)
            XCTAssertFalse(v.sid?.isEmpty ?? true, "\(label): Notification.sid")
            XCTAssertFalse(v.accountSid?.isEmpty ?? true, "\(label): Notification.account_sid")
            XCTAssertFalse(v.callSid?.isEmpty ?? true, "\(label): Notification.call_sid")
            XCTAssertFalse(v.apiVersion?.isEmpty ?? true, "\(label): Notification.api_version")
            XCTAssertFalse(v.errorCode?.isEmpty ?? true, "\(label): Notification.error_code")
            XCTAssertFalse(v.log?.isEmpty ?? true, "\(label): Notification.log")
            XCTAssertFalse(v.messageDate?.isEmpty ?? true, "\(label): Notification.message_date")
            XCTAssertFalse(v.messageText?.isEmpty ?? true, "\(label): Notification.message_text")
            XCTAssertFalse(v.moreInfo?.isEmpty ?? true, "\(label): Notification.more_info")
            XCTAssertNotNil(v.requestUrl, "\(label): Notification.request_url presence")
            XCTAssertNotNil(v.requestVariables, "\(label): Notification.request_variables presence")
            XCTAssertNotNil(v.responseBody, "\(label): Notification.response_body presence")
            XCTAssertNotNil(v.responseHeaders, "\(label): Notification.response_headers presence")
            XCTAssertFalse(v.uri?.isEmpty ?? true, "\(label): Notification.uri")
            XCTAssertFalse(v.dateCreated?.isEmpty ?? true, "\(label): Notification.date_created")
            XCTAssertFalse(v.dateUpdated?.isEmpty ?? true, "\(label): Notification.date_updated")

        case "ListCallNotification", "ListNotification":
            let v = try decoder.decode(NotificationsList.self, from: body)
            XCTAssertTrue(v.pageSize > 0, "\(label): NotificationsList.page_size")
            XCTAssertFalse(v.uri.isEmpty, "\(label): NotificationsList.uri")
            for notification in v.notifications {
                XCTAssertFalse(notification.sid?.isEmpty ?? true, "\(label): Notification.sid")
                XCTAssertFalse(notification.accountSid?.isEmpty ?? true, "\(label): Notification.account_sid")
                XCTAssertFalse(notification.callSid?.isEmpty ?? true, "\(label): Notification.call_sid")
                XCTAssertFalse(notification.errorCode?.isEmpty ?? true, "\(label): Notification.error_code")
                XCTAssertFalse(notification.messageDate?.isEmpty ?? true, "\(label): Notification.message_date")
                XCTAssertFalse(notification.uri?.isEmpty ?? true, "\(label): Notification.uri")
            }

        case "ListCallEvent":
            let v = try decoder.decode(EventsList.self, from: body)
            XCTAssertTrue(v.pageSize > 0, "\(label): EventsList.page_size")
            XCTAssertFalse(v.uri.isEmpty, "\(label): EventsList.uri")
            for event in v.events {
                let request = try XCTUnwrap(event.request, "\(label): CallEvent.request presence")
                let response = try XCTUnwrap(event.response, "\(label): CallEvent.response presence")
                XCTAssertFalse(request.method.isEmpty, "\(label): CallEvent.request.method")
                XCTAssertFalse(request.parameters.isEmpty, "\(label): CallEvent.request.parameters")
                XCTAssertFalse(request.url.isEmpty, "\(label): CallEvent.request.url")
                XCTAssertFalse(response.contentType.isEmpty, "\(label): CallEvent.response.content_type")
                XCTAssertFalse(response.dateCreated.isEmpty, "\(label): CallEvent.response.date_created")
                XCTAssertTrue(response.requestDuration >= 0, "\(label): CallEvent.response.request_duration")
                XCTAssertFalse(response.responseBody.isEmpty, "\(label): CallEvent.response.response_body")
                XCTAssertTrue(response.responseCode >= 100, "\(label): CallEvent.response.response_code")
            }

        case "CreateMessage", "FetchMessage", "UpdateMessage":
            let v = try decoder.decode(Message.self, from: body)
            XCTAssertFalse(v.sid?.isEmpty ?? true, "\(label): Message.sid")
            XCTAssertFalse(v.accountSid?.isEmpty ?? true, "\(label): Message.account_sid")
            XCTAssertFalse(v.apiVersion?.isEmpty ?? true, "\(label): Message.api_version")
            XCTAssertFalse(v.to?.isEmpty ?? true, "\(label): Message.to")
            XCTAssertFalse(v.status.isEmpty, "\(label): Message.status")
            XCTAssertFalse(v.numSegments?.isEmpty ?? true, "\(label): Message.num_segments")
            XCTAssertFalse(v.numMedia?.isEmpty ?? true, "\(label): Message.num_media")
            XCTAssertFalse(v.direction.isEmpty, "\(label): Message.direction")
            XCTAssertFalse(v.dateCreated?.isEmpty ?? true, "\(label): Message.date_created")
            XCTAssertFalse(v.dateUpdated?.isEmpty ?? true, "\(label): Message.date_updated")
            XCTAssertFalse(v.uri?.isEmpty ?? true, "\(label): Message.uri")

        case "ListMessage":
            let v = try decoder.decode(MessageList.self, from: body)
            XCTAssertTrue(v.pageSize > 0, "\(label): MessageList.page_size")
            XCTAssertFalse(v.uri?.isEmpty ?? true, "\(label): MessageList.uri")
            for message in v.messages {
                XCTAssertFalse(message.sid?.isEmpty ?? true, "\(label): Message.sid")
                XCTAssertFalse(message.accountSid?.isEmpty ?? true, "\(label): Message.account_sid")
                XCTAssertFalse(message.to?.isEmpty ?? true, "\(label): Message.to")
                XCTAssertFalse(message.status.isEmpty, "\(label): Message.status")
                XCTAssertFalse(message.direction.isEmpty, "\(label): Message.direction")
                XCTAssertFalse(message.uri?.isEmpty ?? true, "\(label): Message.uri")
            }

        case "CreateUserDefinedMessageSubscription":
            let v = try decoder.decode(UserDefinedMessageSubscription.self, from: body)
            XCTAssertFalse(v.sid?.isEmpty ?? true, "\(label): UserDefinedMessageSubscription.sid")
            XCTAssertFalse(v.accountSid?.isEmpty ?? true, "\(label): UserDefinedMessageSubscription.account_sid")
            XCTAssertFalse(v.callSid?.isEmpty ?? true, "\(label): UserDefinedMessageSubscription.call_sid")
            XCTAssertFalse(v.dateCreated?.isEmpty ?? true, "\(label): UserDefinedMessageSubscription.date_created")
            XCTAssertFalse(v.uri?.isEmpty ?? true, "\(label): UserDefinedMessageSubscription.uri")

        case "CreateNewKey":
            let v = try decoder.decode(NewKey.self, from: body)
            XCTAssertFalse(v.sid?.isEmpty ?? true, "\(label): NewKey.sid")
            XCTAssertFalse(v.friendlyName?.isEmpty ?? true, "\(label): NewKey.friendly_name")
            XCTAssertFalse(v.dateCreated?.isEmpty ?? true, "\(label): NewKey.date_created")
            XCTAssertFalse(v.dateUpdated?.isEmpty ?? true, "\(label): NewKey.date_updated")
            XCTAssertFalse(v.secret?.isEmpty ?? true, "\(label): NewKey.secret")

        case "FetchKey", "UpdateKey":
            let v = try decoder.decode(Key.self, from: body)
            XCTAssertFalse(v.sid?.isEmpty ?? true, "\(label): Key.sid")
            XCTAssertFalse(v.friendlyName?.isEmpty ?? true, "\(label): Key.friendly_name")
            XCTAssertFalse(v.dateCreated?.isEmpty ?? true, "\(label): Key.date_created")
            XCTAssertFalse(v.dateUpdated?.isEmpty ?? true, "\(label): Key.date_updated")

        case "ListKey":
            let v = try decoder.decode(KeyList.self, from: body)
            XCTAssertEqual(v.pageSize, 50, "\(label): KeyList.page_size")
            XCTAssertFalse(v.firstPageUri?.isEmpty ?? true, "\(label): KeyList.first_page_uri")
            XCTAssertFalse(v.uri?.isEmpty ?? true, "\(label): KeyList.uri")
            for key in v.keys {
                XCTAssertFalse(key.sid?.isEmpty ?? true, "\(label): KeyList.keys[].sid")
                XCTAssertFalse(key.friendlyName?.isEmpty ?? true, "\(label): KeyList.keys[].friendly_name")
            }

        case "CreateMessageFeedback":
            let v = try decoder.decode(MessageFeedback.self, from: body)
            XCTAssertFalse(v.accountSid?.isEmpty ?? true, "\(label): MessageFeedback.account_sid")
            XCTAssertFalse(v.messageSid?.isEmpty ?? true, "\(label): MessageFeedback.message_sid")
            XCTAssertFalse(v.outcome.isEmpty, "\(label): MessageFeedback.outcome")
            XCTAssertFalse(v.dateCreated?.isEmpty ?? true, "\(label): MessageFeedback.date_created")
            XCTAssertFalse(v.dateUpdated?.isEmpty ?? true, "\(label): MessageFeedback.date_updated")
            XCTAssertFalse(v.uri?.isEmpty ?? true, "\(label): MessageFeedback.uri")

        case "ListUsageRecord", "ListUsageRecordAllTime", "ListUsageRecordDaily",
             "ListUsageRecordLastMonth", "ListUsageRecordMonthly", "ListUsageRecordThisMonth",
             "ListUsageRecordToday", "ListUsageRecordYearly", "ListUsageRecordYesterday":
            let v = try decoder.decode(UsageRecordList.self, from: body)
            XCTAssertTrue(v.page >= 0, "\(label): UsageRecordList.page")
            XCTAssertTrue(v.pageSize > 0, "\(label): UsageRecordList.page_size")
            XCTAssertFalse(v.firstPageUri?.isEmpty ?? true, "\(label): UsageRecordList.first_page_uri")
            XCTAssertFalse(v.uri?.isEmpty ?? true, "\(label): UsageRecordList.uri")
            for record in v.usageRecords {
                XCTAssertFalse(record.accountSid?.isEmpty ?? true, "\(label): UsageRecord.account_sid")
                XCTAssertFalse(record.apiVersion?.isEmpty ?? true, "\(label): UsageRecord.api_version")
                XCTAssertFalse(record.asOf?.isEmpty ?? true, "\(label): UsageRecord.as_of")
                XCTAssertFalse(record.category?.isEmpty ?? true, "\(label): UsageRecord.category")
                // These live Twilio values are intentionally outside b6ee86d1's
                // narrower enum; the open model preserves the observed wire shape.
                if opId == "ListUsageRecord" {
                    XCTAssertEqual(record.category, "calleridlookups", "\(label): observed Usage category")
                } else {
                    XCTAssertEqual(record.category, "sms-inbound-shortcode", "\(label): observed Usage category")
                }
                XCTAssertNotNil(record.countUnit, "\(label): UsageRecord.count_unit")
                XCTAssertFalse(record.description?.isEmpty ?? true, "\(label): UsageRecord.description")
                XCTAssertFalse(record.startDate?.isEmpty ?? true, "\(label): UsageRecord.start_date")
                XCTAssertFalse(record.endDate?.isEmpty ?? true, "\(label): UsageRecord.end_date")
                XCTAssertFalse(record.price?.isEmpty ?? true, "\(label): UsageRecord.price")
                XCTAssertFalse(record.priceUnit?.isEmpty ?? true, "\(label): UsageRecord.price_unit")
                XCTAssertEqual(record.subresourceUris?.count, 8, "\(label): UsageRecord.subresource_uris")
                XCTAssertFalse(record.uri?.isEmpty ?? true, "\(label): UsageRecord.uri")
                XCTAssertFalse(record.usage?.isEmpty ?? true, "\(label): UsageRecord.usage")
                XCTAssertFalse(record.usageUnit?.isEmpty ?? true, "\(label): UsageRecord.usage_unit")
            }

        default:
            XCTFail("conformance harness: no mapping for operation_id=\(opId). Add an explicit mapping; operations are never skipped.")
        }
    }
}
