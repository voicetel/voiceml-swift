import Foundation

public struct SipDomainTransferCallerId: OpenStringEnum {
    public let rawValue: String
    public init(rawValue: String) { self.rawValue = rawValue }
    public static let fromTransferee = SipDomainTransferCallerId(rawValue: "from-transferee")
    public static let fromTransferor = SipDomainTransferCallerId(rawValue: "from-transferor")
}

public struct SipDomainTransferMode: OpenStringEnum {
    public let rawValue: String
    public init(rawValue: String) { self.rawValue = rawValue }
    public static let disableAll = SipDomainTransferMode(rawValue: "disable-all")
    public static let enableAll = SipDomainTransferMode(rawValue: "enable-all")
    public static let sipOnly = SipDomainTransferMode(rawValue: "sip-only")
}

/// A SIP ingress domain — Twilio-compatible `SD…` resource.
public struct SipDomain: Codable, Sendable {
    public var sid: String?
    public var accountSid: String?
    public var domainName: String?
    public var apiVersion: String?
    public var friendlyName: String?
    public var authType: String?
    public var voiceUrl: String?
    public var voiceMethod: String?
    public var voiceFallbackUrl: String?
    public var voiceFallbackMethod: String?
    public var voiceStatusCallbackUrl: String?
    public var voiceStatusCallbackMethod: String?
    public var sipRegistration: Bool?
    public var emergencyCallingEnabled: Bool?
    public var secure: Bool?
    public var byocTrunkSid: String?
    public var emergencyCallerSid: String?
    public var transferCallerId: SipDomainTransferCallerId?
    public var transferMode: SipDomainTransferMode?
    public var dateCreated: String?
    public var dateUpdated: String?
    public var uri: String?
    public var subresourceUris: [String: String]?
}

public struct SipDomainList: Codable, Sendable {
    public var domains: [SipDomain]
    public var page: Int?
    public var pageSize: Int?
    public var start: Int?
    public var end: Int?
    public var firstPageUri: String?
    public var nextPageUri: String?
    public var previousPageUri: String?
    public var uri: String?
}

public struct SipCredentialList: Codable, Sendable {
    public var sid: String?
    public var accountSid: String?
    public var friendlyName: String?
    public var dateCreated: String?
    public var dateUpdated: String?
    public var uri: String?
    public var subresourceUris: [String: String]?
}

public struct SipCredentialListList: Codable, Sendable {
    public var credentialLists: [SipCredentialList]
    public var page: Int?
    public var pageSize: Int?
    public var start: Int?
    public var end: Int?
    public var firstPageUri: String?
    public var nextPageUri: String?
    public var previousPageUri: String?
    public var uri: String?
}

public struct SipCredential: Codable, Sendable {
    public var sid: String?
    public var accountSid: String?
    public var credentialListSid: String?
    public var username: String?
    public var dateCreated: String?
    public var dateUpdated: String?
    public var uri: String?
}

public struct SipCredentialListPage: Codable, Sendable {
    public var credentials: [SipCredential]
    public var page: Int?
    public var pageSize: Int?
    public var start: Int?
    public var end: Int?
    public var firstPageUri: String?
    public var nextPageUri: String?
    public var previousPageUri: String?
    public var uri: String?
}

/// Single-use device provisioning activation code minted for one SIP Credential.
/// VoiceML extension; the code is shown once and expires after 30 days.
public struct SipProvisionCode: Codable, Sendable {
    public var sid: String
    public var code: String
    public var expiresAt: String
}

public struct SipIpAccessControlList: Codable, Sendable {
    public var sid: String?
    public var accountSid: String?
    public var friendlyName: String?
    public var dateCreated: String?
    public var dateUpdated: String?
    public var uri: String?
    public var subresourceUris: [String: String]?
}

public struct SipIpAccessControlListList: Codable, Sendable {
    public var ipAccessControlLists: [SipIpAccessControlList]
    public var page: Int?
    public var pageSize: Int?
    public var start: Int?
    public var end: Int?
    public var firstPageUri: String?
    public var nextPageUri: String?
    public var previousPageUri: String?
    public var uri: String?
}

public struct SipIpAddress: Codable, Sendable {
    public var sid: String?
    public var accountSid: String?
    public var ipAccessControlListSid: String?
    public var friendlyName: String?
    public var ipAddress: String?
    public var cidrPrefixLength: Int?
    public var dateCreated: String?
    public var dateUpdated: String?
    public var uri: String?
}

