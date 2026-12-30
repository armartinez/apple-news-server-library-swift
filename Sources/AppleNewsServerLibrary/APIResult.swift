//
//  APIResult.swift
//  AppleNewsServerLibrary
//
//  Created by Axel Martinez on 30/12/26.
//

public enum APIResult<T: Sendable>: Sendable {
    case success(response: T)
    case failure(APIFailure)
}
