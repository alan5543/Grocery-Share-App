//
//  CalendarModels.swift
//  GroceryRm
//
//  Created by Alan Yang on 31/3/2025.
//

import Foundation

struct ExpenseCalendarResponse: Codable {
    let group_id: String
    let year: Int
    let month: Int
    let daily_expenses: [ExpenseCalendarDay]
}

struct ExpenseCalendarDay: Codable {
    let date: String
    let total_expense: String
}
