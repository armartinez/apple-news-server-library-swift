//
//  APIError.swift
//  AppleNewsServerLibrary
//
//  Created by Axel Martinez on 30/12/26.
//

///The error codes the Apple News API returns.
///
///[Code](https://developer.apple.com/documentation/applenewsapi/code)
public enum APIError: String, Decodable, Encodable, Hashable, Sendable {
    ///The API key specified in the `Authorization` header does not exist.
    case apiKeyNotFound = "API_KEY_NOT_FOUND"

    ///A country code for publishing or updating the article is not supported by your channel.
    case articleTerritoryNotAllowed = "ARTICLE_TERRITORY_NOT_ALLOWED"

    ///The section you specified does not exist.
    case doesNotExist = "DOES_NOT_EXIST"

    ///Two `Authorization` elements with the same scheme were supplied.
    case duplicateAuthElement = "DUPLICATE_AUTH_ELEMENT"

    ///You tried to access a resource that your API key does not have permission to access.
    case forbidden = "FORBIDDEN"

    ///The section URL has the wrong hostname or port.
    case incorrectHost = "INCORRECT_HOST"

    case invalid = "INVALID"

    ///The `Authorization` header parameters were not parseable as key-value pairs separated by semicolons.
    case invalidAuthFormat = "INVALID_AUTH_FORMAT"

    ///The first part of the `Authorization` header was not “`HHMAC`”.
    case invalidAuthScheme = "INVALID_AUTH_SCHEME"

    ///The body of the request is not encoded with the encoding specified in `Content-Encoding`.
    case incorrectEncoding = "INCORRECT_ENCODING"

    ///The JSON specified in the request cannot be parsed as JSON.
    case invalidJSON = "INVALID_JSON"

    ///The section URL has a section ID that is not a valid UUID.
    case invalidResourceID = "INVALID_RESOURCE_ID"

    ///The path in the section URL does not start with `/sections/`.
    case invalidResourceType = "INVALID_RESOURCE_TYPE"

    ///The section URL must have the `https` scheme.
    case invalidScheme = "INVALID_SCHEME"

    ///The value specified for `field_name` is not of the correct type for that field.
    case invalidType = "INVALID_TYPE"

    ///The section URL you specified is not a valid URL.
    case invalidURL = "INVALID_URL"

    ///The HTTP method you specified is not valid for this URL.
    case methodNotAllowed = "METHOD_NOT_ALLOWED"

    ///The date field specified in the `Authorization` header was not within 5 minutes of the server’s time.
    case dateNotRecent = "DATE_NOT_RECENT"

    ///A required field is missing. The key path indicates the field that was not supplied in the request.
    case missing = "MISSING"

    ///The key field was empty in the `Authorization` header.
    case missingAPIKeyID = "MISSING_API_KEY_ID"

    ///The section URL is missing the `section_id` UUID.
    case missingResourceID = "MISSING_RESOURCE_ID"

    ///The signature field was empty in the `Authorization` header.
    case missingSignature = "MISSING_SIGNATURE"

    ///The date field was empty in the `Authorization` header.
    case missingDate = "MISSING_DATE"

    ///The `size` parameter is not an integer greater than or equal to zero.
    case mimePartInvalidSize = "MIME_PART_INVALID_SIZE"

    ///The `Accept` header, if specified, must allow `application/json`.
    case notAcceptable = "NOT_ACCEPTABLE"

    case notFound = "NOT_FOUND"

    case notAllowed = "NOT_ALLOWED"

    ///The `Content-Type` value specified is not supported by the specified endpoint.
    case unsupportedMediaType = "UNSUPPORTED_MEDIA_TYPE"

    ///The encoding specified in `Content-Type` or `Content-Transfer-Encoding` is not supported.
    case unsupportedEncoding = "UNSUPPORTED_ENCODING"

    ///The `Authorization` header was not set.
    case unauthorized = "UNAUTHORIZED"

    ///The `key` field in the `Authorization` header was not a UUID.
    case invalidAPIKeyFormat = "INVALID_API_KEY_FORMAT"

    ///An article with the same title was published to the same channel within the last 24 hours.
    case duplicateArticleFound = "DUPLICATE_ARTICLE_FOUND"

    ///A parameter was supplied twice in the `Authorization` header.
    case duplicateAuthParameter = "DUPLICATE_AUTH_PARAMETER"

    ///The date field specified in the `Authorization` header was not in ISO 8601 format.
    case invalidDateFormat = "INVALID_DATE_FORMAT"

    ///The JSON in the Apple News Format document (`article.json`) is invalid. Test with News Preview first.
    case invalidDocument = "INVALID_DOCUMENT"

    ///The request body cannot be parsed as valid MIME-multipart.
    case invalidMIMEMultipart = "INVALID_MIME_MULTIPART"

    ///The specified MIME part is larger than 20 MB.
    case mimePartTooLarge = "MIME_PART_TOO_LARGE"

    ///The MIME part took too long to load from the request body.
    case mimePartTooSlow = "MIME_PART_TOO_SLOW"

    ///The `size` specified does not match the actual size of the MIME part.
    case mimePartIncorrectSize = "MIME_PART_INCORRECT_SIZE"

    ///The image is either a bad image or has an invalid format.
    case failedToParseImage = "FAILED_TO_PARSE_IMAGE"

    ///This channel is currently only allowed to publish preview articles, but `isPreview` is `false`.
    case onlyPreviewAllowed = "ONLY_PREVIEW_ALLOWED"

    ///This channel is currently not allowed to publish articles.
    case publishingNotAllowed = "PUBLISHING_NOT_ALLOWED"

    ///A country code for publishing or updating the article is invalid.
    case invalidArticleTerritory = "INVALID_ARTICLE_TERRITORY"

    ///The request body is too large. The maximum size allowed is 500 MB.
    case requestBodyTooLarge = "REQUEST_BODY_TOO_LARGE"

    ///More than 500 articles are not allowed in `isPreview` mode.
    case tooManyPreviewArticles = "TOO_MANY_PREVIEW_ARTICLES"

    ///Your channel does not support `videoURL` in articles.
    case videoURLNotAllowed = "VIDEO_URL_NOT_ALLOWED"

    ///The revision specified does not match the current revision, most likely because the article has been updated by another call.
    case wrongRevision = "WRONG_REVISION"

    ///The `signature` field given by the client did not match the signature computed by the server.
    case wrongSignature = "WRONG_SIGNATURE"
}
