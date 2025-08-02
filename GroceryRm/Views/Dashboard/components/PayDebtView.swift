//
//  PayDebtView.swift
//  GroceryRm
//
//  Created by Alan Yang on 31/3/2025.
//

import SwiftUI

struct PayDebtView: View {
    let debt: Debt
    let onPay: (Double) async -> Void
    @Environment(\.dismiss) var dismiss
    @State private var paymentAmount: Double = 0.0
    
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                // Title
                Text("Pay Debt")
                    .font(.custom("AvenirNext-DemiBold", size: 20))
                    .padding(.top)
                
                // Debtor-Creditor Relationship
                HStack {
                    VStack {
                        Text(debt.debtor.icon)
                            .font(.system(size: 30))
                        Text(debt.debtor.name)
                            .font(.custom("AvenirNext-Regular", size: 16))
                    }
                    Spacer()
                    Image(systemName: "arrow.right")
                        .foregroundColor(Colors.blue)
                        .font(.title2)
                    Text(String(format: "$%.2f", debt.amountValue))
                        .font(.custom("AvenirNext-Regular", size: 16))
                        .foregroundColor(.gray)
                    Spacer()
                    VStack {
                        Text(debt.creditor.icon)
                            .font(.system(size: 30))
                        Text(debt.creditor.name)
                            .font(.custom("AvenirNext-Regular", size: 16))
                    }
                }
                .padding(.horizontal)
                
                // Slider to Select Payment Amount
                VStack {
                    Text("Payment Amount: $\(String(format: "%.2f", paymentAmount))")
                        .font(.custom("AvenirNext-Regular", size: 16))
                    Slider(value: $paymentAmount, in: 0...debt.amountValue, step: 0.01)
                        .accentColor(Colors.blue)
                    Text("Max: $\(String(format: "%.2f", debt.amountValue))")
                        .font(.custom("AvenirNext-Regular", size: 14))
                        .foregroundColor(.gray)
                }
                .padding(.horizontal)
                
                // Pay Button
                Button(action: {
                    Task {
                        await onPay(paymentAmount)
                        dismiss()
                    }
                }) {
                    Text("Pay Now")
                        .font(.custom("AvenirNext-DemiBold", size: 16))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(paymentAmount > 0 ? Colors.blue : Color.gray)
                        .cornerRadius(10)
                }
                .disabled(paymentAmount <= 0)
                .padding(.horizontal)
                
                Spacer()
            }
            .padding()
            .navigationBarItems(leading: Button("Cancel") {
                dismiss()
            })
        }
    }
}

struct PayDebtView_Previews: PreviewProvider {
    static var previews: some View {
        PayDebtView(
            debt: Debt(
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
            onPay: { _ in }
        )
        .previewDisplayName("Pay Debt View")
    }
}
