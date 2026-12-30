//
//  APIFailure.swift
//  AppleNewsServerLibrary
//
//  Created by Axel Martinez on 30/12/26.
//

import Foundation
import NIOHTTP1

public struct APIFailure: Sendable {
    public let statusCode: Int?
    ///The code of the first error in the response
    public let rawApiError: String?
    ///The code of the first error in the response
    public let apiError: APIError?
    ///The message of the first error in the response
    public let errorMessage: String?
    ///All the errors in the response
    public let errors: [ErrorDetail]
    public let causedBy: Swift.Error?
    ///The headers of the response, keyed by lowercased header name
    public let headers: [String: [String]]
    ///How long to wait before sending the request again, from the `Retry-After` header of a response with status 429
    public let retryAfter: Duration?

    init(
        statusCode: Int?, rawApiError: String?, apiError: APIError?, errorMessage: String?, errors: [ErrorDetail], causedBy: Swift.Error?, headers: [String: [String]]
    ) {
        self.statusCode = statusCode
        self.rawApiError = rawApiError
        self.apiError = apiError
        self.errorMessage = errorMessage
        self.errors = errors
        self.causedBy = causedBy
        self.headers = headers
        self.retryAfter = APIFailure.parseRetryAfter(headers)
    }

    static func parseRetryAfter(_ headers: [String: [String]]) -> Duration? {
        guard let value = headers["retry-after"]?.first?.trimmingCharacters(in: .whitespaces),
            !value.isEmpty, value.allSatisfy({ $0.isASCII && $0.isNumber }), let seconds = Int64(value)
        else {
            return nil
        }
        return .seconds(seconds)
    }

    static func normalizeHeaders(_ headers: HTTPHeaders) -> [String: [String]] {
        var normalizedHeaders: [String: [String]] = [:]
        for (name, value) in headers {
            normalizedHeaders[name.lowercased(), default: []].append(value)
        }
        return normalizedHeaders
    }
}
