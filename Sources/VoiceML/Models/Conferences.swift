import Foundation

/// Conference lifecycle status. Open enum.
public struct ConferenceStatus: OpenStringEnum {
    public let rawValue: String
    public init(rawValue: String) { self.rawValue = rawValue }
    public static let initStatus = ConferenceStatus(rawValue: "init")
    public static let inProgress = ConferenceStatus(rawValue: "in-progress")
    public static let completed = ConferenceStatus(rawValue: "completed")
}

/// Participant lifecycle status. Open enum.
public struct ParticipantStatus: OpenStringEnum {
    public let rawValue: String
    public init(rawValue: String) { self.rawValue = rawValue }
    public static let queued = ParticipantStatus(rawValue: "queued")
    public static let connecting = ParticipantStatus(rawValue: "connecting")
    public static let ringing = ParticipantStatus(rawValue: "ringing")
    public static let connected = ParticipantStatus(rawValue: "connected")
    public static let onHold = ParticipantStatus(rawValue: "on-hold")
    public static let complete = ParticipantStatus(rawValue: "complete")
    public static let failed = ParticipantStatus(rawValue: "failed")
    public static let completed = ParticipantStatus(rawValue: "completed")
}

public struct Conference: Codable, Sendable {
    public var sid: String?
    public var accountSid: String?
    public var friendlyName: String?
    public var status: ConferenceStatus?
    public var region: String?
    public var apiVersion: String?
    public var uri: String?
    public var dateCreated: String?
    public var dateUpdated: String?
    public var reasonConferenceEnded: String?
    public var callSidEndingConference: String?
    public var subresourceUris: [String: String]?
    /// VoiceML extension — count of current participants.
    public var memberCount: Int?
}

public struct ConferenceList: Codable, Sendable {
    public var conferences: [Conference]
    public var page: Int?
    public var pageSize: Int?
    public var start: Int?
    public var end: Int?
    public var firstPageUri: String?
    public var nextPageUri: String?
    public var previousPageUri: String?
    public var uri: String?
}

public struct Participant: Codable, Sendable {
    public var callSid: String?
    public var conferenceSid: String?
    public var accountSid: String?
    public var muted: Bool?
    public var hold: Bool?
    public var coaching: Bool?
    public var callSidToCoach: String?
    public var queueTime: String?
    public var startConferenceOnEnter: Bool?
    public var endConferenceOnExit: Bool?
    public var status: ParticipantStatus?
    public var label: String?
    public var apiVersion: String?
    public var uri: String?
    public var dateCreated: String?
    public var dateUpdated: String?
}

public struct ParticipantList: Codable, Sendable {
    public var participants: [Participant]
    public var page: Int?
    public var pageSize: Int?
    public var start: Int?
    public var end: Int?
    public var firstPageUri: String?
    public var nextPageUri: String?
    public var previousPageUri: String?
    public var uri: String?
}

/// v1 supports only `Status=completed`.
public struct EndConferenceRequest: Sendable {
    public var status: String

    public init(status: String = "completed") {
        self.status = status
    }

    func formFields() -> [FormField] {
        [FormField("Status", status)]
    }
}

/// Body for `POST /Conferences/{sid}`. Every field is optional: send `status:
/// "completed"` to end the conference, or an `announceUrl` to play an announcement to
/// every participant.
public struct UpdateConferenceRequest: Sendable {
    /// `completed` is the only accepted value.
    public var status: String?
    /// Played (audio) or run (TwiML with Play, Say, Pause or Redirect) to the whole
    /// conference.
    public var announceUrl: String?
    public var announceMethod: HttpMethod?

    public init(
        status: String? = nil,
        announceUrl: String? = nil,
        announceMethod: HttpMethod? = nil
    ) {
        self.status = status
        self.announceUrl = announceUrl
        self.announceMethod = announceMethod
    }

