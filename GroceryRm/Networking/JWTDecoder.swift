// Sources/Networking/JWTDecoder.swift
import Foundation

struct JWTDecoder {
    struct JWTClaims: Codable {
        let exp: Int  // Expiration time as a Unix timestamp
    }

    static func isTokenExpired(_ token: String) throws -> Bool {
        // Split the JWT into its parts (header, payload, signature)
        let components = token.split(separator: ".")
        guard components.count == 3 else {
            throw JWTError.invalidFormat
        }

        // Decode the payload (second part)
        let payload = String(components[1])
        let base64 = payload
            .replacingOccurrences(of: "-", with: "+")
            .replacingOccurrences(of: "_", with: "/")
            .padding(toLength: ((payload.count + 3) / 4) * 4, withPad: "=", startingAt: 0)

        guard let data = Data(base64Encoded: base64) else {
            throw JWTError.base64DecodingFailed
        }

        let claims = try JSONDecoder().decode(JWTClaims.self, from: data)
        let expirationDate = Date(timeIntervalSince1970: TimeInterval(claims.exp))
        return expirationDate < Date()
    }
}

enum JWTError: Error, LocalizedError {
    case invalidFormat
    case base64DecodingFailed

    var errorDescription: String? {
        switch self {
        case .invalidFormat:
            return "Invalid JWT format: token must have 3 parts separated by dots."
        case .base64DecodingFailed:
            return "Failed to decode base64 payload of JWT."
        }
    }
}
