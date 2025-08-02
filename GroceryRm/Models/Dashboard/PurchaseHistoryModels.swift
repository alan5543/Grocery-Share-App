//
//  PurchaseHistoryModels.swift
//  GroceryRm
//
//  Created by Alan Yang on 31/3/2025.
//

import Foundation

struct PurchaseHistoryResponse: Codable {
    let group_id: String
    let view: String
    let total_items: Int
    let total_spent: Double
    let items: [PurchaseHistoryItem]
    let pagination: PurchasePagination
}

struct PurchaseHistoryItem: Codable, Identifiable {
    let id: String
    let name: String
    let general_name: String
    let price: String
    let actual_price: String
    let quantity: Double
    let category: PurchaseCategory
    let receipt_name: String
    let purchase_date: String

    var priceAsDouble: Double {
        Double(price) ?? 0.0
    }
}

struct PurchaseCategory: Codable, Identifiable, Equatable {
    let id: String
    let group: String
    let name: String
    let is_default: Bool
    let created_at: String
    
    // Implement Equatable by defining the == function
        static func == (lhs: PurchaseCategory, rhs: PurchaseCategory) -> Bool {
            return lhs.id == rhs.id &&
                   lhs.group == rhs.group &&
                   lhs.name == rhs.name &&
                   lhs.is_default == rhs.is_default &&
                   lhs.created_at == rhs.created_at
        }
}

struct PurchasePagination: Codable {
    let current_page: Int
    let page_size: Int
    let total_pages: Int
    let next: String?
    let previous: String?
}
