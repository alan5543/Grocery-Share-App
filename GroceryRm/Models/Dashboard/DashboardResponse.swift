//
//  DashboardResponse.swift
//  GroceryRm
//
//  Created by Alan Yang on 30/3/2025.
//

import Foundation

struct DashboardResponse: Codable {
    let group_id: String // Changed to String to match API response
    let my_member_id: String // new added
    let year: Int
    let month: Int
    let my_total_expense: Double
    let charts: Charts
    let group_expenses: GroupExpenses
    let debts: [Debt]
}

struct Charts: Codable {
    let seven_day_expenses: [DailyExpense]
    let monthly_expenses: [MonthlyExpense]
    let category_expenses: [CategoryExpense]
}

struct DailyExpense: Codable {
    let date: String
    let total_expense: String
    
    var expenseValue: Double { Double(total_expense) ?? 0.0 }
}

struct MonthlyExpense: Codable, Identifiable {
    let year: Int
    let month: Int
    let total_expense: String
    
    var expenseValue: Double { Double(total_expense) ?? 0.0 }
    var id: String { "\(year)-\(month)" } // Unique ID based on year and month
}

struct CategoryExpense: Codable {
    let category: Category
    let total_expense: String
    
    var expenseValue: Double { Double(total_expense) ?? 0.0 }
}

struct Category: Codable {
    let id: String // Changed to String to match API response
    let group: String // Changed to String to match API response
    let name: String
    let is_default: Bool
    let created_at: String
}

struct GroupExpenses: Codable {
    let total: Double
    let members: [MemberExpense]
}

struct MemberExpense: Codable, Identifiable {
    let group_member: GroupMember
    let total_expense: String
    
    var expenseValue: Double { Double(total_expense) ?? 0.0 }
    var id: String { group_member.id } // Updated to use group_member.id
}

struct GroupMember: Codable, Identifiable {
    let id: String // Changed to String to match API response
    let group: String // Changed to String to match API response
    let user: Int
    let name: String
    let icon: String
    let joined_at: String
}

struct Debt: Codable, Identifiable {
    let id: String // Changed to String to match API response
    let group: String // Changed to String to match API response
    let debtor: GroupMember
    let creditor: GroupMember
    let amount: String
    let last_updated: String
    
    var amountValue: Double {
            if let value = Double(amount) {
                return (value * 100).rounded() / 100 // Round to 2 decimal places
            }
            return 0.0
        }
}
