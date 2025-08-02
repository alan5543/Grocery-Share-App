//
//  MonthlyExpenseChart.swift
//  GroceryRm
//
//  Created by Alan Yang on 30/3/2025.
//

import SwiftUI
import Charts

struct MonthlyExpenseChart: View {
    let expenses: [MonthlyExpense]
    
    var body: some View {
        VStack {
            Text("Monthly Expenses")
                .font(.custom("AvenirNext-DemiBold", size: 16))
                .padding(.top, 10)
            Chart {
                ForEach(expenses.reversed().prefix(12)) { expense in
                    BarMark(
                        x: .value("Month", "\(expense.month)"),
                        y: .value("Expense", expense.expenseValue)
                    )
                    .foregroundStyle(Colors.pink)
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

struct MonthlyExpenseChart_Previews: PreviewProvider {
    static var previews: some View {
        MonthlyExpenseChart(
            expenses: [
                MonthlyExpense(year: 2025, month: 3, total_expense: "8.42"),
                MonthlyExpense(year: 2025, month: 1, total_expense: "0.00"),
                MonthlyExpense(year: 2024, month: 12, total_expense: "0.00")
            ]
        )
        .previewLayout(.sizeThatFits)
        .padding()
        .background(Color.white)
        .previewDisplayName("Monthly Expense Chart")
    }
}
