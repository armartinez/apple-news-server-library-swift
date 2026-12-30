//
//  ArticleLinksRequest.swift
//  AppleNewsServerLibrary
//
//  Created by Axel Martinez on 8/11/25.
//

import Foundation

///See the required field for the Create an Article request.
///
///[ArticleLinksRequest](https://developer.apple.com/documentation/applenewsapi/articlelinksrequest)
public struct ArticleLinksRequest: Decodable, Encodable, Hashable, Sendable {

    public init(sections: [String]) {
        self.sections = sections
    }

    ///The URL of the sections, if any, in which this article appears.
    public var sections: [String]

    public enum CodingKeys: CodingKey {
        case sections
    }

    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.sections = try container.decode([String].self, forKey: .sections)
    }

    public func encode(to encoder: any Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(self.sections, forKey: .sections)
    }
}
