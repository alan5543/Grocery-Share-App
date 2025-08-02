//
//  SettingsViewModel.swift
//  GroceryRm
//
//  Created by Alan Yang on 31/3/2025.
//

import Foundation

class SettingsViewModel: ObservableObject {
    @Published var groupMembers: [GroupMember] = []
    @Published var categories: [PurchaseCategory] = []
    @Published var errorMessage: String?
    @Published var isLoading: Bool = false

    private let appState: AppState

    init(appState: AppState) {
        self.appState = appState
    }

    func fetchGroupMembers(groupId: String) async {
        do {
            let url = URL(string: Constants.apiBaseURL + "groups/\(groupId)/members/")!
            
//            let url = URL(string: "http://127.0.0.1:8000/api/groups/\(groupId)/members/")!
            let response: [GroupMember] = try await APIClient.shared.request(url, method: "GET")
            await MainActor.run {
                self.groupMembers = response
                self.errorMessage = nil
            }
        } catch {
            await MainActor.run {
                self.errorMessage = error.localizedDescription
            }
        }
    }

    func fetchCategories(groupId: String) async {
        do {
            let url = URL(string: Constants.apiBaseURL + "categories/\(groupId)/")!

//            let url = URL(string: "http://127.0.0.1:8000/api/categories/\(groupId)/")!
            let response: [PurchaseCategory] = try await APIClient.shared.request(url, method: "GET")
            await MainActor.run {
                self.categories = response
                self.errorMessage = nil
            }
        } catch {
            await MainActor.run {
                self.errorMessage = error.localizedDescription
            }
        }
    }

    func createCategory(name: String, groupId: String) async {
        do {
            let url = URL(string: Constants.apiBaseURL + "categories/create/")!
//            let url = URL(string: "http://127.0.0.1:8000/api/categories/create/")!
            let body: [String: Any] = [
                "group_id": groupId,
                "name": name
            ]
            let jsonData = try JSONSerialization.data(
                withJSONObject: body, options: [])
            let response: PurchaseCategory = try await APIClient.shared.request(url, method: "POST", body: jsonData)
            await MainActor.run {
                self.categories.append(response)
                self.errorMessage = nil
            }
        } catch {
            await MainActor.run {
                self.errorMessage = error.localizedDescription
            }
        }
    }

    func updateCategory(categoryId: String, name: String) async {
        do {
            let url = URL(string: Constants.apiBaseURL + "categories/\(categoryId)/update/")!

//            let url = URL(string: "http://127.0.0.1:8000/api/categories/\(categoryId)/update/")!
            let body: [String: Any] = [
                "name": name
            ]
            let jsonData = try JSONSerialization.data(
                withJSONObject: body, options: [])
            let response: PurchaseCategory = try await APIClient.shared.request(url, method: "PUT", body: jsonData)
            await MainActor.run {
                if let index = self.categories.firstIndex(where: { $0.id == categoryId }) {
                    self.categories[index] = response
                }
                self.errorMessage = nil
            }
        } catch {
            await MainActor.run {
                self.errorMessage = error.localizedDescription
            }
        }
    }

    func withdrawFromGroup() async -> Bool {
        do {
            let url = URL(string: Constants.apiBaseURL + "groups/withdraw/")!
//            let url = URL(string: "http://127.0.0.1:8000/api/groups/withdraw/")!
            let response: WithdrawResponse = try await APIClient.shared.request(url, method: "POST")
            await MainActor.run {
                self.errorMessage = nil
            }
            return true
        } catch {
            await MainActor.run {
                self.errorMessage = error.localizedDescription
            }
            return false
        }
    }

    func logout() -> Bool {
        do {
            appState.logout()
            self.errorMessage = nil
            return true
        } catch {
            self.errorMessage = "Failed to log out."
            return false
        }
    }
}
