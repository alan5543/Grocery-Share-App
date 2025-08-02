//
//  ItemsSectionView.swift
//  GroceryRm
//
//  Created by Alan Yang on 2/4/2025.
//

import SwiftUI


struct ItemsSectionView: View {
    @Binding var items: [ReceiptItem]
    let groupMembers: [GroupMember]
    let categories: [PurchaseCategory]
    let splitPreference: SplitPreference // From ConfirmationFormView
    let defaultSplitUserId: String? // From ConfirmationFormView

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "cart.fill")
                    .foregroundColor(.blue)
                Text("Items")
                    .font(.headline)
                    .foregroundColor(.primary)
                Spacer()
                Button(action: {
                    items.append(ReceiptItem(
                        name: "",
                        general_name: "",
                        quantity: 1.0,
                        price: 0.0,
                        actual_price: 0.0,
                        category: categories.first?.name ?? "Miscellaneous",
                        split_method: splitPreference == .defaultByUser ? "BY_USER" : "EVENLY",
                        split_user_id: splitPreference == .defaultByUser ? defaultSplitUserId : nil,
                        paid_by_id: nil
                    ))
                }) {
                    Image(systemName: "plus.circle.fill")
                        .foregroundColor(.blue)
                }
                .accessibilityLabel("Add Item")
            }
            Divider()
            if items.isEmpty {
                Text("No items added.")
                    .font(.subheadline)
                    .foregroundColor(.gray)
                    .padding(.vertical, 8)
            } else {
                ForEach($items.indices, id: \.self) { index in
                    ItemRow(
                        item: $items[index],
                        groupMembers: groupMembers,
                        categories: categories,
                        onDelete: {
                            items.remove(at: index)
                        }
                    )
                }
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 10)
                .fill(Color(.systemBackground))
                .shadow(radius: 2)
        )
        .padding(.horizontal)
    }
}


#Preview {
    // Main preview with all test cases
    VStack(spacing: 20) {
        // Case 1: With items (default split evenly)
        ItemsSectionView(
            items: .constant([
                ReceiptItem(
                    name: "Large Eggs",
                    general_name: "Eggs",
                    quantity: 1.0,
                    price: 3.93,
                    actual_price: 3.93,
                    category: "Food Groceries",
                    split_method: "EVENLY",
                    split_user_id: nil,
                    paid_by_id: nil
                ),
                ReceiptItem(
                    name: "Bananas",
                    general_name: "Banana",
                    quantity: 1.5,
                    price: 1.22,
                    actual_price: 1.83,
                    category: "Food Groceries",
                    split_method: "EVENLY",
                    split_user_id: nil,
                    paid_by_id: nil
                )
            ]),
            groupMembers: PreviewData.groupMembers,
            categories: PreviewData.categories,
            splitPreference: .defaultEvenly,
            defaultSplitUserId: nil
        )
        
        // Case 2: Empty state
        ItemsSectionView(
            items: .constant([]),
            groupMembers: PreviewData.groupMembers,
            categories: PreviewData.categories,
            splitPreference: .defaultEvenly,
            defaultSplitUserId: nil
        )
        
        // Case 3: Split by user
        ItemsSectionView(
            items: .constant([
                ReceiptItem(
                    name: "Steak",
                    general_name: "Meat",
                    quantity: 1.0,
                    price: 12.99,
                    actual_price: 12.99,
                    category: "Meat",
                    split_method: "BY_USER",
                    split_user_id: PreviewData.groupMembers[0].id,
                    paid_by_id: nil
                )
            ]),
            groupMembers: PreviewData.groupMembers,
            categories: PreviewData.categories,
            splitPreference: .defaultByUser,
            defaultSplitUserId: PreviewData.groupMembers[0].id
        )
    }
    .padding()
    .background(Color(.systemGroupedBackground))
}

// Preview data container
struct PreviewData {
    static let groupMembers: [GroupMember] = [
        GroupMember(
            id: "1",
            group: "group1",
            user: 101,
            name: "John Doe",
            icon: "person.circle.fill",
            joined_at: "2023-01-15T10:30:00Z"
        ),
        GroupMember(
            id: "2",
            group: "group1",
            user: 102,
            name: "Jane Smith",
            icon: "person.crop.circle",
            joined_at: "2023-02-20T14:45:00Z"
        ),
        GroupMember(
            id: "3",
            group: "group1",
            user: 103,
            name: "Bob Johnson",
            icon: "person.fill",
            joined_at: "2023-03-05T09:15:00Z"
        )
    ]
    
    static let categories: [PurchaseCategory] = [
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
            is_default: false,
            created_at: ""
        ),
        PurchaseCategory(
            id: "3",
            group: "group1",
            name: "Dairy",
            is_default: false,
            created_at: ""
        )
    ]
}
