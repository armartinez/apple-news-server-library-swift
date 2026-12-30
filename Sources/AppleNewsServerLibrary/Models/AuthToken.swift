//
//  AuthToken.swift
//  AppleNewsServerLibrary
//
//  Created by Axel Martinez on 5/11/25.
//

import Foundation

///An authentication token for the Apple News API.
public struct AuthToken: Decodable, Encodable, Hashable, Sendable {

    public init(accessToken: String, tokenType: String = "Bearer", expiresIn: Int, scope: String? = nil) {
        self.accessToken = accessToken
        self.tokenType = tokenType
        self.expiresIn = expiresIn
        self.scope = scope
    }

    ///The access token.
    public var accessToken: String

    ///The type of the token.
    public var tokenType: String

    ///The number of seconds until the token expires.
    public var expiresIn: Int

    ///The scope of the token.
    public var scope: String?

    public enum CodingKeys: String, CodingKey {
        case accessToken = "access_token"
        case tokenType = "token_type"
        case expiresIn = "expires_in"
        case scope
    }

    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.accessToken = try container.decode(String.self, forKey: .accessToken)
        self.tokenType = try container.decode(String.self, forKey: .tokenType)
        self.expiresIn = try container.decode(Int.self, forKey: .expiresIn)
        self.scope = try container.decodeIfPresent(String.self, forKey: .scope)
    }

    public func encode(to encoder: any Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(self.accessToken, forKey: .accessToken)
        try container.encode(self.tokenType, forKey: .tokenType)
        try container.encode(self.expiresIn, forKey: .expiresIn)
        try container.encodeIfPresent(self.scope, forKey: .scope)
    }
}
