//
//  MultipartFormData.swift
//  AppleNewsServerLibrary
//
//  Created by Axel Martinez on 30/12/26.
//

import Foundation

// A multipart/form-data request body, used by the Create an Article and Update an Article endpoints.
struct MultipartFormData: Sendable {

    private struct Part: Sendable {
        let name: String
        let fileName: String?
        let contentType: String
        let data: Data
    }

    let boundary: String
    private var parts: [Part] = []

    init(boundary: String = UUID().uuidString) {
        self.boundary = boundary
    }

    // The value of the Content-Type header for this body.
    var contentType: String {
        "multipart/form-data; boundary=\(boundary)"
    }

    mutating func append(name: String, fileName: String? = nil, contentType: String, data: Data) {
        parts.append(Part(name: name, fileName: fileName, contentType: contentType, data: data))
    }

    // Adds a part for each resource, named after its file name as the API requires.
    mutating func append(_ resources: [ArticleResource]) {
        for resource in resources {
            append(name: resource.fileName, fileName: resource.fileName, contentType: resource.contentType, data: resource.data)
        }
    }

    mutating func appendJSON<T: Encodable>(name: String, value: T) throws {
        append(name: name, contentType: "application/json", data: try getJsonEncoder().encode(value))
    }

    func encoded() -> Data {
        var body = Data()
        
        for part in parts {
            var disposition = "form-data; name=\"\(part.name)\""
            if let fileName = part.fileName {
                disposition += "; filename=\"\(fileName)\""
            }
            body.append(Data("--\(boundary)\r\n".utf8))
            body.append(Data("Content-Type: \(part.contentType)\r\n".utf8))
            body.append(Data("Content-Disposition: \(disposition)\r\n\r\n".utf8))
            body.append(part.data)
            body.append(Data("\r\n".utf8))
        }
        
        body.append(Data("--\(boundary)--\r\n".utf8))
        
        return body
    }
}
