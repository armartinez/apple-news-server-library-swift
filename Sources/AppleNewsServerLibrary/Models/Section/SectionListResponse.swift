//
//  SectionsResponse.swift
//  AppleNewsLibrary
//
//  Created by Axel Martinez on 11/11/25.
//

/// Response containing multiple sections with flattened section and links
public struct SectionListResponse: Codable, Sendable {
    public let sections: [Section]
    
    enum CodingKeys: String, CodingKey {
        case data
    }
    
    public init(sections: [Section]) {
        self.sections = sections
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        
        self.sections = try container.decode([Section].self, forKey: .data)
        
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        
        try container.encode(self.sections, forKey: .data)
    }
}
