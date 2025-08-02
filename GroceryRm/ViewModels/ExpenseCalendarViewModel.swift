//
//  ExpenseCalendarViewModel.swift
//  GroceryRm
//
//  Created by Alan Yang on 31/3/2025.
//

import Foundation

class ExpenseCalendarViewModel: ObservableObject {
    @Published var calendarData: ExpenseCalendarResponse?
    @Published var errorMessage: String?
    @Published var currentYear: Int
    @Published var currentMonth: Int
    @Published var days: [CalendarDay] = []
    
    private var groupId: String
    private let calendar = Calendar.current
    private var fetchTask: Task<Void, Never>? // Track the ongoing fetch task
    
    init(groupId: String, year: Int = 2025, month: Int = 3) {
        self.groupId = groupId
        self.currentYear = year
        self.currentMonth = month
        updateDays()
    }
    
    func updateGroupId(_ newGroupId: String) {
        // Cancel any ongoing fetch
        fetchTask?.cancel()
        self.groupId = newGroupId
        Task {
            await fetchDailyExpenses()
        }
    }
    
    func fetchDailyExpenses() async {
        // Cancel any previous fetch task
        fetchTask?.cancel()
        
        // Create a new fetch task
        fetchTask = Task { @MainActor in
            do {
                // Capture the current groupId at the time of the request
                let currentGroupId = self.groupId
                print("Fetching for Calendar Group Id: \(currentGroupId), Year: \(currentYear), Month: \(currentMonth)")
                
                let url = URL(string: Constants.apiBaseURL + "groups/\(currentGroupId)/calendar/\(currentYear)/\(currentMonth)/")!

//                let url = URL(string: "http://127.0.0.1:8000/api/groups/\(currentGroupId)/calendar/\(currentYear)/\(currentMonth)/")!
                let response: ExpenseCalendarResponse = try await APIClient.shared.request(url, method: "GET")
                
                // Check if the task was cancelled before updating state
                try Task.checkCancellation()
                
                self.calendarData = response
                self.errorMessage = nil
                updateDays()
            } catch is CancellationError {
                // Task was cancelled, do nothing
                print("Fetch cancelled for Group Id: \(groupId)")
            } catch {
                self.errorMessage = error.localizedDescription
            }
        }
        
        // Await the task to ensure it completes or is cancelled
        await fetchTask?.value
    }
    
    func previousMonth() {
        if currentMonth == 1 {
            currentMonth = 12
            currentYear -= 1
        } else {
            currentMonth -= 1
        }
        updateDays()
        Task {
            await fetchDailyExpenses()
        }
    }
    
    func nextMonth() {
        if currentMonth == 12 {
            currentMonth = 1
            currentYear += 1
        } else {
            currentMonth += 1
        }
        updateDays()
        Task {
            await fetchDailyExpenses()
        }
    }
    
    func updateDays() {
        guard
            let firstDayOfMonth = calendar.date(
                from: DateComponents(year: currentYear, month: currentMonth, day: 1)),
            let range = calendar.range(
                of: .day, in: .month, for: firstDayOfMonth)
        else {
            days = []
            return
        }

        let daysInMonth = range.count
        let firstWeekday = calendar.component(.weekday, from: firstDayOfMonth) - 1

        var newDays: [CalendarDay] = []
        for index in 0..<firstWeekday {
            newDays.append(CalendarDay(
                day: nil,
                date: nil,
                year: currentYear,
                month: currentMonth,
                index: index,
                groupId: groupId
            ))
        }

        for day in 1...daysInMonth {
            let date = calendar.date(
                from: DateComponents(year: currentYear, month: currentMonth, day: day))!
            newDays.append(CalendarDay(
                day: day,
                date: date,
                year: currentYear,
                month: currentMonth,
                index: day,
                groupId: groupId
            ))
        }

        let remainingSlots = (7 - (newDays.count % 7)) % 7
        for index in 0..<remainingSlots {
            newDays.append(CalendarDay(
                day: nil,
                date: nil,
                year: currentYear,
                month: currentMonth,
                index: firstWeekday + daysInMonth + index,
                groupId: groupId
            ))
        }

        self.days = newDays
    }
}
