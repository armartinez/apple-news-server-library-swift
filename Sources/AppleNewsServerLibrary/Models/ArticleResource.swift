//
//  ArticleResource.swift
//  AppleNewsServerLibrary
//
//  Created by Axel Martinez on 30/12/26.
//

import Foundation

///A file that an Apple News Format document references with a `bundle://` URL, such as an image or a font.
///
///The resource is sent as its own part of a Create an Article or Update an Article request.
///
///[Create an Article](https://developer.apple.com/documentation/applenewsapi/post-channels-_channelid_-articles)
public struct ArticleResource: Hashable, Sendable {

    public init(fileName: String, contentType: String = "application/octet-stream", data: Data) {
        self.fileName = fileName
        self.contentType = contentType
        self.data = data
    }

    ///The path of the `bundle://` URL that references the resource in the document.
    ///
    ///For example, a document that references `bundle://logo.png` needs a resource with the file name `logo.png`.
    public var fileName: String

    ///The content type of the resource.
    ///
    ///Images can be `image/jpeg`, `image/png`, `image/gif` or `application/octet-stream`. Fonts are `application/octet-stream`.
    public var contentType: String

    ///The content of the resource.
    public var data: Data
}
