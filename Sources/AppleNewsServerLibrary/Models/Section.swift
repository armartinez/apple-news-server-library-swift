//
//  Section.swift
//  AppleNewsServerLibrary
//
//  Created by Axel Martinez on 5/11/25.
//

import Foundation

///See the fields the section endpoints returned.
///
///[Section](https://developer.apple.com/documentation/applenewsapi/section)
public struct Section: Decodable, Encodable, Hashable, Sendable {

    public init(id: UUID, createdAt: Date, modifiedAt: Date, name: String, isDefault: Bool, links: SectionLinks) {
        self.id = id
        self.createdAt = createdAt
        self.modifiedAt = modifiedAt
        self.name = name
        self.isDefault = isDefault
        self.links = links
    }

    ///The unique identifier of the specified section.
    public var id: UUID

    ///The date and time this section was created.
    public var createdAt: Date

    ///The date and time this section was last modified.
    public var modifiedAt: Date

    ///The name of the section.
    public var name: String

    ///A Boolean value that indicates whether this is the default section for the channel.
    public var isDefault: Bool

    ///The URLs of the section and of the channel in which it appears.
    ///
    ///[SectionLinks](https://developer.apple.com/documentation/applenewsapi/sectionlinks)
    public var links: SectionLinks

    public enum CodingKeys: CodingKey {
        case id
        case createdAt
        case modifiedAt
        case name
        case isDefault
        case links
    }

    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.id = try container.decode(UUID.self, forKey: .id)
        self.createdAt = try container.decode(Date.self, forKey: .createdAt)
        self.modifiedAt = try container.decode(Date.self, forKey: .modifiedAt)
        self.name = try container.decode(String.self, forKey: .name)
        self.isDefault = try container.decode(Bool.self, forKey: .isDefault)
        self.links = try container.decode(SectionLinks.self, forKey: .links)
    }

    public func encode(to encoder: any Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(self.id, forKey: .id)
        try container.encode(self.createdAt, forKey: .createdAt)
        try container.encode(self.modifiedAt, forKey: .modifiedAt)
        try container.encode(self.name, forKey: .name)
        try container.encode(self.isDefault, forKey: .isDefault)
        try container.encode(self.links, forKey: .links)
    }
}
