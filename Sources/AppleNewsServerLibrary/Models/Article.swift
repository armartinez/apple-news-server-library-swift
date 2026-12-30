//
//  Article.swift
//  AppleNewsServerLibrary
//
//  Created by Axel Martinez on 5/11/25.
//

import Foundation

///See the fields the article endpoints returned.
///
///[Article](https://developer.apple.com/documentation/applenewsapi/article)
public struct Article: Decodable, Encodable, Hashable, Sendable {

    public init(
        id: String,
        title: String,
        createdAt: Date,
        modifiedAt: Date,
        shareURL: String,
        revision: String,
        document: Data? = nil,
        state: State,
        accessLevel: AccessLevel? = nil,
        maturityRating: MaturityRating? = nil,
        links: ArticleLinksResponse,
        isSponsored: Bool,
        isPreview: Bool,
        isHidden: Bool? = nil,
        isCandidateToBeFeatured: Bool,
        isPaid: Bool? = nil,
        accessoryText: String? = nil,
        warnings: [Warning]? = nil
    ) {
        self.init(
            id: id,
            title: title,
            createdAt: createdAt,
            modifiedAt: modifiedAt,
            shareURL: shareURL,
            revision: revision,
            document: document,
            rawState: state.rawValue,
            rawAccessLevel: accessLevel?.rawValue,
            rawMaturityRating: maturityRating?.rawValue,
            links: links,
            isSponsored: isSponsored,
            isPreview: isPreview,
            isHidden: isHidden,
            isCandidateToBeFeatured: isCandidateToBeFeatured,
            isPaid: isPaid,
            accessoryText: accessoryText,
            warnings: warnings
        )
    }

    @_disfavoredOverload
    public init(
        id: String,
        title: String,
        createdAt: Date,
        modifiedAt: Date,
        shareURL: String,
        revision: String,
        document: Data? = nil,
        rawState: String,
        rawAccessLevel: String? = nil,
        rawMaturityRating: String? = nil,
        links: ArticleLinksResponse,
        isSponsored: Bool,
        isPreview: Bool,
        isHidden: Bool? = nil,
        isCandidateToBeFeatured: Bool,
        isPaid: Bool? = nil,
        accessoryText: String? = nil,
        warnings: [Warning]? = nil
    ) {
        self.id = id
        self.title = title
        self.createdAt = createdAt
        self.modifiedAt = modifiedAt
        self.shareURL = shareURL
        self.revision = revision
        self.document = document
        self.rawState = rawState
        self.rawAccessLevel = rawAccessLevel
        self.rawMaturityRating = rawMaturityRating
        self.links = links
        self.isSponsored = isSponsored
        self.isPreview = isPreview
        self.isHidden = isHidden
        self.isCandidateToBeFeatured = isCandidateToBeFeatured
        self.isPaid = isPaid
        self.accessoryText = accessoryText
        self.warnings = warnings
    }

    ///The unique identifier of the article.
    public var id: String

    ///The title of the article, as specified in the Apple News Format document.
    public var title: String

    ///The article.
    public let type: String = "article"

    ///The date and time the article was created.
    public var createdAt: Date

    ///The date and time this article was last modified.
    public var modifiedAt: Date

    ///The URL to the article within the News app.
    public var shareURL: String

    ///The current revision token for the article.
    ///
    ///You must send the latest revision when you update the article. This field prevents multiple users from updating an article simultaneously, which results in data loss.
    public var revision: String

    ///The content of the article, as an Apple News Format document.
    public var document: Data?

    ///The current state of the article.
    public var state: State? {
        get {
            State(rawValue: rawState)
        }
        set {
            if let newValue {
                self.rawState = newValue.rawValue
            }
        }
    }

    ///See ``state``
    public var rawState: String

    ///The access level of the article.
    public var accessLevel: AccessLevel? {
        get {
            rawAccessLevel.flatMap { AccessLevel(rawValue: $0) }
        }
        set {
            self.rawAccessLevel = newValue.map { $0.rawValue }
        }
    }

    ///See ``accessLevel``
    public var rawAccessLevel: String?

    ///A string value that indicates the viewing audience for the content.
    ///
    ///A `MATURE` rating indicates explicit content that’s only appropriate for a specific audience.
    public var maturityRating: MaturityRating? {
        get {
            rawMaturityRating.flatMap { MaturityRating(rawValue: $0) }
        }
        set {
            self.rawMaturityRating = newValue.map { $0.rawValue }
        }
    }

    ///See ``maturityRating``
    public var rawMaturityRating: String?

    ///The URLs of the article, and of the channel and sections in which it appears.
    ///
    ///[ArticleLinksResponse](https://developer.apple.com/documentation/applenewsapi/articlelinksresponse)
    public var links: ArticleLinksResponse

    ///A Boolean value that indicates whether this article consists of sponsored content for promotional purposes.
    public var isSponsored: Bool

    ///A Boolean value that indicates whether this article is a preview that’s only visible to members of your channel.
    public var isPreview: Bool

    ///A Boolean value that indicates whether the article is temporarily hidden from display in feeds in Apple News.
    public var isHidden: Bool?

