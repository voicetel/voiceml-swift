import Foundation

/// `client.sip.*` — top-level SIP Trunking holder.
public final class SipResource: Sendable {
    public let domains: SipDomainsResource
    public let credentialLists: SipCredentialListsResource
    public let ipAccessControlLists: SipIpAccessControlListsResource
    public let registrations: SipRegistrationsResource

    init(transport: Transport) {
        self.domains = SipDomainsResource(transport: transport)
        self.credentialLists = SipCredentialListsResource(transport: transport)
        self.ipAccessControlLists = SipIpAccessControlListsResource(transport: transport)
        self.registrations = SipRegistrationsResource(transport: transport)
    }
}

/// `GET /SIP/Registrations.json` — live registration state on the tenant's SIP domains.
public final class SipRegistrationsResource: Sendable {
    private let transport: Transport
    init(transport: Transport) { self.transport = transport }

    /// Fetch the page after `page`, following its `next_page_uri` verbatim.
    public func nextPage(of page: SipRegistrationList) async throws -> SipRegistrationList? {
        guard let url = transport.resolvePageURI(page.nextPageUri) else { return nil }
        return try await transport.requestPage(url)
    }

    public func list(_ params: ListPageParams = .init()) async throws -> SipRegistrationList {
        try await transport.request(VoiceMLRequest(
            method: .get,
            path: try transport.accountPath(["SIP", "Registrations"]),
            query: params.queryItems()
        ))
    }
}

/// `/SIP/Domains` + the four mapping endpoints.
public final class SipDomainsResource: Sendable {
    private let transport: Transport
    init(transport: Transport) { self.transport = transport }

    private func path(_ parts: String...) throws -> String {
        try transport.accountPath(parts)
    }

    // --- CRUD ---
    public func list(_ params: ListSipFilterParams = .init()) async throws -> SipDomainList {
        try await transport.request(VoiceMLRequest(method: .get, path: try path("SIP", "Domains"), query: params.queryItems()))
    }

    public func create(_ body: CreateSipDomainRequest) async throws -> SipDomain {
        try await transport.request(VoiceMLRequest(method: .post, path: try path("SIP", "Domains"), form: body.formFields()))
    }

    public func fetch(sid: String) async throws -> SipDomain {
        try await transport.request(VoiceMLRequest(method: .get, path: try path("SIP", "Domains", sid)))
    }

    public func update(sid: String, _ body: UpdateSipDomainRequest) async throws -> SipDomain {
        try await transport.request(VoiceMLRequest(method: .post, path: try path("SIP", "Domains", sid), form: body.formFields()))
    }

    public func delete(sid: String) async throws {
        try await transport.requestVoid(VoiceMLRequest(method: .delete, path: try path("SIP", "Domains", sid)))
    }

    public func fetchRecording(domainSid: String) async throws -> SipDomainRecording {
        try await transport.request(VoiceMLRequest(
            method: .get,
            path: try path("SIP", "Domains", domainSid, "Recording")
        ))
    }

    public func updateRecording(
        domainSid: String,
        _ body: UpdateSipDomainRecordingRequest
    ) async throws -> SipDomainRecording {
        try await transport.request(VoiceMLRequest(
            method: .post,
            path: try path("SIP", "Domains", domainSid, "Recording"),
            form: body.formFields()
        ))
    }

    /// Fetch a SIP domain user's voicemail message-waiting counts.
    public func fetchMessageWaiting(domainSid: String, username: String) async throws -> SipMessageWaiting {
        try await transport.request(VoiceMLRequest(
            method: .get,
            path: try path("SIP", "Domains", domainSid, "MessageWaiting", username)
        ))
    }

    /// Report a SIP domain user's voicemail message-waiting counts.
    public func updateMessageWaiting(
        domainSid: String,
        username: String,
        _ body: UpdateSipMessageWaitingRequest
    ) async throws -> SipMessageWaiting {
        try await transport.request(VoiceMLRequest(
            method: .post,
            path: try path("SIP", "Domains", domainSid, "MessageWaiting", username),
            form: body.formFields()
        ))
    }

    /// Forget a SIP domain user's message-waiting counts and turn the lamp off.
    public func deleteMessageWaiting(domainSid: String, username: String) async throws {
        try await transport.requestVoid(VoiceMLRequest(
            method: .delete,
            path: try path("SIP", "Domains", domainSid, "MessageWaiting", username)
        ))
    }

