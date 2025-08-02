//
//  SignInSheet.swift
//  GroceryRm
//
//  Created by Alan Yang on 29/3/2025.
//

// Sources/Views/Auth/SignInSheet.swift

import SwiftUI

struct SignInSheet: View {
    @Environment(\.dismiss) var dismiss
    @StateObject private var viewModel = AuthViewModel()
    @EnvironmentObject private var appState: AppState

    @Binding var isLoading: Bool
    @Binding var showErrorAlert: Bool
    @Binding var errorMessage: String
    var onSuccess: () -> Void

    @State private var username = ""
    @State private var password = ""

    var body: some View {
        NavigationStack {
            ZStack {
                // Main content
                VStack(spacing: 20) {
                    Text("Sign In")
                        .font(.custom("AvenirNext-Bold", size: 35))
                        .foregroundColor(Colors.darkPink)
                    
                    TextField("Username", text: $username)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .frame(height: 50)
                        .font(.system(size: 22))
                        .padding(.horizontal)
                    
                    PasswordField(placeholder: "Password", text: $password)
                    
                    if let error = viewModel.errorMessage {
                        Text(error)
                            .foregroundColor(.red)
                            .padding()
                    }
                    
                    Button(action: {
                        Task {
                            await viewModel.login(
                                username: username,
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
                        Text("Sign In")
                            .font(.custom("AvenirNext-DemiBold", size: 18))
                            .foregroundColor(.white)
                            .frame(width: 200, height: 50)
                            .background(viewModel.isLoading ? Color.gray : Colors.darkPink)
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
                    AuthLoadingView(message: "Explore Your Grocery...")
                    
                }
            }
        }
    }
}


struct SignInSheet_Previews: PreviewProvider {
    static var previews: some View {
        SignInSheet(
            isLoading: .constant(false),
            showErrorAlert: .constant(false),
            errorMessage: .constant(""),
            onSuccess: {}
        )
        .environmentObject(AppState())
    }
}
