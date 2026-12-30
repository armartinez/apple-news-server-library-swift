//
//  ErrorResponse.swift
//  AppleNewsServerLibrary
//
//  Created by Axel Martinez on 5/11/25.
//

import Foundation

///The errors the Apple News API returned for a request.
///
///[About Apple News API Error Messages](https://developer.apple.com/documentation/applenews/about-apple-news-api-error-messages)
public struct ErrorResponse: Decodable, Encodable, Hashable, Sendable, Swift.Error {

    public init(errors: [ErrorDetail]) {
        self.errors = errors
    }

    ///The errors of the request.
    ///
    ///[Error](https://developer.apple.com/documentation/applenewsapi/error)
    public var errors: [ErrorDetail]

    public enum CodingKeys: CodingKey {
        case errors
    }

    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.errors = try container.decode([ErrorDetail].self, forKey: .errors)
    }

    public func encode(to encoder: any Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(self.errors, forKey: .errors)
    }
}
