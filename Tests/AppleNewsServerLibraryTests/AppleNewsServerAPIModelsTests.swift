//
//  AppleNewsServerAPIModelsTests.swift
//  AppleNewsServerLibrary
//
//  Created by Axel Martinez on 30/12/26.
//

import Foundation
import Testing

@testable import AppleNewsServerLibrary

struct AppleNewsServerAPIModelsTests {

    @Test func articleKeepsUnknownState() throws {
        let body = try TestingUtility.readFile("resources/models/articleResponse.json").replacingOccurrences(of: "\"LIVE\"", with: "\"SOMETHING_NEW\"")
        let articleResponse = try getJsonDecoder().decode(ArticleResponse.self, from: Data(body.utf8))
        #expect(nil == articleResponse.article.state)
        #expect("SOMETHING_NEW" == articleResponse.article.rawState)

        let encoded = try TestingUtility.readJsonObject(try getJsonEncoder().encode(articleResponse.article))
        #expect("SOMETHING_NEW" == encoded["state"] as? String)
    }

    @Test func articleStateSetter() throws {
        let body = try TestingUtility.readFile("resources/models/articleResponse.json")
        var article = try getJsonDecoder().decode(ArticleResponse.self, from: Data(body.utf8)).article

        article.state = .takenDown
        #expect(Article.State.takenDown == article.state)
        #expect("TAKEN_DOWN" == article.rawState)

        article.state = nil
        #expect("TAKEN_DOWN" == article.rawState)

        article.maturityRating = nil
        #expect(nil == article.rawMaturityRating)
        TestingUtility.confirmCodableInternallyConsistent(article)
    }

    @Test func updateArticleMetadataEncodesAllFields() throws {
        let metadata = UpdateArticleMetadata(
            revision: "AAAAAAAAAAAAAAAAAAAAAA==",
            isPreview: false,
            isSponsored: true,
            isHidden: false,
            isCandidateToBeFeatured: true,
            maturityRating: .kids,
            accessLevel: .protected,
            links: ArticleLinksRequest(sections: ["https://news-api.apple.com/sections/9a8b7c6d-5e4f-4a3b-8c2d-1e0f9a8b7c6d"]),
            accessoryText: "By Jane Appleseed",
            targetTerritoryCountryCodes: ["AU"]
        )

        let encoded = try TestingUtility.readJsonObject(try getJsonEncoder().encode(metadata))
        #expect("AAAAAAAAAAAAAAAAAAAAAA==" == encoded["revision"] as? String)
        #expect(false == encoded["isPreview"] as? Bool)
        #expect(true == encoded["isSponsored"] as? Bool)
        #expect("KIDS" == encoded["maturityRating"] as? String)
        #expect("PROTECTED" == encoded["accessLevel"] as? String)
        #expect("By Jane Appleseed" == encoded["accessoryText"] as? String)
        #expect(["AU"] == encoded["targetTerritoryCountryCodes"] as? [String])
        let links = try #require(encoded["links"] as? [String: Any])
        #expect(["https://news-api.apple.com/sections/9a8b7c6d-5e4f-4a3b-8c2d-1e0f9a8b7c6d"] == links["sections"] as? [String])
        TestingUtility.confirmCodableInternallyConsistent(metadata)
    }

    @Test func createArticleMetadataOmitsMissingFields() throws {
        let metadata = CreateArticleMetadata(isPreview: true)

        let encoded = try TestingUtility.readJsonObject(try getJsonEncoder().encode(metadata))
        #expect(["isPreview"] == Array(encoded.keys))
        TestingUtility.confirmCodableInternallyConsistent(metadata)
    }

    @Test func errorResponse() throws {
        let body = try TestingUtility.readBytes("resources/models/errorResponse.json")
        let errorResponse = try getJsonDecoder().decode(ErrorResponse.self, from: body)
        #expect(2 == errorResponse.errors.count)
        let error = try #require(errorResponse.errors.first)
        #expect(APIError.wrongRevision == error.code)
        #expect("WRONG_REVISION" == error.rawCode)
        #expect(409 == error.status)
        #expect(["data", "revision"] == error.keyPath)
        #expect("AAAAAAAAAAAAAAAAAAAAAA==" == error.value)
        #expect("The revision specified does not match the current revision." == error.message)
        #expect(nil == errorResponse.errors.last?.code)
        #expect("SOMETHING_NEW" == errorResponse.errors.last?.rawCode)
        TestingUtility.confirmCodableInternallyConsistent(errorResponse)

        let encoded = try TestingUtility.readJsonObject(try getJsonEncoder().encode(error))
        #expect("WRONG_REVISION" == encoded["code"] as? String)
        #expect(["data", "revision"] == encoded["keyPath"] as? [String])
    }

    @Test func errorDetailCodeSetter() {
        var error = ErrorDetail(code: .notFound, status: 404)
        #expect("NOT_FOUND" == error.rawCode)

        error.code = .forbidden
        #expect(APIError.forbidden == error.code)
        #expect("FORBIDDEN" == error.rawCode)

        error.code = nil
        #expect("FORBIDDEN" == error.rawCode)
    }

    @Test func promoteArticleRequestEncoding() throws {
        let request = PromoteArticleRequest(articleIds: ["1f2e3d4c-5b6a-4978-8a9b-0c1d2e3f4a5b"])

        let encoded = try TestingUtility.readJsonObject(try getJsonEncoder().encode(request))
        #expect(["1f2e3d4c-5b6a-4978-8a9b-0c1d2e3f4a5b"] == encoded["promotedArticles"] as? [String])
        TestingUtility.confirmCodableInternallyConsistent(request)
    }

    @Test func throttling() throws {
        let throttling = Throttling(estimatedDelayInSeconds: 0, quotaAvailable: 10)
        #expect(!throttling.isThrottled)
        #expect(0 == throttling.queueSize)
        TestingUtility.confirmCodableInternallyConsistent(Meta(throttling: throttling))
    }
}
