//
//  ReceiptHeaderView.swift
//  GroceryRm
//
//  Created by Alan Yang on 2/4/2025.
//

import SwiftUI

struct ReceiptHeaderView: View {
    @Binding var receiptName: String
    @Binding var totalAmount: String
    let purchaseDate: Date

    private let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter
    }()

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            TextField("Receipt Name", text: $receiptName)
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(.primary)
            EditableDetailRow(
                label: "Total Amount",
                value: $totalAmount,
                prefix: "$",
                keyboardType: .decimalPad
            )
            Text(dateFormatter.string(from: purchaseDate))
                .font(.subheadline)
                .foregroundColor(.gray)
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

// Modified EditableDetailRow to support both numeric and flexible string input
struct EditableDetailRow: View {
    let label: String
    @Binding var value: String
    var prefix: String? = nil
    var suffix: String? = nil
    var keyboardType: UIKeyboardType = .default

    @State private var isEditing: Bool = false

    var body: some View {
        HStack {
            Text(label)
                .font(.subheadline)
                .foregroundColor(.gray)
            Spacer()
            HStack(spacing: 4) {
                if let prefix = prefix {
                    Text(prefix)
                        .font(.subheadline)
                        .foregroundColor(.gray)
                }
                TextField(
                    "", text: $value,
                    onEditingChanged: { editing in
                        isEditing = editing
                        if !editing {
                            if keyboardType == .decimalPad
                                || keyboardType == .numberPad
                            {
                                // If the field is empty, set to "0.00"
                                if value.isEmpty {
                                    value = "0.00"
                                } else if let number = Double(value) {
                                    value = String(format: "%.2f", number)
                                }
                            }
                        }
                    }
                )
                .font(.subheadline)
                .foregroundColor(.primary)
                .keyboardType(keyboardType)
                .multilineTextAlignment(.trailing)
                .onChange(of: value) {
                    // Apply numeric filtering only for decimalPad or numberPad
                    if keyboardType == .decimalPad || keyboardType == .numberPad
                    {
                        // Allow only numbers and a single decimal point
                        let filtered = value.filter {
                            "0123456789.".contains($0)
                        }
                        if filtered != value {
                            value = filtered
                            return
                        }

                        // Ensure only one decimal point
                        let components = filtered.split(separator: ".")
                        if components.count > 2 {
                            value = components[0] + "." + components[1]
                            return
                        }
                    }
                    // If keyboardType is not numeric, allow any string input (no filtering)
                }
                .accessibilityLabel(label)
                if let suffix = suffix {
                    Text(suffix)
                        .font(.subheadline)
                        .foregroundColor(.gray)
                }
            }
            .padding(.vertical, 8)
            .padding(.horizontal, 12)
            .background(
                RoundedRectangle(cornerRadius: 8)
                    .fill(Color(.systemGray6))
            )
        }
    }
}

// Preview for ReceiptHeaderView
struct ReceiptHeaderView_Previews: PreviewProvider {
    static var previews: some View {
        // Create a wrapper view to provide @State for the bindings
        PreviewWrapper()
            .previewLayout(.sizeThatFits)
            .padding()
            .background(Color(.systemGroupedBackground))
    }

    // Wrapper view to provide @State for bindings
    struct PreviewWrapper: View {
        @State private var receiptName: String = "Sample Receipt"
        @State private var totalAmount: String = "19.68"

        var body: some View {
            ReceiptHeaderView(
                receiptName: $receiptName,
                totalAmount: $totalAmount,
                purchaseDate: Date()
            )
        }
    }
}
