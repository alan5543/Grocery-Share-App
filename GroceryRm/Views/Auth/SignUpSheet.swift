//
//  SignUpSheet.swift
//  GroceryRm
//
//  Created by Alan Yang on 29/3/2025.
//

// Sources/Views/Auth/SignUpSheet.swift

import SwiftUI

struct SignUpSheet: View {
    @Environment(\.dismiss) var dismiss
    @StateObject private var viewModel = AuthViewModel()
    @EnvironmentObject private var appState: AppState

    @Binding var isLoading: Bool
    @Binding var showErrorAlert: Bool
    @Binding var errorMessage: String
    var onSuccess: () -> Void

    @State private var username = ""
    @State private var email = ""
    @State private var password = ""
    @State private var confirmPassword = ""
    @State private var passwordMismatchError: String? = nil

    var body: some View {
        NavigationStack {
            ZStack {
                // Main content
                VStack(spacing: 20) {
                    Text("Start Your Journey")
                        .font(.custom("AvenirNext-Bold", size: 34))
                        .foregroundColor(Colors.darkPink) // Updated to match SignInSheet theme

                    TextField("Username", text: $username)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .frame(height: 50)
                        .font(.system(size: 22))
                        .padding(.horizontal)

                    TextField("Email", text: $email)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .frame(height: 50)
                        .font(.system(size: 22))
                        .padding(.horizontal)

                    PasswordField(placeholder: "Password", text: $password)

                    PasswordField(placeholder: "Confirm Password", text: $confirmPassword)

                    if let error = viewModel.errorMessage {
                        Text(error)
                            .foregroundColor(.red)
                            .padding()
                    }

                    if let mismatchError = passwordMismatchError {
                        Text(mismatchError)
                            .foregroundColor(.red)
                            .padding()
                    }

                    Button(action: {
                        // Validate passwords match before proceeding
                        if password != confirmPassword {
                            passwordMismatchError = "Passwords do not match"
                            return
                        }
                        passwordMismatchError = nil

                        Task {
                            await viewModel.signup(
                                username: username,
                                email: email,
                                password: password,
                                appState: appState
                            )
                            await MainActor.run {
                                isLoading = viewModel.isLoading
                                if let error = viewModel.errorMessage {
                                    errorMessage = error
                                    showErrorAlert = true
                                } else {
                                    dismiss()
                                    onSuccess()
                                }
                            }
                        }
                    }) {
                        Text("Sign Up")
                            .font(.custom("AvenirNext-DemiBold", size: 18))
                            .foregroundColor(.white)
                            .frame(width: 200, height: 50)
                            .background(viewModel.isLoading ? Color.gray : Colors.darkPink) // Updated to match SignInSheet theme
                            .cornerRadius(10)
                    }
                    .disabled(viewModel.isLoading)

                    Button("Cancel") {
                        dismiss()
                    }
                    .foregroundColor(.red)
                    .disabled(viewModel.isLoading) // Disable Cancel button during loading
                }
                .padding()
                .blur(radius: viewModel.isLoading ? 3 : 0) // Blur the content while loading

                // Loading overlay
                if viewModel.isLoading {
                    AuthLoadingView(message: "Creating Your Account...")
                }
            }
        }
    }
}

struct SignUpSheet_Previews: PreviewProvider {
    static var previews: some View {
        SignUpSheet(
            isLoading: .constant(false),
            showErrorAlert: .constant(false),
            errorMessage: .constant(""),
            onSuccess: {}
        )
        .environmentObject(AppState())
    }
}
