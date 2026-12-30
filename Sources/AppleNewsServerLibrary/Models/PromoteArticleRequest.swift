//
//  PromoteArticleRequest.swift
//  AppleNewsServerLibrary
//
//  Created by Axel Martinez on 30/12/26.
//

///See the required field for the Promote an Article request.
///
///[PromoteArticleRequest](https://developer.apple.com/documentation/applenewsapi/promotearticlerequest)
public struct PromoteArticleRequest: Decodable, Encodable, Hashable, Sendable {

    public init(articleIds: [String]) {
        self.articleIds = articleIds
    }

    ///The list of article UUIDs you want to promote for the specified section.
    public var articleIds: [String]

    // The endpoint reads the identifiers from `promotedArticles`, as in the documentation's example request.
    public enum CodingKeys: String, CodingKey {
        case articleIds = "promotedArticles"
    }

    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.articleIds = try container.decode([String].self, forKey: .articleIds)
    }

    public func encode(to encoder: any Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(self.articleIds, forKey: .articleIds)
    }
}
