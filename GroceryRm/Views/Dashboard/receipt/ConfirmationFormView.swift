//
//  ConfirmationFormView.swift
//  GroceryRm
//
//  Created by Alan Yang on 31/3/2025.
//

import SwiftUI

// Main Confirmation Form View
struct ConfirmationFormView: View {
    @ObservedObject var viewModel: AddReceiptViewModel
    let receiptPreview: ReceiptPreviewResponse?
    let onDismiss: () -> Void
    let groupId: String
    @State private var isConfirming = false

    @State private var receiptName: String
    @State private var totalAmount: String
    @State private var subtotal: String
    @State private var taxAmount: String
    @State private var taxRate: String
    @State private var discountAmount: String
    @State private var discountRate: String
    @State private var purchaseDate: Date
    @State private var items: [ReceiptItem]
    @State private var paidById: String?
    @State private var showingErrorAlert = false
    @State private var showingDatePicker = false

    // Updated state for split preference
    @State private var splitPreference: SplitPreference = .selectIndividually
    @State private var defaultSplitUserId: String? = nil

    private let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter
    }()

    init(
        groupId: String,
        viewModel: AddReceiptViewModel,
        receiptPreview: ReceiptPreviewResponse?,
        onDismiss: @escaping () -> Void
    ) {
        self.groupId = groupId
        self.viewModel = viewModel
        self.receiptPreview = receiptPreview
        self.onDismiss = onDismiss

//        print("receiptPreview")
//        print(receiptPreview)
        
        if let preview = receiptPreview {
            self._receiptName = State(initialValue: preview.name)
            self._totalAmount = State(
                initialValue: preview.total_amount == 0
                    ? "" : String(format: "%.2f", preview.total_amount))
            self._subtotal = State(
                initialValue: preview.subtotal == 0
                    ? "" : String(format: "%.2f", preview.subtotal))
            self._taxAmount = State(
                initialValue: preview.tax_amount == 0
                    ? "" : String(format: "%.2f", preview.tax_amount))
            self._taxRate = State(
                initialValue: preview.tax_rate == 0
                    ? "" : String(format: "%.2f", preview.tax_rate))
            self._discountAmount = State(
                initialValue: preview.discount_amount == 0
                    ? "" : String(format: "%.2f", preview.discount_amount))
            self._discountRate = State(
                initialValue: preview.discount_rate == 0
                    ? "" : String(format: "%.2f", preview.discount_rate))
            let dateFormatter = DateFormatter()
            dateFormatter.dateFormat = "yyyy-MM-dd"
            self._purchaseDate = State(
                initialValue: dateFormatter.date(from: preview.purchase_date)
                    ?? Date())
            self._items = State(
                initialValue: preview.items.map { item in
                    var mutableItem = item
                    mutableItem.split_method = "EVENLY"
                    mutableItem.split_user_id = nil
                    mutableItem.paid_by_id = nil
                    return mutableItem
                })
            self._paidById = State(initialValue: nil)
        } else {
            self._receiptName = State(initialValue: "")
            self._totalAmount = State(initialValue: "")
            self._subtotal = State(initialValue: "")
            self._taxAmount = State(initialValue: "")
            self._taxRate = State(initialValue: "")
            self._discountAmount = State(initialValue: "")
            self._discountRate = State(initialValue: "")
            self._purchaseDate = State(initialValue: Date())
            self._items = State(initialValue: [])
            self._paidById = State(initialValue: nil)
        }
    }

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    ReceiptHeaderView(
                        receiptName: $receiptName,
                        totalAmount: $totalAmount,
                        purchaseDate: purchaseDate
                    )

                    ReceiptDetailsView(
                        subtotal: $subtotal,
                        taxAmount: $taxAmount,
                        taxRate: $taxRate,
                        discountAmount: $discountAmount,
                        discountRate: $discountRate,
                        purchaseDate: $purchaseDate,
                        showingDatePicker: $showingDatePicker
                    )

                    PaidByView(
                        paidById: $paidById,
                        groupMembers: viewModel.groupMembers
                    )

                    // Updated Default Split Settings Section
                    DefaultSplitSettingsView(
                        splitPreference: $splitPreference,
                        defaultSplitUserId: $defaultSplitUserId,
                        groupMembers: viewModel.groupMembers
                    )
                    .onChange(of: splitPreference) {
                        switch splitPreference {
                        case .defaultEvenly:
                            for index in items.indices {
                                items[index].split_method = "EVENLY"
                                items[index].split_user_id = nil
                            }
                        case .defaultByUser:
                            for index in items.indices {
                                items[index].split_method = "BY_USER"
                                items[index].split_user_id = defaultSplitUserId
                            }
                        case .selectIndividually:
                            // Do nothing, let the user set each item manually
                            break
                        }
                    }
                    .onChange(of: defaultSplitUserId) {
                        if splitPreference == .defaultByUser {
                            for index in items.indices {
                                items[index].split_user_id = defaultSplitUserId
                            }
                        }
                    }

                    ItemsSectionView(
                        items: $items,
                        groupMembers: viewModel.groupMembers,
                        categories: viewModel.categories,
                        splitPreference: splitPreference,  // Pass split preference
                        defaultSplitUserId: defaultSplitUserId  // Pass default split user
                    )
                }
                .padding(.vertical)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Confirm Receipt")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        onDismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Confirm") {
                        isConfirming = true
                        Task {
                            for index in items.indices {
                                items[index].paid_by_id = paidById
                            }

                            let request = ReceiptConfirmationRequest(
                                name: receiptName,
                                total_amount: Double(totalAmount) ?? 0.0,
                                subtotal: Double(subtotal) ?? 0.0,
                                tax_amount: Double(taxAmount) ?? 0.0,
                                tax_rate: Double(taxRate) ?? 0.0 / 100,
                                discount_amount: Double(discountAmount) ?? 0.0,
                                discount_rate: Double(discountRate) ?? 0.0
                                    / 100,
                                purchase_date: dateFormatter.string(
                                    from: purchaseDate),
                                items: items,
                                error: nil
                            )

                            // Print the request before sending
                            //                            print("Sending request to backend:")
                            //                            if let jsonData = try? JSONEncoder().encode(
                            //                                request),
                            //                                let jsonString = String(
                            //                                    data: jsonData, encoding: .utf8)
                            //                            {
                            //                                print(jsonString)
                            //                            } else {
                            //                                print("Failed to encode request as JSON")
                            //                                print(request)
                            //                            }
                            //                            onDismiss()

                            let success = await viewModel.confirmReceipt(
                                request)
                            isConfirming = false
                            
                            if success {
                                onDismiss()
                            } else {
                                showingErrorAlert = true
                            }
                        }
                    }
                    .disabled(!isFormValid || isConfirming)
                }
            }
            .alert(isPresented: $showingErrorAlert) {
                Alert(
                    title: Text("Error"),
                    message: Text(
                        viewModel.errorMessage ?? "An error occurred."),
                    dismissButton: .default(Text("OK"))
                )
            }
            .task {
                await viewModel.fetchCategories(groupId: groupId.lowercased())
            }
            // Add this modifier to your main ScrollView or NavigationView
            .overlay {
                if isConfirming {
                    Color.black.opacity(0.4)
                        .ignoresSafeArea()
                        .overlay(
                            ProgressView()
                                .scaleEffect(1.5)
                                .tint(.white)
                        )
                }
            }
        }
    }

    private var isFormValid: Bool {
        !receiptName.isEmpty
            && Double(totalAmount) != nil
            && Double(subtotal) != nil
            //        && Double(taxAmount) != nil
            //            && (taxRate.isEmpty || Double(taxRate) != nil)
            //            && Double(discountAmount) != nil
            //            && (discountRate.isEmpty || Double(discountRate) != nil)
            && !items.isEmpty && paidById != nil
            && items.allSatisfy { item in
                !item.name.isEmpty
                    //                && !item.general_name.isEmpty
                    && item.quantity > 0
                    && item.price >= 0
                    && item.actual_price >= 0
                    && !item.category.isEmpty
                    && (item.split_method == "EVENLY"
                        || (item.split_method == "BY_USER"
                            && item.split_user_id != nil))
            }
    }
}

