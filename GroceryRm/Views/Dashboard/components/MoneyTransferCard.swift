//
//  MoneyTransferCard.swift
//  GroceryRm
//
//  Created by Alan Yang on 30/3/2025.
//

import SwiftUI

struct MoneyTransferCard: View {
    let debts: [Debt]
    let myMemberId: String
    let payDebt: (String, Double) async -> Void
    @State private var selectedDebt: Debt?

    var body: some View {
        VStack(alignment: .leading, spacing: 15) {
            Text("Money Transfers")
                .font(.custom("AvenirNext-DemiBold", size: 18))

            ForEach(debts, id: \.id) { debt in
                let canPay =
                    debt.debtor.id == myMemberId
                    || debt.creditor.id == myMemberId

                HStack {
                    Text(debt.debtor.icon)
                        .font(.system(size: 24))
                    Text(debt.debtor.name)
                        .font(.custom("AvenirNext-Regular", size: 16))
                    Spacer()
                    Image(systemName: "arrow.right")
                        .foregroundColor(Colors.blue)
                    Text(String(format: "$%.2f", debt.amountValue))
                        .font(.custom("AvenirNext-Regular", size: 16))
                        .foregroundColor(.gray)
                    Spacer()
                    Text(debt.creditor.icon)
                        .font(.system(size: 24))
                    Text(debt.creditor.name)
                        .font(.custom("AvenirNext-Regular", size: 16))
                }
                .padding(.vertical, 5)
                .onTapGesture {
                    if canPay {
                        selectedDebt = debt
                    }
                }
                .disabled(!canPay)
                .opacity(canPay ? 1.0 : 0.5)  // Dim the row if the user can't pay
                .sheet(item: $selectedDebt) { debt in
                    PayDebtView(debt: debt) { amount in
                        await payDebt(debt.id, amount)
                    }
                }
            }
        }
        .padding()
        .background(Color.white)
        .cornerRadius(15)
        .shadow(color: .black.opacity(0.3), radius: 5, x: 0, y: 3)
    }
}

struct MoneyTransferCard_Previews: PreviewProvider {
    static var previews: some View {
        MoneyTransferCard(
            debts: [
                Debt(
                    id: "0162c7d6-43d9-4c0c-9e03-3fca8bd1636f",
                    group: "78ccc2e7-9509-4cfa-a7e4-ff2f67b04a55",
                    debtor: GroupMember(
                        id: "b63a54e4-00ed-4cf6-8f20-3501fe88ea39",
                        group: "78ccc2e7-9509-4cfa-a7e4-ff2f67b04a55",
                        user: 6,
                        name: "Chloe",
                        icon: "👤",
                        joined_at: "2025-03-28T15:18:05.187380Z"
                    ),
                    creditor: GroupMember(
                        id: "666edb99-0fd2-4de3-82b2-ab712f0ed34c",
                        group: "78ccc2e7-9509-4cfa-a7e4-ff2f67b04a55",
                        user: 4,
                        name: "Alan",
                        icon: "👩",
                        joined_at: "2025-03-28T15:16:26.979084Z"
                    ),
                    amount: "1.35",
                    last_updated: "2025-03-28T15:27:54.050056Z"
                ),
                Debt(
                    id: "c41f094c-ef8c-4006-815f-1922299ae598",
                    group: "78ccc2e7-9509-4cfa-a7e4-ff2f67b04a55",
                    debtor: GroupMember(
                        id: "b63a54e4-00ed-4cf6-8f20-3501fe88ea39",
                        group: "78ccc2e7-9509-4cfa-a7e4-ff2f67b04a55",
                        user: 6,
                        name: "Chloe",
                        icon: "👤",
                        joined_at: "2025-03-28T15:18:05.187380Z"
                    ),
                    creditor: GroupMember(
                        id: "4fd48e58-13de-4a21-9b81-f2da4d7222cf",
                        group: "78ccc2e7-9509-4cfa-a7e4-ff2f67b04a55",
                        user: 5,
                        name: "Mandy",
                        icon: "👤",
                        joined_at: "2025-03-28T15:17:18.888386Z"
                    ),
                    amount: "3.31",
                    last_updated: "2025-03-28T15:53:49.815854Z"
                ),
            ],
            myMemberId: "666edb99-0fd2-4de3-82b2-ab712f0ed34c",
            payDebt: { _, _ in }
        )
        .previewLayout(.sizeThatFits)
        .padding()
        .background(Color.gray.opacity(0.1))
        .previewDisplayName("Money Transfer Card")
    }
}