    // --- Historical CredentialList mappings ---
    public func listCredentialListMappings(domainSid: String, _ params: ListSipPageParams = .init()) async throws -> SipCredentialListMappingList {
        try await transport.request(VoiceMLRequest(method: .get, path: try path("SIP", "Domains", domainSid, "CredentialListMappings"), query: params.queryItems()))
    }
    public func createCredentialListMapping(domainSid: String, _ body: CreateSipCredentialListMappingRequest) async throws -> SipDomainMapping {
        try await transport.request(VoiceMLRequest(method: .post, path: try path("SIP", "Domains", domainSid, "CredentialListMappings"), form: body.formFields()))
    }
    public func fetchCredentialListMapping(domainSid: String, mappingSid: String) async throws -> SipDomainMapping {
        try await transport.request(VoiceMLRequest(method: .get, path: try path("SIP", "Domains", domainSid, "CredentialListMappings", mappingSid)))
    }
    public func deleteCredentialListMapping(domainSid: String, mappingSid: String) async throws {
        try await transport.requestVoid(VoiceMLRequest(method: .delete, path: try path("SIP", "Domains", domainSid, "CredentialListMappings", mappingSid)))
    }

    // --- Historical IpAccessControlList mappings ---
    public func listIpAccessControlListMappings(domainSid: String, _ params: ListSipPageParams = .init()) async throws -> SipIpAccessControlListMappingList {
        try await transport.request(VoiceMLRequest(method: .get, path: try path("SIP", "Domains", domainSid, "IpAccessControlListMappings"), query: params.queryItems()))
    }
    public func createIpAccessControlListMapping(domainSid: String, _ body: CreateSipIpAccessControlListMappingRequest) async throws -> SipDomainMapping {
        try await transport.request(VoiceMLRequest(method: .post, path: try path("SIP", "Domains", domainSid, "IpAccessControlListMappings"), form: body.formFields()))
    }
    public func fetchIpAccessControlListMapping(domainSid: String, mappingSid: String) async throws -> SipDomainMapping {
        try await transport.request(VoiceMLRequest(method: .get, path: try path("SIP", "Domains", domainSid, "IpAccessControlListMappings", mappingSid)))
    }
    public func deleteIpAccessControlListMapping(domainSid: String, mappingSid: String) async throws {
        try await transport.requestVoid(VoiceMLRequest(method: .delete, path: try path("SIP", "Domains", domainSid, "IpAccessControlListMappings", mappingSid)))
    }

    // --- Auth/Calls/CredentialListMappings ---
    public func listAuthCallsCredentialListMappings(domainSid: String, _ params: ListSipPageParams = .init()) async throws -> SipAuthDomainMappingList {
        try await transport.request(VoiceMLRequest(method: .get, path: try path("SIP", "Domains", domainSid, "Auth", "Calls", "CredentialListMappings"), query: params.queryItems()))
    }
    public func createAuthCallsCredentialListMapping(domainSid: String, _ body: CreateSipCredentialListMappingRequest) async throws -> SipAuthDomainMapping {
        try await transport.request(VoiceMLRequest(method: .post, path: try path("SIP", "Domains", domainSid, "Auth", "Calls", "CredentialListMappings"), form: body.formFields()))
    }
    public func fetchAuthCallsCredentialListMapping(domainSid: String, mappingSid: String) async throws -> SipAuthDomainMapping {
        try await transport.request(VoiceMLRequest(method: .get, path: try path("SIP", "Domains", domainSid, "Auth", "Calls", "CredentialListMappings", mappingSid)))
    }
    public func deleteAuthCallsCredentialListMapping(domainSid: String, mappingSid: String) async throws {
        try await transport.requestVoid(VoiceMLRequest(method: .delete, path: try path("SIP", "Domains", domainSid, "Auth", "Calls", "CredentialListMappings", mappingSid)))
    }