// Preview
struct ConfirmationFormView_Previews: PreviewProvider {
    class MockAddReceiptViewModel: AddReceiptViewModel {
        private var mockMembers: [GroupMember] = [
            GroupMember(
                id: "4fd48e58-13de-4a21-9b81-f2da4d7222cf",
                group: "group1",
                user: 101,
                name: "John Doe",
                icon: "person.circle.fill",
                joined_at: "2023-01-15T10:30:00Z"
            ),
            GroupMember(
                id: "666edb99-0fd2-4de3-82b2-ab712f0ed34c",
                group: "group1",
                user: 102,
                name: "Jane Smith",
                icon: "person.crop.circle",
                joined_at: "2023-02-20T14:45:00Z"
            ),
            GroupMember(
                id: "b63a54e4-00ed-4cf6-8f20-3501fe88ea39",
                group: "group1",
                user: 103,
                name: "Bob Johnson",
                icon: "person.fill",
                joined_at: "2023-03-05T09:15:00Z"
            ),
        ]

        private var mockCategories: [PurchaseCategory] = [
            PurchaseCategory(
                id: "1",
                group: "group1",
                name: "Food Groceries",
                is_default: true,
                created_at: ""
            ),
            PurchaseCategory(
                id: "2",
                group: "group1",
                name: "Meat",
                is_default: true,
                created_at: ""
            ),
            PurchaseCategory(
                id: "3",
                group: "group1",
                name: "Seafood",
                is_default: true,
                created_at: ""
            ),
        ]