    func formFields() -> [FormField] {
        [
            FormField("Status", status),
            FormField("AnnounceUrl", announceUrl),
            FormField("AnnounceMethod", announceMethod?.rawValue),
        ]
    }
}

/// Body for `POST /Conferences/{sid}/Participants/{callSid}`. Every field is optional.
public struct UpdateParticipantRequest: Sendable {
    public var muted: Bool?
    public var hold: Bool?
    public var callSidToCoach: String?
    public var coaching: Bool?
    /// Played (audio) or run (TwiML with Play, Say, Pause or Redirect) to the
    /// participant. Refused before the conference starts and while the participant is
    /// on hold.
    public var announceUrl: String?
    public var announceMethod: HttpMethod?
    /// Played (audio) or run (TwiML with Play, Say, Pause or Redirect) while the
    /// participant is on hold.
    public var holdUrl: String?
    public var holdMethod: HttpMethod?
    /// Play a beep to the conference when the participant leaves.
    public var beepOnExit: Bool?
    /// End the conference when the participant leaves.
    public var endConferenceOnExit: Bool?

    public init(
        muted: Bool? = nil,
        hold: Bool? = nil,
        callSidToCoach: String? = nil,
        coaching: Bool? = nil,
        announceUrl: String? = nil,
        announceMethod: HttpMethod? = nil,
        holdUrl: String? = nil,
        holdMethod: HttpMethod? = nil,
        beepOnExit: Bool? = nil,
        endConferenceOnExit: Bool? = nil
    ) {
        self.muted = muted
        self.hold = hold
        self.callSidToCoach = callSidToCoach
        self.coaching = coaching
        self.announceUrl = announceUrl
        self.announceMethod = announceMethod
        self.holdUrl = holdUrl
        self.holdMethod = holdMethod
        self.beepOnExit = beepOnExit
        self.endConferenceOnExit = endConferenceOnExit
    }

    func formFields() -> [FormField] {
        [
            FormField("Muted", muted),
            FormField("Hold", hold),
            FormField("CallSidToCoach", callSidToCoach),
            FormField("Coaching", coaching),
            FormField("AnnounceUrl", announceUrl),
            FormField("AnnounceMethod", announceMethod?.rawValue),
            FormField("HoldUrl", holdUrl),
            FormField("HoldMethod", holdMethod?.rawValue),
            FormField("BeepOnExit", beepOnExit),
            FormField("EndConferenceOnExit", endConferenceOnExit),
        ]
    }
}

/// Filter parameters for `GET /Conferences`.
public struct ListConferencesParams: Sendable {
    public var friendlyName: String?
    public var status: ConferenceStatus?
    public var dateCreated: String?
    public var dateCreatedLt: String?
    public var dateCreatedGt: String?
    public var dateUpdated: String?
    public var dateUpdatedLt: String?
    public var dateUpdatedGt: String?
    public var page: Int?
    public var pageSize: Int?
    public var pageToken: String?

    public init(
        friendlyName: String? = nil,
        status: ConferenceStatus? = nil,
        dateCreated: String? = nil,
        dateCreatedLt: String? = nil,
        dateCreatedGt: String? = nil,
        dateUpdated: String? = nil,
        dateUpdatedLt: String? = nil,
        dateUpdatedGt: String? = nil,
        page: Int? = nil,
        pageSize: Int? = nil,
        pageToken: String? = nil
    ) {
        self.friendlyName = friendlyName
        self.status = status
        self.dateCreated = dateCreated
        self.dateCreatedLt = dateCreatedLt
        self.dateCreatedGt = dateCreatedGt
        self.dateUpdated = dateUpdated
        self.dateUpdatedLt = dateUpdatedLt
        self.dateUpdatedGt = dateUpdatedGt
        self.page = page
        self.pageSize = pageSize
        self.pageToken = pageToken
    }

