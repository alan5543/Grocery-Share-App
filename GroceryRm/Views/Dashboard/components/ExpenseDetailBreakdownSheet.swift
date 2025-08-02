//
//  ExpenseDetailBreakdownSheet.swift
//  GroceryRm
//
//  Created by Alan Yang on 30/3/2025.
//

import SwiftUI

struct ExpenseDetailBreakdownSheet: View {
    @Environment(\.dismiss) var dismiss
    let expenseDetailData: ExpenseDetailResponse?
    
    var body: some View {
        NavigationView {
            VStack {
                if let details = expenseDetailData {
                    // Header
                    Text("Expense Details - \(details.month)/\(String(details.year))")
                        .font(.custom("AvenirNext-Bold", size: 20))
                        .padding()
                    
                    // List of expenses
                    List {
                        ForEach(details.expenses) { expense in
                            VStack(alignment: .leading, spacing: 8) {
                                // Item Name and Amount
                                HStack {
                                    Text(expense.receipt_item.general_name)
                                        .font(.custom("AvenirNext-DemiBold", size: 16))
                                    Spacer()
                                    Text("$\(expense.amount)")
                                        .font(.custom("AvenirNext-Bold", size: 16))
                                        .foregroundColor(.green)
                                }
                                
                                // Category
                                Text("Category: \(expense.receipt_item.category.name)")
                                    .font(.custom("AvenirNext-Regular", size: 14))
                                    .foregroundColor(.gray)
                                
                                // Receipt Name
                                Text("Receipt: \(expense.receipt_name)")
                                    .font(.custom("AvenirNext-Regular", size: 14))
                                    .foregroundColor(.gray)
                                
                                // Purchase Date
                                Text("Date: \(expense.purchase_date)")
                                    .font(.custom("AvenirNext-Regular", size: 14))
                                    .foregroundColor(.gray)
                                
                                // Quantity and Price
                                Text("Quantity: \(String(format: "%.2f", expense.receipt_item.quantity))")
                                    .font(.custom("AvenirNext-Regular", size: 14))
                                    .foregroundColor(.gray)
                                Text("Price per Unit: $\(expense.receipt_item.price)")
                                    .font(.custom("AvenirNext-Regular", size: 14))
                                    .foregroundColor(.gray)
                            }
                            .padding(.vertical, 5)
                        }
                    }
                    .listStyle(InsetGroupedListStyle())
                } else {
                    Text("No expense details available")
                        .font(.custom("AvenirNext-Regular", size: 16))
                        .foregroundColor(.gray)
                }
            }
            .navigationTitle("Expense Details")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}

struct ExpenseDetailBreakdownSheet_Previews: PreviewProvider {
    static var previews: some View {
        ExpenseDetailBreakdownSheet(expenseDetailData: nil)
            .previewDisplayName("Expense Detail Breakdown Sheet")
    }
}
