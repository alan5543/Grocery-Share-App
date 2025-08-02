//
//  SevenDayExpenseChart.swift
//  GroceryRm
//
//  Created by Alan Yang on 30/3/2025.
//

import SwiftUI
import Charts

struct SevenDayExpenseChart: View {
    let expenses: [DailyExpense]
    
    var body: some View {
        VStack {
            Text("7-Day Expenses")
                .font(.custom("AvenirNext-DemiBold", size: 16))
                .padding(.top, 10)
            Chart {
                ForEach(expenses, id: \.date) { expense in
                    LineMark(
                        x: .value("Date", String(expense.date.suffix(5))),
                        y: .value("Expense", expense.expenseValue)
                    )
                    .foregroundStyle(Colors.blue)
                    .lineStyle(StrokeStyle(lineWidth: 2))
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

struct SevenDayExpenseChart_Previews: PreviewProvider {
    static var previews: some View {
        SevenDayExpenseChart(
            expenses: [
                DailyExpense(date: "2025-03-23", total_expense: "0.00"),
                DailyExpense(date: "2025-03-24", total_expense: "0.00"),
                DailyExpense(date: "2025-03-25", total_expense: "0.00"),
                DailyExpense(date: "2025-03-26", total_expense: "8.42"),
                DailyExpense(date: "2025-03-27", total_expense: "0.00"),
                DailyExpense(date: "2025-03-28", total_expense: "0.00"),
                DailyExpense(date: "2025-03-29", total_expense: "0.00")
            ]
        )
        .previewLayout(.sizeThatFits)
        .padding()
        .background(Color.white)
        .previewDisplayName("7-Day Expense Chart")
    }
}
