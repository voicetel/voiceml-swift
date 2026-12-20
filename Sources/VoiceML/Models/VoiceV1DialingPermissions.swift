import Foundation

public struct VoiceV1DialingPermissionsCountryBulkUpdate: Codable, Sendable {
    public var updateCount: Int
    public var updateRequest: String?
}

public struct VoiceV1DialingPermissionsCountry: Codable, Sendable {
    public var continent: String?
    public var countryCodes: [String]?
    public var highRiskSpecialNumbersEnabled: Bool?
    public var highRiskTollfraudNumbersEnabled: Bool?
    public var isoCode: String?
    public var links: [String: String]?
    public var lowRiskNumbersEnabled: Bool?
    public var name: String?
    public var url: String?
}

public struct VoiceV1DialingPermissionsCountryList: Codable, Sendable {
    public var content: [VoiceV1DialingPermissionsCountry]
    public var meta: V1Meta
}

public struct VoiceV1DialingPermissionsHrsPrefix: Codable, Sendable {
    public var prefix: String?
}

public struct VoiceV1DialingPermissionsHrsPrefixList: Codable, Sendable {
    public var content: [VoiceV1DialingPermissionsHrsPrefix]
    public var meta: V1Meta
}

public struct CreateVoiceV1DialingPermissionsCountryBulkUpdateRequest: Sendable {
    /// JSON array whose entries contain `iso_code` and the three risk flags.
    public var updateRequest: String

    public init(updateRequest: String) {
        self.updateRequest = updateRequest
    }

    func formFields() -> [FormField] {
        [FormField("UpdateRequest", updateRequest)]
    }
}

public struct ListVoiceV1DialingPermissionsCountriesParams: Sendable {
    public var isoCode: String?
    public var continent: String?
    public var countryCode: String?
    /// Canonical query flags are strings, not booleans.
    public var lowRiskNumbersEnabled: String?
    public var highRiskSpecialNumbersEnabled: String?
    public var highRiskTollfraudNumbersEnabled: String?
    public var pageSize: Int?
    public var page: Int?
    public var pageToken: String?

    public init(
        isoCode: String? = nil,
        continent: String? = nil,
        countryCode: String? = nil,
        lowRiskNumbersEnabled: String? = nil,
        highRiskSpecialNumbersEnabled: String? = nil,
        highRiskTollfraudNumbersEnabled: String? = nil,
        pageSize: Int? = nil,
        page: Int? = nil,
        pageToken: String? = nil
    ) {
        self.isoCode = isoCode
        self.continent = continent
        self.countryCode = countryCode
        self.lowRiskNumbersEnabled = lowRiskNumbersEnabled
        self.highRiskSpecialNumbersEnabled = highRiskSpecialNumbersEnabled
        self.highRiskTollfraudNumbersEnabled = highRiskTollfraudNumbersEnabled
        self.pageSize = pageSize
        self.page = page
        self.pageToken = pageToken
    }

    func queryItems() -> [QueryItem] {
        [
            QueryItem("IsoCode", isoCode),
            QueryItem("Continent", continent),
            QueryItem("CountryCode", countryCode),
            QueryItem("LowRiskNumbersEnabled", lowRiskNumbersEnabled),
            QueryItem("HighRiskSpecialNumbersEnabled", highRiskSpecialNumbersEnabled),
            QueryItem("HighRiskTollfraudNumbersEnabled", highRiskTollfraudNumbersEnabled),
            QueryItem("PageSize", pageSize.map(String.init)),
            QueryItem("Page", page.map(String.init)),
            QueryItem("PageToken", pageToken),
        ]
    }
}
