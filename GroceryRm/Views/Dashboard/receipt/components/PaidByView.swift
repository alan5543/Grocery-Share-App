//
//  PaidByView.swift
//  GroceryRm
//
//  Created by Alan Yang on 2/4/2025.
//

import SwiftUI


struct PaidByView: View {
    @Binding var paidById: String?
    let groupMembers: [GroupMember]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "person.fill")
                    .foregroundColor(.blue)
                Text("Paid By")
                    .font(.headline)
                    .foregroundColor(.primary)
            }
            Divider()
            Picker("Paid By", selection: $paidById) {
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
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 10)
                .fill(Color(.systemBackground))
                .shadow(radius: 2)
        )
        .padding(.horizontal)
    }
}


// Preview for PaidByView
struct PaidByView_Previews: PreviewProvider {
    static var previews: some View {
        // Create a wrapper view to provide @State for the binding
        PreviewWrapper()
            .previewLayout(.sizeThatFits)
            .padding()
            .background(Color(.systemGroupedBackground))
    }

    // Wrapper view to provide @State for the binding and sample group members
    struct PreviewWrapper: View {
        @State private var paidById: String? = nil

        // Sample group members data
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

        var body: some View {
            PaidByView(
                paidById: $paidById,
                groupMembers: groupMembers
            )
        }
    }
}
