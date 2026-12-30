//
//  AppleNewsServerAPIClientTests.swift
//  AppleNewsServerLibrary
//
//  Created by Axel Martinez on 7/11/25.
//

import AsyncHTTPClient
import Crypto
import Foundation
import NIOFoundationCompat
import NIOHTTP1
import Testing

@testable import AppleNewsServerLibrary

struct AppleNewsServerAPIClientTests {

    typealias RequestVerifier = @Sendable (HTTPClientRequest, Data?) throws -> Void

    private static let apiKey = "1e3gfc5e-e9f8-4232-a6be-17bf40edad09"
    // Base64 of "test-api-secret"
    private static let apiSecret = "dGVzdC1hcGktc2VjcmV0"
    private static let channelId = "4b3e4c5f-1a2b-4c3d-8e9f-0a1b2c3d4e5f"
    private static let articleId = "1f2e3d4c-5b6a-4978-8a9b-0c1d2e3f4a5b"
    private static let sectionId = "9a8b7c6d-5e4f-4a3b-8c2d-1e0f9a8b7c6d"
    private static let revision = "AAAAAAAAAAAAAAAAAAAAAA=="
    private static let document = #"{"version":"1.7","identifier":"example-article"}"#

    @Test func readChannelInformation() async throws {
        let client = try await getClientWithBody("resources/models/readChannelResponse.json") { request, body in
            #expect(.GET == request.method)
            #expect("https://news-api.apple.com/channels/\(Self.channelId)" == request.url)
            #expect(nil == body)
            try verifyHeaders(request, body)
        }

        let response = await client.readChannelInformation(channelId: Self.channelId)

        guard case .success(let channelResponse) = response else {
            Issue.record("Unexpected response type: \(response)")
            return
        }
        let channel = channelResponse.channel
        #expect(UUID(uuidString: Self.channelId) == channel.id)
        #expect("Example Channel" == channel.name)
        #expect("https://example.com" == channel.website)
        #expect(["ExampleSans-Regular"] == channel.fonts)
        #expect("https://apple.news/TExampleChannel" == channel.shareUrl)
        #expect(Date(timeIntervalSince1970: 1_762_336_800) == channel.createdAt)
        #expect("https://news-api.apple.com/channels/\(Self.channelId)" == channel.links.`self`)
        #expect("https://news-api.apple.com/sections/\(Self.sectionId)" == channel.links.defaultSection)
        TestingUtility.confirmCodableInternallyConsistent(channelResponse)
    }

    @Test func readChannelQuotaInformation() async throws {
        let client = try await getClientWithBody("resources/models/readChannelQuotaResponse.json") { request, body in
            #expect(.GET == request.method)
            #expect("https://news-api.apple.com/channels/\(Self.channelId)/quota" == request.url)
            #expect(nil == body)
            try verifyHeaders(request, body)
        }

        let response = await client.readChannelQuotaInformation(channelId: Self.channelId)

        guard case .success(let throttling) = response else {
            Issue.record("Unexpected response type: \(response)")
            return
        }
        #expect(Throttling(estimatedDelayInSeconds: 0, isThrottled: false, queueSize: 0, quotaAvailable: 200) == throttling)
        TestingUtility.confirmCodableInternallyConsistent(throttling)
    }

