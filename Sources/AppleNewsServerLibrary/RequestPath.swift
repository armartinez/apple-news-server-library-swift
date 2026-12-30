//
//  RequestPath.swift
//  AppleNewsServerLibrary
//
//  Created by Axel Martinez on 30/12/26.
//

import Foundation

// A request path whose interpolated segments are percent-encoded, so an identifier can't change the path.
struct RequestPath: ExpressibleByStringInterpolation, Sendable {
    // The unreserved characters of RFC 3986, which a path segment doesn't need to encode.
    private static let pathSegmentAllowedCharacters = CharacterSet(charactersIn: "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-._~")

    let value: String
    // False when an interpolated segment is empty, "." or "..".
    let isValid: Bool

    init(stringLiteral value: String) {
        self.value = value
        self.isValid = true
    }

    init(stringInterpolation: StringInterpolation) {
        self.value = stringInterpolation.value
        self.isValid = stringInterpolation.isValid
    }

    struct StringInterpolation: StringInterpolationProtocol {
        var value = ""
        var isValid = true

        init(literalCapacity: Int, interpolationCount: Int) {
            value.reserveCapacity(literalCapacity)
        }

        mutating func appendLiteral(_ literal: String) {
            value.append(literal)
        }

        mutating func appendInterpolation(_ pathSegment: String) {
            let encodedSegment = pathSegment.addingPercentEncoding(withAllowedCharacters: RequestPath.pathSegmentAllowedCharacters) ?? ""
            if encodedSegment.isEmpty || encodedSegment == "." || encodedSegment == ".." {
                isValid = false
            }
            value.append(encodedSegment)
        }
    }
}
