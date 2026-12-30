//
//  ArticleResponse.swift
//  AppleNewsServerLibrary
//
//  Created by Axel Martinez on 5/11/25.
//

import Foundation

///See which objects make up the Create an Article, Read an Article, and Update an Article responses.
///
///[ArticleResponse](https://developer.apple.com/documentation/applenewsapi/articleresponse)
public struct ArticleResponse: Decodable, Encodable, Hashable, Sendable {

    public init(article: Article, meta: Meta? = nil, metadata: CreateArticleMetadata? = nil) {
        self.article = article
        self.meta = meta
        self.metadata = metadata
    }

    ///The article.
    ///
    ///[Article](https://developer.apple.com/documentation/applenewsapi/article)
    public var article: Article

    ///The throttling information for the request.
    ///
    ///[Meta](https://developer.apple.com/documentation/applenewsapi/meta)
    public var meta: Meta?

    ///The metadata of the article.
    ///
    ///[Create Article Metadata Fields](https://developer.apple.com/documentation/applenewsapi/create-article-metadata-fields)
    public var metadata: CreateArticleMetadata?

    public enum CodingKeys: CodingKey {
        case data
    }

    // The keys inside `data` that aren't fields of the article.
    private enum DataKeys: CodingKey {
        case meta
    }

    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let dataDecoder = try container.superDecoder(forKey: .data)
        self.article = try Article(from: dataDecoder)
        self.meta = try dataDecoder.container(keyedBy: DataKeys.self).decodeIfPresent(Meta.self, forKey: .meta)
        self.metadata = try? CreateArticleMetadata(from: dataDecoder)
    }

    public func encode(to encoder: any Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        let dataEncoder = container.superEncoder(forKey: .data)
        try self.article.encode(to: dataEncoder)
        var dataContainer = dataEncoder.container(keyedBy: DataKeys.self)
        try dataContainer.encodeIfPresent(self.meta, forKey: .meta)
        // `metadata` is read from the article's own fields, which the article already encodes.
        // Encoding it again would overwrite the article's `links` with the request form of the links.
    }
}
