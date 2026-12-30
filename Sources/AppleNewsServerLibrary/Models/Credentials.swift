//
//  Credentials.swift
//  AppleNewsServerLibrary
//
//  Created by Axel Martinez on 5/11/25.
//

import Foundation

///The credentials for authenticating with the Apple News API.
///
///[About the Apple News Security Model](https://developer.apple.com/documentation/applenews/about-the-apple-news-security-model)
public struct Credentials: Decodable, Encodable, Hashable, Sendable {

    public init(apiKeyId: String, apiSecret: String) {
        self.apiKeyId = apiKeyId
        self.apiSecret = apiSecret
    }

    ///The identifier of your API key from News Publisher.
    public var apiKeyId: String

    ///The secret of your API key from News Publisher.
    public var apiSecret: String

    public enum CodingKeys: CodingKey {
        case apiKeyId
        case apiSecret
    }

    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.apiKeyId = try container.decode(String.self, forKey: .apiKeyId)
        self.apiSecret = try container.decode(String.self, forKey: .apiSecret)
    }

    public func encode(to encoder: any Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(self.apiKeyId, forKey: .apiKeyId)
        try container.encode(self.apiSecret, forKey: .apiSecret)
    }
}
