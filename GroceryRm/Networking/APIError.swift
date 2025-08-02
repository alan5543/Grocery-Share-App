//
//  APIError.swift
//  GroceryRm
//
//  Created by Alan Yang on 29/3/2025.
//

import Foundation

enum APIError: Error, LocalizedError {
    case unauthorized
    case badRequest
    case forbidden
    case notFound
    case serverError(Int)
    case invalidResponse
    case decodingError(Error)

    var errorDescription: String? {
        switch self {
        case .unauthorized:
            return "Your session has expired. Please log in again."
        case .badRequest:
            return "Bad request. Please check your input."
        case .forbidden:
            return "You don't have permission to perform this action."
        case .notFound:
            return "Resource not found."
        case .serverError(let statusCode):
            return "Server error: \(statusCode)"
        case .invalidResponse:
            return "Invalid response from the server."
        case .decodingError(let error):
            return "Failed to decode response: \(error.localizedDescription)"
        }
    }
}
