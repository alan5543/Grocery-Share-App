//
//  HistoryView.swift
//  GroceryRm
//
//  Created by Alan Yang on 29/3/2025.
//

// Sources/Views/Dashboard/HistoryView.swift
import SwiftUI

struct HistoryView: View {
    @StateObject private var viewModel: HistoryViewModel
    let groupId: String
    @EnvironmentObject private var appState: AppState

    @State private var showingSortOptions = false
    @State private var showingFilterOptions = false
    @State private var lastFetchedGroupId: String?  // Track the last fetched group ID
    

    init(groupId: String) {
        self.groupId = groupId
        self._viewModel = StateObject(wrappedValue: HistoryViewModel(groupId: groupId))
    }

    var body: some View {
        NavigationView {
            VStack {
                // Summary Header
                VStack {
                    Text("Total Spent: $\(String(format: "%.2f", viewModel.totalSpent))")
                        .font(.custom("AvenirNext-DemiBold", size: 18))
                        .foregroundColor(.white.opacity(0.9))
                    Text("Total Items: \(viewModel.totalItems)")
                        .font(.custom("AvenirNext-Regular", size: 16))
                        .foregroundColor(.white.opacity(0.9))
                }
                .padding(.vertical, 8)
                .frame(maxWidth: .infinity)
                .background(
                    LinearGradient(
                        gradient: Gradient(colors: [Colors.pink, Colors.pink.opacity(0.8)]),
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )

                // Search Bar
                SearchBar(text: $viewModel.searchQuery) { newValue in
                    Task {
                        await viewModel.fetchHistoryItems(reset: true)
                    }
                }
                .padding(.horizontal)

                // Filter and Sort Controls
                HStack {
                    // View Type Picker
                    Picker("View", selection: $viewModel.selectedView) {
                        Text("My Items").tag("my_items")
                        Text("Group Items").tag("group_items")
                    }
                    .pickerStyle(SegmentedPickerStyle())
                    .onChange(of: viewModel.selectedView) {
                        Task {
                            await viewModel.fetchHistoryItems(reset: true)
                        }
                    }

                    Spacer()

                    // Sort Button
                    Button(action: {
                        showingSortOptions = true
                    }) {
                        Image(systemName: "arrow.up.arrow.down")
                            .foregroundColor(.blue)
                    }
                    .actionSheet(isPresented: $showingSortOptions) {
                        ActionSheet(
                            title: Text("Sort By"),
                            buttons: [
                                .default(Text("Purchase Date (Desc)")) {
                                    viewModel.selectedSortBy = "purchase_date"
                                    viewModel.selectedSortOrder = "desc"
                                    Task {
                                        await viewModel.fetchHistoryItems(reset: true)
                                    }
                                },
                                .default(Text("Purchase Date (Asc)")) {
                                    viewModel.selectedSortBy = "purchase_date"
                                    viewModel.selectedSortOrder = "asc"
                                    Task {
                                        await viewModel.fetchHistoryItems(reset: true)
                                    }
                                },
                                .default(Text("Price (Desc)")) {
                                    viewModel.selectedSortBy = "price"
                                    viewModel.selectedSortOrder = "desc"
                                    Task {
                                        await viewModel.fetchHistoryItems(reset: true)
                                    }
                                },
                                .default(Text("Price (Asc)")) {
                                    viewModel.selectedSortBy = "price"
                                    viewModel.selectedSortOrder = "asc"
                                    Task {
                                        await viewModel.fetchHistoryItems(reset: true)
                                    }
                                },
                                .default(Text("Quantity (Desc)")) {
                                    viewModel.selectedSortBy = "quantity"
                                    viewModel.selectedSortOrder = "desc"
                                    Task {
                                        await viewModel.fetchHistoryItems(reset: true)
                                    }
                                },
                                .default(Text("Quantity (Asc)")) {
                                    viewModel.selectedSortBy = "quantity"
                                    viewModel.selectedSortOrder = "asc"
                                    Task {
                                        await viewModel.fetchHistoryItems(reset: true)
                                    }
                                },
                                .cancel()
                            ]
                        )
                    }

                    // Filter Button
                    Button(action: {
                        showingFilterOptions = true
                    }) {
                        Image(systemName: "line.3.horizontal.decrease.circle")
                            .foregroundColor(.blue)
                    }
                    .sheet(isPresented: $showingFilterOptions) {
                        NavigationView {
                            Form {
                                Section(header: Text("Filter by Category")) {
                                    Picker("Category", selection: $viewModel.selectedCategoryId) {
                                        Text("All Categories").tag(String?.none)
                                        ForEach(viewModel.categories) { category in
                                            Text(category.name).tag(String?.some(category.id))
                                        }
                                    }
                                    .pickerStyle(.menu)
                                }
                            }
                            .navigationTitle("Filter Options")
                            .toolbar {
                                ToolbarItem(placement: .cancellationAction) {
                                    Button("Cancel") {
                                        showingFilterOptions = false
                                    }
                                }
                                ToolbarItem(placement: .confirmationAction) {
                                    Button("Apply") {
                                        Task {
                                            await viewModel.fetchHistoryItems(reset: true)
                                            showingFilterOptions = false
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
                .padding(.horizontal)
                .padding(.vertical, 8)

                // History Items List
                List {
                    if viewModel.historyItems.isEmpty && !viewModel.isLoading {
                        Text("No items found.")
                            .font(.custom("AvenirNext-Regular", size: 16))
                            .foregroundColor(.gray)
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                    }

                    ForEach(viewModel.historyItems) { item in
                        PurchaseHistoryItemView(item: item)
                            .onAppear {
                                if item.id == viewModel.historyItems.last?.id {
                                    Task {
                                        await viewModel.fetchHistoryItems()
                                    }
                                }
                            }
                    }

                    if viewModel.isLoading {
                        ProgressView("Loading...")
                            .frame(maxWidth: .infinity, alignment: .center)
                            .padding()
                    }
                }
                .listStyle(PlainListStyle())

                if let errorMessage = viewModel.errorMessage {
                    Text("Error: \(errorMessage)")
                        .foregroundColor(.red)
                        .padding()
                }
            }
            .task {
                await viewModel.fetchCategories()
                await viewModel.fetchHistoryItems(reset: true)
            }
            .onChange(of: appState.currentGroup?.id) { oldValue, newValue in
                // Fetch new data when the group changes
                Task {
                    await fetchHistoryIfNeeded()
                }
            }
        }
    }
    
    private func fetchHistoryIfNeeded() async {
        guard let currentGroupId = appState.currentGroup?.id else {
            // No group selected, clear the dashboard
            await MainActor.run {
                viewModel.historyItems = []
                viewModel.categories = []
                lastFetchedGroupId = nil
            }
            return
        }
        
        viewModel.setGroupId(newGroupId: currentGroupId.uuidString)
        
        // Only fetch if the group ID has changed
        if lastFetchedGroupId?.lowercased()
            != currentGroupId.uuidString.lowercased()
        {
            await viewModel.fetchCategories()
            await viewModel.fetchHistoryItems(reset: true)
            
            await MainActor.run {
                lastFetchedGroupId = currentGroupId.uuidString.lowercased()
            }
        }
    }
}

// History Item View
struct PurchaseHistoryItemView: View {
    let item: PurchaseHistoryItem

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(item.name)
                    .font(.custom("AvenirNext-Medium", size: 16))
                    .foregroundColor(.primary)
                Spacer()
                Text("$\(String(format: "%.2f", item.priceAsDouble))")
                    .font(.custom("AvenirNext-DemiBold", size: 16))
                    .foregroundColor(.blue)
            }

            Text("General: \(item.general_name)")
                .font(.custom("AvenirNext-Regular", size: 14))
                .foregroundColor(.gray)

            Text("Quantity: \(String(format: "%.1f", item.quantity))")
                .font(.custom("AvenirNext-Regular", size: 14))
                .foregroundColor(.gray)

            Text("Category: \(item.category.name)")
                .font(.custom("AvenirNext-Regular", size: 14))
                .foregroundColor(.gray)

            Text("Purchased: \(item.purchase_date)")
                .font(.custom("AvenirNext-Regular", size: 14))
                .foregroundColor(.gray)

            Text("Receipt: \(item.receipt_name)")
                .font(.custom("AvenirNext-Regular", size: 14))
                .foregroundColor(.gray)
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(8)
        .shadow(radius: 1)
        .padding(.horizontal)
        .padding(.vertical, 4)
    }
}

// Search Bar Component
struct SearchBar: View {
    @Binding var text: String
    let onCommit: (String) -> Void
    @State private var searchTask: Task<Void, Never>?

    var body: some View {
        HStack {
            TextField("Search items...", text: $text, onCommit: {
                searchTask?.cancel()
                searchTask = Task {
                    try? await Task.sleep(nanoseconds: 500_000_000) // 0.5 seconds debounce
                    onCommit(text)
                }
            })
            .padding(8)
            .background(Color(.systemGray6))
            .cornerRadius(8)
            .padding(.vertical, 4)

            if !text.isEmpty {
                Button(action: {
                    text = ""
                    onCommit("")
                }) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.gray)
                }
                .padding(.trailing, 8)
            }
        }
    }
}

struct HistoryView_Previews: PreviewProvider {
    static var previews: some View {
        HistoryView(groupId: "78ccc2e7-9509-4cfa-a7e4-ff2f67b04a55")
            .previewDevice(PreviewDevice(rawValue: "iPhone 14 Pro"))
            .previewDisplayName("History View")
    }
}