    func queryItems() -> [QueryItem] {
        [
            QueryItem("FriendlyName", friendlyName),
            QueryItem("Status", status?.rawValue),
            QueryItem("DateCreated", dateCreated),
            QueryItem("DateCreated<", dateCreatedLt),
            QueryItem("DateCreated>", dateCreatedGt),
            QueryItem("DateUpdated", dateUpdated),
            QueryItem("DateUpdated<", dateUpdatedLt),
            QueryItem("DateUpdated>", dateUpdatedGt),
            QueryItem("Page", page.map(String.init)),
            QueryItem("PageSize", pageSize.map(String.init)),
            QueryItem("PageToken", pageToken),
        ]
    }
}

/// Filter parameters for `GET /Conferences/{sid}/Participants`.
public struct ListParticipantsParams: Sendable {
    public var muted: Bool?
    public var hold: Bool?
    public var coaching: Bool?
    public var page: Int?
    public var pageSize: Int?
    public var pageToken: String?

    public init(
        muted: Bool? = nil,
        hold: Bool? = nil,
        coaching: Bool? = nil,
        page: Int? = nil,
        pageSize: Int? = nil,
        pageToken: String? = nil
    ) {
        self.muted = muted
        self.hold = hold
        self.coaching = coaching
        self.page = page
        self.pageSize = pageSize
        self.pageToken = pageToken
    }

    func queryItems() -> [QueryItem] {
        [
            QueryItem("Muted", muted.map { $0 ? "true" : "false" }),
            QueryItem("Hold", hold.map { $0 ? "true" : "false" }),
            QueryItem("Coaching", coaching.map { $0 ? "true" : "false" }),
            QueryItem("Page", page.map(String.init)),
            QueryItem("PageSize", pageSize.map(String.init)),
            QueryItem("PageToken", pageToken),
        ]
    }
}

/// Body for `POST /Conferences/{sid}/Participants`. `from` and `to` are required.
public struct CreateParticipantRequest: Sendable {
    public var from: String
    public var to: String
    public var label: String?
    public var muted: Bool?
    public var startConferenceOnEnter: Bool?
    public var endConferenceOnExit: Bool?
    public var timeout: Int?
    public var statusCallback: String?
    public var statusCallbackMethod: String?
    public var statusCallbackEvent: String?
    /// Participant's conference lifecycle webhook.
    public var conferenceStatusCallback: String?
    public var conferenceStatusCallbackMethod: HttpMethod?
    /// Space- or comma-separated conference event filter (default `start end`).
    public var conferenceStatusCallbackEvent: String?
    public var callSidToCoach: String?
    public var clientNotificationUrl: String?
    public var coaching: Bool?
    public var timeLimit: Int?
    /// `true`, `false`, `onEnter` or `onExit`. Play a beep to the conference when the participant joins or leaves.
    public var beep: String?
    /// Played (audio) or run (TwiML) while the conference waits to start. An empty value plays nothing.
    public var waitUrl: String?
    public var waitMethod: HttpMethod?
    /// Maximum participants (2-250) in the conference; applies when this participant creates it.
    public var maxParticipants: Int?
    /// Record the participant's call.
    public var record: Bool?
    /// `mono` or `dual`.
    public var recordingChannels: String?
    /// `inbound`, `outbound` or `both`.
    public var recordingTrack: String?
    /// Requested when the participant recording's status changes.
    public var recordingStatusCallback: String?
    public var recordingStatusCallbackMethod: HttpMethod?
    /// `trim-silence` or `do-not-trim`. Trim leading and trailing silence from the participant recording.
    public var trim: String?
    /// `true`, `false`, `record-from-start` or `do-not-record`. Record the conference the participant joins.
    public var conferenceRecord: String?
    /// `trim-silence` or `do-not-trim`.
    public var conferenceTrim: String?
    /// Requested when the conference recording's status changes.
    public var conferenceRecordingStatusCallback: String?
    public var conferenceRecordingStatusCallbackMethod: HttpMethod?
    /// Conference recording events to report (`in-progress`, `completed`, `failed`, `absent`), sent as one repeated key per value.
    public var conferenceRecordingStatusCallbackEvent: [String]?
    /// `Enable` or `DetectMessageEnd`. Detect whether a human, answering machine or fax answered the participant's call.
    public var machineDetection: String?
    /// Seconds to attempt detection before answering `unknown`.
    public var machineDetectionTimeout: Int?
    /// Milliseconds of speech below which the answerer is taken for a human (1000-6000).
    public var machineDetectionSpeechThreshold: Int?
    /// Milliseconds of silence after speech that end it (500-5000).
    public var machineDetectionSpeechEndThreshold: Int?
    /// Milliseconds of initial silence after which the verdict is `unknown` (2000-10000).
    public var machineDetectionSilenceTimeout: Int?
    /// Requested with the AnsweredBy verdict of the participant's call. Detection on a participant is always asynchronous.
    public var amdStatusCallback: String?
    public var amdStatusCallbackMethod: HttpMethod?
    /// BYOC trunk SID used when `to` is a telephone number.
    public var byoc: String?