    // --- Auth/Calls/IpAccessControlListMappings ---
    public func listAuthCallsIpAccessControlListMappings(domainSid: String, _ params: ListSipPageParams = .init()) async throws -> SipAuthDomainMappingList {
        try await transport.request(VoiceMLRequest(method: .get, path: try path("SIP", "Domains", domainSid, "Auth", "Calls", "IpAccessControlListMappings"), query: params.queryItems()))
    }
    public func createAuthCallsIpAccessControlListMapping(domainSid: String, _ body: CreateSipIpAccessControlListMappingRequest) async throws -> SipAuthDomainMapping {
        try await transport.request(VoiceMLRequest(method: .post, path: try path("SIP", "Domains", domainSid, "Auth", "Calls", "IpAccessControlListMappings"), form: body.formFields()))
    }
    public func fetchAuthCallsIpAccessControlListMapping(domainSid: String, mappingSid: String) async throws -> SipAuthDomainMapping {
        try await transport.request(VoiceMLRequest(method: .get, path: try path("SIP", "Domains", domainSid, "Auth", "Calls", "IpAccessControlListMappings", mappingSid)))
    }
    public func deleteAuthCallsIpAccessControlListMapping(domainSid: String, mappingSid: String) async throws {
        try await transport.requestVoid(VoiceMLRequest(method: .delete, path: try path("SIP", "Domains", domainSid, "Auth", "Calls", "IpAccessControlListMappings", mappingSid)))
    }

    // --- Auth/Registrations/CredentialListMappings ---
    public func listAuthRegistrationsCredentialListMappings(domainSid: String, _ params: ListSipPageParams = .init()) async throws -> SipAuthDomainMappingList {
        try await transport.request(VoiceMLRequest(method: .get, path: try path("SIP", "Domains", domainSid, "Auth", "Registrations", "CredentialListMappings"), query: params.queryItems()))
    }
    public func createAuthRegistrationsCredentialListMapping(domainSid: String, _ body: CreateSipCredentialListMappingRequest) async throws -> SipAuthDomainMapping {
        try await transport.request(VoiceMLRequest(method: .post, path: try path("SIP", "Domains", domainSid, "Auth", "Registrations", "CredentialListMappings"), form: body.formFields()))
    }
    public func fetchAuthRegistrationsCredentialListMapping(domainSid: String, mappingSid: String) async throws -> SipAuthDomainMapping {
        try await transport.request(VoiceMLRequest(method: .get, path: try path("SIP", "Domains", domainSid, "Auth", "Registrations", "CredentialListMappings", mappingSid)))
    }
    public func deleteAuthRegistrationsCredentialListMapping(domainSid: String, mappingSid: String) async throws {
        try await transport.requestVoid(VoiceMLRequest(method: .delete, path: try path("SIP", "Domains", domainSid, "Auth", "Registrations", "CredentialListMappings", mappingSid)))
    }
}

/// `/SIP/CredentialLists` + nested /Credentials.
public final class SipCredentialListsResource: Sendable {
    private let transport: Transport
    init(transport: Transport) { self.transport = transport }
    private func path(_ parts: String...) throws -> String {
        try transport.accountPath(parts)
    }

    public func list(_ params: ListSipFilterParams = .init()) async throws -> SipCredentialListList {
        try await transport.request(VoiceMLRequest(method: .get, path: try path("SIP", "CredentialLists"), query: params.queryItems()))
    }
    public func create(_ body: CreateSipCredentialListRequest) async throws -> SipCredentialList {
        try await transport.request(VoiceMLRequest(method: .post, path: try path("SIP", "CredentialLists"), form: body.formFields()))
    }
    public func fetch(sid: String) async throws -> SipCredentialList {
        try await transport.request(VoiceMLRequest(method: .get, path: try path("SIP", "CredentialLists", sid)))
    }
    public func update(sid: String, _ body: UpdateSipCredentialListRequest) async throws -> SipCredentialList {
        try await transport.request(VoiceMLRequest(method: .post, path: try path("SIP", "CredentialLists", sid), form: body.formFields()))
    }
    public func delete(sid: String) async throws {
        try await transport.requestVoid(VoiceMLRequest(method: .delete, path: try path("SIP", "CredentialLists", sid)))
    }

    public func listCredentials(credentialListSid: String, _ params: ListSipPageParams = .init()) async throws -> SipCredentialListPage {
        try await transport.request(VoiceMLRequest(method: .get, path: try path("SIP", "CredentialLists", credentialListSid, "Credentials"), query: params.queryItems()))
    }
    public func createCredential(credentialListSid: String, _ body: CreateSipCredentialRequest) async throws -> SipCredential {
        try await transport.request(VoiceMLRequest(method: .post, path: try path("SIP", "CredentialLists", credentialListSid, "Credentials"), form: body.formFields()))
    }
    public func fetchCredential(credentialListSid: String, sid: String) async throws -> SipCredential {
        try await transport.request(VoiceMLRequest(method: .get, path: try path("SIP", "CredentialLists", credentialListSid, "Credentials", sid)))
    }
    public func updateCredential(credentialListSid: String, sid: String, _ body: UpdateSipCredentialRequest) async throws -> SipCredential {
        try await transport.request(VoiceMLRequest(method: .post, path: try path("SIP", "CredentialLists", credentialListSid, "Credentials", sid), form: body.formFields()))
    }
    public func deleteCredential(credentialListSid: String, sid: String) async throws {
        try await transport.requestVoid(VoiceMLRequest(method: .delete, path: try path("SIP", "CredentialLists", credentialListSid, "Credentials", sid)))
    }

