// Sources/Networking/APIClient.swift
import Foundation

class APIClient {
    static let shared = APIClient()
    private let session: URLSession
    private weak var appState: AppState?

    private init() {
        let configuration = URLSessionConfiguration.default
        self.session = URLSession(configuration: configuration)
    }

    func configure(with appState: AppState) {
        self.appState = appState
    }

    func request<T: Codable>(_ url: URL, method: String, body: Data? = nil, requiresAuth: Bool = true) async throws -> T {
        var accessToken: String?
        if requiresAuth {
            let token = KeychainManager.shared.getAccessToken()
            if token == nil || (token != nil && (try? JWTDecoder.isTokenExpired(token!)) == true) {
                // Access token is missing or expired, attempt to refresh
                try await refreshToken()
            }
            
            // Get the updated access token after potential refresh
            guard let updatedToken = KeychainManager.shared.getAccessToken() else {
                logout()
                throw APIError.unauthorized
            }
            accessToken = updatedToken
        }

        var request = URLRequest(url: url)
        request.httpMethod = method
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        if let accessToken = accessToken {
            request.setValue("Bearer \(accessToken)", forHTTPHeaderField: "Authorization")
        }

        if let body = body {
            request.httpBody = body
        }

        let (data, response) = try await session.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIError.invalidResponse
        }

        switch httpResponse.statusCode {
        case 200...299:
            return try JSONDecoder().decode(T.self, from: data)
        case 401:
            if requiresAuth {
                try await refreshToken()
                // Retry the request with the new token
                return try await self.request(url, method: method, body: body, requiresAuth: true)
            } else {
                throw APIError.unauthorized
            }
        case 400:
            throw APIError.badRequest
        case 403:
            throw APIError.forbidden
        case 404:
            throw APIError.notFound
        default:
            throw APIError.serverError(httpResponse.statusCode)
        }
    }
    
    
    // New method for multipart form-data requests
        func requestWithMultipart<T: Codable>(_ url: URL, method: String, boundary: String, body: Data, requiresAuth: Bool = true) async throws -> T {
            var accessToken: String?
            if requiresAuth {
                let token = KeychainManager.shared.getAccessToken()
                if token == nil || (token != nil && (try? JWTDecoder.isTokenExpired(token!)) == true) {
                    // Access token is missing or expired, attempt to refresh
                    try await refreshToken()
                }
                
                // Get the updated access token after potential refresh
                guard let updatedToken = KeychainManager.shared.getAccessToken() else {
                    logout()
                    throw APIError.unauthorized
                }
                accessToken = updatedToken
            }

            var request = URLRequest(url: url)
            request.httpMethod = method
            request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")

            if let accessToken = accessToken {
                request.setValue("Bearer \(accessToken)", forHTTPHeaderField: "Authorization")
            }

            request.httpBody = body

            let (data, response) = try await session.data(for: request)
            
            // Print raw data as string
//            if let jsonString = String(data: data, encoding: .utf8) {
//                print("Response JSON:\n\(jsonString)")
//            } else {
//                print("Could not convert data to string")
//            }

            
            guard let httpResponse = response as? HTTPURLResponse else {
                throw APIError.invalidResponse
            }

            switch httpResponse.statusCode {
            case 200...299:
                return try JSONDecoder().decode(T.self, from: data)
            case 401:
                if requiresAuth {
                    try await refreshToken()
                    // Retry the request with the new token
                    return try await self.requestWithMultipart(url, method: method, boundary: boundary, body: body, requiresAuth: true)
                } else {
                    throw APIError.unauthorized
                }
            case 400:
                throw APIError.badRequest
            case 403:
                throw APIError.forbidden
            case 404:
                throw APIError.notFound
            default:
                throw APIError.serverError(httpResponse.statusCode)
            }
        }

    private func refreshToken() async throws {
        // Check if we have a refresh token
        guard let refreshToken = KeychainManager.shared.getRefreshToken() else {
            logout()
            throw APIError.unauthorized
        }

        let url = URL(string: Constants.apiBaseURL + "auth/token/refresh/")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        let body = try JSONEncoder().encode(["refresh": refreshToken])
        request.httpBody = body

        let (data, response) = try await session.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse else {
            logout()
            throw APIError.invalidResponse
        }

        switch httpResponse.statusCode {
        case 200...299:
            print(data)
            let tokenResponse = try JSONDecoder().decode(RefreshAccessTokenResponse.self, from: data)
            print(tokenResponse)
            KeychainManager.shared.saveAccessToken(tokenResponse.access)
        default:
            // If the refresh token is invalid or expired, log out
            logout()
            throw APIError.unauthorized
        }
    }

    private func logout() {
//        await MainActor.run {
////            KeychainManager.shared.deleteTokens()
//            appState?.logout()
//        }
        appState?.logout()
    }
}