public struct SipIpAddressList: Codable, Sendable {
    public var ipAddresses: [SipIpAddress]
    public var page: Int?
    public var pageSize: Int?
    public var start: Int?
    public var end: Int?
    public var firstPageUri: String?
    public var nextPageUri: String?
    public var previousPageUri: String?
    public var uri: String?
}

public struct SipDomainMapping: Codable, Sendable {
    public var sid: String?
    public var accountSid: String?
    public var friendlyName: String?
    public var domainSid: String?
    public var dateCreated: String?
    public var dateUpdated: String?
    public var uri: String?
}

public struct SipCredentialListMappingList: Codable, Sendable {
    public var credentialListMappings: [SipDomainMapping]
    public var page: Int?
    public var pageSize: Int?
    public var start: Int?
    public var end: Int?
    public var firstPageUri: String?
    public var nextPageUri: String?
    public var previousPageUri: String?
    public var uri: String?
}

public struct SipIpAccessControlListMappingList: Codable, Sendable {
    public var ipAccessControlListMappings: [SipDomainMapping]
    public var page: Int?
    public var pageSize: Int?
    public var start: Int?
    public var end: Int?
    public var firstPageUri: String?
    public var nextPageUri: String?
    public var previousPageUri: String?
    public var uri: String?
}

/// Shape returned by the `/SIP/Domains/{sid}/Auth/Calls/{CredentialListMappings,IpAccessControlListMappings}`
/// and `/SIP/Domains/{sid}/Auth/Registrations/CredentialListMappings` endpoints.
/// Differs from `SipDomainMapping` in that it omits `uri` and `domain_sid` —
/// the auth subresources echo only the mapped-resource sid/account/timestamps.
public struct SipAuthMapping: Codable, Sendable {
    public var sid: String?
    public var accountSid: String?
    public var friendlyName: String?
    public var dateCreated: String?
    public var dateUpdated: String?
}

/// Envelope for the `/SIP/Domains/{sid}/Auth/...` mapping list endpoints.
/// Twilio serializes items under the generic `contents` key (vs. the
/// resource-named `credential_list_mappings` / `ip_access_control_list_mappings`
/// used by the non-Auth mapping endpoints).
public struct SipAuthMappingList: Codable, Sendable {
    public var contents: [SipAuthMapping]
    public var page: Int
    public var pageSize: Int
    public var start: Int?
    public var end: Int?
    public var firstPageUri: String?
    public var nextPageUri: String?
    public var previousPageUri: String?
    public var uri: String?
}

public typealias SipAuthDomainMapping = SipAuthMapping
public typealias SipAuthDomainMappingList = SipAuthMappingList

public struct SipDomainRecordingMode: OpenStringEnum {
    public let rawValue: String
    public init(rawValue: String) { self.rawValue = rawValue }
    public static let doNotRecord = SipDomainRecordingMode(rawValue: "do-not-record")
    public static let recordFromRinging = SipDomainRecordingMode(rawValue: "record-from-ringing")
    public static let recordFromAnswer = SipDomainRecordingMode(rawValue: "record-from-answer")
    public static let recordFromRingingDual = SipDomainRecordingMode(rawValue: "record-from-ringing-dual")
    public static let recordFromAnswerDual = SipDomainRecordingMode(rawValue: "record-from-answer-dual")
}

public struct SipDomainRecording: Codable, Sendable {
    public var mode: SipDomainRecordingMode
    public var trim: TrimMode
}

/// A SIP domain user's voicemail message-waiting counts (VoiceML extension):
/// what the user's subscribed phones show as the message-waiting lamp (RFC 3842).
public struct SipMessageWaiting: Codable, Sendable {
    public var accountSid: String?
    public var domainSid: String?
    public var username: String?
    public var newMessages: Int?
    public var oldMessages: Int?
    public var messagesWaiting: Bool?
    public var dateUpdated: String?
    public var uri: String?
}

// MARK: - Request bodies

/// Body for `POST /SIP/Domains`. `domainName` is required.
public struct CreateSipDomainRequest: Sendable {
    public var domainName: String
    public var friendlyName: String?
    public var voiceUrl: String?
    public var voiceMethod: String?
    public var voiceFallbackUrl: String?
    public var voiceFallbackMethod: String?
    public var voiceStatusCallbackUrl: String?
    public var voiceStatusCallbackMethod: String?
    public var sipRegistration: Bool?
    public var secure: Bool?
    public var emergencyCallingEnabled: Bool?
    public var byocTrunkSid: String?
    public var emergencyCallerSid: String?
    public var transferCallerId: SipDomainTransferCallerId?
    public var transferMode: SipDomainTransferMode?

