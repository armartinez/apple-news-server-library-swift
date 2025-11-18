//
//  SectionResponse.swift
//  AppleNewsLibrary
//
//  Created by Axel Martinez on 5/11/25.
//

import Foundation

/// Response containing a single section
public struct SectionResponse: Codable, Sendable {
    public let section: Section
    
    enum CodingKeys: String, CodingKey {
        case data
    }
    
    public init(section: Section) {
        self.section = section
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        
        self.section = try container.decode(Section.self, forKey: .data)
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        
        try container.encode(self.section, forKey: .data)
    }
}

