//
//  SortDirection.swift
//  AppleNewsServerLibrary
//
//  Created by Axel Martinez on 30/12/26.
//

///The order in which the search endpoints return articles.
///
///[Search Articles in a Channel](https://developer.apple.com/documentation/applenewsapi/get-channels-_channelid_-articles)
public enum SortDirection: String, Decodable, Encodable, Hashable, Sendable {
    ///Return the oldest articles first.
    case ascending = "ASC"

    ///Return the newest articles first.
    case descending = "DESC"
}