    public init(domainName: String, friendlyName: String? = nil, voiceUrl: String? = nil,
                voiceMethod: String? = nil, voiceFallbackUrl: String? = nil,
                voiceFallbackMethod: String? = nil, voiceStatusCallbackUrl: String? = nil,
                voiceStatusCallbackMethod: String? = nil, sipRegistration: Bool? = nil,
                secure: Bool? = nil, emergencyCallingEnabled: Bool? = nil,
                byocTrunkSid: String? = nil, emergencyCallerSid: String? = nil,
                transferCallerId: SipDomainTransferCallerId? = nil,
                transferMode: SipDomainTransferMode? = nil) {
        self.domainName = domainName
        self.friendlyName = friendlyName
        self.voiceUrl = voiceUrl
        self.voiceMethod = voiceMethod
        self.voiceFallbackUrl = voiceFallbackUrl
        self.voiceFallbackMethod = voiceFallbackMethod
        self.voiceStatusCallbackUrl = voiceStatusCallbackUrl
        self.voiceStatusCallbackMethod = voiceStatusCallbackMethod
        self.sipRegistration = sipRegistration
        self.secure = secure
        self.emergencyCallingEnabled = emergencyCallingEnabled
        self.byocTrunkSid = byocTrunkSid
        self.emergencyCallerSid = emergencyCallerSid
        self.transferCallerId = transferCallerId
        self.transferMode = transferMode
    }

    public func formFields() -> [FormField] {
        var f: [FormField] = [FormField("DomainName", domainName)]
        if let v = friendlyName { f.append(FormField("FriendlyName", v)) }
        if let v = voiceUrl { f.append(FormField("VoiceUrl", v)) }
        if let v = voiceMethod { f.append(FormField("VoiceMethod", v)) }
        if let v = voiceFallbackUrl { f.append(FormField("VoiceFallbackUrl", v)) }
        if let v = voiceFallbackMethod { f.append(FormField("VoiceFallbackMethod", v)) }
        if let v = voiceStatusCallbackUrl { f.append(FormField("VoiceStatusCallbackUrl", v)) }
        if let v = voiceStatusCallbackMethod { f.append(FormField("VoiceStatusCallbackMethod", v)) }
        if let v = sipRegistration { f.append(FormField("SipRegistration", v)) }
        if let v = secure { f.append(FormField("Secure", v)) }
        if let v = emergencyCallingEnabled { f.append(FormField("EmergencyCallingEnabled", v)) }
        if let v = byocTrunkSid { f.append(FormField("ByocTrunkSid", v)) }
        if let v = emergencyCallerSid { f.append(FormField("EmergencyCallerSid", v)) }
        if let v = transferCallerId { f.append(FormField("TransferCallerId", v.rawValue)) }
        if let v = transferMode { f.append(FormField("TransferMode", v.rawValue)) }
        return f
    }
}

/// Body for `POST /SIP/Domains/{Sid}`. All fields optional.
public struct UpdateSipDomainRequest: Sendable {
    public var friendlyName: String?
    public var voiceUrl: String?
    public var voiceMethod: String?
    public var voiceFallbackUrl: String?
    public var voiceFallbackMethod: String?
    public var voiceStatusCallbackUrl: String?
    public var voiceStatusCallbackMethod: String?
    public var sipRegistration: Bool?
    public var secure: Bool?
    public var emergencyCallingEnabled: Bool?
    public var byocTrunkSid: String?
    public var emergencyCallerSid: String?
    public var transferCallerId: SipDomainTransferCallerId?
    public var transferMode: SipDomainTransferMode?

    public init(friendlyName: String? = nil, voiceUrl: String? = nil, voiceMethod: String? = nil,
                voiceFallbackUrl: String? = nil, voiceFallbackMethod: String? = nil,
                voiceStatusCallbackUrl: String? = nil, voiceStatusCallbackMethod: String? = nil,
                sipRegistration: Bool? = nil, secure: Bool? = nil,
                emergencyCallingEnabled: Bool? = nil, byocTrunkSid: String? = nil,
                emergencyCallerSid: String? = nil,
                transferCallerId: SipDomainTransferCallerId? = nil,
                transferMode: SipDomainTransferMode? = nil) {
        self.friendlyName = friendlyName
        self.voiceUrl = voiceUrl
        self.voiceMethod = voiceMethod
        self.voiceFallbackUrl = voiceFallbackUrl
        self.voiceFallbackMethod = voiceFallbackMethod
        self.voiceStatusCallbackUrl = voiceStatusCallbackUrl
        self.voiceStatusCallbackMethod = voiceStatusCallbackMethod
        self.sipRegistration = sipRegistration
        self.secure = secure
        self.emergencyCallingEnabled = emergencyCallingEnabled
        self.byocTrunkSid = byocTrunkSid
        self.emergencyCallerSid = emergencyCallerSid
        self.transferCallerId = transferCallerId
        self.transferMode = transferMode
    }