    @Test func createArticle() async throws {
        let client = try await getClientWithBody("resources/models/articleResponse.json") { request, body in
            #expect(.POST == request.method)
            #expect("https://news-api.apple.com/channels/\(Self.channelId)/articles" == request.url)
            let parts = try parseMultipart(request, body)
            #expect(["metadata", "article.json", "image.jpg"] == parts.map(\.name))

            let metadata = try #require(parts.first)
            #expect(nil == metadata.fileName)
            #expect("application/json" == metadata.contentType)
            let metadataJson = try #require(try TestingUtility.readJsonObject(metadata.body)["data"] as? [String: Any])
            #expect(true == metadataJson["isPreview"] as? Bool)
            #expect("MATURE" == metadataJson["maturityRating"] as? String)
            #expect("By Jane Appleseed" == metadataJson["accessoryText"] as? String)
            #expect(["GB", "US"] == metadataJson["targetTerritoryCountryCodes"] as? [String])
            let links = try #require(metadataJson["links"] as? [String: Any])
            #expect(["https://news-api.apple.com/sections/\(Self.sectionId)"] == links["sections"] as? [String])

            let article = parts[1]
            #expect("article.json" == article.fileName)
            #expect("application/json" == article.contentType)
            #expect(Self.document == String(decoding: article.body, as: UTF8.self))

            let image = try #require(parts.last)
            #expect("image.jpg" == image.fileName)
            #expect("image/jpeg" == image.contentType)
            #expect(Data("image-bytes".utf8) == image.body)
            try verifyHeaders(request, body)
        }

        let metadata = CreateArticleMetadata(
            isPreview: true,
            maturityRating: .mature,
            links: ArticleLinksRequest(sections: ["https://news-api.apple.com/sections/\(Self.sectionId)"]),
            accessoryText: "By Jane Appleseed",
            targetTerritoryCountryCodes: ["GB", "US"]
        )
        let response = await client.createArticle(
            channelId: Self.channelId,
            article: Data(Self.document.utf8),
            metadata: metadata,
            resources: [ArticleResource(fileName: "image.jpg", contentType: "image/jpeg", data: Data("image-bytes".utf8))]
        )

        guard case .success(let articleResponse) = response else {
            Issue.record("Unexpected response type: \(response)")
            return
        }
        try verifyArticle(articleResponse.article)
        #expect(Throttling(estimatedDelayInSeconds: 1260, isThrottled: true, queueSize: 42, quotaAvailable: 0) == articleResponse.meta?.throttling)
    }

    @Test func createArticleWithoutMetadata() async throws {
        let client = try await getClientWithBody("resources/models/articleResponse.json") { request, body in
            let parts = try parseMultipart(request, body)
            #expect(["article.json"] == parts.map(\.name))
            try verifyHeaders(request, body)
        }

        let response = await client.createArticle(channelId: Self.channelId, article: Data(Self.document.utf8))

        guard case .success = response else {
            Issue.record("Unexpected response type: \(response)")
            return
        }
    }

    @Test func readArticleInformation() async throws {
        let client = try await getClientWithBody("resources/models/articleResponse.json") { request, body in
            #expect(.GET == request.method)
            #expect("https://news-api.apple.com/articles/\(Self.articleId)" == request.url)
            #expect(nil == body)
            try verifyHeaders(request, body)
        }

        let response = await client.readArticleInformation(articleId: Self.articleId)

        guard case .success(let articleResponse) = response else {
            Issue.record("Unexpected response type: \(response)")
            return
        }
        try verifyArticle(articleResponse.article)
        #expect(1260 == articleResponse.meta?.throttling.estimatedDelayInSeconds)
        TestingUtility.confirmCodableInternallyConsistent(articleResponse)
    }

    @Test func updateArticle() async throws {
        let client = try await getClientWithBody("resources/models/articleResponse.json") { request, body in
            #expect(.POST == request.method)
            #expect("https://news-api.apple.com/articles/\(Self.articleId)" == request.url)
            let parts = try parseMultipart(request, body)
            #expect(["metadata", "article.json", "font.otf"] == parts.map(\.name))
            let metadata = try #require(parts.first)
            let metadataJson = try #require(try TestingUtility.readJsonObject(metadata.body)["data"] as? [String: Any])
            #expect(Self.revision == metadataJson["revision"] as? String)
            #expect(false == metadataJson["isHidden"] as? Bool)
            #expect(Self.document == String(decoding: parts[1].body, as: UTF8.self))
            #expect("application/octet-stream" == parts.last?.contentType)
            try verifyHeaders(request, body)
        }

        let response = await client.updateArticle(
            articleId: Self.articleId, metadata: UpdateArticleMetadata(revision: Self.revision, isHidden: false), article: Data(Self.document.utf8),
            resources: [ArticleResource(fileName: "font.otf", data: Data("font-bytes".utf8))])

        guard case .success(let articleResponse) = response else {
            Issue.record("Unexpected response type: \(response)")
            return
        }
        try verifyArticle(articleResponse.article)
    }

