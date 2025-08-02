//
//  SettingsView.swift
//  GroceryRm
//
//  Created by Alan Yang on 29/3/2025.
//

// Sources/Views/Dashboard/SettingsView.swift
import SwiftUI

struct SettingsView: View {
    @StateObject private var viewModel: SettingsViewModel
    @EnvironmentObject private var appState: AppState
    let groupId: String

    @State private var showingAddCategorySheet = false
    @State private var showingEditCategorySheet = false
    @State private var showingWithdrawConfirmation = false
    @State private var showingLogoutConfirmation = false
    @State private var newCategoryName = ""
    @State private var editingCategory: PurchaseCategory?
    @State private var editedCategoryName = ""
    @State private var lastFetchedGroupId: String?  // Track the last fetched group ID

    @Environment(\.dismiss) var dismiss // For navigation after withdraw/logout

    init(groupId: String) {
        self.groupId = groupId
        self._viewModel = StateObject(wrappedValue: SettingsViewModel(appState: AppState()))
    }

    var body: some View {
        NavigationView {
            List {
                // Group Information Section
                Section(header: Text("Group Information")) {
                    if let group = appState.currentGroup {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Name: \(group.name)")
                                .font(.custom("AvenirNext-Medium", size: 16))
                            Text("Created: \(group.createdAt)")
                                .font(.custom("AvenirNext-Regular", size: 14))
                                .foregroundColor(.gray)
                            Button(action: {
                                shareGroupLink(link: group.inviteCode)
                            }) {
                                HStack {
                                    Text("Share Group Link")
                                        .font(.custom("AvenirNext-Medium", size: 16))
                                        .foregroundColor(.blue)
                                    Spacer()
                                    Image(systemName: "square.and.arrow.up")
                                        .foregroundColor(.blue)
                                }
                            }
                        }
                    } else {
                        Text("No group selected.")
                            .font(.custom("AvenirNext-Regular", size: 16))
                            .foregroundColor(.gray)
                    }
                }

                // Group Members Section
                Section(header: Text("Group Members")) {
                    if viewModel.groupMembers.isEmpty {
                        Text("No members found.")
                            .font(.custom("AvenirNext-Regular", size: 16))
                            .foregroundColor(.gray)
                    } else {
                        ForEach(viewModel.groupMembers) { member in
                            HStack {
                                Text(member.icon)
                                    .font(.system(size: 24))
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(member.name)
                                        .font(.custom("AvenirNext-Medium", size: 16))
                                    Text("Joined: \(member.joined_at)")
                                        .font(.custom("AvenirNext-Regular", size: 14))
                                        .foregroundColor(.gray)
                                }
                            }
                            .padding(.vertical, 4)
                        }
                    }
                }

                // Categories Section
                Section(
                    header: HStack {
                        Text("Categories")
                        Spacer()
                        Button(action: {
                            showingAddCategorySheet = true
                        }) {
                            Image(systemName: "plus.circle.fill")
                                .foregroundColor(.blue)
                        }
                    }
                ) {
                    if viewModel.categories.isEmpty {
                        Text("No categories found.")
                            .font(.custom("AvenirNext-Regular", size: 16))
                            .foregroundColor(.gray)
                    } else {
                        ForEach(viewModel.categories) { category in
                            HStack {
                                Text(category.name)
                                    .font(.custom("AvenirNext-Regular", size: 16))
                                Spacer()
                                if !category.is_default {
                                    Button(action: {
                                        editingCategory = category
                                        editedCategoryName = category.name
                                        showingEditCategorySheet = true
                                    }) {
                                        Image(systemName: "pencil")
                                            .foregroundColor(.blue)
                                    }
                                }
                            }
                            .padding(.vertical, 4)
                        }
                    }
                }

                // Withdraw and Logout Section
                Section {
                    Button(action: {
                        showingWithdrawConfirmation = true
                    }) {
                        Text("Withdraw from Group")
                            .font(.custom("AvenirNext-Medium", size: 16))
                            .foregroundColor(.red)
                    }
                    .alert(isPresented: $showingWithdrawConfirmation) {
                        Alert(
                            title: Text("Withdraw from Group"),
                            message: Text("Are you sure you want to withdraw from this group? This action cannot be undone."),
                            primaryButton: .destructive(Text("Withdraw")) {
                                Task {
                                    let success = await viewModel.withdrawFromGroup()
                                    if success {
                                        appState.currentGroup = nil // Clear the current group
                                        dismiss() // Navigate back to group selection screen
                                    }
                                }
                            },
                            secondaryButton: .cancel()
                        )
                    }

                    Button(action: {
                        showingLogoutConfirmation = true
                    }) {
                        Text("Logout")
                            .font(.custom("AvenirNext-Medium", size: 16))
                            .foregroundColor(.red)
                    }
                    .alert(isPresented: $showingLogoutConfirmation) {
                        Alert(
                            title: Text("Logout"),
                            message: Text("Are you sure you want to log out?"),
                            primaryButton: .destructive(Text("Logout")) {
                                Task {
                                    let success = viewModel.logout()
                                    if success {
                                        appState.currentGroup = nil // Clear the current group
                                        dismiss() // Navigate back to login screen
                                    }
                                }
                            },
                            secondaryButton: .cancel()
                        )
                    }
                }
            }
            .navigationTitle("Settings")
            .sheet(isPresented: $showingAddCategorySheet) {
                NavigationView {
                    Form {
                        Section(header: Text("New Category")) {
                            TextField("Category Name", text: $newCategoryName)
                        }
                    }
                    .navigationTitle("Add Category")
                    .toolbar {
                        ToolbarItem(placement: .cancellationAction) {
                            Button("Cancel") {
                                newCategoryName = ""
                                showingAddCategorySheet = false
                            }
                        }
                        ToolbarItem(placement: .confirmationAction) {
                            Button("Add") {
                                Task {
                                    await viewModel.createCategory(
                                        name: newCategoryName,
                                        groupId: groupId
                                    )
                                    newCategoryName = ""
                                    showingAddCategorySheet = false
                                }
                            }
                            .disabled(newCategoryName.isEmpty)
                        }
                    }
                }
            }
            .sheet(isPresented: $showingEditCategorySheet) {
                NavigationView {
                    Form {
                        Section(header: Text("Edit Category")) {
                            TextField("Category Name", text: $editedCategoryName)
                        }
                    }
                    .navigationTitle("Edit Category")
                    .toolbar {
                        ToolbarItem(placement: .cancellationAction) {
                            Button("Cancel") {
                                editedCategoryName = ""
                                editingCategory = nil
                                showingEditCategorySheet = false
                            }
                        }
                        ToolbarItem(placement: .confirmationAction) {
                            Button("Save") {
                                if let category = editingCategory {
                                    Task {
                                        await viewModel.updateCategory(categoryId: category.id, name: editedCategoryName)
                                        editedCategoryName = ""
                                        editingCategory = nil
                                        showingEditCategorySheet = false
                                    }
                                }
                            }
                            .disabled(editedCategoryName.isEmpty)
                        }
                    }
                }
            }
            .task {
                await fetchSettingIfNeeded()
            }
            .onChange(of: appState.currentGroup?.id) { oldValue, newValue in
                // Fetch new data when the group changes
                Task {
                    await fetchSettingIfNeeded()
                }
            }
        }
        .environmentObject(appState) // Ensure AppState is passed to child views
        
    }
    
    private func fetchSettingIfNeeded() async {
        guard let currentGroupId = appState.currentGroup?.id else {
            // No group selected, clear the dashboard
            await MainActor.run {
                viewModel.groupMembers = []
                viewModel.categories = []
                lastFetchedGroupId = nil
            }
            return
        }

        // Only fetch if the group ID has changed
        if lastFetchedGroupId?.lowercased()
            != currentGroupId.uuidString.lowercased()
        {
            await viewModel.fetchGroupMembers(groupId: currentGroupId.uuidString.lowercased())
            await viewModel.fetchCategories(groupId: currentGroupId.uuidString.lowercased())
            await MainActor.run {
                lastFetchedGroupId = currentGroupId.uuidString.lowercased()
            }
        }
    }

    private func shareGroupLink(link: String) {
        let activityController = UIActivityViewController(activityItems: [URL(string: link)!], applicationActivities: nil)
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
           let rootViewController = windowScene.windows.first?.rootViewController {
            rootViewController.present(activityController, animated: true, completion: nil)
        }
    }
}

struct SettingsView_Previews: PreviewProvider {
    static var previews: some View {
        let appState = AppState()
        appState.currentGroup = Group(
            id: UUID(),
            name: "Family Groceries",
            icon: "fdd",
            creator: 0,
            inviteCode: "",
            createdAt: "2025-03-28T15:16:26.964259Z"
        )
        return SettingsView(groupId: "78ccc2e7-9509-4cfa-a7e4-ff2f67b04a55")
            .environmentObject(appState)
            .previewDevice(PreviewDevice(rawValue: "iPhone 14 Pro"))
            .previewDisplayName("Settings View")
    }
}
