//
//  SectionLinks.swift
//  AppleNewsServerLibrary
//
//  Created by Axel Martinez on 5/11/25.
//

import Foundation

///See the links the section endpoints returned.
///
///[SectionLinks](https://developer.apple.com/documentation/applenewsapi/sectionlinks)
public struct SectionLinks: Decodable, Encodable, Hashable, Sendable {

    public init(self value: String, channel: String) {
        self.`self` = value
        self.channel = channel
    }

    ///The URL at which you can read the section.
    public var `self`: String

    ///The URL of the channel in which this section appears.
    public var channel: String

    public enum CodingKeys: CodingKey {
        case `self`
        case channel
    }

    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.`self` = try container.decode(String.self, forKey: .`self`)
        self.channel = try container.decode(String.self, forKey: .channel)
    }

    public func encode(to encoder: any Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(self.`self`, forKey: .`self`)
        try container.encode(self.channel, forKey: .channel)
    }
}
