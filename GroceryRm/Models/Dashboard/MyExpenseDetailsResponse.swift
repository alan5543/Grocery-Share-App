//
//  MyExpenseDetailsResponse.swift
//  GroceryRm
//
//  Created by Alan Yang on 30/3/2025.
//

import Foundation

// Top-level response
struct ExpenseDetailResponse: Codable {
    let group_id: String
    let year: Int
    let month: Int
    let expenses: [ExpenseDetailEntry]
}

// Individual expense detail
struct ExpenseDetailEntry: Codable, Identifiable {
    let id: String
    let receipt_item: ExpenseDetailReceiptItem
    let amount: String
    let receipt_name: String
    let purchase_date: String
}

// Receipt item details
struct ExpenseDetailReceiptItem: Codable {
    let id: String
    let receipt: String
    let category: ExpenseDetailCategory
    let name: String
    let general_name: String
    let quantity: Double
    let price: String
    let actual_price: String
    let added_at: String
    let splits: [ExpenseDetailSplit]
}

// Category details
struct ExpenseDetailCategory: Codable {
    let id: String
    let group: String
    let name: String
    let is_default: Bool
    let created_at: String
}

// Split details
struct ExpenseDetailSplit: Codable, Identifiable {
    let id: String
    let receipt_item: String
    let group_member: ExpenseDetailMember
    let amount: String
    let paid_by: ExpenseDetailMember
    let created_at: String
}

// Group member details
struct ExpenseDetailMember: Codable, Identifiable {
    let id: String
    let group: String
    let user: Int
    let name: String
    let icon: String
    let joined_at: String
}
