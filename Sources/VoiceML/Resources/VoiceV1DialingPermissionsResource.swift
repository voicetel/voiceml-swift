import Foundation

public final class VoiceV1BulkCountryUpdatesResource: Sendable {
    private let transport: Transport

    init(transport: Transport) {
        self.transport = transport
    }

    public func create(
        _ body: CreateVoiceV1DialingPermissionsCountryBulkUpdateRequest
    ) async throws -> VoiceV1DialingPermissionsCountryBulkUpdate {
        try await transport.request(VoiceMLRequest(
            method: .post,
            path: try transport.rootPath(["v1", "DialingPermissions", "BulkCountryUpdates"]),
            form: body.formFields()
        ))
    }
}

public final class VoiceV1DialingPermissionsCountriesResource: Sendable {
    private let transport: Transport

    init(transport: Transport) {
        self.transport = transport
    }

    public func list(
        _ params: ListVoiceV1DialingPermissionsCountriesParams = .init()
    ) async throws -> VoiceV1DialingPermissionsCountryList {
        try await transport.request(VoiceMLRequest(
            method: .get,
            path: try transport.rootPath(["v1", "DialingPermissions", "Countries"]),
            query: params.queryItems()
        ))
    }

    public func fetch(isoCode: String) async throws -> VoiceV1DialingPermissionsCountry {
        try await transport.request(VoiceMLRequest(
            method: .get,
            path: try transport.rootPath(["v1", "DialingPermissions", "Countries", isoCode])
        ))
    }

    public func listHighRiskSpecialPrefixes(
        isoCode: String,
        _ params: ListPageParams = .init()
    ) async throws -> VoiceV1DialingPermissionsHrsPrefixList {
        try await transport.request(VoiceMLRequest(
            method: .get,
            path: try transport.rootPath([
                "v1", "DialingPermissions", "Countries", isoCode, "HighRiskSpecialPrefixes",
            ]),
            query: params.queryItems()
        ))
    }
}
