//
//  Throttling.swift
//  AppleNewsServerLibrary
//
//  Created by Axel Martinez on 9/11/25.
//

///See the object that wraps the throttling information that’s returned for the Create an Article and Update an Article endpoints.
///
///[Throttling](https://developer.apple.com/documentation/applenewsapi/throttling)
public struct Throttling: Decodable, Encodable, Hashable, Sendable {

    public init(estimatedDelayInSeconds: Int, isThrottled: Bool = false, queueSize: Int = 0, quotaAvailable: Int) {
        self.estimatedDelayInSeconds = estimatedDelayInSeconds
        self.isThrottled = isThrottled
        self.queueSize = queueSize
        self.quotaAvailable = quotaAvailable
    }

    ///Estimate of the number of seconds until this request begins processing.
    public var estimatedDelayInSeconds: Int

    ///A Boolean value that indicates whether requests to this channel are currently being throttled.
    ///
    ///If `true`, the server adds this request to the queue to process later rather than immediately.
    public var isThrottled: Bool

    ///The number of requests currently queued for later processing.
    public var queueSize: Int

    ///The number of additional article publish or update requests that you can submit now, before the system begins throttling.
    public var quotaAvailable: Int

    public enum CodingKeys: CodingKey {
        case estimatedDelayInSeconds
        case isThrottled
        case queueSize
        case quotaAvailable
    }

    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.estimatedDelayInSeconds = try container.decode(Int.self, forKey: .estimatedDelayInSeconds)
        self.isThrottled = try container.decode(Bool.self, forKey: .isThrottled)
        self.queueSize = try container.decode(Int.self, forKey: .queueSize)
        self.quotaAvailable = try container.decode(Int.self, forKey: .quotaAvailable)
    }

    public func encode(to encoder: any Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(self.estimatedDelayInSeconds, forKey: .estimatedDelayInSeconds)
        try container.encode(self.isThrottled, forKey: .isThrottled)
        try container.encode(self.queueSize, forKey: .queueSize)
        try container.encode(self.quotaAvailable, forKey: .quotaAvailable)
    }
}
