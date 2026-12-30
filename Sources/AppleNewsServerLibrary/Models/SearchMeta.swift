//
//  SearchMeta.swift
//  AppleNewsServerLibrary
//
//  Created by Axel Martinez on 11/11/25.
//

///The information you use to get the next page of search results.
///
///[SearchResponse](https://developer.apple.com/documentation/applenewsapi/searchresponse)
public struct SearchMeta: Decodable, Encodable, Hashable, Sendable {

    public init(nextPageToken: String? = nil) {
        self.nextPageToken = nextPageToken
    }

    ///The value you set for the `pageToken` parameter to get the next page of results.
    public var nextPageToken: String?

    public enum CodingKeys: CodingKey {
        case nextPageToken
    }

    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.nextPageToken = try container.decodeIfPresent(String.self, forKey: .nextPageToken)
    }

    public func encode(to encoder: any Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encodeIfPresent(self.nextPageToken, forKey: .nextPageToken)
    }
}
