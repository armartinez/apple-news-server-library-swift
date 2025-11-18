//
//  ChannelResponse.swift
//  AppleNewsLibrary
//
//  Created by Axel Martinez on 5/11/25.
//

import Foundation
 
/// Response containing multiple channels
public struct ChannelResponse: Codable, Sendable {
    public let channel: Channel

    enum CodingKeys: CodingKey {
        case data
    }
    
    public init(channel: Channel) {
        self.channel = channel
    }
    
    public init(from decoder: Decoder) throws {
        let decoder = try decoder.container(keyedBy: CodingKeys.self)
        
        self.channel = try decoder.decode(Channel.self, forKey: .data)
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        
        try container.encode(self.channel, forKey: .data)
    }
}
