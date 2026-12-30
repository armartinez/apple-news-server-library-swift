//
//  SectionListResponse.swift
//  AppleNewsServerLibrary
//
//  Created by Axel Martinez on 11/11/25.
//

///The sections the List All Sections endpoint returned.
///
///[List All Sections](https://developer.apple.com/documentation/applenewsapi/get-channels-_channelid_-sections)
public struct SectionListResponse: Decodable, Encodable, Hashable, Sendable {

    public init(sections: [Section]) {
        self.sections = sections
    }

    ///The sections of the channel.
    ///
    ///[Section](https://developer.apple.com/documentation/applenewsapi/section)
    public var sections: [Section]

    public enum CodingKeys: CodingKey {
        case data
    }

    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.sections = try container.decode([Section].self, forKey: .data)
    }

    public func encode(to encoder: any Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(self.sections, forKey: .data)
    }
}
