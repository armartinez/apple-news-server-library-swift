//
//  DataWrapper.swift
//  AppleNewsServerLibrary
//
//  Created by Axel Martinez on 30/12/26.
//

// Wraps a request or response body in the `data` key that the Apple News API uses.
struct DataWrapper<Content: Decodable & Encodable & Sendable>: Decodable, Encodable, Sendable {
    let data: Content
}
