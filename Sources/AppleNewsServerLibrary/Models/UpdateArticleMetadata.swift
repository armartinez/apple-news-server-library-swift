//
//  UpdateArticleMetadata.swift
//  AppleNewsServerLibrary
//
//  Created by Axel Martinez on 5/11/25.
//

import Foundation

///See the metadata fields for the Update an Article request.
///
///[Update Article Metadata Fields](https://developer.apple.com/documentation/applenewsapi/update-article-metadata-fields)
public struct UpdateArticleMetadata: Decodable, Encodable, Hashable, Sendable {

    public init(
        revision: String,
        isPreview: Bool? = nil,
        isSponsored: Bool? = nil,
        isHidden: Bool? = nil,
        isCandidateToBeFeatured: Bool? = nil,
        maturityRating: Article.MaturityRating? = nil,
        accessLevel: Article.AccessLevel? = nil,
        links: ArticleLinksRequest? = nil,
        accessoryText: String? = nil,
        targetTerritoryCountryCodes: [String]? = nil
    ) {
        self.init(
            revision: revision,
            isPreview: isPreview,
            isSponsored: isSponsored,
            isHidden: isHidden,
            isCandidateToBeFeatured: isCandidateToBeFeatured,
            rawMaturityRating: maturityRating?.rawValue,
            rawAccessLevel: accessLevel?.rawValue,
            links: links,
            accessoryText: accessoryText,
            targetTerritoryCountryCodes: targetTerritoryCountryCodes
        )
    }

    @_disfavoredOverload
    public init(
        revision: String,
        isPreview: Bool? = nil,
        isSponsored: Bool? = nil,
        isHidden: Bool? = nil,
        isCandidateToBeFeatured: Bool? = nil,
        rawMaturityRating: String? = nil,
        rawAccessLevel: String? = nil,
        links: ArticleLinksRequest? = nil,
        accessoryText: String? = nil,
        targetTerritoryCountryCodes: [String]? = nil
    ) {
        self.revision = revision
        self.isPreview = isPreview
        self.isSponsored = isSponsored
        self.isHidden = isHidden
        self.isCandidateToBeFeatured = isCandidateToBeFeatured
        self.rawMaturityRating = rawMaturityRating
        self.rawAccessLevel = rawAccessLevel
        self.links = links
        self.accessoryText = accessoryText
        self.targetTerritoryCountryCodes = targetTerritoryCountryCodes
    }

    ///The current revision token for the article.
    ///
    ///The value of this field must match the latest revision from an earlier Create, Read, or Update Article call. This field prevents multiple users from updating an article simultaneously, which results in data loss.
    public var revision: String

    ///A Boolean that indicates whether this article should be public (live) or should be a preview that’s only visible to members of your channel.
    ///
    ///Set `isPreview` to `false` to publish the article immediately and make it visible to all News users. If your channel hasn’t yet been approved to publish articles in Apple News Format, setting `isPreview` to `false` results in an `ONLY_PREVIEW_ALLOWED` error.
    public var isPreview: Bool?

    ///A Boolean that indicates whether this article consists of sponsored content for promotional purposes.
    ///
    ///You must mark sponsored content as such; channels that don’t follow this policy may be suspended. When using `isSponsored`, if you don’t want the sponsored article to appear in your channel’s feed, set sections to `[]` (an empty array).
    public var isSponsored: Bool?

    ///A Boolean that indicates whether the article should be temporarily hidden from display in the News feed.
    ///
    ///Note that a hidden article is accessible if you have a direct link to the article.
    public var isHidden: Bool?

    ///A Boolean that indicates whether this article should be considered for featuring in Apple News.
    public var isCandidateToBeFeatured: Bool?

    ///A string that indicates the viewing audience for the content.
    ///
    ///`MATURE` indicates explicit content that’s only appropriate for a specific audience. By default, the article inherits the value you set for your channel in News Publisher.
    public var maturityRating: Article.MaturityRating? {
        get {
            rawMaturityRating.flatMap { Article.MaturityRating(rawValue: $0) }
        }
        set {
            self.rawMaturityRating = newValue.map { $0.rawValue }
        }
    }

    ///See ``maturityRating``
    public var rawMaturityRating: String?

    ///The access level of the article.
    public var accessLevel: Article.AccessLevel? {
        get {
            rawAccessLevel.flatMap { Article.AccessLevel(rawValue: $0) }
        }
        set {
            self.rawAccessLevel = newValue.map { $0.rawValue }
        }
    }

    ///See ``accessLevel``
    public var rawAccessLevel: String?

    ///The section links for the article.
    ///
    ///[ArticleLinksRequest](https://developer.apple.com/documentation/applenewsapi/articlelinksrequest)
    public var links: ArticleLinksRequest?

    ///The text to include below the article excerpt in the channel view, such as a `byline` or `category` label.
    public var accessoryText: String?

    ///The target country codes required for publishing the updated article, in ISO 3166-1 alpha-2 format, such as `GB` and `AU`.
    ///
    ///If you don’t specify them, the updated article is visible in the countries you specified when you created it, or in all of your channel’s territories.
    public var targetTerritoryCountryCodes: [String]?

    public enum CodingKeys: CodingKey {
        case revision
        case isPreview
        case isSponsored
        case isHidden
        case isCandidateToBeFeatured
        case maturityRating
        case accessLevel
        case links
        case accessoryText
        case targetTerritoryCountryCodes
    }

    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.revision = try container.decode(String.self, forKey: .revision)
        self.isPreview = try container.decodeIfPresent(Bool.self, forKey: .isPreview)
        self.isSponsored = try container.decodeIfPresent(Bool.self, forKey: .isSponsored)
        self.isHidden = try container.decodeIfPresent(Bool.self, forKey: .isHidden)
        self.isCandidateToBeFeatured = try container.decodeIfPresent(Bool.self, forKey: .isCandidateToBeFeatured)
        self.rawMaturityRating = try container.decodeIfPresent(String.self, forKey: .maturityRating)
        self.rawAccessLevel = try container.decodeIfPresent(String.self, forKey: .accessLevel)
        self.links = try container.decodeIfPresent(ArticleLinksRequest.self, forKey: .links)
        self.accessoryText = try container.decodeIfPresent(String.self, forKey: .accessoryText)
        self.targetTerritoryCountryCodes = try container.decodeIfPresent([String].self, forKey: .targetTerritoryCountryCodes)
    }

    public func encode(to encoder: any Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(self.revision, forKey: .revision)
        try container.encodeIfPresent(self.isPreview, forKey: .isPreview)
        try container.encodeIfPresent(self.isSponsored, forKey: .isSponsored)
        try container.encodeIfPresent(self.isHidden, forKey: .isHidden)
        try container.encodeIfPresent(self.isCandidateToBeFeatured, forKey: .isCandidateToBeFeatured)
        try container.encodeIfPresent(self.rawMaturityRating, forKey: .maturityRating)
        try container.encodeIfPresent(self.rawAccessLevel, forKey: .accessLevel)
        try container.encodeIfPresent(self.links, forKey: .links)
        try container.encodeIfPresent(self.accessoryText, forKey: .accessoryText)
        try container.encodeIfPresent(self.targetTerritoryCountryCodes, forKey: .targetTerritoryCountryCodes)
    }
}
