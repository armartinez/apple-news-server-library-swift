//
//  ChannelLinks.swift
//  AppleNewsServerLibrary
//
//  Created by Axel Martinez on 5/11/25.
//

import Foundation

///See the links the read channel endpoint returned.
///
///[ChannelLinks](https://developer.apple.com/documentation/applenewsapi/channellinks)
public struct ChannelLinks: Decodable, Encodable, Hashable, Sendable {

    public init(self value: String, defaultSection: String? = nil) {
        self.`self` = value
        self.defaultSection = defaultSection
    }

    ///The URL at which you can read the channel.
    public var `self`: String

    ///The URL for this channel’s default section.
    ///
    ///Every channel has a default section, even if no others are defined.
    public var defaultSection: String?

    public enum CodingKeys: CodingKey {
        case `self`
        case defaultSection
    }

    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.`self` = try container.decode(String.self, forKey: .`self`)
        self.defaultSection = try container.decodeIfPresent(String.self, forKey: .defaultSection)
    }

    public func encode(to encoder: any Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(self.`self`, forKey: .`self`)
        try container.encodeIfPresent(self.defaultSection, forKey: .defaultSection)
    }
}
