//
//  ExpenseCalendarView.swift
//  GroceryRm
//
//  Created by Alan Yang on 31/3/2025.
//

import SwiftUI

struct ExpenseCalendarView: View {
    @StateObject private var viewModel: ExpenseCalendarViewModel
    private let daysOfWeek = ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"]
    @Binding var isPresented: Bool
    let fetchExpenseDetailsByDate: (Int, Int, Int) async -> Void
    
    private let groupId: String

    init(
        groupId: String,
        year: Int = 2025,
        month: Int = 3,
        isPresented: Binding<Bool>,
        fetchExpenseDetailsByDate: @escaping (Int, Int, Int) async -> Void
    ) {
        self.groupId = groupId
        
        _viewModel = StateObject(
            wrappedValue: ExpenseCalendarViewModel(
                groupId: groupId, year: year, month: month))
        self._isPresented = isPresented
        self.fetchExpenseDetailsByDate = fetchExpenseDetailsByDate
    }

    var body: some View {
        VStack {
            // Header: Month/Year and Navigation Buttons
            HStack {
                Button(action: {
                    viewModel.previousMonth()
                }) {
                    Image(systemName: "chevron.left")
                        .font(.title2)
                        .foregroundColor(.blue)
                }

                Spacer()

                Text(
                    "\(monthName(viewModel.currentMonth)) \(String(viewModel.currentYear))"
                )
                .font(.custom("AvenirNext-Bold", size: 20))

                Spacer()

                Button(action: {
                    viewModel.nextMonth()
                }) {
                    Image(systemName: "chevron.right")
                        .font(.title2)
                        .foregroundColor(.blue)
                }
            }
            .padding(.horizontal)
            .padding(.vertical, 10)

            // Days of the Week
            HStack {
                ForEach(daysOfWeek, id: \.self) { day in
                    Text(day)
                        .font(.custom("AvenirNext-Medium", size: 14))
                        .frame(maxWidth: .infinity)
                        .foregroundColor(.gray)
                }
            }

            // Calendar Grid
            if let calendarData = viewModel.calendarData {
                LazyVGrid(
                    columns: Array(repeating: GridItem(.flexible()), count: 7),
                    spacing: 10
                ) {
                    ForEach(viewModel.days) { calendarDay in
                        if let day = calendarDay.day,
                           let date = calendarDay.date
                        {
                            let expense = getExpenseForDay(
                                date: date,
                                dailyExpenses: calendarData.daily_expenses)
                            let hasExpense = expense > 0
                            VStack {
                                Text("\(day)")
                                    .font(
                                        .custom("AvenirNext-Regular", size: 16)
                                    )
                                    .foregroundColor(
                                        hasExpense ? .white : .black
                                    )
                                    .frame(width: 40, height: 40)
                                    .background(
                                        hasExpense ? Color.green : Color.clear
                                    )
                                    .clipShape(Circle())
                                    .onTapGesture {
                                        Task {
                                            await fetchExpenseDetailsByDate(
                                                viewModel.currentYear,
                                                viewModel.currentMonth, day)
                                            isPresented = true
                                        }
                                    }

                                if hasExpense {
                                    Text("$\(String(format: "%.2f", expense))")
                                        .font(
                                            .custom(
                                                "AvenirNext-Regular", size: 12)
                                        )
                                        .foregroundColor(.green)
                                }
                            }
                        } else {
                            Color.clear
                                .frame(width: 40, height: 40)
                        }
                    }
                }
                .padding()
            } else if let errorMessage = viewModel.errorMessage {
                Text("Error: \(errorMessage)")
                    .foregroundColor(.red)
                    .padding()
            } else {
                ProgressView("Loading...")
                    .padding()
            }
        }
        .background(Color.white)
        .cornerRadius(15)
        .shadow(color: .black.opacity(0.3), radius: 5, x: 0, y: 3)
        .task(id: groupId) {
            // This will trigger whenever groupId changes, even if view is recreated
            viewModel.updateGroupId(groupId)
        }
        .task {
            await viewModel.fetchDailyExpenses()
        }
    }

    private func monthName(_ month: Int) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM"
        let date = Calendar.current.date(
            from: DateComponents(year: viewModel.currentYear, month: month))!
        return formatter.string(from: date)
    }

    private func getExpenseForDay(
        date: Date, dailyExpenses: [ExpenseCalendarDay]
    ) -> Double {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        let dateString = formatter.string(from: date)

        if let expense = dailyExpenses.first(where: { $0.date == dateString }) {
            return Double(expense.total_expense) ?? 0.0
        }
        return 0.0
    }
}

struct ExpenseCalendarView_Previews: PreviewProvider {
    static var previews: some View {
        ExpenseCalendarView(
            groupId: "78ccc2e7-9509-4cfa-a7e4-ff2f67b04a55",
            isPresented: .constant(false),
            fetchExpenseDetailsByDate: { _, _, _ in }
        )
        .previewDevice(PreviewDevice(rawValue: "iPhone 14 Pro"))
        .previewDisplayName("Expense Calendar View")
    }
}
