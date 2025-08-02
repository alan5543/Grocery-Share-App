//
//  ReceiptDetailsView.swift
//  GroceryRm
//
//  Created by Alan Yang on 2/4/2025.
//

import SwiftUI


struct ReceiptDetailsView: View {
    @Binding var subtotal: String
    @Binding var taxAmount: String
    @Binding var taxRate: String
    @Binding var discountAmount: String
    @Binding var discountRate: String
    @Binding var purchaseDate: Date
    @Binding var showingDatePicker: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "doc.text.fill")
                    .foregroundColor(.blue)
                Text("Receipt Details")
                    .font(.headline)
                    .foregroundColor(.primary)
            }
            Divider()
            EditableDetailRow(
                label: "Subtotal",
                value: $subtotal,
                prefix: "$",
                keyboardType: .decimalPad
            )
            EditableDetailRow(
                label: "Tax Amount (Optional)",
                value: $taxAmount,
                prefix: "$",
                keyboardType: .decimalPad
            )
            PercentageRow(
                label: "Tax Rate (Optional)",
                value: $taxRate,
                suffix: "%"
            )
            EditableDetailRow(
                label: "Discount Amount (Optional)",
                value: $discountAmount,
                prefix: "$",
                keyboardType: .decimalPad
            )
            PercentageRow(
                label: "Discount Rate (Optional)",
                value: $discountRate,
                suffix: "%"
            )
            DatePickerRow(
                label: "Purchase Date",
                date: $purchaseDate,
                showingDatePicker: $showingDatePicker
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


// Preview for ReceiptDetailsView
struct ReceiptDetailsView_Previews: PreviewProvider {
    static var previews: some View {
        // Create a wrapper view to provide @State for the bindings
        PreviewWrapper()
            .previewLayout(.sizeThatFits)
            .padding()
            .background(Color(.systemGroupedBackground))
    }

    // Wrapper view to provide @State for bindings
    struct PreviewWrapper: View {
        @State private var subtotal: String = "19.68"
        @State private var taxAmount: String = "0.00"
        @State private var taxRate: String = "0.00"
        @State private var discountAmount: String = "0.00"
        @State private var discountRate: String = "0.00"
        @State private var purchaseDate: Date = {
            let formatter = DateFormatter()
            formatter.dateFormat = "yyyy-MM-dd"
            return formatter.date(from: "2025-03-26") ?? Date()
        }()
        @State private var showingDatePicker: Bool = false

        var body: some View {
            ReceiptDetailsView(
                subtotal: $subtotal,
                taxAmount: $taxAmount,
                taxRate: $taxRate,
                discountAmount: $discountAmount,
                discountRate: $discountRate,
                purchaseDate: $purchaseDate,
                showingDatePicker: $showingDatePicker
            )
        }
    }
}
