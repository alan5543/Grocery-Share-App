//
//  HistoryViewModel.swift
//  GroceryRm
//
//  Created by Alan Yang on 31/3/2025.
//

import Foundation

class HistoryViewModel: ObservableObject {
    @Published var historyItems: [PurchaseHistoryItem] = []
    @Published var categories: [PurchaseCategory] = []
    @Published var totalItems: Int = 0
    @Published var totalSpent: Double = 0.0
    @Published var errorMessage: String?

    // Filter and sort options
    @Published var selectedView: String = "my_items"  // "my_items" or "group_items"
    @Published var selectedSortBy: String = "purchase_date"  // "purchase_date", "price", "quantity"
    @Published var selectedSortOrder: String = "desc"  // "asc" or "desc"
    @Published var selectedCategoryId: String?  // Optional category ID for filtering
    @Published var searchQuery: String = ""

    // Pagination
    @Published var currentPage: Int = 1
    @Published var pageSize: Int = 10
    @Published var totalPages: Int = 1
    @Published var isLoading: Bool = false
    private var canLoadMore: Bool { currentPage < totalPages }

    private var groupId: String

    init(groupId: String) {
        self.groupId = groupId
    }

    func fetchCategories() async {
        do {
            let url = URL(string: Constants.apiBaseURL + "categories/\(groupId)/")!

//            let url = URL(
//                string: "http://127.0.0.1:8000/api/categories/\(groupId)/")!
            let response: [PurchaseCategory] = try await APIClient.shared
                .request(url, method: "GET")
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
    
    func setGroupId(newGroupId: String) {
        groupId = newGroupId
    }

    func fetchHistoryItems(reset: Bool = false) async {
        // Reset pagination if needed
        if reset {
            await MainActor.run {
                self.currentPage = 1
                self.historyItems = []
                self.totalPages = 1  // Reset totalPages to allow fetching the first page
                self.isLoading = false  // Ensure isLoading is false to allow the fetch
            }
        }

        // Prevent multiple simultaneous requests, but allow the fetch on reset
        guard !isLoading else {
            return
        }

        // Only check canLoadMore if we're not resetting
        if !reset {
            guard canLoadMore else {
                return
            }
        }

        await MainActor.run {
            self.isLoading = true
        }

        do {
            
            var components = URLComponents(
                string: "\(Constants.apiBaseURL)groups/\(groupId)/history/")!
            components.queryItems = [
                URLQueryItem(name: "view", value: selectedView),
                URLQueryItem(name: "sort_by", value: selectedSortBy),
                URLQueryItem(name: "sort_order", value: selectedSortOrder),
                URLQueryItem(
                    name: "search",
                    value: searchQuery.isEmpty ? nil : searchQuery),
                URLQueryItem(name: "category_id", value: selectedCategoryId),
                URLQueryItem(name: "page", value: String(currentPage)),
                URLQueryItem(name: "page_size", value: String(pageSize)),
            ]

            guard let url = components.url else {
                throw URLError(.badURL)
            }

            let response: PurchaseHistoryResponse = try await APIClient.shared
                .request(url, method: "GET")
            await MainActor.run {
                if reset {
                    self.historyItems = response.items
                } else {
                    self.historyItems.append(contentsOf: response.items)
                }
                self.totalItems = response.total_items
                self.totalSpent = response.total_spent
                self.currentPage += 1
                self.totalPages = response.pagination.total_pages
                self.isLoading = false
                self.errorMessage = nil
            }
        } catch {
            await MainActor.run {
                self.errorMessage = error.localizedDescription
                self.isLoading = false
            }
        }
    }
}
