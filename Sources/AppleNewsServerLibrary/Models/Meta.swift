//
//  Meta.swift
//  AppleNewsServerLibrary
//
//  Created by Axel Martinez on 9/11/25.
//

///See the object that wraps the throttling information that’s returned for the Create an Article and Read an Article endpoints.
///
///[Meta](https://developer.apple.com/documentation/applenewsapi/meta)
public struct Meta: Decodable, Encodable, Hashable, Sendable {

    public init(throttling: Throttling) {
        self.throttling = throttling
    }

    ///The rate at which the server processes the requests.
    ///
    ///[Throttling](https://developer.apple.com/documentation/applenewsapi/throttling)
    public var throttling: Throttling

    public enum CodingKeys: CodingKey {
        case throttling
    }

    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.throttling = try container.decode(Throttling.self, forKey: .throttling)
    }

    public func encode(to encoder: any Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(self.throttling, forKey: .throttling)
    }
}