    public func formFields() -> [FormField] {
        var f: [FormField] = []
        if let v = friendlyName { f.append(FormField("FriendlyName", v)) }
        if let v = voiceUrl { f.append(FormField("VoiceUrl", v)) }
        if let v = voiceMethod { f.append(FormField("VoiceMethod", v)) }
        if let v = voiceFallbackUrl { f.append(FormField("VoiceFallbackUrl", v)) }
        if let v = voiceFallbackMethod { f.append(FormField("VoiceFallbackMethod", v)) }
        if let v = voiceStatusCallbackUrl { f.append(FormField("VoiceStatusCallbackUrl", v)) }
        if let v = voiceStatusCallbackMethod { f.append(FormField("VoiceStatusCallbackMethod", v)) }
        if let v = sipRegistration { f.append(FormField("SipRegistration", v)) }
        if let v = secure { f.append(FormField("Secure", v)) }
        if let v = emergencyCallingEnabled { f.append(FormField("EmergencyCallingEnabled", v)) }
        if let v = byocTrunkSid { f.append(FormField("ByocTrunkSid", v)) }
        if let v = emergencyCallerSid { f.append(FormField("EmergencyCallerSid", v)) }
        if let v = transferCallerId { f.append(FormField("TransferCallerId", v.rawValue)) }
        if let v = transferMode { f.append(FormField("TransferMode", v.rawValue)) }
        return f
    }
}

public struct CreateSipCredentialListRequest: Sendable {
    public var friendlyName: String
    public init(friendlyName: String) { self.friendlyName = friendlyName }
    public func formFields() -> [FormField] { [FormField("FriendlyName", friendlyName)] }
}

public struct UpdateSipCredentialListRequest: Sendable {
    public var friendlyName: String?
    public init(friendlyName: String? = nil) { self.friendlyName = friendlyName }
    public func formFields() -> [FormField] {
        var f: [FormField] = []
        if let v = friendlyName { f.append(FormField("FriendlyName", v)) }
        return f
    }
}

public struct CreateSipCredentialRequest: Sendable {
    public var username: String
    public var password: String
    public init(username: String, password: String) { self.username = username; self.password = password }
    public func formFields() -> [FormField] { [FormField("Username", username), FormField("Password", password)] }
}

public struct UpdateSipCredentialRequest: Sendable {
    public var password: String
    public init(password: String) { self.password = password }
    public func formFields() -> [FormField] { [FormField("Password", password)] }
}

/// Body for `POST .../Credentials/{Sid}/ProvisionCodes.json`.
/// `domain` accepts a bare label under `vml.voice.tel` or the full
/// `<label>.vml.voice.tel` name.
public struct CreateSipProvisionCodeRequest: Sendable {
    public var domain: String
    public init(domain: String) { self.domain = domain }
    public func formFields() -> [FormField] { [FormField("Domain", domain)] }
}

public struct CreateSipIpAccessControlListRequest: Sendable {
    public var friendlyName: String
    public init(friendlyName: String) { self.friendlyName = friendlyName }
    public func formFields() -> [FormField] { [FormField("FriendlyName", friendlyName)] }
}

public struct UpdateSipIpAccessControlListRequest: Sendable {
    public var friendlyName: String?
    public init(friendlyName: String? = nil) { self.friendlyName = friendlyName }
    public func formFields() -> [FormField] {
        var f: [FormField] = []
        if let v = friendlyName { f.append(FormField("FriendlyName", v)) }
        return f
    }
}

public struct CreateSipIpAddressRequest: Sendable {
    public var friendlyName: String
    public var ipAddress: String
    public var cidrPrefixLength: Int?
    public init(friendlyName: String, ipAddress: String, cidrPrefixLength: Int? = nil) {
        self.friendlyName = friendlyName; self.ipAddress = ipAddress; self.cidrPrefixLength = cidrPrefixLength
    }
    public func formFields() -> [FormField] {
        var f: [FormField] = [FormField("FriendlyName", friendlyName), FormField("IpAddress", ipAddress)]
        if let v = cidrPrefixLength { f.append(FormField("CidrPrefixLength", v)) }
        return f
    }
}

