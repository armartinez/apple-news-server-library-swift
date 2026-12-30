//
//  SectionResponse.swift
//  AppleNewsServerLibrary
//
//  Created by Axel Martinez on 5/11/25.
//

import Foundation

///See which objects make up the section response.
///
///[SectionResponse](https://developer.apple.com/documentation/applenewsapi/sectionresponse)
public struct SectionResponse: Decodable, Encodable, Hashable, Sendable {

    public init(section: Section) {
        self.section = section
    }

    ///The section.
    ///
    ///[Section](https://developer.apple.com/documentation/applenewsapi/section)
    public var section: Section

    public enum CodingKeys: CodingKey {
        case data
    }

    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.section = try container.decode(Section.self, forKey: .data)
    }

    public func encode(to encoder: any Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(self.section, forKey: .data)
    }
}