    ///A Boolean value that indicates whether this article should be considered for featuring in Apple News.
    public var isCandidateToBeFeatured: Bool

    ///A Boolean value that indicates whether this article is paid content.
    public var isPaid: Bool?

    ///Text that appears alongside article headlines — author name, channel name, subtitle, and so on.
    ///
    ///Maximum length: 100 characters. Default value: `metadata.authors` from the Apple News Format article.
    public var accessoryText: String?

    ///A list of warning messages indicating nonfatal problems with the article.
    ///
    ///[Warning](https://developer.apple.com/documentation/applenewsapi/warning)
    public var warnings: [Warning]?

    ///The state of an article.
    public enum State: String, Decodable, Encodable, Hashable, Sendable {
        case processing = "PROCESSING"
        case live = "LIVE"
        case processingUpdate = "PROCESSING_UPDATE"
        case takenDown = "TAKEN_DOWN"
        case failedProcessing = "FAILED_PROCESSING"
        case failedProcessingUpdate = "FAILED_PROCESSING_UPDATE"
        case duplicate = "DUPLICATE"
    }

    ///The access level of an article.
    public enum AccessLevel: String, Decodable, Encodable, Hashable, Sendable {
        case `public` = "PUBLIC"
        case protected = "PROTECTED"
    }

    ///The viewing audience for the content of an article.
    public enum MaturityRating: String, Decodable, Encodable, Hashable, Sendable {
        case general = "GENERAL"
        case mature = "MATURE"
        case kids = "KIDS"
    }

    public enum CodingKeys: String, CodingKey {
        case id
        case title
        case type
        case createdAt
        case modifiedAt
        case shareURL = "shareUrl"
        case revision
        case document
        case state
        case accessLevel
        case maturityRating
        case links
        case isSponsored
        case isPreview
        case isHidden
        case isCandidateToBeFeatured
        case isPaid
        case accessoryText
        case warnings
    }

    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.id = try container.decode(String.self, forKey: .id)
        self.title = try container.decode(String.self, forKey: .title)
        self.createdAt = try container.decode(Date.self, forKey: .createdAt)
        self.modifiedAt = try container.decode(Date.self, forKey: .modifiedAt)
        self.shareURL = try container.decode(String.self, forKey: .shareURL)
        self.revision = try container.decode(String.self, forKey: .revision)
        // The API returns the document as a JSON object, which is kept as its serialized bytes. Sorting the keys keeps the bytes, and so equality, stable across round trips.
        if let anyDocument = try? container.decode(AnyCodable.self, forKey: .document), let dictionary = anyDocument.value as? [String: Any] {
            self.document = try JSONSerialization.data(withJSONObject: dictionary, options: [.sortedKeys])
        } else {
            self.document = nil
        }
        self.rawState = try container.decode(String.self, forKey: .state)
        self.rawAccessLevel = try container.decodeIfPresent(String.self, forKey: .accessLevel)
        self.rawMaturityRating = try container.decodeIfPresent(String.self, forKey: .maturityRating)
        self.links = try container.decode(ArticleLinksResponse.self, forKey: .links)
        self.isSponsored = try container.decode(Bool.self, forKey: .isSponsored)
        self.isPreview = try container.decode(Bool.self, forKey: .isPreview)
        self.isHidden = try container.decodeIfPresent(Bool.self, forKey: .isHidden)
        self.isCandidateToBeFeatured = try container.decode(Bool.self, forKey: .isCandidateToBeFeatured)
        self.isPaid = try container.decodeIfPresent(Bool.self, forKey: .isPaid)
        self.accessoryText = try container.decodeIfPresent(String.self, forKey: .accessoryText)
        self.warnings = try container.decodeIfPresent([Warning].self, forKey: .warnings)
    }

    public func encode(to encoder: any Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(self.id, forKey: .id)
        try container.encode(self.title, forKey: .title)
        try container.encode(self.type, forKey: .type)
        try container.encode(self.createdAt, forKey: .createdAt)
        try container.encode(self.modifiedAt, forKey: .modifiedAt)
        try container.encode(self.shareURL, forKey: .shareURL)
        try container.encode(self.revision, forKey: .revision)
        // Encode the document bytes back as a JSON object.
        if let document = self.document, let jsonObject = try? JSONSerialization.jsonObject(with: document, options: []) {
            try container.encode(AnyCodable(value: jsonObject), forKey: .document)
        }
        try container.encode(self.rawState, forKey: .state)
        try container.encodeIfPresent(self.rawAccessLevel, forKey: .accessLevel)
        try container.encodeIfPresent(self.rawMaturityRating, forKey: .maturityRating)
        try container.encode(self.links, forKey: .links)
        try container.encode(self.isSponsored, forKey: .isSponsored)
        try container.encode(self.isPreview, forKey: .isPreview)
        try container.encodeIfPresent(self.isHidden, forKey: .isHidden)
        try container.encode(self.isCandidateToBeFeatured, forKey: .isCandidateToBeFeatured)
        try container.encodeIfPresent(self.isPaid, forKey: .isPaid)
        try container.encodeIfPresent(self.accessoryText, forKey: .accessoryText)
        try container.encodeIfPresent(self.warnings, forKey: .warnings)
    }
}
