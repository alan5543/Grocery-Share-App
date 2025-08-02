//
//  ShoppingListViewModel.swift
//  GroceryRm
//
//  Created by Alan Yang on 31/3/2025.
//

import Foundation

class ShoppingListViewModel: ObservableObject {
    @Published var shoppingLists: [ShoppingList] = []
    @Published var errorMessage: String?

    func fetchShoppingLists(groupId: String) async {
        do {
            let url = URL(
                string: Constants.apiBaseURL + "shopping-lists/\(groupId)/")!
            let response: [ShoppingList] = try await APIClient.shared.request(
                url, method: "GET")
            await MainActor.run {
                self.shoppingLists = response
                self.errorMessage = nil
            }
        } catch {
            await MainActor.run {
                self.errorMessage = error.localizedDescription
            }
        }
    }

    func createShoppingList(groupId: String, name: String) async {
        do {
            let url = URL(
                string: Constants.apiBaseURL + "shopping-lists/create/")!
            let body: [String: Any] = [
                "group_id": groupId,
                "name": name,
            ]
            let jsonData = try JSONSerialization.data(
                withJSONObject: body, options: [])
            let response: ShoppingList = try await APIClient.shared.request(
                url, method: "POST", body: jsonData)
            await MainActor.run {
                self.shoppingLists.append(response)
                self.errorMessage = nil
            }
        } catch {
            await MainActor.run {
                self.errorMessage = error.localizedDescription
            }
        }
    }

    func createShoppingItem(
        shoppingListId: String, name: String, quantity: Int, memo: String?
    ) async {
        do {
            let url = URL(
                string: Constants.apiBaseURL + "shopping-list-items/create/")!
            var body: [String: Any] = [
                "shopping_list_id": shoppingListId,
                "name": name,
                "quantity": quantity,
            ]
            if let memo = memo, !memo.isEmpty {
                body["memo"] = memo
            }
            let jsonData = try JSONSerialization.data(
                withJSONObject: body, options: [])
            let response: ShoppingListItem = try await APIClient.shared.request(
                url, method: "POST", body: jsonData)
            await MainActor.run {
                if let index = self.shoppingLists.firstIndex(where: {
                    $0.id == shoppingListId
                }) {
                    self.shoppingLists[index].items.append(response)
                    self.errorMessage = nil
                }
            }
        } catch {
            await MainActor.run {
                self.errorMessage = error.localizedDescription
            }
        }
    }

    func toggleShoppingItem(itemId: String, shoppingListId: String) async {
        do {
            let url = URL(
                string: Constants.apiBaseURL
                    + "shopping-list-items/\(itemId)/toggle/")!
            let response: ShoppingListItem = try await APIClient.shared.request(
                url, method: "POST")
            await MainActor.run {
                if let listIndex = self.shoppingLists.firstIndex(where: {
                    $0.id == shoppingListId
                }),
                   let itemIndex = self.shoppingLists[listIndex].items
                    .firstIndex(where: { $0.id == itemId })
                {
                    self.shoppingLists[listIndex].items[itemIndex] = response
                    self.errorMessage = nil
                }
            }
        } catch {
            await MainActor.run {
                self.errorMessage = error.localizedDescription
            }
        }
    }

    func deleteShoppingList(listId: String) async {
        do {
            let url = URL(
                string: Constants.apiBaseURL
                    + "shopping-lists/\(listId)/delete/")!
            let response: ShoppingListDeleteResponse =
                try await APIClient.shared.request(
                    url, method: "DELETE")
            await MainActor.run {
                self.shoppingLists.removeAll { $0.id == listId }
                self.errorMessage = nil
            }
        } catch {
            await MainActor.run {
                self.errorMessage = error.localizedDescription
            }
        }
    }

