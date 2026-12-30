//
//  ErrorDetail.swift
//  AppleNewsServerLibrary
//
//  Created by Axel Martinez on 5/11/25.
//

import Foundation

///See the properties of an error the Apple News API returned.
///
///[Error](https://developer.apple.com/documentation/applenewsapi/error)
public struct ErrorDetail: Decodable, Encodable, Hashable, Sendable {

    public init(code: APIError, status: Int, keyPath: [String]? = nil, value: String? = nil, message: String? = nil) {
        self.init(rawCode: code.rawValue, status: status, keyPath: keyPath, value: value, message: message)
    }

    @_disfavoredOverload
    public init(rawCode: String, status: Int, keyPath: [String]? = nil, value: String? = nil, message: String? = nil) {
        self.rawCode = rawCode
        self.status = status
        self.keyPath = keyPath
        self.value = value
        self.message = message
    }

    ///An error code that, in combination with the key path, uniquely identifies the error for the specified endpoint.
    ///
    ///[Code](https://developer.apple.com/documentation/applenewsapi/code)
    public var code: APIError? {
        get {
            APIError(rawValue: rawCode)
        }
        set {
            if let newValue {
                self.rawCode = newValue.rawValue
            }
        }
    }

    ///See ``code``
    public var rawCode: String

    ///A code the server issues in response to a request.
    ///
    ///[Status](https://developer.apple.com/documentation/applenewsapi/status)
    public var status: Int

    ///An array of field names that uniquely identifies a field in the JSON input of the request.
    public var keyPath: [String]?

    ///If applicable, the value supplied in the request for the field that `keyPath` specifies.
    public var value: String?

    ///A user-friendly, detailed explanation of the error code.
    public var message: String?

    public enum CodingKeys: CodingKey {
        case code
        case status
        case keyPath
        case value
        case message
    }

    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.rawCode = try container.decode(String.self, forKey: .code)
        self.status = try container.decode(Int.self, forKey: .status)
        self.keyPath = try container.decodeIfPresent([String].self, forKey: .keyPath)
        self.value = try container.decodeIfPresent(String.self, forKey: .value)
        self.message = try container.decodeIfPresent(String.self, forKey: .message)
    }

    public func encode(to encoder: any Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(self.rawCode, forKey: .code)
        try container.encode(self.status, forKey: .status)
        try container.encodeIfPresent(self.keyPath, forKey: .keyPath)
        try container.encodeIfPresent(self.value, forKey: .value)
        try container.encodeIfPresent(self.message, forKey: .message)
    }
}
