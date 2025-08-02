//
//  GraphArea.swift
//  GroceryRm
//
//  Created by Alan Yang on 30/3/2025.
//


import SwiftUI
import Charts

struct GraphArea: View {
    let sevenDayExpenses: [DailyExpense]
    let monthlyExpenses: [MonthlyExpense]
    let categoryExpenses: [CategoryExpense]
    
    var body: some View {
        VStack {
            TabView {
                SevenDayExpenseChart(expenses: sevenDayExpenses)
                    .tag(0)
                MonthlyExpenseChart(expenses: monthlyExpenses)
                    .tag(1)
                CategoryExpenseChart(expenses: categoryExpenses)
                    .tag(2)
            }
            .frame(height: 320)
            .tabViewStyle(PageTabViewStyle())
            .indexViewStyle(PageIndexViewStyle(backgroundDisplayMode: .always))
        }
        .background(Color.white)
        .cornerRadius(15)
        .shadow(color: .black.opacity(0.3), radius: 5, x: 0, y: 3)
    }
}

struct GraphArea_Previews: PreviewProvider {
    static var previews: some View {
        GraphArea(
            sevenDayExpenses: [
                DailyExpense(date: "2025-03-23", total_expense: "0.00"),
                DailyExpense(date: "2025-03-24", total_expense: "0.00"),
                DailyExpense(date: "2025-03-25", total_expense: "0.00"),
                DailyExpense(date: "2025-03-26", total_expense: "8.42"),
                DailyExpense(date: "2025-03-27", total_expense: "0.00"),
                DailyExpense(date: "2025-03-28", total_expense: "0.00"),
                DailyExpense(date: "2025-03-29", total_expense: "0.00")
            ],
            monthlyExpenses: [
                MonthlyExpense(year: 2025, month: 3, total_expense: "8.42"),
                MonthlyExpense(year: 2025, month: 1, total_expense: "0.00"),
                MonthlyExpense(year: 2024, month: 12, total_expense: "0.00")
            ],
            categoryExpenses: [
                CategoryExpense(
                    category: Category(
                        id: "df220192-9f02-4155-a982-f7c448830b1f",
                        group: "78ccc2e7-9509-4cfa-a7e4-ff2f67b04a55",
                        name: "Food Groceries",
                        is_default: true,
                        created_at: "2025-03-28T15:16:26.964259Z"
                    ),
                    total_expense: "3.88"
                ),
                CategoryExpense(
                    category: Category(
                        id: "7f440b86-e3c1-4e38-8764-c9feba5dce90",
                        group: "78ccc2e7-9509-4cfa-a7e4-ff2f67b04a55",
                        name: "Meat",
                        is_default: false,
                        created_at: "2025-03-28T15:53:49.774341Z"
                    ),
                    total_expense: "4.54"
                )
            ]
        )
        .previewLayout(.sizeThatFits)
        .padding()
        .background(Color.gray.opacity(0.1))
        .previewDisplayName("Graph Area")
    }
}
