//
//  AppleNewsServerAPIClient.swift
//  AppleNewsServerLibrary
//
//  Created by Axel Martinez on 13/11/25.
//

import AsyncHTTPClient
import Crypto
import Foundation
import NIOFoundationCompat
import NIOHTTP1

public actor AppleNewsServerAPIClient: Sendable {

    public enum ConfigurationError: Swift.Error, Hashable, Sendable {
        /// Invalid configuration for Apple News API Client
        case invalidConfiguration
    }

    private static let userAgent = "apple-news-server-library/swift/1.0.0"
    private static let productionUrl = "https://news-api.apple.com"

    private let apiKey: String
    private let signingKey: SymmetricKey
    private let url: String
    private let client: HTTPClient = .shared
    // For testing purposes
    private var executeRequestOverride: (@Sendable (HTTPClientRequest, Data?) async throws -> HTTPClientResponse)?

    ///Create an Apple News API client
    ///
    ///- Parameters:
    ///  - apiKey: The identifier of your API key from News Publisher
    ///  - apiSecret: The Base64-encoded secret of your API key from News Publisher
    ///- Throws: ``ConfigurationError/invalidConfiguration`` when the API key is empty, or the API secret is empty or isn't Base64-encoded
    public init(apiKey: String, apiSecret: String) throws {
        guard !apiKey.isEmpty, let secret = Data(base64Encoded: apiSecret), !secret.isEmpty else {
            throw ConfigurationError.invalidConfiguration
        }

        self.apiKey = apiKey
        self.signingKey = SymmetricKey(data: secret)
        self.url = AppleNewsServerAPIClient.productionUrl
        self.executeRequestOverride = nil
    }

    // Test helper method to set request override
    func setExecuteRequestOverride(_ override: @escaping @Sendable (HTTPClientRequest, Data?) async throws -> HTTPClientResponse) {
        self.executeRequestOverride = override
    }

    private enum RequestBody {
        case encodable(any Encodable)
        case raw(Data, contentType: String)
    }

    private func makeRequest<T: Encodable>(path: RequestPath, method: HTTPMethod, queryParameters: [String: [String]], body: T?) async -> APIResult<Data> {
        guard let b = body else {
            return await makeRequest(path: path, method: method, queryParameters: queryParameters, body: nil)
        }
        return await makeRequest(path: path, method: method, queryParameters: queryParameters, body: .encodable(b))
    }

    private func makeRequest(path: RequestPath, method: HTTPMethod, queryParameters: [String: [String]], body: Data, contentType: String) async -> APIResult<Data> {
        await makeRequest(path: path, method: method, queryParameters: queryParameters, body: .raw(body, contentType: contentType))
    }

    private func makeRequest(path: RequestPath, method: HTTPMethod, queryParameters: [String: [String]], body: RequestBody?) async -> APIResult<Data> {
        do {
            var queryItems: [URLQueryItem] = []

            for (parameter, values) in queryParameters {
                for val in values {
                    queryItems.append(URLQueryItem(name: parameter, value: val))
                }
            }

            guard path.isValid else {
                return APIResult.failure(APIFailure(statusCode: nil, rawApiError: nil, apiError: nil, errorMessage: nil, errors: [], causedBy: nil, headers: [:]))
            }

            var urlComponents = URLComponents(string: self.url)
            urlComponents?.percentEncodedPath = path.value

            if !queryItems.isEmpty {
                urlComponents?.queryItems = queryItems
                // URLComponents leaves "+" as is, but servers read it as a space.
                let percentEncodedQuery = urlComponents?.percentEncodedQuery?.replacingOccurrences(of: "+", with: "%2B")
                urlComponents?.percentEncodedQuery = percentEncodedQuery
            }

            guard let url = urlComponents?.url else {
                return APIResult.failure(APIFailure(statusCode: nil, rawApiError: nil, apiError: nil, errorMessage: nil, errors: [], causedBy: nil, headers: [:]))
            }

            var urlRequest = HTTPClientRequest(url: url.absoluteString)

            // The body comes first, because the Authorization header signs it.
            let requestBody: Data?
            let contentType: String?

            switch body {
            case .encodable(let encodable):
                requestBody = try getJsonEncoder().encode(encodable)
                contentType = "application/json"
            case .raw(let rawData, let rawContentType):
                requestBody = rawData
                contentType = rawContentType
            case nil:
                requestBody = nil
                contentType = nil
            }

            let authorization = makeAuthorizationHeader(method: method, url: url.absoluteString, contentType: contentType, body: requestBody, date: Date())
            urlRequest.headers.add(name: "User-Agent", value: AppleNewsServerAPIClient.userAgent)
            urlRequest.headers.add(name: "Authorization", value: authorization)
            urlRequest.headers.add(name: "Accept", value: "application/json")
            urlRequest.method = method

            if let requestBody, let contentType {
                urlRequest.body = .bytes(.init(data: requestBody))
                urlRequest.headers.add(name: "Content-Type", value: contentType)
            }

            let response = try await executeRequest(urlRequest, requestBody)
            let responseHeaders = APIFailure.normalizeHeaders(response.headers)
            var body = try await response.body.collect(upTo: 1024 * 1024)

            guard let data = body.readData(length: body.readableBytes) else {
                throw APIFetchError(headers: responseHeaders)
            }
            if response.status.code >= 200 && response.status.code < 300 {
                return APIResult.success(response: data)
            } else if let errorResponse = try? getJsonDecoder().decode(ErrorResponse.self, from: data), let firstError = errorResponse.errors.first {
                return APIResult.failure(
                    APIFailure(
                        statusCode: Int(response.status.code), rawApiError: firstError.rawCode, apiError: firstError.code, errorMessage: firstError.message,
                        errors: errorResponse.errors, causedBy: nil, headers: responseHeaders))
            } else {
                return APIResult.failure(
                    APIFailure(statusCode: Int(response.status.code), rawApiError: nil, apiError: nil, errorMessage: nil, errors: [], causedBy: nil, headers: responseHeaders))
            }
        } catch (let error) {
            let responseHeaders = (error as? APIFetchError)?.headers ?? [:]
            return APIResult.failure(APIFailure(statusCode: nil, rawApiError: nil, apiError: nil, errorMessage: nil, errors: [], causedBy: error, headers: responseHeaders))
        }
    }

    // requestBody passed for testing purposes
    func executeRequest(_ urlRequest: HTTPClientRequest, _ requestBody: Data?) async throws -> HTTPClientResponse {
        if let override = executeRequestOverride {
            return try await override(urlRequest, requestBody)
        }
        return try await self.client.execute(urlRequest, timeout: .seconds(30))
    }

    private func makeRequestWithResponseBody<T: Encodable, R: Decodable>(path: RequestPath, method: HTTPMethod, queryParameters: [String: [String]], body: T?) async -> APIResult<R>
    {
        let response = await makeRequest(path: path, method: method, queryParameters: queryParameters, body: body)
        return decodeResponseBody(response)
    }

    private func makeRequestWithResponseBody<R: Decodable>(path: RequestPath, method: HTTPMethod, queryParameters: [String: [String]], body: Data, contentType: String) async
        -> APIResult<R>
    {
        let response = await makeRequest(path: path, method: method, queryParameters: queryParameters, body: body, contentType: contentType)
        return decodeResponseBody(response)
    }

    private func decodeResponseBody<R: Decodable>(_ response: APIResult<Data>) -> APIResult<R> {
        switch response {
        case .success(let data):
            let decoder = getJsonDecoder()
            do {
                let decodedBody = try decoder.decode(R.self, from: data)
                return APIResult.success(response: decodedBody)
            } catch (let error) {
                return APIResult.failure(APIFailure(statusCode: nil, rawApiError: nil, apiError: nil, errorMessage: nil, errors: [], causedBy: error, headers: [:]))
            }
        case .failure(let failure):
            return APIResult.failure(failure)
        }
    }

    private func makeRequestWithoutResponseBody<T: Encodable>(
        path: RequestPath,
        method: HTTPMethod,
        queryParameters: [String: [String]],
        body: T?
    ) async -> APIResult<Void> {
        let response = await makeRequest(path: path, method: method, queryParameters: queryParameters, body: body)

        switch response {
        case .success:
            return APIResult.success(response: ())
        case .failure(let failure):
            return APIResult.failure(failure)
        }
    }

    // Builds the HHMAC Authorization header. The canonical request is the byte-wise concatenation of the method,
    // the full URL and the date, followed by the Content-Type and the full body when the request has a body.
    // It's signed with HMAC SHA-256, using the Base64-decoded API secret as the key.
    func makeAuthorizationHeader(method: HTTPMethod, url: String, contentType: String?, body: Data?, date: Date) -> String {
        let dateString = ISO8601DateFormatter().string(from: date)
        var canonicalRequest = Data((method.rawValue + url + dateString).utf8)

        if let contentType, let body {
            canonicalRequest.append(Data(contentType.utf8))
            canonicalRequest.append(body)
        }

        let signature = Data(HMAC<SHA256>.authenticationCode(for: canonicalRequest, using: signingKey)).base64EncodedString()
        return "HHMAC; key=\(apiKey); signature=\(signature); date=\(dateString)"
    }

    // The query parameters that both search endpoints take.
    private func makeSearchQueryParameters(fromDate: Date?, toDate: Date?, pageSize: Int?, pageToken: String?, sortDirection: SortDirection?) -> [String: [String]] {
        var queryParams: [String: [String]] = [:]
        let dateFormatter = ISO8601DateFormatter()

        if let fromDate {
            queryParams["fromDate"] = [dateFormatter.string(from: fromDate)]
        }

        if let toDate {
            queryParams["toDate"] = [dateFormatter.string(from: toDate)]
        }

        if let pageSize {
            queryParams["pageSize"] = [String(pageSize)]
        }

        if let pageToken {
            queryParams["pageToken"] = [pageToken]
        }

        if let sortDirection {
            queryParams["sortDir"] = [sortDirection.rawValue]
        }

        return queryParams
    }

    ///Read channel information
    ///
    ///- Parameter channelId: The channel identifier
    ///- Returns: Channel information or error
    ///[Read Channel Information](https://developer.apple.com/documentation/applenewsapi/get-channels-_channelid_)
    public func readChannelInformation(channelId: String) async -> APIResult<ChannelResponse> {
        let request: String? = nil

        return await makeRequestWithResponseBody(path: "/channels/\(channelId)", method: .GET, queryParameters: [:], body: request)
    }

    ///Read channel quota information
    ///
    ///Returns the channel’s remaining quota for create and update requests, the queue size, and the estimated wait time.
    ///
    ///- Parameter channelId: The channel identifier
    ///- Returns: Quota information or error
    ///[Read Channel Quota Information](https://developer.apple.com/documentation/applenewsapi/get-channels-_channelid_-quota)
    public func readChannelQuotaInformation(channelId: String) async -> APIResult<Throttling> {
        let request: String? = nil

        return await makeRequestWithResponseBody(path: "/channels/\(channelId)/quota", method: .GET, queryParameters: [:], body: request)
    }

    ///Create an article
    ///
    ///- Parameters:
    ///  - channelId: The channel identifier
    ///  - article: The Apple News Format document of the article, sent as `article.json`
    ///  - metadata: The optional metadata of the article
    ///  - resources: The files the document references with `bundle://` URLs, such as images and fonts
    ///- Returns: The created article information or error
    ///[Create an Article](https://developer.apple.com/documentation/applenewsapi/post-channels-_channelid_-articles)
    public func createArticle(channelId: String, article: Data, metadata: CreateArticleMetadata? = nil, resources: [ArticleResource] = []) async -> APIResult<ArticleResponse> {
        var form = MultipartFormData()

        if let metadata {
            do {
                try form.appendJSON(name: "metadata", value: DataWrapper(data: metadata))
            } catch {
                return APIResult.failure(APIFailure(statusCode: nil, rawApiError: nil, apiError: nil, errorMessage: nil, errors: [], causedBy: error, headers: [:]))
            }
        }

        form.append(name: "article.json", fileName: "article.json", contentType: "application/json", data: article)
        form.append(resources)
        return await makeRequestWithResponseBody(path: "/channels/\(channelId)/articles", method: .POST, queryParameters: [:], body: form.encoded(), contentType: form.contentType)
    }

    ///Read article information
    ///
    ///- Parameter articleId: The article identifier
    ///- Returns: Article information or error
    ///[Read Article Information](https://developer.apple.com/documentation/applenewsapi/get-articles-_articleid_)
    public func readArticleInformation(articleId: String) async -> APIResult<ArticleResponse> {
        let request: String? = nil

        return await makeRequestWithResponseBody(path: "/articles/\(articleId)", method: .GET, queryParameters: [:], body: request)
    }

    ///Update an article
    ///
    ///- Parameters:
    ///  - articleId: The article identifier
    ///  - metadata: The metadata of the article, including the current revision token
    ///  - article: The updated Apple News Format document of the article, sent as `article.json`, or `nil` to keep the current document
    ///  - resources: The new or changed files the document references with `bundle://` URLs, such as images and fonts
    ///- Returns: The updated article information or error
    ///[Update an Article](https://developer.apple.com/documentation/applenewsapi/post-articles-_articleid_)
    public func updateArticle(articleId: String, metadata: UpdateArticleMetadata, article: Data? = nil, resources: [ArticleResource] = []) async -> APIResult<ArticleResponse> {
        var form = MultipartFormData()

        do {
            try form.appendJSON(name: "metadata", value: DataWrapper(data: metadata))
        } catch {
            return APIResult.failure(APIFailure(statusCode: nil, rawApiError: nil, apiError: nil, errorMessage: nil, errors: [], causedBy: error, headers: [:]))
        }

        if let article {
            form.append(name: "article.json", fileName: "article.json", contentType: "application/json", data: article)
        }

        form.append(resources)
        return await makeRequestWithResponseBody(path: "/articles/\(articleId)", method: .POST, queryParameters: [:], body: form.encoded(), contentType: form.contentType)
    }

    ///Delete an article
    ///
    ///- Parameter articleId: The article identifier
    ///- Returns: Success or error
    ///[Delete an Article](https://developer.apple.com/documentation/applenewsapi/delete-articles-_articleid_)
    public func deleteArticle(articleId: String) async -> APIResult<Void> {
        let request: String? = nil

        return await makeRequestWithoutResponseBody(path: "/articles/\(articleId)", method: .DELETE, queryParameters: [:], body: request)
    }

    ///Search for articles in a channel
    ///
    ///- Parameters:
    ///  - channelId: The channel identifier
    ///  - fromDate: Only return articles created after this date
    ///  - toDate: Only return articles created before this date
    ///  - pageSize: The number of articles to return on each page, from 1 to 100
    ///  - pageToken: The ``SearchMeta/nextPageToken`` of the previous page, to get the next page
    ///  - sortDirection: Whether to return the oldest or the newest articles first
    ///- Returns: List of articles or error
    ///[Search Articles in a Channel](https://developer.apple.com/documentation/applenewsapi/get-channels-_channelid_-articles)
    public func searchArticlesInChannel(
        channelId: String, fromDate: Date? = nil, toDate: Date? = nil, pageSize: Int? = nil, pageToken: String? = nil, sortDirection: SortDirection? = nil
    ) async -> APIResult<SearchResponse> {
        let queryParams = makeSearchQueryParameters(fromDate: fromDate, toDate: toDate, pageSize: pageSize, pageToken: pageToken, sortDirection: sortDirection)
        let request: String? = nil

        return await makeRequestWithResponseBody(path: "/channels/\(channelId)/articles", method: .GET, queryParameters: queryParams, body: request)
    }

    ///Search for articles in a section
    ///
    ///- Parameters:
    ///  - sectionId: The section identifier
    ///  - fromDate: Only return articles created after this date
    ///  - toDate: Only return articles created before this date
    ///  - pageSize: The number of articles to return on each page, from 1 to 100
    ///  - pageToken: The ``SearchMeta/nextPageToken`` of the previous page, to get the next page
    ///  - sortDirection: Whether to return the oldest or the newest articles first
    ///- Returns: List of articles or error
    ///[Search Articles in a Section](https://developer.apple.com/documentation/applenewsapi/get-sections-_sectionid_-articles)
    public func searchArticlesInSection(
        sectionId: String, fromDate: Date? = nil, toDate: Date? = nil, pageSize: Int? = nil, pageToken: String? = nil, sortDirection: SortDirection? = nil
    ) async -> APIResult<SearchResponse> {
        let queryParams = makeSearchQueryParameters(fromDate: fromDate, toDate: toDate, pageSize: pageSize, pageToken: pageToken, sortDirection: sortDirection)
        let request: String? = nil

        return await makeRequestWithResponseBody(path: "/sections/\(sectionId)/articles", method: .GET, queryParameters: queryParams, body: request)
    }

    ///Read section information
    ///
    ///- Parameter sectionId: The section identifier
    ///- Returns: Section information or error
    ///[Read Section Information](https://developer.apple.com/documentation/applenewsapi/get-sections-_sectionid_)
    public func readSectionInformation(sectionId: String) async -> APIResult<SectionResponse> {
        let request: String? = nil

        return await makeRequestWithResponseBody(path: "/sections/\(sectionId)", method: .GET, queryParameters: [:], body: request)
    }

    ///List sections in a channel
    ///
    ///- Parameter channelId: The channel identifier
    ///- Returns: List of sections or error
    ///[List All Sections](https://developer.apple.com/documentation/applenewsapi/get-channels-_channelid_-sections)
    public func listAllSections(channelId: String) async -> APIResult<SectionListResponse> {
        let request: String? = nil

        return await makeRequestWithResponseBody(path: "/channels/\(channelId)/sections", method: .GET, queryParameters: [:], body: request)
    }

    ///Set the list of promoted articles for a section
    ///
    ///The list replaces any previous list of promoted articles for the section. Send an empty list to remove them.
    ///
    ///- Parameters:
    ///  - sectionId: The section identifier
    ///  - promoteArticleRequest: The identifiers of the articles to promote, up to six
    ///- Returns: The URLs of the promoted articles or error
    ///[Promote Articles in a Section](https://developer.apple.com/documentation/applenewsapi/post-sections-_sectionid_-promotedarticles)
    public func promoteArticlesInSection(sectionId: String, promoteArticleRequest: PromoteArticleRequest) async -> APIResult<PromoteArticleResponse> {
        await makeRequestWithResponseBody(
            path: "/sections/\(sectionId)/promotedArticles", method: .POST, queryParameters: [:], body: DataWrapper(data: promoteArticleRequest))
    }

    // Carries the response headers out of a request whose response body couldn't be read.
    private struct APIFetchError: Swift.Error {
        let headers: [String: [String]]
    }
}
