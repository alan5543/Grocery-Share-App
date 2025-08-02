//
//  CalendarDay.swift
//  GroceryRm
//
//  Created by Alan Yang on 31/3/2025.
//

import Foundation

struct CalendarDay: Identifiable {
    let id: String // Use a deterministic ID as a String
        let day: Int? // The day number (nil for padding)
        let date: Date? // The full date (nil for padding)

    init(day: Int?, date: Date?, year: Int, month: Int, index: Int, groupId: String) {
            self.day = day
            self.date = date
            // Generate a deterministic ID based on year, month, day, index, and groupId
            if let day = day {
                self.id = "\(groupId)-\(year)-\(month)-\(day)"
            } else {
                // For padding days, use the index to ensure uniqueness
                self.id = "\(groupId)-\(year)-\(month)-padding-\(index)"
            }
        }
    
}
