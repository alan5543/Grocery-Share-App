//
//  ExpenseCard.swift
//  GroceryRm
//
//  Created by Alan Yang on 30/3/2025.
//

import SwiftUI

struct ExpenseCard: View {
    let title: String
    let amount: Double
    let color: Color
    @Binding var isPresented: Bool // Binding to control sheet presentation
    let fetchExpenseDetails: () async -> Void // Closure to fetch expense details
    
    var body: some View {
        Button(action: {
            Task {
                await fetchExpenseDetails()
                isPresented = true
            }
        }) {
            VStack {
                Text(title)
                    .font(.custom("AvenirNext-DemiBold", size: 18))
                    .foregroundColor(.white)
                Text(String(format: "$%.2f", amount))
                    .font(.custom("AvenirNext-Bold", size: 32))
                    .foregroundColor(.white)
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(
                LinearGradient(
                    gradient: Gradient(colors: [color, color.opacity(0.8)]),
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
            .cornerRadius(15)
            .shadow(color: .black.opacity(0.3), radius: 5, x: 0, y: 3)
        }
    }
}

struct ExpenseCard_Previews: PreviewProvider {
    static var previews: some View {
        ExpenseCard(
            title: "My Total Expense",
            amount: 8.42,
            color: Colors.pink,
            isPresented: .constant(false),
            fetchExpenseDetails: { }
        )
        .previewLayout(.sizeThatFits)
        .padding()
        .background(Color.gray.opacity(0.1))
        .previewDisplayName("Expense Card")
    }
}
