//
//  GroupExpenseCard.swift
//  GroceryRm
//
//  Created by Alan Yang on 30/3/2025.
//

import SwiftUI

struct GroupExpenseCard: View {
    let total: Double
    let members: [MemberExpense]
    @Binding var isPresented: Bool // Binding to control sheet presentation
    let fetchOtherExpenseDetails: (String) async -> Void // Now accepts a userId
    
    var body: some View {
        VStack(alignment: .leading, spacing: 15) {
            Text("Group Total Expense")
                .font(.custom("AvenirNext-DemiBold", size: 18))
            Text(String(format: "$%.2f", total))
                .font(.custom("AvenirNext-Bold", size: 26))
            
            Text("Ranking")
                .font(.custom("AvenirNext-Medium", size: 16))
                .padding(.top, 5)
            
            ForEach(members.sorted(by: { $0.expenseValue > $1.expenseValue })) { member in
                Button(action: {
                    Task {
                        await fetchOtherExpenseDetails(member.group_member.id) // Pass userId here
                        isPresented = true
                    }
                }) {
                    HStack {
                        Text(member.group_member.icon)
                            .font(.system(size: 24))
                        Text(member.group_member.name)
                            .font(.custom("AvenirNext-Regular", size: 16))
                        Spacer()
                        Text(String(format: "$%.2f", member.expenseValue))
                            .font(.custom("AvenirNext-Regular", size: 16))
                            .foregroundColor(.gray)
                    }
                    .padding(.vertical, 5)
                }
            }
        }
        .padding()
        .background(Color.white)
        .cornerRadius(15)
        .shadow(color: .black.opacity(0.3), radius: 5, x: 0, y: 3)
    }
}

struct GroupExpenseCard_Previews: PreviewProvider {
    static var previews: some View {
        GroupExpenseCard(
            total: 24.7,
            members: [
                MemberExpense(
                    group_member: GroupMember(
                        id: "4fd48e58-13de-4a21-9b81-f2da4d7222cf",
                        group: "78ccc2e7-9509-4cfa-a7e4-ff2f67b04a55",
                        user: 5,
                        name: "Mandy",
                        icon: "👤",
                        joined_at: "2025-03-28T15:17:18.888386Z"
                    ),
                    total_expense: "11.62"
                ),
                MemberExpense(
                    group_member: GroupMember(
                        id: "666edb99-0fd2-4de3-82b2-ab712f0ed34c",
                        group: "78ccc2e7-9509-4cfa-a7e4-ff2f67b04a55",
                        user: 4,
                        name: "Alan",
                        icon: "👩",
                        joined_at: "2025-03-28T15:16:26.979084Z"
                    ),
                    total_expense: "8.42"
                ),
                MemberExpense(
                    group_member: GroupMember(
                        id: "b63a54e4-00ed-4cf6-8f20-3501fe88ea39",
                        group: "78ccc2e7-9509-4cfa-a7e4-ff2f67b04a55",
                        user: 6,
                        name: "Chloe",
                        icon: "👤",
                        joined_at: "2025-03-28T15:18:05.187380Z"
                    ),
                    total_expense: "4.66"
                )
            ],
            isPresented: .constant(false),
            fetchOtherExpenseDetails: { userId in
                print("Fetching details for user: \(userId)")
                // Simulate an async call in preview
                try? await Task.sleep(nanoseconds: 500_000_000)
            }
        )
        .previewLayout(.sizeThatFits)
        .padding()
        .background(Color.gray.opacity(0.1))
        .previewDisplayName("Group Expense Card")
    }
}
