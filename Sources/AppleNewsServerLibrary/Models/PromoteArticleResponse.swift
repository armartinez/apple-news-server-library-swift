//
//  PromoteArticleResponse.swift
//  AppleNewsServerLibrary
//
//  Created by Axel Martinez on 30/12/26.
//

///See the field the Promote an Article response returned.
///
///[PromoteArticleResponse](https://developer.apple.com/documentation/applenewsapi/promotearticleresponse)
public struct PromoteArticleResponse: Decodable, Encodable, Hashable, Sendable {

    public init(promotedArticles: [String]? = nil) {
        self.promotedArticles = promotedArticles
    }

    ///The list of URLs for the promoted articles.
    public var promotedArticles: [String]?

    public enum CodingKeys: CodingKey {
        case data
    }

    private enum DataKeys: CodingKey {
        case promotedArticles
    }

    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let data = try container.nestedContainer(keyedBy: DataKeys.self, forKey: .data)
        self.promotedArticles = try data.decodeIfPresent([String].self, forKey: .promotedArticles)
    }

    public func encode(to encoder: any Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        var data = container.nestedContainer(keyedBy: DataKeys.self, forKey: .data)
        try data.encodeIfPresent(self.promotedArticles, forKey: .promotedArticles)
    }
}
