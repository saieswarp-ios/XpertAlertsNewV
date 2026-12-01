//
//  APIClientError.swift
//  XpertAlertsNewV
//
//  Created by IOS DEV on 20/11/26.
//

import Foundation

enum APIClientError: LocalizedError {
    case invalidURL
    case serverNotFound
    case serverError(Int)

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid API URL. Please check the URL."

        case .serverNotFound:
            return "Server endpoint not found. Please check the API URL."

        case .serverError(let statusCode):
            return "Server error (\(statusCode)). Please try again later."
        }
    }
}
