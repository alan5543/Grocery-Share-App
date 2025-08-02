//
//  ReceiptModels.swift
//  GroceryRm
//
//  Created by Alan Yang on 31/3/2025.
//

import Foundation

// Receipt Preview Response (from image upload)
struct ReceiptPreviewResponse: Codable {
    let name: String
    let total_amount: Double
    let subtotal: Double
    let tax_amount: Double
    let tax_rate: Double
    let discount_amount: Double
    let discount_rate: Double
    let purchase_date: String
    let items: [ReceiptItem]
    let error: String?
}

// Receipt Item (used in both preview and confirmation)
struct ReceiptItem: Codable, Identifiable {
    var id: String { "\(name)-\(general_name)-\(price)" } // Unique combination
    var name: String
    var general_name: String
    var quantity: Double
    var price: Double
    var actual_price: Double
    var category: String
    var split_method: String? // "EVENLY" or "BY_USER"
    var split_user_id: String? // For BY_USER
    var paid_by_id: String? // Set for the entire receipt
}

// Receipt Confirmation Request (sent to confirm API)
struct ReceiptConfirmationRequest: Codable {
    let name: String
    let total_amount: Double
    let subtotal: Double
    let tax_amount: Double
    let tax_rate: Double
    let discount_amount: Double
    let discount_rate: Double
    let purchase_date: String
    let items: [ReceiptItem]
    let error: String?
}

// Receipt Confirmation Response (returned after confirm API)
struct ReceiptConfirmationResponse: Codable {
    let id: String
    let group: String
    let name: String
    let total_amount: String
    let subtotal: String
    let tax_amount: String
    let tax_rate: String
    let discount_amount: String
    let discount_rate: String
    let purchase_date: String
    let uploaded_by: Int
    let error: String?
    let created_at: String
    let updated_at: String
    let items: [ConfirmedReceiptItem]
}

struct ConfirmedReceiptItem: Codable {
    let id: String
    let receipt: String
    let category: PurchaseCategory
    let name: String
    let general_name: String
    let quantity: Double
    let price: String
    let actual_price: String
    let added_at: String
    let splits: [ReceiptSplit]
}

struct ReceiptSplit: Codable {
    let id: String
    let receipt_item: String
    let group_member: GroupMember
    let amount: String
    let paid_by: GroupMember
    let created_at: String
}
