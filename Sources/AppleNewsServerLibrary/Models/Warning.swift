//
//  Warning.swift
//  AppleNewsServerLibrary
//
//  Created by Axel Martinez on 5/11/25.
//

///See the properties of a warning the Apple News API returned.
///
///[Warning](https://developer.apple.com/documentation/applenewsapi/warning)
public struct Warning: Decodable, Encodable, Hashable, Sendable {

    public init(message: String, keyPath: [String]? = nil, value: String? = nil) {
        self.message = message
        self.keyPath = keyPath
        self.value = value
    }

    ///A user-friendly, detailed explanation of the nonfatal warning.
    public var message: String

    ///An array of field names that uniquely identifies a field in the JSON input of the request.
    public var keyPath: [String]?

    ///If applicable, the value supplied in the request for the field that `keyPath` specifies.
    public var value: String?

    public enum CodingKeys: CodingKey {
        case message
        case keyPath
        case value
    }

    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.message = try container.decode(String.self, forKey: .message)
        self.keyPath = try container.decodeIfPresent([String].self, forKey: .keyPath)
        self.value = try container.decodeIfPresent(String.self, forKey: .value)
    }

    public func encode(to encoder: any Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(self.message, forKey: .message)
        try container.encodeIfPresent(self.keyPath, forKey: .keyPath)
        try container.encodeIfPresent(self.value, forKey: .value)
    }
}
