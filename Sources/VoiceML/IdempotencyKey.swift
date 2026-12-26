import Foundation

/// Task-local `Idempotency-Key` carried by every POST sent inside
/// ``VoiceMLClient/withIdempotencyKey(_:operation:)``.
enum IdempotencyContext {
    @TaskLocal static var key: String?
}

extension VoiceMLClient {
    /// Run `operation` with an `Idempotency-Key` request header on every POST it
    /// sends through any VoiceML client.
    ///
    /// After a completed request returns a 2xx, 3xx or 4xx response, a later request
    /// with the same key and identical body bytes can replay that response for up to
    /// 24 hours; reusing a key with a different body answers 409 (error code 20040).
    /// Keys are scoped to the account, not the URL, so use a distinct key for each
    /// logical operation. The header alone does not make retries exactly-once.
    ///
    /// GET and DELETE requests never carry the header; the SIP Domain recording-settings
    /// and message-waiting updates do not declare it and never receive the automatic header;
    /// a header a method sets explicitly (such as `idempotencyKeyHeader:` on user-defined
    /// messages) wins.
    ///
    /// ```swift
    /// let call = try await VoiceMLClient.withIdempotencyKey("order-1234-call") {
    ///     try await client.calls.create(.init(to: to, from: from, url: twimlURL))
    /// }
    /// ```
    ///
    /// - Throws: ``ConfigurationError`` when `key` is empty, before `operation` runs.
    public static func withIdempotencyKey<T>(
        _ key: String,
        operation: () async throws -> T
    ) async throws -> T {
        guard !key.isEmpty else {
            throw ConfigurationError("Idempotency-Key must not be empty")
        }
        return try await IdempotencyContext.$key.withValue(key) {
            try await operation()
        }
    }
}
