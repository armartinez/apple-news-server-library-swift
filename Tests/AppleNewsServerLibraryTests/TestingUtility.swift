//
//  TestingUtility.swift
//  AppleNewsServerLibrary
//
//  Created by Axel Martinez on 30/12/26.
//

import Foundation
import Testing

@testable import AppleNewsServerLibrary

enum TestingUtility {

    static func readFile(_ path: String) throws -> String {
        let url = try #require(Bundle.module.url(forResource: path, withExtension: ""))
        return try String(contentsOf: url, encoding: .utf8)
    }

    static func readBytes(_ path: String) throws -> Data {
        let url = try #require(Bundle.module.url(forResource: path, withExtension: ""))
        return try Data(contentsOf: url)
    }

    static func readJsonObject(_ data: Data) throws -> [String: Any] {
        try #require(try JSONSerialization.jsonObject(with: data) as? [String: Any])
    }

    static func confirmCodableInternallyConsistent<T>(_ codable: T, sourceLocation: SourceLocation = #_sourceLocation) where T: Codable, T: Equatable {
        let type = type(of: codable)
        #expect(throws: Never.self, sourceLocation: sourceLocation) {
            let parsedValue = try getJsonDecoder().decode(type, from: getJsonEncoder().encode(codable))
            #expect(parsedValue == codable, sourceLocation: sourceLocation)
        }
    }
}
