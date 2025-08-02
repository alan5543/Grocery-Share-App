//
//  SummaryViewModel.swift
//  GroceryRm
//
//  Created by Alan Yang on 30/3/2025.
//

// View Model
import Foundation

class SummaryViewModel: ObservableObject {
    @Published var dashboard: DashboardResponse?
    @Published var expenseDetailData: ExpenseDetailResponse?
    @Published var errorMessage: String?

    func fetchDashboard(groupId: String) async {
        do {
            let url = URL(string: Constants.apiBaseURL + "groups/\(groupId)/dashboard/")!

//            let url = URL(
//                string: "http://127.0.0.1:8000/api/groups/\(groupId)/dashboard/"
//            )!
            let response: DashboardResponse = try await APIClient.shared
                .request(url, method: "GET")
            await MainActor.run {
                self.dashboard = response
            }
        } catch {
            await MainActor.run {
                self.errorMessage = error.localizedDescription
            }
        }
    }

    func fetchExpenseDetails(groupId: String) async {
        do {
            let url = URL(string: Constants.apiBaseURL + "groups/\(groupId)/my-expenses/details/")!

//            let url = URL(
//                string:
//                    "http://127.0.0.1:8000/api/groups/\(groupId)/my-expenses/details/"
//            )!
            let response: ExpenseDetailResponse = try await APIClient.shared
                .request(url, method: "GET")
            await MainActor.run {
                self.expenseDetailData = response
                self.errorMessage = nil
            }
        } catch {
            await MainActor.run {
                self.errorMessage = error.localizedDescription
            }
        }
    }

    func fetchOtherExpenseDetails(groupId: String, userId: String) async {
        do {
            let url = URL(string: Constants.apiBaseURL + "groups/\(groupId)/other-expenses/\(userId)/details/")!

//            let url = URL(
//                string:
//                    "http://127.0.0.1:8000/api/groups/\(groupId)/other-expenses/\(userId)/details/"
//            )!
            let response: ExpenseDetailResponse = try await APIClient.shared
                .request(url, method: "GET")
            await MainActor.run {
                self.expenseDetailData = response
                self.errorMessage = nil
            }
        } catch {
            await MainActor.run {
                self.errorMessage = error.localizedDescription
            }
        }
    }

    func fetchExpenseDetailsByDate(
        groupId: String, year: Int, month: Int, day: Int
    ) async {
        do {
            let url = URL(string: Constants.apiBaseURL + "groups/\(groupId)/my-expenses/by-date/?year=\(year)&month=\(month)&day=\(day)")!

//            let url = URL(
//                string:
//                    "http://127.0.0.1:8000/api/groups/\(groupId)/my-expenses/by-date/?year=\(year)&month=\(month)&day=\(day)"
//            )!
            let response: ExpenseDetailResponse = try await APIClient.shared
                .request(url, method: "GET")
            await MainActor.run {
                self.expenseDetailData = response
                self.errorMessage = nil
            }
        } catch {
            await MainActor.run {
                self.errorMessage = error.localizedDescription
            }
        }
    }

    func payDebt(groupId: String, debtId: String, amount: Double) async {
        do {
            let url = URL(string: Constants.apiBaseURL + "groups/\(groupId)/debts/\(debtId)/pay/")!

//            let url = URL(
//                string:
//                    "http://127.0.0.1:8000/api/groups/\(groupId)/debts/\(debtId)/pay/"
//            )!
            let body: [String: Any] = ["amount": amount]

            // Convert dictionary to JSON Data
            let jsonData = try JSONSerialization.data(
                withJSONObject: body, options: [])
            let response: Debt = try await APIClient.shared.request(
                url, method: "POST", body: jsonData)
            await MainActor.run {
                self.errorMessage = nil
            }
            // Refresh the dashboard data
            await fetchDashboard(groupId: groupId)
        } catch {
            await MainActor.run {
                self.errorMessage = error.localizedDescription
            }
        }
    }
}
