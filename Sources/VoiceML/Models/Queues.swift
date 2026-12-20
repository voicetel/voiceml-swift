import Foundation

public struct Queue: Codable, Sendable {
    public var sid: String?
    public var accountSid: String?
    public var friendlyName: String?
    public var currentSize: Int?
    /// The maximum number of calls that can be in the queue. The default is 1000 and
    /// the maximum is 5000.
    public var maxSize: Int?
    public var averageWaitTime: Int?
    public var dateCreated: String?
    public var dateUpdated: String?
    public var uri: String?
}

public struct QueueList: Codable, Sendable {
    public var queues: [Queue]
    public var page: Int?
    public var pageSize: Int?
    public var start: Int?
    public var end: Int?
    public var firstPageUri: String?
    public var nextPageUri: String?
    public var previousPageUri: String?
    public var uri: String?
}

public struct QueueMember: Codable, Sendable {
    public var callSid: String?
    public var queueSid: String?
    public var accountSid: String?
    public var dateEnqueued: String?
    public var waitTime: Int?
    public var position: Int?
    public var uri: String?
}

public struct QueueMemberList: Codable, Sendable {
    public var queueMembers: [QueueMember]
    public var page: Int?
    public var pageSize: Int?
    public var start: Int?
    public var end: Int?
    public var firstPageUri: String?
    public var nextPageUri: String?
    public var previousPageUri: String?
    public var uri: String?
}

public struct CreateQueueRequest: Sendable {
    public var friendlyName: String
    /// The maximum number of calls allowed in the queue (1-5000); omitted = 1000.
    public var maxSize: Int?

    public init(friendlyName: String, maxSize: Int? = nil) {
        self.friendlyName = friendlyName
        self.maxSize = maxSize
    }

    func formFields() -> [FormField] {
        [
            FormField("FriendlyName", friendlyName),
            FormField("MaxSize", maxSize),
        ]
    }
}

public struct UpdateQueueRequest: Sendable {
    public var friendlyName: String?
    /// The maximum number of calls allowed in the queue (1-5000); omitted leaves it
    /// unchanged.
    public var maxSize: Int?

    public init(friendlyName: String? = nil, maxSize: Int? = nil) {
        self.friendlyName = friendlyName
        self.maxSize = maxSize
    }

    func formFields() -> [FormField] {
        [
            FormField("FriendlyName", friendlyName),
            FormField("MaxSize", maxSize),
        ]
    }
}

/// Body for the dequeue endpoints — `Url` is required.
public struct DequeueRequest: Sendable {
    public var url: String
    public var method: HttpMethod?

    public init(url: String, method: HttpMethod? = nil) {
        self.url = url
        self.method = method
    }

    func formFields() -> [FormField] {
        [
            FormField("Url", url),
            FormField("Method", method?.rawValue),
        ]
    }
}