    func deleteShoppingItem(itemId: String, shoppingListId: String) async {
        do {
            let url = URL(
                string: Constants.apiBaseURL
                    + "shopping-list-items/\(itemId)/delete/")!
            let response: ShoppingListDeleteResponse =
                try await APIClient.shared.request(
                    url, method: "DELETE")
            await MainActor.run {
                if let listIndex = self.shoppingLists.firstIndex(where: {
                    $0.id == shoppingListId
                }) {
                    self.shoppingLists[listIndex].items.removeAll {
                        $0.id == itemId
                    }
                    self.errorMessage = nil
                }
            }
        } catch {
            await MainActor.run {
                self.errorMessage = error.localizedDescription
            }
        }
    }

    func reorderItems(for listId: String, fromOffsets: IndexSet, toOffset: Int) {
        if let index = shoppingLists.firstIndex(where: { $0.id == listId }) {
            var updatedList = shoppingLists[index]
            updatedList.items.move(fromOffsets: fromOffsets, toOffset: toOffset)
            shoppingLists[index] = updatedList
            saveItemOrder(for: listId, items: updatedList.items)
        }
    }

    private func saveItemOrder(for listId: String, items: [ShoppingListItem]) {
        Task {
            do {
                let url = URL(
                    string: Constants.apiBaseURL
                        + "shopping-lists/\(listId)/reorder/")!
                let itemIds = items.map { $0.id }
                let body = try JSONEncoder().encode([
                    "item_ids": itemIds
                ])
                let _: ShoppingListReorderResponse = try await APIClient.shared
                    .request(
                        url,
                        method: "POST",
                        body: body
                    )
            } catch {
                await MainActor.run {
                    self.errorMessage =
                        "Failed to save item order: \(error.localizedDescription)"
                }
            }
        }
    }

    // New methods for moving a shopping list up or down
    func moveListUp(listId: String, groupId: String) {
        guard let index = shoppingLists.firstIndex(where: { $0.id == listId }), index > 0 else { return }
        var updatedLists = shoppingLists
        updatedLists.swapAt(index, index - 1)
        self.shoppingLists = updatedLists
        saveListOrder(groupId: groupId, lists: updatedLists)
    }

    func moveListDown(listId: String, groupId: String) {
        guard let index = shoppingLists.firstIndex(where: { $0.id == listId }), index < shoppingLists.count - 1 else { return }
        var updatedLists = shoppingLists
        updatedLists.swapAt(index, index + 1)
        self.shoppingLists = updatedLists
        saveListOrder(groupId: groupId, lists: updatedLists)
    }

    private func saveListOrder(groupId: String, lists: [ShoppingList]) {
        // Send the new order to the server in the background
        Task {
            do {
                let url = URL(
                    string: Constants.apiBaseURL
                        + "shopping-lists/\(groupId)/reorderlist/")!
                let listIds = lists.map { $0.id }
                let body = try JSONEncoder().encode([
                    "list_ids": listIds
                ])
                let _: ShoppingGroupReorderResponse = try await APIClient.shared
                    .request(
                        url,
                        method: "POST",
                        body: body
                    )
            } catch {
                await MainActor.run {
                    self.errorMessage =
                        "Failed to save list order: \(error.localizedDescription)"
                }
            }
        }
    }
    
    
    func updateShoppingItem(
            itemId: String,
            shoppingListId: String,
            name: String,
            quantity: Int,
            memo: String?
        ) async {
            do {
                let url = URL(
                    string: Constants.apiBaseURL
                        + "shopping-list-items/\(itemId)/update/")!
                var body: [String: Any] = [
                    "name": name,
                    "quantity": quantity,
                ]
                if let memo = memo, !memo.isEmpty {
                    body["memo"] = memo
                }
                let jsonData = try JSONSerialization.data(
                    withJSONObject: body, options: [])
                let response: ShoppingListItem = try await APIClient.shared.request(
                    url, method: "PUT", body: jsonData)
                await MainActor.run {
                    if let listIndex = self.shoppingLists.firstIndex(where: {
                        $0.id == shoppingListId
                    }),
                       let itemIndex = self.shoppingLists[listIndex].items
                        .firstIndex(where: { $0.id == itemId })
                    {
                        self.shoppingLists[listIndex].items[itemIndex] = response
                        self.errorMessage = nil
                    }
                }
            } catch {
                await MainActor.run {
                    self.errorMessage = error.localizedDescription
                }
            }
        }
}