    @Test func updateArticleMetadataOnly() async throws {
        let client = try await getClientWithBody("resources/models/articleResponse.json") { request, body in
            let parts = try parseMultipart(request, body)
            #expect(["metadata"] == parts.map(\.name))
            try verifyHeaders(request, body)
        }

        let response = await client.updateArticle(articleId: Self.articleId, metadata: UpdateArticleMetadata(revision: Self.revision))

        guard case .success = response else {
            Issue.record("Unexpected response type: \(response)")
            return
        }
    }

    @Test func deleteArticle() async throws {
        let client = try await getAppleNewsServerAPIClient("", .noContent) { request, body in
            #expect(.DELETE == request.method)
            #expect("https://news-api.apple.com/articles/\(Self.articleId)" == request.url)
            #expect(nil == body)
            try verifyHeaders(request, body)
        }

        let response = await client.deleteArticle(articleId: Self.articleId)

        guard case .success = response else {
            Issue.record("Unexpected response type: \(response)")
            return
        }
    }

    @Test func searchArticlesInChannel() async throws {
        let client = try await getClientWithBody("resources/models/searchArticlesResponse.json") { request, body in
            #expect(.GET == request.method)
            let url = try #require(URLComponents(string: request.url))
            #expect("/channels/\(Self.channelId)/articles" == url.path)
            let queryItems = Dictionary(uniqueKeysWithValues: (url.queryItems ?? []).map { ($0.name, $0.value ?? "") })
            #expect(
                ["fromDate": "2025-11-01T00:00:00Z", "toDate": "2025-11-08T00:00:00Z", "pageSize": "1", "pageToken": "AoE/BTAwMzNiZTIx==", "sortDir": "DESC"] == queryItems)
            #expect(nil == body)
            try verifyHeaders(request, body)
        }

        let response = await client.searchArticlesInChannel(
            channelId: Self.channelId,
            fromDate: Date(timeIntervalSince1970: 1_761_955_200),
            toDate: Date(timeIntervalSince1970: 1_762_560_000),
            pageSize: 1,
            pageToken: "AoE/BTAwMzNiZTIx==",
            sortDirection: .descending
        )