    public init(
        from: String,
        to: String,
        label: String? = nil,
        muted: Bool? = nil,
        startConferenceOnEnter: Bool? = nil,
        endConferenceOnExit: Bool? = nil,
        timeout: Int? = nil,
        statusCallback: String? = nil,
        statusCallbackMethod: String? = nil,
        statusCallbackEvent: String? = nil,
        conferenceStatusCallback: String? = nil,
        conferenceStatusCallbackMethod: HttpMethod? = nil,
        conferenceStatusCallbackEvent: String? = nil,
        callSidToCoach: String? = nil,
        clientNotificationUrl: String? = nil,
        coaching: Bool? = nil,
        timeLimit: Int? = nil,
        beep: String? = nil,
        waitUrl: String? = nil,
        waitMethod: HttpMethod? = nil,
        maxParticipants: Int? = nil,
        record: Bool? = nil,
        recordingChannels: String? = nil,
        recordingTrack: String? = nil,
        recordingStatusCallback: String? = nil,
        recordingStatusCallbackMethod: HttpMethod? = nil,
        trim: String? = nil,
        conferenceRecord: String? = nil,
        conferenceTrim: String? = nil,
        conferenceRecordingStatusCallback: String? = nil,
        conferenceRecordingStatusCallbackMethod: HttpMethod? = nil,
        conferenceRecordingStatusCallbackEvent: [String]? = nil,
        machineDetection: String? = nil,
        machineDetectionTimeout: Int? = nil,
        machineDetectionSpeechThreshold: Int? = nil,
        machineDetectionSpeechEndThreshold: Int? = nil,
        machineDetectionSilenceTimeout: Int? = nil,
        amdStatusCallback: String? = nil,
        amdStatusCallbackMethod: HttpMethod? = nil,
        byoc: String? = nil
    ) {
        self.from = from
        self.to = to
        self.label = label
        self.muted = muted
        self.startConferenceOnEnter = startConferenceOnEnter
        self.endConferenceOnExit = endConferenceOnExit
        self.timeout = timeout
        self.statusCallback = statusCallback
        self.statusCallbackMethod = statusCallbackMethod
        self.statusCallbackEvent = statusCallbackEvent
        self.conferenceStatusCallback = conferenceStatusCallback
        self.conferenceStatusCallbackMethod = conferenceStatusCallbackMethod
        self.conferenceStatusCallbackEvent = conferenceStatusCallbackEvent
        self.callSidToCoach = callSidToCoach
        self.clientNotificationUrl = clientNotificationUrl
        self.coaching = coaching
        self.timeLimit = timeLimit
        self.beep = beep
        self.waitUrl = waitUrl
        self.waitMethod = waitMethod
        self.maxParticipants = maxParticipants
        self.record = record
        self.recordingChannels = recordingChannels
        self.recordingTrack = recordingTrack
        self.recordingStatusCallback = recordingStatusCallback
        self.recordingStatusCallbackMethod = recordingStatusCallbackMethod
        self.trim = trim
        self.conferenceRecord = conferenceRecord
        self.conferenceTrim = conferenceTrim
        self.conferenceRecordingStatusCallback = conferenceRecordingStatusCallback
        self.conferenceRecordingStatusCallbackMethod = conferenceRecordingStatusCallbackMethod
        self.conferenceRecordingStatusCallbackEvent = conferenceRecordingStatusCallbackEvent
        self.machineDetection = machineDetection
        self.machineDetectionTimeout = machineDetectionTimeout
        self.machineDetectionSpeechThreshold = machineDetectionSpeechThreshold
        self.machineDetectionSpeechEndThreshold = machineDetectionSpeechEndThreshold
        self.machineDetectionSilenceTimeout = machineDetectionSilenceTimeout
        self.amdStatusCallback = amdStatusCallback
        self.amdStatusCallbackMethod = amdStatusCallbackMethod
        self.byoc = byoc
    }

