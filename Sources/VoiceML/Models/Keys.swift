import Foundation

/// An API key without its secret. All four properties are required by the
/// canonical schema but nullable on the wire.
public struct Key: Codable, Sendable {
    public var sid: String?
    public var friendlyName: String?
    public var dateCreated: String?
    public var dateUpdated: String?
}

/// The create-key response, which additionally carries the secret exactly once.
/// The secret is redacted from reflection and debug output.
public struct NewKey: Codable, Sendable, CustomReflectable, CustomDebugStringConvertible {
    public var sid: String?
    public var friendlyName: String?
    public var dateCreated: String?
    public var dateUpdated: String?
    public var secret: String?

    public var customMirror: Mirror {
        Mirror(
            self,
            children: [
                "sid": sid as Any,
                "friendlyName": friendlyName as Any,
                "dateCreated": dateCreated as Any,
                "dateUpdated": dateUpdated as Any,
                "secret": "<redacted>",
            ],
            displayStyle: .struct
        )
    }

    public var debugDescription: String {
        "NewKey(sid: \(sid ?? "nil"), secret: <redacted>)"
    }
}

public struct KeyList: Codable, Sendable {
    public var keys: [Key]
    public var page: Int
    public var pageSize: Int
    public var start: Int?
    public var end: Int?
    public var firstPageUri: String?
    public var nextPageUri: String?
    public var previousPageUri: String?
    public var uri: String?
}

public struct CreateKeyRequest: Sendable {
    public var friendlyName: String?

    public init(friendlyName: String? = nil) {
        self.friendlyName = friendlyName
    }

    func formFields() -> [FormField] {
        [FormField("FriendlyName", friendlyName)]
    }
}

public struct UpdateKeyRequest: Sendable {
    public var friendlyName: String?

    public init(friendlyName: String? = nil) {
        self.friendlyName = friendlyName
    }

    func formFields() -> [FormField] {
        [FormField("FriendlyName", friendlyName)]
    }
}
