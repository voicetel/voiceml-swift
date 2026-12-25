import Foundation

/// Status callback block inside a Voice v2 Recording Configuration.
public struct VoiceV2RecordingStatusCallback: Codable, Sendable {
    public var events: [String]?
    public var method: String?
    public var url: String?

    public init(events: [String]? = nil, method: String? = nil, url: String? = nil) {
        self.events = events
        self.method = method
        self.url = url
    }
}

/// Composition policy (channels, track, trim) of a Recording Configuration.
public struct VoiceV2RecordingCompositionPolicy: Codable, Sendable {
    public var channels: String?
    public var track: String?
    public var trim: String?

    public init(channels: String? = nil, track: String? = nil, trim: String? = nil) {
        self.channels = channels
        self.track = track
        self.trim = trim
    }
}

/// One `features` entry of a Voice v2 Recording Configuration.
public struct VoiceV2RecordingFeature: Codable, Sendable {
    public var description: String?
    public var featureId: String?
    public var type: String?

    public init(description: String? = nil, featureId: String? = nil, type: String? = nil) {
        self.description = description
        self.featureId = featureId
        self.type = type
    }
}

/// One `mediaTransformations` entry of a Voice v2 Recording Configuration.
public struct VoiceV2RecordingMediaTransformation: Codable, Sendable {
    public var description: String?
    public var mediaTransformationId: String?
    public var type: String?

    public init(description: String? = nil, mediaTransformationId: String? = nil, type: String? = nil) {
        self.description = description
        self.mediaTransformationId = mediaTransformationId
        self.type = type
    }
}

/// Configuration object inside a Voice v2 Recording Configuration.
/// Wire keys inside this object are camelCase (`configurationType`, `featureId`, …),
/// matching the property names under both the default JSON encoder and
/// Transport's `.convertFromSnakeCase` decoder (neither rewrites unseparated words).
public struct VoiceV2RecordingConfigurationObject: Codable, Sendable {
    public var callRecordingStatusCallback: VoiceV2RecordingStatusCallback?
    public var compositionPolicy: VoiceV2RecordingCompositionPolicy?
    public var conferenceRecordingStatusCallback: VoiceV2RecordingStatusCallback?
    public var configurationType: String?
    public var features: [VoiceV2RecordingFeature]?
    public var mediaTransformations: [VoiceV2RecordingMediaTransformation]?

    public init(
        callRecordingStatusCallback: VoiceV2RecordingStatusCallback? = nil,
        compositionPolicy: VoiceV2RecordingCompositionPolicy? = nil,
        conferenceRecordingStatusCallback: VoiceV2RecordingStatusCallback? = nil,
        configurationType: String? = nil,
        features: [VoiceV2RecordingFeature]? = nil,
        mediaTransformations: [VoiceV2RecordingMediaTransformation]? = nil
    ) {
        self.callRecordingStatusCallback = callRecordingStatusCallback
        self.compositionPolicy = compositionPolicy
        self.conferenceRecordingStatusCallback = conferenceRecordingStatusCallback
        self.configurationType = configurationType
        self.features = features
        self.mediaTransformations = mediaTransformations
    }
}

/// JSON body for creating or full-replacing a Voice v2 Recording Configuration.
/// Outer keys are `configuration`, `description`, and `unique_name` (snake_case);
/// `configuration` is required while nil `description`/`uniqueName` are omitted.
public struct VoiceV2RecordingConfigurationRequest: Encodable, Sendable {
    public var configuration: VoiceV2RecordingConfigurationObject
    public var description: String?
    public var uniqueName: String?

    public init(
        configuration: VoiceV2RecordingConfigurationObject,
        description: String? = nil,
        uniqueName: String? = nil
    ) {
        self.configuration = configuration
        self.description = description
        self.uniqueName = uniqueName
    }

    private enum CodingKeys: String, CodingKey {
        case configuration
        case description
        case uniqueName = "unique_name"
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(configuration, forKey: .configuration)
        try container.encodeIfPresent(description, forKey: .description)
        try container.encodeIfPresent(uniqueName, forKey: .uniqueName)
    }

    func jsonBody() throws -> Data {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        return try encoder.encode(self)
    }
}

/// Meta block of a Voice v2 Recording Configurations list page.
public struct VoiceV2RecordingListMeta: Decodable, Sendable {
    public var directToken: Bool?
    public var listKey: String?
    public var nextToken: String?
    public var pageSize: Int?
    public var previousToken: String?

    public init(
        directToken: Bool? = nil,
        listKey: String? = nil,
        nextToken: String? = nil,
        pageSize: Int? = nil,
        previousToken: String? = nil
    ) {
        self.directToken = directToken
        self.listKey = listKey
        self.nextToken = nextToken
        self.pageSize = pageSize
        self.previousToken = previousToken
    }
}

/// A Voice v2 Recording Configuration resource.
public struct VoiceV2RecordingConfiguration: Decodable, Sendable {
    public var accountSid: String?
    public var configuration: VoiceV2RecordingConfigurationObject?
    public var dateCreated: String?
    public var dateUpdated: String?
    public var description: String?
    public var id: String?
    public var uniqueName: String?

    public init(
        accountSid: String? = nil,
        configuration: VoiceV2RecordingConfigurationObject? = nil,
        dateCreated: String? = nil,
        dateUpdated: String? = nil,
        description: String? = nil,
        id: String? = nil,
        uniqueName: String? = nil
    ) {
        self.accountSid = accountSid
        self.configuration = configuration
        self.dateCreated = dateCreated
        self.dateUpdated = dateUpdated
        self.description = description
        self.id = id
        self.uniqueName = uniqueName
    }
}

/// One `{content, meta}` page of Voice v2 Recording Configurations.
public struct VoiceV2RecordingConfigurationList: Decodable, Sendable {
    public var content: [VoiceV2RecordingConfiguration]
    public var meta: VoiceV2RecordingListMeta?

    public init(content: [VoiceV2RecordingConfiguration] = [], meta: VoiceV2RecordingListMeta? = nil) {
        self.content = content
        self.meta = meta
    }
}