    func formFields() -> [FormField] {
        var fields: [FormField] = [
            FormField("From", from),
            FormField("To", to),
            FormField("Label", label),
            FormField("Muted", muted),
            FormField("StartConferenceOnEnter", startConferenceOnEnter),
            FormField("EndConferenceOnExit", endConferenceOnExit),
            FormField("Timeout", timeout),
            FormField("StatusCallback", statusCallback),
            FormField("StatusCallbackMethod", statusCallbackMethod),
            FormField("StatusCallbackEvent", statusCallbackEvent),
            FormField("ConferenceStatusCallback", conferenceStatusCallback),
            FormField("ConferenceStatusCallbackMethod", conferenceStatusCallbackMethod?.rawValue),
            FormField("ConferenceStatusCallbackEvent", conferenceStatusCallbackEvent),
            FormField("CallSidToCoach", callSidToCoach),
            FormField("ClientNotificationUrl", clientNotificationUrl),
            FormField("Coaching", coaching),
            FormField("TimeLimit", timeLimit),
            FormField("Beep", beep),
            FormField("WaitUrl", waitUrl),
            FormField("WaitMethod", waitMethod?.rawValue),
            FormField("MaxParticipants", maxParticipants),
            FormField("Record", record),
            FormField("RecordingChannels", recordingChannels),
            FormField("RecordingTrack", recordingTrack),
            FormField("RecordingStatusCallback", recordingStatusCallback),
            FormField("RecordingStatusCallbackMethod", recordingStatusCallbackMethod?.rawValue),
            FormField("Trim", trim),
            FormField("ConferenceRecord", conferenceRecord),
            FormField("ConferenceTrim", conferenceTrim),
            FormField("ConferenceRecordingStatusCallback", conferenceRecordingStatusCallback),
            FormField("ConferenceRecordingStatusCallbackMethod", conferenceRecordingStatusCallbackMethod?.rawValue),
            FormField("MachineDetection", machineDetection),
            FormField("MachineDetectionTimeout", machineDetectionTimeout),
            FormField("MachineDetectionSpeechThreshold", machineDetectionSpeechThreshold),
            FormField("MachineDetectionSpeechEndThreshold", machineDetectionSpeechEndThreshold),
            FormField("MachineDetectionSilenceTimeout", machineDetectionSilenceTimeout),
            FormField("AmdStatusCallback", amdStatusCallback),
            FormField("AmdStatusCallbackMethod", amdStatusCallbackMethod?.rawValue),
            FormField("Byoc", byoc),
        ]
        for event in conferenceRecordingStatusCallbackEvent ?? [] {
            fields.append(FormField("ConferenceRecordingStatusCallbackEvent", event))
        }
        return fields
    }
}