    /// Mint a single-use, 30-day device provisioning activation code.
    public func createProvisionCode(
        credentialListSid: String,
        sid: String,
        _ body: CreateSipProvisionCodeRequest,
        idempotencyKey: String? = nil
    ) async throws -> SipProvisionCode {
        try await transport.request(VoiceMLRequest(
            method: .post,
            path: try path("SIP", "CredentialLists", credentialListSid, "Credentials", sid, "ProvisionCodes"),
            form: body.formFields(),
            headers: idempotencyKey.map { ["Idempotency-Key": $0] } ?? [:]
        ))
    }

    /// Revoke a device provisioning activation code without rotating the SIP password.
    public func deleteProvisionCode(
        credentialListSid: String,
        sid: String,
        provisionCodeSid: String
    ) async throws {
        try await transport.requestVoid(VoiceMLRequest(
            method: .delete,
            path: try path("SIP", "CredentialLists", credentialListSid, "Credentials", sid, "ProvisionCodes", provisionCodeSid)
        ))
    }
}

/// `/SIP/IpAccessControlLists` + nested /IpAddresses.
public final class SipIpAccessControlListsResource: Sendable {
    private let transport: Transport
    init(transport: Transport) { self.transport = transport }
    private func path(_ parts: String...) throws -> String {
        try transport.accountPath(parts)
    }

    public func list(_ params: ListSipFilterParams = .init()) async throws -> SipIpAccessControlListList {
        try await transport.request(VoiceMLRequest(method: .get, path: try path("SIP", "IpAccessControlLists"), query: params.queryItems()))
    }
    public func create(_ body: CreateSipIpAccessControlListRequest) async throws -> SipIpAccessControlList {
        try await transport.request(VoiceMLRequest(method: .post, path: try path("SIP", "IpAccessControlLists"), form: body.formFields()))
    }
    public func fetch(sid: String) async throws -> SipIpAccessControlList {
        try await transport.request(VoiceMLRequest(method: .get, path: try path("SIP", "IpAccessControlLists", sid)))
    }
    public func update(sid: String, _ body: UpdateSipIpAccessControlListRequest) async throws -> SipIpAccessControlList {
        try await transport.request(VoiceMLRequest(method: .post, path: try path("SIP", "IpAccessControlLists", sid), form: body.formFields()))
    }
    public func delete(sid: String) async throws {
        try await transport.requestVoid(VoiceMLRequest(method: .delete, path: try path("SIP", "IpAccessControlLists", sid)))
    }

    public func listIpAddresses(aclSid: String, _ params: ListSipFilterParams = .init()) async throws -> SipIpAddressList {
        try await transport.request(VoiceMLRequest(method: .get, path: try path("SIP", "IpAccessControlLists", aclSid, "IpAddresses"), query: params.queryItems()))
    }
    public func createIpAddress(aclSid: String, _ body: CreateSipIpAddressRequest) async throws -> SipIpAddress {
        try await transport.request(VoiceMLRequest(method: .post, path: try path("SIP", "IpAccessControlLists", aclSid, "IpAddresses"), form: body.formFields()))
    }
    public func fetchIpAddress(aclSid: String, sid: String) async throws -> SipIpAddress {
        try await transport.request(VoiceMLRequest(method: .get, path: try path("SIP", "IpAccessControlLists", aclSid, "IpAddresses", sid)))
    }
    public func updateIpAddress(aclSid: String, sid: String, _ body: UpdateSipIpAddressRequest) async throws -> SipIpAddress {
        try await transport.request(VoiceMLRequest(method: .post, path: try path("SIP", "IpAccessControlLists", aclSid, "IpAddresses", sid), form: body.formFields()))
    }
    public func deleteIpAddress(aclSid: String, sid: String) async throws {
        try await transport.requestVoid(VoiceMLRequest(method: .delete, path: try path("SIP", "IpAccessControlLists", aclSid, "IpAddresses", sid)))
    }
}