public struct UpdateSipIpAddressRequest: Sendable {
    public var friendlyName: String?
    public var ipAddress: String?
    public var cidrPrefixLength: Int?
    public init(friendlyName: String? = nil, ipAddress: String? = nil, cidrPrefixLength: Int? = nil) {
        self.friendlyName = friendlyName; self.ipAddress = ipAddress; self.cidrPrefixLength = cidrPrefixLength
    }
    public func formFields() -> [FormField] {
        var f: [FormField] = []
        if let v = friendlyName { f.append(FormField("FriendlyName", v)) }
        if let v = ipAddress { f.append(FormField("IpAddress", v)) }
        if let v = cidrPrefixLength { f.append(FormField("CidrPrefixLength", v)) }
        return f
    }
}

public struct CreateSipCredentialListMappingRequest: Sendable {
    public var credentialListSid: String
    public init(credentialListSid: String) { self.credentialListSid = credentialListSid }
    public func formFields() -> [FormField] { [FormField("CredentialListSid", credentialListSid)] }
}

public struct CreateSipIpAccessControlListMappingRequest: Sendable {
    public var ipAccessControlListSid: String
    public init(ipAccessControlListSid: String) { self.ipAccessControlListSid = ipAccessControlListSid }
    public func formFields() -> [FormField] { [FormField("IpAccessControlListSid", ipAccessControlListSid)] }
}

public struct UpdateSipDomainRecordingRequest: Sendable {
    public var mode: SipDomainRecordingMode?
    public var trim: TrimMode?

    public init(mode: SipDomainRecordingMode? = nil, trim: TrimMode? = nil) {
        self.mode = mode
        self.trim = trim
    }

    func formFields() -> [FormField] {
        [
            FormField("Mode", mode?.rawValue),
            FormField("Trim", trim?.rawValue),
        ]
    }
}

/// Body for `POST /SIP/Domains/{DomainSid}/MessageWaiting/{Username}.json`.
/// Whole numbers 0-99999; name at least one count (an unnamed one keeps its stored value).
public struct UpdateSipMessageWaitingRequest: Sendable {
    public var newMessages: Int?
    public var oldMessages: Int?

    public init(newMessages: Int? = nil, oldMessages: Int? = nil) {
        self.newMessages = newMessages
        self.oldMessages = oldMessages
    }

    func formFields() -> [FormField] {
        [
            FormField("NewMessages", newMessages),
            FormField("OldMessages", oldMessages),
        ]
    }
}

/// Query params for `/SIP` list endpoints that support the `FriendlyName` filter
/// (Domains, CredentialLists, IpAccessControlLists, IpAddresses).
public struct ListSipFilterParams: Sendable {
    public var friendlyName: String?
    public var page: Int?
    public var pageSize: Int?
    public var pageToken: String?

    public init(friendlyName: String? = nil, page: Int? = nil, pageSize: Int? = nil, pageToken: String? = nil) {
        self.friendlyName = friendlyName
        self.page = page
        self.pageSize = pageSize
        self.pageToken = pageToken
    }

    public func queryItems() -> [QueryItem] {
        var q: [QueryItem] = []
        if let v = friendlyName { q.append(QueryItem("FriendlyName", v)) }
        if let v = page { q.append(QueryItem("Page", String(v))) }
        if let v = pageSize { q.append(QueryItem("PageSize", String(v))) }
        if let v = pageToken { q.append(QueryItem("PageToken", v)) }
        return q
    }
}

/// Query params for `/SIP` list endpoints.
public struct ListSipPageParams: Sendable {
    public var page: Int?
    public var pageSize: Int?
    public var pageToken: String?
    public init(page: Int? = nil, pageSize: Int? = nil, pageToken: String? = nil) {
        self.page = page; self.pageSize = pageSize; self.pageToken = pageToken
    }
    public func queryItems() -> [QueryItem] {
        var q: [QueryItem] = []
        if let v = page { q.append(QueryItem("Page", String(v))) }
        if let v = pageSize { q.append(QueryItem("PageSize", String(v))) }
        if let v = pageToken { q.append(QueryItem("PageToken", v)) }
        return q
    }
}