        override var groupMembers: [GroupMember] {
            get { mockMembers }
            set { mockMembers = newValue }
        }

        override var categories: [PurchaseCategory] {
            get { mockCategories }
            set { mockCategories = newValue }
        }

        override func confirmReceipt(_ request: ReceiptConfirmationRequest)
            async -> Bool
        {
            print("Mock confirmation with: \(request)")
            return true
        }
    }

    static let sampleReceiptPreview = ReceiptPreviewResponse(
        name: "Loblaws Receipt 03/26/2025",
        total_amount: 19.68,
        subtotal: 19.68,
        tax_amount: 0.0,
        tax_rate: 0.0,
        discount_amount: 0.0,
        discount_rate: 0.0,
        purchase_date: "2025-03-26",
        items: [
            ReceiptItem(
                name: "Cate Gs Cnty Msh",
                general_name: "Grocery",
                quantity: 1,
                price: 2.0,
                actual_price: 2.0,
                category: "Food Groceries",
                split_method: "EVENLY",
                split_user_id: nil,
                paid_by_id: nil
            ),
            ReceiptItem(
                name: "Large Eggs",
                general_name: "Eggs",
                quantity: 1,
                price: 3.93,
                actual_price: 3.93,
                category: "Food Groceries",
                split_method: "EVENLY",
                split_user_id: nil,
                paid_by_id: nil
            ),
            ReceiptItem(
                name: "Banana",
                general_name: "Banana",
                quantity: 1,
                price: 1.22,
                actual_price: 1.22,
                category: "Food Groceries",
                split_method: "EVENLY",
                split_user_id: nil,
                paid_by_id: nil
            ),
            ReceiptItem(
                name: "Chkn Thigh Cp",
                general_name: "Chicken",
                quantity: 1,
                price: 4.54,
                actual_price: 4.54,
                category: "Meat",
                split_method: "EVENLY",
                split_user_id: nil,
                paid_by_id: nil
            ),
            ReceiptItem(
                name: "Shrmp Raw Peeled",
                general_name: "Shrimp",
                quantity: 1,
                price: 7.99,
                actual_price: 7.99,
                category: "Seafood",
                split_method: "EVENLY",
                split_user_id: nil,
                paid_by_id: nil
            ),
        ],
        error: nil
    )

    static var previews: some View {
        ConfirmationFormView(
            groupId: "",
            viewModel: MockAddReceiptViewModel(groupId: ""),
            receiptPreview: sampleReceiptPreview,
            onDismiss: {}
        )
    }
}
