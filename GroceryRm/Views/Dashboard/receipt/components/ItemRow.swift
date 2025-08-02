//
//  ItemRow.swift
//  GroceryRm
//
//  Created by Alan Yang on 2/4/2025.
//

import SwiftUI

struct ItemRow: View {
    @Binding var item: ReceiptItem
    let groupMembers: [GroupMember]
    let categories: [PurchaseCategory]
    let onDelete: () -> Void

    @State private var isExpanded: Bool = true
    @State private var selectedCategory: String // Local state to manage Picker selection

    init(
        item: Binding<ReceiptItem>,
        groupMembers: [GroupMember],
        categories: [PurchaseCategory],
        onDelete: @escaping () -> Void
    ) {
        self._item = item
        self.groupMembers = groupMembers
        self.categories = categories
        self.onDelete = onDelete
        
//        // Debug print the incoming values
//        print("Initializing ItemRow with:")
//        print("- Current item category: \(item.wrappedValue.category)")
//        print("- Available categories: \(categories.map { $0.name })")
        
        // Initialize selectedCategory with the item's category
        self._selectedCategory = State(initialValue: item.wrappedValue.category)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Button(action: {
                    withAnimation {
                        isExpanded.toggle()
                    }
                }) {
                    HStack {
                        Text(item.name.isEmpty ? "New Item" : item.name)
                            .font(.subheadline)
                            .fontWeight(.medium)
                            .foregroundColor(.primary)
                            .padding(.horizontal, 15)
                        
                        Spacer()
                        
                        Text("$\(String(format: "%.2f", item.actual_price))")
                            .font(.subheadline)
                            .foregroundColor(.blue)
                        
                        Image(systemName: isExpanded ? "chevron.down" : "chevron.right")
                            .foregroundColor(.gray)
                    }
                }
                Button(action: onDelete) {
                    Image(systemName: "trash")
                        .foregroundColor(.red)
                }
                .accessibilityLabel("Delete Item")
            }
            if isExpanded {
                VStack(alignment: .leading, spacing: 8) {
                    EditableDetailRow(
                        label: "Name",
                        value: Binding(
                            get: { item.name },
                            set: { item.name = $0 }
                        ),
                        keyboardType: .default
                    )
                    EditableDetailRow(
                        label: "General Name",
                        value: Binding(
                            get: { item.general_name },
                            set: { item.general_name = $0 }
                        ),
                        keyboardType: .default
                    )
                    EditableDetailRow(
                        label: "Quantity",
                        value: Binding(
                            get: { String(format: "%.2f", item.quantity) },
                            set: { if let value = Double($0) { item.quantity = value } }
                        ),
                        keyboardType: .decimalPad
                    )
                    EditableDetailRow(
                        label: "Price",
                        value: Binding(
                            get: { String(format: "%.2f", item.price) },
                            set: { if let value = Double($0) { item.price = value } }
                        ),
                        prefix: "$",
                        keyboardType: .decimalPad
                    )
                    EditableDetailRow(
                        label: "Actual Price",
                        value: Binding(
                            get: { String(format: "%.2f", item.actual_price) },
                            set: { if let value = Double($0) { item.actual_price = value } }
                        ),
                        prefix: "$",
                        keyboardType: .decimalPad
                    )
                    HStack {
                        Text("Category")
                            .font(.subheadline)
                            .foregroundColor(.gray)
                        Spacer()
                        if categories.isEmpty {
                            Text("Loading categories...")
                                .font(.subheadline)
                                .foregroundColor(.gray)
                                .padding(.vertical, 8)
                                .padding(.horizontal, 12)
                                .background(
                                    RoundedRectangle(cornerRadius: 8)
                                        .fill(Color(.systemGray6))
                                )
                        } else {
                            Picker("Category", selection: $selectedCategory) {
                                ForEach(categories, id: \.id) { category in
                                    Text(category.name).tag(category.name)
                                }
                                Text("Miscellaneous").tag("Miscellaneous")
                            }
                            .pickerStyle(MenuPickerStyle())
                            .padding(.vertical, 8)
                            .padding(.horizontal, 12)
                            .background(
                                RoundedRectangle(cornerRadius: 8)
                                    .fill(Color(.systemGray6))
                            )
                        }
                    }
                    Picker("Split Method", selection: Binding(
                        get: { item.split_method ?? "EVENLY" },
                        set: { item.split_method = $0 }
                    )) {
                        Text("Evenly").tag("EVENLY")
                        Text("By User").tag("BY_USER")
                    }
                    .pickerStyle(SegmentedPickerStyle())
                    .padding(.vertical, 4)
                    if item.split_method == "BY_USER" {
                        Picker("Split User", selection: Binding(
                            get: { item.split_user_id },
                            set: { item.split_user_id = $0 }
                        )) {
                            Text("Select a member").tag(String?.none)
                            ForEach(groupMembers) { member in
                                Text(member.name).tag(String?.some(member.id))
                            }
                        }
                        .pickerStyle(MenuPickerStyle())
                        .padding(.vertical, 8)
                        .padding(.horizontal, 12)
                        .background(
                            RoundedRectangle(cornerRadius: 8)
                                .fill(Color(.systemGray6))
                        )
                    }
                }
                .padding(.leading, 16)
            }
        }
        .padding(.vertical, 8)
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(Color(.systemGray6))
        )
        .onChange(of: selectedCategory) {
            item.category = selectedCategory
        }
        .onChange(of: categories) {
            print("Categories updated: \(categories.map { $0.name })")
            if !categories.contains(where: { $0.name == selectedCategory }) {
                if categories.contains(where: { $0.name == item.category }) {
                    selectedCategory = item.category
                } else {
                    selectedCategory = categories.first?.name ?? "Miscellaneous"
                    item.category = selectedCategory
                }
            }
        }
        .onAppear {
            print("ItemRow appeared with selectedCategory: \(selectedCategory)")
            if !categories.isEmpty && !categories.contains(where: { $0.name == item.category }) {
                selectedCategory = categories.first?.name ?? "Miscellaneous"
                item.category = selectedCategory
            }
        }
    }
}

struct ItemRow_Previews: PreviewProvider {
    static var previews: some View {
        PreviewWrapper()
            .previewLayout(.sizeThatFits)
            .padding()
            .background(Color(.systemGroupedBackground))
    }

    struct PreviewWrapper: View {
        @State private var item: ReceiptItem = ReceiptItem(
            name: "Large Eggs",
            general_name: "Eggs",
            quantity: 1.0,
            price: 3.93,
            actual_price: 3.93,
            category: "Food Groceries",
            split_method: "EVENLY",
            split_user_id: nil,
            paid_by_id: nil
        )

        let groupMembers: [GroupMember] = [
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
            )
        ]

        let categories: [PurchaseCategory] = [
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
            )
        ]

        var body: some View {
            ItemRow(
                item: $item,
                groupMembers: groupMembers,
                categories: categories,
                onDelete: {
                    print("Item deleted")
                }
            )
        }
    }
}
