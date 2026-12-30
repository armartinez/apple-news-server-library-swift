//
//  SearchResponse.swift
//  AppleNewsServerLibrary
//
//  Created by Axel Martinez on 5/11/25.
//

import Foundation

///See the fields the search article endpoints returned.
///
///[SearchResponse](https://developer.apple.com/documentation/applenewsapi/searchresponse)
public struct SearchResponse: Decodable, Encodable, Hashable, Sendable {

    public init(data: [Article], links: SearchResponseLinks? = nil, meta: SearchMeta? = nil) {
        self.articles = data
        self.links = links
        self.meta = meta
    }

    ///A list of article objects.
    ///
    ///[Article](https://developer.apple.com/documentation/applenewsapi/article)
    public var articles: [Article]

    ///The URLs of this page of results and of the next page.
    public var links: SearchResponseLinks?

    ///The information you use to get the next page of results.
    public var meta: SearchMeta?

    public enum CodingKeys: CodingKey {
        case data
        case links
        case meta
    }

    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.articles = try container.decode([Article].self, forKey: .data)
        self.links = try container.decodeIfPresent(SearchResponseLinks.self, forKey: .links)
        self.meta = try container.decodeIfPresent(SearchMeta.self, forKey: .meta)
    }

    public func encode(to encoder: any Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(self.articles, forKey: .data)
        try container.encodeIfPresent(self.links, forKey: .links)
        try container.encodeIfPresent(self.meta, forKey: .meta)
    }
}
