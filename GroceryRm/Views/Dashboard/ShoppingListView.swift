//
//  ShoppingListView.swift
//  GroceryRm
//
//  Created by Alan Yang on 29/3/2025.
//

// Sources/Views/Dashboard/ShoppingListView.swift

import SwiftUI

struct ShoppingListView: View {
    @StateObject private var viewModel = ShoppingListViewModel()
    let groupId: String

    @EnvironmentObject private var appState: AppState
    @State private var showingCreateListSheet = false
    @State private var showingItemSheet = false
    @State private var selectedListId: String?
    @State private var selectedItem: ShoppingListItem?  // For editing
    @State private var newListName = ""
    @State private var itemName = ""
    @State private var itemQuantity = 1
    @State private var itemMemo = ""
    @State private var listToDelete: ShoppingList?
    @State private var showingListDeleteConfirmation = false
    @State private var lastFetchedGroupId: String?
    @State private var isEditing = false

    var body: some View {
        NavigationView {
            VStack {
                if let errorMessage = viewModel.errorMessage {
                    Text("Error: \(errorMessage)")
                        .foregroundColor(.red)
                        .padding()
                }

                shoppingListContent
            }
            .navigationTitle("Shopping Lists")
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: {
                        isEditing.toggle()
                    }) {
                        Text(isEditing ? "Done" : "Edit")
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        showingCreateListSheet = true
                    }) {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingCreateListSheet) {
                CreateListSheet(
                    newListName: $newListName,
                    onCreate: { name in
                        Task {
                            await viewModel.createShoppingList(groupId: groupId, name: name)
                        }
                    },
                    onCancel: {
                        showingCreateListSheet = false
                    }
                )
            }
            .sheet(isPresented: $showingItemSheet) {
                ItemSheet(
                    itemName: $itemName,
                    itemQuantity: $itemQuantity,
                    itemMemo: $itemMemo,
                    isEditing: selectedItem != nil,
                    onSave: { name, quantity, memo in
                        if let item = selectedItem, let listId = selectedListId {
                            // Edit existing item
                            Task {
                                await viewModel.updateShoppingItem(
                                    itemId: item.id,
                                    shoppingListId: listId,
                                    name: name,
                                    quantity: quantity,
                                    memo: memo
                                )
                            }
                        } else if let listId = selectedListId {
                            // Add new item
                            Task {
                                await viewModel.createShoppingItem(
                                    shoppingListId: listId,
                                    name: name,
                                    quantity: quantity,
                                    memo: memo
                                )
                            }
                        }
                    },
                    onCancel: {
                        showingItemSheet = false
                        selectedItem = nil
                    }
                )
            }
            .task {
                await viewModel.fetchShoppingLists(groupId: groupId)
            }
            .onChange(of: appState.currentGroup?.id) { _, _ in
                Task {
                    await fetchShoppingListIfNeeded()
                }
            }
        }
    }

    private var shoppingListContent: some View {
        List {
            ForEach(viewModel.shoppingLists) { list in
                ShoppingListSectionView(
                    listId: list.id,
                    groupId: groupId,
                    onAddItem: {
                        selectedListId = list.id
                        selectedItem = nil  // Clear for adding
                        itemName = ""
                        itemQuantity = 1
                        itemMemo = ""
                        showingItemSheet = true
                    },
                    onEditItem: { item in
                        selectedListId = list.id
                        selectedItem = item
                        itemName = item.name
                        itemQuantity = item.quantity
                        itemMemo = item.memo ?? ""
                        showingItemSheet = true
                    },
                    onToggleItem: { item in
                        Task {
                            await viewModel.toggleShoppingItem(
                                itemId: item.id,
                                shoppingListId: list.id
                            )
                        }
                    },
                    onDeleteItem: deleteItem,
                    onDeleteList: {
                        listToDelete = list
                        showingListDeleteConfirmation = true
                    }
                )
                .environmentObject(viewModel)
            }
        }
        .environment(\.editMode, .constant(isEditing ? .active : .inactive))
        .alert(isPresented: $showingListDeleteConfirmation) {
            deleteListAlert
        }
    }

    private var deleteListAlert: Alert {
        Alert(
            title: Text("Delete List"),
            message: Text("Are you sure you want to delete \(listToDelete?.name ?? "")?"),
            primaryButton: .destructive(Text("Delete")) {
                if let list = listToDelete {
                    Task {
                        await viewModel.deleteShoppingList(listId: list.id)
                        showingListDeleteConfirmation = false
                        listToDelete = nil
                    }
                }
            },
            secondaryButton: .cancel()
        )
    }

    private func deleteItem(_ item: ShoppingListItem) {
        if let listId = viewModel.shoppingLists.first(
            where: { $0.items.contains(where: { $0.id == item.id }) }
        )?.id {
            Task {
                await viewModel.deleteShoppingItem(itemId: item.id, shoppingListId: listId)
            }
        }
    }

    private func fetchShoppingListIfNeeded() async {
        guard let currentGroupId = appState.currentGroup?.id else {
            await MainActor.run {
                viewModel.shoppingLists = []
                lastFetchedGroupId = nil
            }
            return
        }

        if lastFetchedGroupId?.lowercased() != currentGroupId.uuidString.lowercased() {
            await viewModel.fetchShoppingLists(groupId: currentGroupId.uuidString.lowercased())
            await MainActor.run {
                lastFetchedGroupId = currentGroupId.uuidString.lowercased()
            }
        }
    }
}

