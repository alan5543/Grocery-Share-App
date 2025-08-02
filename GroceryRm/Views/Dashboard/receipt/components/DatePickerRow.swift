//
//  DatePickerRow.swift
//  GroceryRm
//
//  Created by Alan Yang on 2/4/2025.
//

import SwiftUI



struct DatePickerRow: View {
    let label: String
    @Binding var date: Date
    @Binding var showingDatePicker: Bool

    private let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        return formatter
    }()

    var body: some View {
        HStack {
            Text(label)
                .font(.subheadline)
                .foregroundColor(.gray)
            Spacer()
            Button(action: {
                showingDatePicker.toggle()
            }) {
                Text(dateFormatter.string(from: date))
                    .font(.subheadline)
                    .foregroundColor(.blue)
            }
        }
        if showingDatePicker {
            DatePicker(
                "",
                selection: $date,
                displayedComponents: [.date]
            )
            .datePickerStyle(.graphical)
            .padding(.vertical, 8)
        }
    }
}


struct DatePickerRow_Previews: PreviewProvider {
    static var previews: some View {
        // Create a wrapper view to provide @State for the bindings
        PreviewWrapper()
            .previewLayout(.sizeThatFits)
            .padding()
            .background(Color(.systemGroupedBackground))
    }

    // Wrapper view to provide @State for the bindings
    struct PreviewWrapper: View {
        @State private var date: Date = {
            let formatter = DateFormatter()
            formatter.dateFormat = "yyyy-MM-dd"
            return formatter.date(from: "2025-03-26") ?? Date()
        }()
        @State private var showingDatePicker: Bool = false

        var body: some View {
            DatePickerRow(
                label: "Purchase Date",
                date: $date,
                showingDatePicker: $showingDatePicker
            )
        }
    }
}
