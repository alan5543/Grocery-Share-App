//
//  PercentageRow.swift
//  GroceryRm
//
//  Created by Alan Yang on 2/4/2025.
//

import SwiftUI


struct PercentageRow: View {
    let label: String
    @Binding var value: String
    var suffix: String? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(label)
                    .font(.subheadline)
                    .foregroundColor(.gray)
                Spacer()
                HStack(spacing: 4) {
                    TextField("", text: $value, prompt: Text(""))
                        .font(.subheadline)
                        .foregroundColor(.primary)
                        .keyboardType(.decimalPad)
                        .multilineTextAlignment(.trailing)
                        .frame(width: 60)
                        .onChange(of: value) { oldValue, newValue in
                            // Allow only numbers and a single decimal point
                            let filtered = newValue.filter { "0123456789.".contains($0) }
                            if filtered != newValue {
                                value = filtered
                                return
                            }
                            
                            // Ensure only one decimal point
                            let components = filtered.components(separatedBy: ".")
                            if components.count > 2 {
                                value = components[0] + "." + components[1]
                                return
                            }
                            
                            // Validate range and format
                            if let number = Double(filtered) {
                                if (0...100).contains(number) {
                                    value = String(format: "%.2f", number)
                                } else if number > 100 {
                                    value = "100.00"
                                }
                            } else if filtered.isEmpty {
                                value = ""
                            }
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
            Slider(
                value: Binding(
                    get: { Double(value) ?? 0.0 },
                    set: { value = $0 == 0 ? "" : String(format: "%.2f", $0) }
                ),
                in: 0...100,
                step: 0.1
            )
            .tint(.blue)
            .padding(.horizontal, 8)
        }
    }
}


struct PercentageRow_Previews: PreviewProvider {
    static var previews: some View {
        // Create a wrapper view to provide @State for the binding
        PreviewWrapper()
            .previewLayout(.sizeThatFits)
            .padding()
            .background(Color(.systemGroupedBackground))
    }

    // Wrapper view to provide @State for the binding
    struct PreviewWrapper: View {
        @State private var value: String = "13.00"

        var body: some View {
            PercentageRow(
                label: "Tax Rate",
                value: $value,
                suffix: "%"
            )
        }
    }
}