// Extracted view for creating a new shopping list
struct CreateListSheet: View {
    @Binding var newListName: String
    let onCreate: (String) -> Void
    let onCancel: () -> Void

    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("New Shopping List")) {
                    TextField("List Name", text: $newListName)
                }
            }
            .navigationTitle("Create Shopping List")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        newListName = ""
                        onCancel()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Create") {
                        onCreate(newListName)
                        newListName = ""
                        onCancel()
                    }
                    .disabled(newListName.isEmpty)
                }
            }
        }
    }
}

// Renamed and modified to handle both adding and editing
struct ItemSheet: View {
    @Binding var itemName: String
    @Binding var itemQuantity: Int
    @Binding var itemMemo: String
    let isEditing: Bool
    let onSave: (String, Int, String?) -> Void
    let onCancel: () -> Void

    var body: some View {
        NavigationView {
            Form {
                Section(header: Text(isEditing ? "Edit Item" : "New Item")) {
                    TextField("Item Name", text: $itemName)
                    Stepper("Quantity: \(itemQuantity)", value: $itemQuantity, in: 1...100)
                    TextField("Memo (optional)", text: $itemMemo)
                        .foregroundColor(.gray)
                }
            }
            .navigationTitle(isEditing ? "Edit Item" : "Add Item")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        itemName = ""
                        itemQuantity = 1
                        itemMemo = ""
                        onCancel()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(isEditing ? "Save" : "Add") {
                        onSave(itemName, itemQuantity, itemMemo.isEmpty ? nil : itemMemo)
                        itemName = ""
                        itemQuantity = 1
                        itemMemo = ""
                        onCancel()
                    }
                    .disabled(itemName.isEmpty)
                }
            }
        }
    }
}

struct ShoppingListSectionView: View {
    let listId: String
    let groupId: String
    let onAddItem: () -> Void
    let onEditItem: (ShoppingListItem) -> Void  // Added for editing
    let onToggleItem: (ShoppingListItem) -> Void
    let onDeleteItem: (ShoppingListItem) -> Void
    let onDeleteList: () -> Void

    @EnvironmentObject private var viewModel: ShoppingListViewModel
    @Environment(\.editMode) private var editMode

    private var list: ShoppingList? {
        viewModel.shoppingLists.first(where: { $0.id == listId })
    }

    var body: some View {
        if let list = list {
            Section(
                header: HStack {
                    Text(list.name)
                        .font(.custom("AvenirNext-DemiBold", size: 18))
                    Spacer()
                    if editMode?.wrappedValue.isEditing == true {
                        Button(action: {
                            viewModel.moveListUp(listId: listId, groupId: groupId)
                        }) {
                            Image(systemName: "arrow.up")
                                .foregroundColor(.gray)
                        }
                        .disabled(viewModel.shoppingLists.first?.id == listId)

                        Button(action: {
                            viewModel.moveListDown(listId: listId, groupId: groupId)
                        }) {
                            Image(systemName: "arrow.down")
                                .foregroundColor(.gray)
                        }
                        .disabled(viewModel.shoppingLists.last?.id == listId)
                    }
                    Button(action: onAddItem) {
                        Image(systemName: "plus.circle.fill")
                            .foregroundColor(.blue)
                    }
                    Button(action: onDeleteList) {
                        Image(systemName: "trash")
                            .foregroundColor(.red)
                    }
                }
            ) {
                if list.items.isEmpty {
                    Text("No items in this list")
                        .font(.custom("AvenirNext-Regular", size: 16))
                        .foregroundColor(.gray)
                } else {
                    ForEach(list.items) { item in
                        ShoppingListItemView(
                            item: item,
                            onToggle: { onToggleItem(item) },
                            onEdit: { onEditItem(item) },  // Added for editing
                            onDelete: { onDeleteItem(item) }
                        )
                    }
                    .onMove { indices, newOffset in
                        viewModel.reorderItems(for: listId, fromOffsets: indices, toOffset: newOffset)
                    }
                }
            }
        }
    }
}

struct ShoppingListItemView: View {
    let item: ShoppingListItem
    let onToggle: () -> Void
    let onEdit: () -> Void  // Added for editing
    let onDelete: () -> Void

    var body: some View {
        HStack {
            Button(action: onToggle) {
                Image(
                    systemName: item.is_purchased
                        ? "checkmark.circle.fill" : "circle"
                )
                .foregroundColor(item.is_purchased ? .green : .gray)
            }

            VStack(alignment: .leading) {
                Text(item.name)
                    .font(.custom("AvenirNext-Regular", size: 16))
                Text("Quantity: \(item.quantity)")
                    .font(.custom("AvenirNext-Regular", size: 14))
                    .foregroundColor(.gray)

                if let memo = item.memo, !memo.isEmpty {
                    Text(memo)
                        .font(.custom("AvenirNext-Italic", size: 14))
                        .foregroundColor(.secondary)
                        .lineLimit(2)
                        .padding(.top, 2)
                }
            }

            Spacer()
        }
        .swipeActions(edge: .trailing) {
            Button(action: onEdit) {
                Label("Edit", systemImage: "pencil")
            }
            .tint(.blue)
            
            Button(role: .destructive, action: onDelete) {
                Label("Delete", systemImage: "trash")
            }
        }
    }
}

struct ShoppingListView_Previews: PreviewProvider {
    static var previews: some View {
        ShoppingListView(groupId: "78ccc2e7-9509-4cfa-a7e4-ff2f67b04a55")
            .previewDevice(PreviewDevice(rawValue: "iPhone 14 Pro"))
            .previewDisplayName("Shopping List View")
    }
}
