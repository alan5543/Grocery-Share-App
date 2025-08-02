//
//  CategoryExpenseChart.swift
//  GroceryRm
//
//  Created by Alan Yang on 30/3/2025.
//

import SwiftUI
import Charts

struct CategoryExpenseChart: View {
    let expenses: [CategoryExpense]
    
    var body: some View {
        VStack {
            Text("Category Expenses")
                .font(.custom("AvenirNext-DemiBold", size: 16))
                .padding(.top, 10)
            Chart {
                ForEach(expenses, id: \.category.id) { expense in
                    BarMark(
                        x: .value("Category", expense.category.name),
                        y: .value("Expense", expense.expenseValue)
                    )
                    .foregroundStyle(Colors.blue)
                }
            }
            .chartXAxis {
                AxisMarks(values: .automatic) { value in
                    AxisValueLabel()
                        .font(.custom("AvenirNext-Regular", size: 12))
//                        .foregroundColor(.gray)
                }
            }
            .chartYAxis {
                AxisMarks(values: .automatic) { value in
                    AxisValueLabel(format: .currency(code: "CAD"))
                        .font(.custom("AvenirNext-Regular", size: 12))
//                        .foregroundColor(.gray)
                }
            }
            .frame(height: 180)
            .padding(.horizontal)
            .padding(.bottom, 10)
        }
    }
}

struct CategoryExpenseChart_Previews: PreviewProvider {
    static var previews: some View {
        CategoryExpenseChart(
            expenses: [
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
        .background(Color.white)
        .previewDisplayName("Category Expense Chart")
    }
}