        guard case .success(let searchResponse) = response else {
            Issue.record("Unexpected response type: \(response)")
            return
        }
        #expect(1 == searchResponse.articles.count)
        let article = try #require(searchResponse.articles.first)
        #expect(Self.articleId == article.id)
        #expect([] == article.links.sections)
        #expect(nil == article.isHidden)
        #expect(nil == article.isPaid)
        #expect(nil == article.maturityRating)
        #expect("https://news-api.apple.com/channels/\(Self.channelId)/articles?pageSize=1&pageToken=AoE/BTAwMzNiZTIx==" == searchResponse.links?.next)
        #expect("AoE/BTAwMzNiZTIx==" == searchResponse.meta?.nextPageToken)
        TestingUtility.confirmCodableInternallyConsistent(searchResponse)
    }

    @Test func searchArticlesInSection() async throws {
        let client = try await getClientWithBody("resources/models/searchArticlesResponse.json") { request, body in
            #expect(.GET == request.method)
            let url = try #require(URLComponents(string: request.url))
            #expect("/sections/\(Self.sectionId)/articles" == url.path)
            let queryItems = Dictionary(uniqueKeysWithValues: (url.queryItems ?? []).map { ($0.name, $0.value ?? "") })
            #expect(["pageSize": "1", "sortDir": "ASC"] == queryItems)
            #expect(nil == body)
            try verifyHeaders(request, body)
        }

        let response = await client.searchArticlesInSection(sectionId: Self.sectionId, pageSize: 1, sortDirection: .ascending)

        guard case .success(let searchResponse) = response else {
            Issue.record("Unexpected response type: \(response)")
            return
        }
        #expect([Self.articleId] == searchResponse.articles.map(\.id))
        #expect("AoE/BTAwMzNiZTIx==" == searchResponse.meta?.nextPageToken)
    }

    @Test func readSectionInformation() async throws {
        let client = try await getClientWithBody("resources/models/readSectionResponse.json") { request, body in
            #expect(.GET == request.method)
            #expect("https://news-api.apple.com/sections/\(Self.sectionId)" == request.url)
            #expect(nil == body)
            try verifyHeaders(request, body)
        }

        let response = await client.readSectionInformation(sectionId: Self.sectionId)

        guard case .success(let sectionResponse) = response else {
            Issue.record("Unexpected response type: \(response)")
            return
        }
        let section = sectionResponse.section
        #expect(UUID(uuidString: Self.sectionId) == section.id)
        #expect("Main" == section.name)
        #expect(section.isDefault)
        #expect("https://news-api.apple.com/channels/\(Self.channelId)" == section.links.channel)
        TestingUtility.confirmCodableInternallyConsistent(sectionResponse)
    }

    @Test func listAllSections() async throws {
        let client = try await getClientWithBody("resources/models/listSectionsResponse.json") { request, body in
            #expect(.GET == request.method)
            #expect("https://news-api.apple.com/channels/\(Self.channelId)/sections" == request.url)
            #expect(nil == body)
            try verifyHeaders(request, body)
        }

        let response = await client.listAllSections(channelId: Self.channelId)

        guard case .success(let sectionListResponse) = response else {
            Issue.record("Unexpected response type: \(response)")
            return
        }
        #expect(["Main", "Sports"] == sectionListResponse.sections.map(\.name))
        #expect([true, false] == sectionListResponse.sections.map(\.isDefault))
        TestingUtility.confirmCodableInternallyConsistent(sectionListResponse)
    }

    @Test func promoteArticlesInSection() async throws {
        let articleIds = [Self.articleId, "2027dd1b-2794-4b0a-b9dc-f7ee696411ff"]
        let client = try await getClientWithBody("resources/models/promoteArticlesResponse.json") { request, body in
            #expect(.POST == request.method)
            #expect("https://news-api.apple.com/sections/\(Self.sectionId)/promotedArticles" == request.url)
            #expect(["application/json"] == request.headers["Content-Type"])
            let requestBody = try #require(body)
            let data = try #require(try TestingUtility.readJsonObject(requestBody)["data"] as? [String: Any])
            #expect(articleIds == data["promotedArticles"] as? [String])
            try verifyHeaders(request, body)
        }

        let response = await client.promoteArticlesInSection(sectionId: Self.sectionId, promoteArticleRequest: PromoteArticleRequest(articleIds: articleIds))

        guard case .success(let promoteArticleResponse) = response else {
            Issue.record("Unexpected response type: \(response)")
            return
        }
        #expect(articleIds.map { "https://news-api.apple.com/articles/\($0)" } == promoteArticleResponse.promotedArticles)
        TestingUtility.confirmCodableInternallyConsistent(promoteArticleResponse)
    }

    @Test func apiErrorResponse() async throws {
        let body = try TestingUtility.readFile("resources/models/errorResponse.json")
        let client = try await getAppleNewsServerAPIClient(body, .conflict, nil, [("X-Request-Id", "abc123")])

        let response = await client.updateArticle(articleId: Self.articleId, metadata: UpdateArticleMetadata(revision: Self.revision))

        guard case .failure(let failure) = response else {
            Issue.record("Unexpected response type: \(response)")
            return
        }
        #expect(409 == failure.statusCode)
        #expect("WRONG_REVISION" == failure.rawApiError)
        #expect(APIError.wrongRevision == failure.apiError)
        #expect("The revision specified does not match the current revision." == failure.errorMessage)
        #expect(nil == failure.causedBy)
        #expect(2 == failure.errors.count)
        #expect(["data", "revision"] == failure.errors.first?.keyPath)
        #expect(nil == failure.errors.last?.code)
        #expect("SOMETHING_NEW" == failure.errors.last?.rawCode)
        #expect(["abc123"] == failure.headers["x-request-id"])
        #expect(["application/json"] == failure.headers["content-type"])
    }

    @Test func retryAfter() async throws {
        let client = try await getAppleNewsServerAPIClient("", .tooManyRequests, nil, [("Retry-After", "120")])

        let response = await client.createArticle(channelId: Self.channelId, article: Data(Self.document.utf8))

        guard case .failure(let failure) = response else {
            Issue.record("Unexpected response type: \(response)")
            return
        }
        #expect(429 == failure.statusCode)
        #expect(.seconds(120) == failure.retryAfter)
    }

    @Test func retryAfterIgnoresInvalidValues() async throws {
        for value in ["", "soon", "-5", "Wed, 21 Oct 2015 07:28:00 GMT"] {
            let client = try await getAppleNewsServerAPIClient("", .tooManyRequests, nil, [("Retry-After", value)])

            guard case .failure(let failure) = await client.readArticleInformation(articleId: Self.articleId) else {
                Issue.record("Unexpected response type")
                continue
            }
            #expect(nil == failure.retryAfter)
        }
    }

    @Test func unparseableErrorResponse() async throws {
        let client = try await getAppleNewsServerAPIClient("Internal Server Error", .internalServerError, nil)

        let response = await client.readArticleInformation(articleId: Self.articleId)

        guard case .failure(let failure) = response else {
            Issue.record("Unexpected response type: \(response)")
            return
        }
        #expect(500 == failure.statusCode)
        #expect(nil == failure.rawApiError)
        #expect(nil == failure.apiError)
        #expect([] == failure.errors)
    }

    @Test func decodingFailure() async throws {
        let client = try await getAppleNewsServerAPIClient("{}", .ok, nil)

        let response = await client.readArticleInformation(articleId: Self.articleId)

        guard case .failure(let failure) = response else {
            Issue.record("Unexpected response type: \(response)")
            return
        }
        #expect(nil == failure.statusCode)
        #expect(failure.causedBy is DecodingError)
        #expect([:] == failure.headers)
    }

    @Test func pathSegmentsArePercentEncoded() async throws {
        let client = try await getAppleNewsServerAPIClient("", .noContent) { request, body in
            #expect("https://news-api.apple.com/articles/a%2Fb%3Fc%23d%20e" == request.url)
            try verifyHeaders(request, body)
        }

        let response = await client.deleteArticle(articleId: "a/b?c#d e")

        guard case .success = response else {
            Issue.record("Unexpected response type: \(response)")
            return
        }
    }

    @Test func invalidPathSegmentsAreRejected() async throws {
        for articleId in ["", ".", ".."] {
            let client = try await getAppleNewsServerAPIClient("", .noContent) { _, _ in
                Issue.record("The request shouldn't be sent for the article ID \"\(articleId)\"")
            }

            guard case .failure(let failure) = await client.deleteArticle(articleId: articleId) else {
                Issue.record("Unexpected response type")
                continue
            }
            #expect(nil == failure.statusCode)
            #expect(nil == failure.causedBy)
        }
    }

    @Test func plusInQueryIsPercentEncoded() async throws {
        let client = try await getClientWithBody("resources/models/searchArticlesResponse.json") { request, body in
            #expect("https://news-api.apple.com/channels/\(Self.channelId)/articles?pageToken=a%2Bb" == request.url)
            let url = try #require(URLComponents(string: request.url))
            #expect(["a+b"] == url.queryItems?.map { $0.value ?? "" })
            try verifyHeaders(request, body)
        }

        let response = await client.searchArticlesInChannel(channelId: Self.channelId, pageToken: "a+b")

        guard case .success = response else {
            Issue.record("Unexpected response type: \(response)")
            return
        }
    }

    @Test func invalidCredentialsAreRejected() {
        #expect(throws: AppleNewsServerAPIClient.ConfigurationError.invalidConfiguration) {
            try AppleNewsServerAPIClient(apiKey: "", apiSecret: Self.apiSecret)
        }
        #expect(throws: AppleNewsServerAPIClient.ConfigurationError.invalidConfiguration) {
            try AppleNewsServerAPIClient(apiKey: Self.apiKey, apiSecret: "")
        }
        #expect(throws: AppleNewsServerAPIClient.ConfigurationError.invalidConfiguration) {
            try AppleNewsServerAPIClient(apiKey: Self.apiKey, apiSecret: "not base64!")
        }
    }

    @Test func authorizationHeaderSignsTheCanonicalRequest() async throws {
        let client = try AppleNewsServerAPIClient(apiKey: Self.apiKey, apiSecret: Self.apiSecret)
        let body = Data(#"{"data":{}}"#.utf8)

        let header = await client.makeAuthorizationHeader(
            method: .POST, url: "https://news-api.apple.com/articles/abc", contentType: "application/json", body: body, date: Date(timeIntervalSince1970: 1_425_524_427))

        // The canonical request is the method, URL, date, Content-Type and body, signed with the Base64-decoded secret.
        let canonicalRequest = Data(#"POSThttps://news-api.apple.com/articles/abc2015-03-05T03:00:27Zapplication/json{"data":{}}"#.utf8)
        let expectedSignature = Data(HMAC<SHA256>.authenticationCode(for: canonicalRequest, using: SymmetricKey(data: Data("test-api-secret".utf8)))).base64EncodedString()
        #expect("HHMAC; key=\(Self.apiKey); signature=\(expectedSignature); date=2015-03-05T03:00:27Z" == header)
    }

    @Test func authorizationHeaderWithoutBody() async throws {
        let client = try AppleNewsServerAPIClient(apiKey: Self.apiKey, apiSecret: Self.apiSecret)

        let header = await client.makeAuthorizationHeader(
            method: .GET, url: "https://news-api.apple.com/channels/abc", contentType: nil, body: nil, date: Date(timeIntervalSince1970: 1_425_524_427))

        let canonicalRequest = Data("GEThttps://news-api.apple.com/channels/abc2015-03-05T03:00:27Z".utf8)
        let expectedSignature = Data(HMAC<SHA256>.authenticationCode(for: canonicalRequest, using: SymmetricKey(data: Data("test-api-secret".utf8)))).base64EncodedString()
        #expect("HHMAC; key=\(Self.apiKey); signature=\(expectedSignature); date=2015-03-05T03:00:27Z" == header)
    }

    private func verifyArticle(_ article: Article) throws {
        #expect(Self.articleId == article.id)
        #expect("Example Article" == article.title)
        #expect("article" == article.type)
        #expect("https://apple.news/AExampleArticle" == article.shareURL)
        #expect(Self.revision == article.revision)
        #expect(Article.State.live == article.state)
        #expect("LIVE" == article.rawState)
        #expect(Article.AccessLevel.public == article.accessLevel)
        #expect(Article.MaturityRating.general == article.maturityRating)
        #expect(article.isCandidateToBeFeatured)
        #expect(!article.isSponsored)
        #expect(false == article.isHidden)
        #expect("By Jane Appleseed" == article.accessoryText)
        #expect([Warning(message: "The component has no text.", keyPath: ["components", "1", "text"])] == article.warnings)
        let document = try TestingUtility.readJsonObject(try #require(article.document))
        #expect("example-article" == document["identifier"] as? String)
        #expect("https://news-api.apple.com/channels/\(Self.channelId)" == article.links.channel)
        #expect(["https://news-api.apple.com/sections/\(Self.sectionId)"] == article.links.sections)
    }

    // Checks the common headers, and that the signature covers the Content-Type and the body that were sent.
    private func verifyHeaders(_ request: HTTPClientRequest, _ body: Data?) throws {
        #expect(["apple-news-server-library/swift/1.0.0"] == request.headers["User-Agent"])
        #expect(["application/json"] == request.headers["Accept"])
        let authorization = try #require(request.headers["Authorization"].first)
        let fields = Dictionary(
            uniqueKeysWithValues: authorization.split(separator: ";").dropFirst().compactMap { field -> (String, String)? in
                let pair = field.trimmingCharacters(in: .whitespaces).split(separator: "=", maxSplits: 1)
                return pair.count == 2 ? (String(pair[0]), String(pair[1])) : nil
            })
        #expect(authorization.hasPrefix("HHMAC; "))
        #expect(Self.apiKey == fields["key"])
        let date = try #require(fields["date"])
        var canonicalRequest = Data((request.method.rawValue + request.url + date).utf8)
        if let body {
            canonicalRequest.append(Data(try #require(request.headers["Content-Type"].first).utf8))
            canonicalRequest.append(body)
        }
        let expectedSignature = Data(HMAC<SHA256>.authenticationCode(for: canonicalRequest, using: SymmetricKey(data: Data("test-api-secret".utf8)))).base64EncodedString()
        #expect(expectedSignature == fields["signature"])
    }

    private struct MultipartPart {
        let name: String
        let fileName: String?
        let contentType: String
        let body: Data
    }

    // Splits a multipart/form-data body into its parts.
    private func parseMultipart(_ request: HTTPClientRequest, _ body: Data?) throws -> [MultipartPart] {
        let contentType = try #require(request.headers["Content-Type"].first)
        #expect(contentType.hasPrefix("multipart/form-data; boundary="))
        let boundary = String(contentType.dropFirst("multipart/form-data; boundary=".count))
        let text = String(decoding: try #require(body), as: UTF8.self)
        #expect(text.hasSuffix("--\(boundary)--\r\n"))
        return try text.components(separatedBy: "--\(boundary)").dropFirst().dropLast().map { rawPart in
            let sections = rawPart.components(separatedBy: "\r\n\r\n")
            let headers = sections[0].components(separatedBy: "\r\n").filter { !$0.isEmpty }
            var content = sections.dropFirst().joined(separator: "\r\n\r\n")
            // Each part ends with a line break before the next boundary. Swift treats "\r\n" as one Character.
            if content.hasSuffix("\r\n") {
                content.removeLast()
            }
            let disposition = try #require(headers.first { $0.hasPrefix("Content-Disposition: ") })
            let partContentType = try #require(headers.first { $0.hasPrefix("Content-Type: ") })
            func parameter(_ key: String) -> String? {
                disposition.components(separatedBy: "; ").first { $0.hasPrefix("\(key)=") }.map {
                    String($0.dropFirst(key.count + 1)).trimmingCharacters(in: CharacterSet(charactersIn: "\""))
                }
            }
            return MultipartPart(
                name: try #require(parameter("name")),
                fileName: parameter("filename"),
                contentType: String(partContentType.dropFirst("Content-Type: ".count)),
                body: Data(content.utf8)
            )
        }
    }

    private func getClientWithBody(_ path: String, _ requestVerifier: @escaping RequestVerifier) async throws -> AppleNewsServerAPIClient {
        let body = try TestingUtility.readFile(path)
        return try await getAppleNewsServerAPIClient(body, .ok, requestVerifier)
    }

    private func getAppleNewsServerAPIClient(
        _ body: String,
        _ status: HTTPResponseStatus,
        _ requestVerifier: RequestVerifier?,
        _ responseHeaders: [(String, String)] = []
    ) async throws -> AppleNewsServerAPIClient {
        let client = try AppleNewsServerAPIClient(apiKey: Self.apiKey, apiSecret: Self.apiSecret)
        await client.setExecuteRequestOverride { request, requestBody in
            try requestVerifier.map { try $0(request, requestBody) }
            let headers = [("Content-Type", "application/json")] + responseHeaders
            let bufferedBody = HTTPClientResponse.Body.bytes(.init(string: body))
            return HTTPClientResponse(version: .http1_1, status: status, headers: HTTPHeaders(headers), body: bufferedBody)
        }
        return client
    }
}
