//
//  Channel.swift
//  AppleNewsServerLibrary
//
//  Created by Axel Martinez on 3/11/25.
//

import Foundation

///See the fields the read channel endpoint returned.
///
///[Channel](https://developer.apple.com/documentation/applenewsapi/channel)
public struct Channel: Decodable, Encodable, Hashable, Sendable {

    public init(id: UUID, createdAt: Date, modifiedAt: Date, name: String, website: String? = nil, fonts: [String]? = nil, shareUrl: String? = nil, links: ChannelLinks) {
        self.id = id
        self.createdAt = createdAt
        self.modifiedAt = modifiedAt
        self.name = name
        self.website = website
        self.fonts = fonts
        self.shareUrl = shareUrl
        self.links = links
    }

    ///The unique identifier of the channel.
    public var id: UUID

    ///The channel.
    public let type: String = "channel"

    ///The date and time the channel was created.
    public var createdAt: Date

    ///The date and time the channel was last modified.
    public var modifiedAt: Date

    ///The name of the channel.
    public var name: String

    ///The website that corresponds to this channel.
    public var website: String?

    ///The list of custom fonts used in the channel. This list may be empty.
    public var fonts: [String]?

    ///The URL to the channel within the News app.
    public var shareUrl: String?

    ///The URLs of the channel and of its default section.
    ///
    ///[ChannelLinks](https://developer.apple.com/documentation/applenewsapi/channellinks)
    public var links: ChannelLinks

    public enum CodingKeys: CodingKey {
        case id
        case type
        case createdAt
        case modifiedAt
        case name
        case website
        case fonts
        case shareUrl
        case links
    }

    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.id = try container.decode(UUID.self, forKey: .id)
        self.createdAt = try container.decode(Date.self, forKey: .createdAt)
        self.modifiedAt = try container.decode(Date.self, forKey: .modifiedAt)
        self.name = try container.decode(String.self, forKey: .name)
        self.website = try container.decodeIfPresent(String.self, forKey: .website)
        self.fonts = try container.decodeIfPresent([String].self, forKey: .fonts)
        self.shareUrl = try container.decodeIfPresent(String.self, forKey: .shareUrl)
        self.links = try container.decode(ChannelLinks.self, forKey: .links)
    }

    public func encode(to encoder: any Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(self.id, forKey: .id)
        try container.encode(self.type, forKey: .type)
        try container.encode(self.createdAt, forKey: .createdAt)
        try container.encode(self.modifiedAt, forKey: .modifiedAt)
        try container.encode(self.name, forKey: .name)
        try container.encodeIfPresent(self.website, forKey: .website)
        try container.encodeIfPresent(self.fonts, forKey: .fonts)
        try container.encodeIfPresent(self.shareUrl, forKey: .shareUrl)
        try container.encode(self.links, forKey: .links)
    }
}
