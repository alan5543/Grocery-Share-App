//
//  TokenResponse.swift
//  GroceryRm
//
//  Created by Alan Yang on 29/3/2025.
//

import Foundation

struct TokenResponse: Codable {
    let access: String
    let refresh: String
    let user: User?
}
