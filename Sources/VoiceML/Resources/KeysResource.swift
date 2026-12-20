import Foundation

/// `/Keys.json` — account API keys. Secrets are returned only by `create`.
public final class KeysResource: Sendable {
    private let transport: Transport

    init(transport: Transport) {
        self.transport = transport
    }

    private func path(_ parts: String...) throws -> String {
        try transport.accountPath(["Keys"] + parts)
    }

    public func list(_ params: ListPageParams = .init()) async throws -> KeyList {
        try await transport.request(VoiceMLRequest(
            method: .get,
            path: try path(),
            query: params.queryItems()
        ))
    }

    public func nextPage(of page: KeyList) async throws -> KeyList? {
        guard let url = transport.resolvePageURI(page.nextPageUri) else { return nil }
        return try await transport.requestPage(url)
    }

    public func create(
        _ body: CreateKeyRequest = .init(),
        idempotencyKey: String? = nil
    ) async throws -> NewKey {
        try await transport.request(VoiceMLRequest(
            method: .post,
            path: try path(),
            form: body.formFields(),
            headers: idempotencyKey.map { ["Idempotency-Key": $0] } ?? [:]
        ))
    }

    public func fetch(sid: String) async throws -> Key {
        try await transport.request(VoiceMLRequest(
            method: .get,
            path: try path(sid)
        ))
    }

    public func update(
        sid: String,
        _ body: UpdateKeyRequest = .init(),
        idempotencyKey: String? = nil
    ) async throws -> Key {
        try await transport.request(VoiceMLRequest(
            method: .post,
            path: try path(sid),
            form: body.formFields(),
            headers: idempotencyKey.map { ["Idempotency-Key": $0] } ?? [:]
        ))
    }

    public func delete(sid: String) async throws {
        try await transport.requestVoid(VoiceMLRequest(
            method: .delete,
            path: try path(sid)
        ))
    }
}
