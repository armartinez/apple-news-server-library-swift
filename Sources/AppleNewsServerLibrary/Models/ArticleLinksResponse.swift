//
//  ArticleLinksResponse.swift
//  AppleNewsServerLibrary
//
//  Created by Axel Martinez on 5/11/25.
//

///See the links the article endpoints returned.
///
///[ArticleLinksResponse](https://developer.apple.com/documentation/applenewsapi/articlelinksresponse)
public struct ArticleLinksResponse: Decodable, Encodable, Hashable, Sendable {

    public init(self value: String, channel: String, sections: [String]) {
        self.`self` = value
        self.channel = channel
        self.sections = sections
    }

    ///The URL at which you can read, update, or delete the article.
    public var `self`: String

    ///The URL of the channel in which this article appears.
    public var channel: String

    ///The URL of the sections, if any, in which this article appears.
    public var sections: [String]

    public enum CodingKeys: CodingKey {
        case `self`
        case channel
        case sections
    }

    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.`self` = try container.decode(String.self, forKey: .`self`)
        self.channel = try container.decode(String.self, forKey: .channel)
        self.sections = try container.decode([String].self, forKey: .sections)
    }

    public func encode(to encoder: any Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(self.`self`, forKey: .`self`)
        try container.encode(self.channel, forKey: .channel)
        try container.encode(self.sections, forKey: .sections)
    }
}
