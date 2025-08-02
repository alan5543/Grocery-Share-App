//
//  User.swift
//  GroceryRm
//
//  Created by Alan Yang on 29/3/2025.
//

import Foundation

struct User: Codable, Identifiable {
    let id: Int
    let username: String
    let email: String
}
