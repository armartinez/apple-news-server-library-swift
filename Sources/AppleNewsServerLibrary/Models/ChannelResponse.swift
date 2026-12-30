//
//  ChannelResponse.swift
//  AppleNewsServerLibrary
//
//  Created by Axel Martinez on 5/11/25.
//

import Foundation

///See which objects make up the channel response.
///
///[ChannelResponse](https://developer.apple.com/documentation/applenewsapi/channelresponse)
public struct ChannelResponse: Decodable, Encodable, Hashable, Sendable {

    public init(channel: Channel) {
        self.channel = channel
    }

    ///The channel.
    ///
    ///[Channel](https://developer.apple.com/documentation/applenewsapi/channel)
    public var channel: Channel

    public enum CodingKeys: CodingKey {
        case data
    }

    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.channel = try container.decode(Channel.self, forKey: .data)
    }

    public func encode(to encoder: any Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(self.channel, forKey: .data)
    }
}
