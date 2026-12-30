//
//  SearchResponseLinks.swift
//  AppleNewsServerLibrary
//
//  Created by Axel Martinez on 5/11/25.
//

///The links the search article endpoints returned.
///
///[SearchResponse](https://developer.apple.com/documentation/applenewsapi/searchresponse)
public struct SearchResponseLinks: Decodable, Encodable, Hashable, Sendable {

    public init(self value: String, next: String? = nil) {
        self.`self` = value
        self.next = next
    }

    ///The URL of this page of results.
    public var `self`: String

    ///The URL of the next page of results, if there is one.
    public var next: String?

    public enum CodingKeys: CodingKey {
        case `self`
        case next
    }

    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.`self` = try container.decode(String.self, forKey: .`self`)
        self.next = try container.decodeIfPresent(String.self, forKey: .next)
    }

    public func encode(to encoder: any Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(self.`self`, forKey: .`self`)
        try container.encodeIfPresent(self.next, forKey: .next)
    }
}
