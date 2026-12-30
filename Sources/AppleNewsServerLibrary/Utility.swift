//
//  Utility.swift
//  AppleNewsServerLibrary
//
//  Created by Axel Martinez on 30/12/26.
//

import Foundation

func getJsonEncoder() -> JSONEncoder {
    let encoder = JSONEncoder()
    encoder.dateEncodingStrategy = .iso8601
    return encoder
}

func getJsonDecoder() -> JSONDecoder {
    let decoder = JSONDecoder()
    decoder.dateDecodingStrategy = .iso8601
    return decoder
}
