import Foundation

/// The accepted user-defined message resource returned on an SDK leg.
public struct UserDefinedMessage: Codable, Sendable {
    public var sid: String?
    public var accountSid: String?
    public var callSid: String?
    public var dateCreated: String?
}

/// A call-scoped subscription to user-defined message events. The canonical
/// schema requires all five properties but permits null for each one.
public struct UserDefinedMessageSubscription: Codable, Sendable {
    public var sid: String?
    public var accountSid: String?
    public var callSid: String?
    public var dateCreated: String?
    public var uri: String?
}

public struct CreateUserDefinedMessageSubscriptionRequest: Sendable {
    public var callback: String
    public var idempotencyKey: String?
    public var method: HttpMethod?

    public init(callback: String, idempotencyKey: String? = nil, method: HttpMethod? = nil) {
        self.callback = callback
        self.idempotencyKey = idempotencyKey
        self.method = method
    }

    func formFields() -> [FormField] {
        [
            FormField("Callback", callback),
            FormField("IdempotencyKey", idempotencyKey),
            FormField("Method", method?.rawValue),
        ]
    }
}
