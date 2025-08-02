//
//  PasswordField.swift
//  GroceryRm
//
//  Created by Alan Yang on 8/4/2025.
//
import SwiftUI

struct PasswordField: View {
    let placeholder: String
    @Binding var text: String
    @State private var isPasswordVisible: Bool = false

    var body: some View {
        HStack {
            // Conditionally show SecureField or TextField based on visibility
            if isPasswordVisible {
                TextField(placeholder, text: $text)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                    .frame(height: 50)
                    .font(.system(size: 22))
            } else {
                SecureField(placeholder, text: $text)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                    .frame(height: 50)
                    .font(.system(size: 22))
            }

            // Eye icon button to toggle visibility
            Button(action: {
                isPasswordVisible.toggle()
            }) {
                Image(systemName: isPasswordVisible ? "eye.slash.fill" : "eye.fill")
                    .foregroundColor(.gray)
                    .padding(.trailing, 10)
            }
            .buttonStyle(PlainButtonStyle()) // Prevent button styling from affecting the icon
        }
        .padding(.horizontal)
    }
}
