import Foundation

/// `client.voiceV2RecordingConfigurations` — Voice v2 Recording Configurations CRUD
/// on `/v2/Configurations/Recording` and `/v2/Configurations/Recording/{IdOrUniqueName}`
/// on the default host. JSON request bodies, no `.json` suffix, and `content`/`meta`
/// list envelope. Fetch accepts an id or unique name; update and delete require an id
/// (the API refuses unique names on write with 46007).
public final class VoiceV2RecordingConfigurationsResource: Sendable {
    private let transport: Transport

    init(transport: Transport) {
        self.transport = transport
    }

    /// `POST /v2/Configurations/Recording` (201). Sends JSON with no `Idempotency-Key`
    /// header (the endpoint does not declare the header parameter).
    public func create(_ body: VoiceV2RecordingConfigurationRequest) async throws -> VoiceV2RecordingConfiguration {
        try await transport.request(VoiceMLRequest(
            method: .post,
            path: try transport.rootPath(["v2", "Configurations", "Recording"]),
            jsonBody: try body.jsonBody()
        ))
    }

    /// `GET /v2/Configurations/Recording/{IdOrUniqueName}` (200) — by id or unique name.
    public func fetch(idOrUniqueName: String) async throws -> VoiceV2RecordingConfiguration {
        try await transport.request(VoiceMLRequest(
            method: .get,
            path: try transport.rootPath(["v2", "Configurations", "Recording", idOrUniqueName])
        ))
    }

    /// `GET /v2/Configurations/Recording` (200) — optional `pageSize` (1…1000) and `pageToken`.
    public func list(pageSize: Int? = nil, pageToken: String? = nil) async throws -> VoiceV2RecordingConfigurationList {
        var query: [QueryItem] = []
        if let pageSize {
            query.append(QueryItem("pageSize", String(pageSize)))
        }
        if let pageToken {
            query.append(QueryItem("pageToken", pageToken))
        }
        return try await transport.request(VoiceMLRequest(
            method: .get,
            path: try transport.rootPath(["v2", "Configurations", "Recording"]),
            query: query
        ))
    }

    /// `PUT /v2/Configurations/Recording/{IdOrUniqueName}` (200) — full replacement by id.
    public func update(id: String, _ body: VoiceV2RecordingConfigurationRequest) async throws -> VoiceV2RecordingConfiguration {
        try await transport.request(VoiceMLRequest(
            method: .put,
            path: try transport.rootPath(["v2", "Configurations", "Recording", id]),
            jsonBody: try body.jsonBody()
        ))
    }

    /// `DELETE /v2/Configurations/Recording/{IdOrUniqueName}` (204) — bodyless delete by id.
    public func delete(id: String) async throws {
        try await transport.requestVoid(VoiceMLRequest(
            method: .delete,
            path: try transport.rootPath(["v2", "Configurations", "Recording", id])
        ))
    }
}
