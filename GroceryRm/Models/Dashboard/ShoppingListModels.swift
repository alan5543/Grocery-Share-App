//
//  ShoppingListModels.swift
//  GroceryRm
//
//  Created by Alan Yang on 31/3/2025.
//

import Foundation

struct ShoppingList: Codable, Identifiable {
    let id: String
    let group: String
    let name: String
    let created_by: Int
    let created_at: String
    let updated_at: String
    var items: [ShoppingListItem] // Change 'let' to 'var'
}

struct ShoppingListItem: Codable, Identifiable {
    let id: String
    let shopping_list: String
    let name: String
    let quantity: Int
    let is_purchased: Bool
    let added_by: User
    let added_at: String
    let purchased_at: String?
    let memo: String? // new added
    let position: Int  // Add position field
}


struct ShoppingListDeleteResponse: Codable {
    let message: String
}

struct ShoppingListReorderResponse: Codable {
    let message: String
}

struct ShoppingGroupReorderResponse: Codable {
    let message: String
}
