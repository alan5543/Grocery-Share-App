//
//  LandingView.swift
//  GroceryRm
//
//  Created by Alan Yang on 29/3/2025.
//

// Sources/Views/Auth/LandingView.swift
import SwiftUI

struct LandingView: View {
    @EnvironmentObject private var appState: AppState
    @StateObject private var viewModel = AuthViewModel()

    @State private var underlineWidth: CGFloat = 0.0
    @State private var isLoading = false
    @State private var showSignInSheet = false
    @State private var showSignUpSheet = false
    @State private var showErrorAlert = false
    @State private var errorMessage = ""
    @State private var navigateToNextView = false

    var body: some View {
        NavigationStack {
            ZStack {
                Colors.pink
                    .ignoresSafeArea()

                VStack(spacing: 20) {
                    Spacer()
                        .frame(height: 90)

                    VStack(spacing: 20) {
                        Image(systemName: "cart.fill")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 80, height: 80)
                            .foregroundColor(.white)
                            .shadow(color: .black.opacity(0.3), radius: 5, x: 0, y: 2)
                            .rotationEffect(.degrees(isLoading ? 3 : -3))
                            .animation(.easeInOut(duration: 1.0).repeatForever(autoreverses: true), value: isLoading)

                        Text("MandyMart")
                            .font(.custom("AvenirNext-Bold", size: 48))
                            .foregroundColor(.white)
                            .shadow(color: .black.opacity(0.3), radius: 5, x: 0, y: 2)
                            .overlay(
                                Rectangle()
                                    .fill(Colors.darkPink)
                                    .frame(width: underlineWidth, height: 4)
                                    .offset(y: 8),
                                alignment: .bottom
                            )
                            .onAppear {
                                withAnimation(.easeInOut(duration: 1.0)) {
                                    underlineWidth = 200
                                }
                            }
                    }

                    Text("Split expenses with ease!")
                        .font(.custom("AvenirNext-MediumItalic", size: 22))
                        .foregroundColor(.white.opacity(0.9))

                    Spacer()

                    Button(action: { showSignInSheet = true }) {
                        Text("Sign In")
                            .font(.custom("AvenirNext-DemiBold", size: 18))
                            .foregroundColor(.black)
                            .frame(width: 300, height: 60)
                            .background(Color.white)
                            .cornerRadius(15)
                            .shadow(color: .black.opacity(0.3), radius: 8, x: 0, y: 4)
                    }
                    .disabled(isLoading)

                    Button(action: { showSignUpSheet = true }) {
                        Text("Sign Up")
                            .font(.custom("AvenirNext-DemiBold", size: 18))
                            .foregroundColor(.white)
                            .frame(width: 300, height: 60)
                            .background(Colors.blue)
                            .cornerRadius(15)
                            .shadow(color: .black.opacity(0.3), radius: 8, x: 0, y: 4)
                    }
                    .disabled(isLoading)
                    .padding(.top, 10)

                    Text("Smart Expense Sharing")
                        .font(.custom("AvenirNext-Italic", size: 14))
                        .foregroundColor(.white.opacity(0.8))
                        .padding(.bottom, 20)
                }
                .padding()
            }
            .navigationDestination(isPresented: $navigateToNextView) {
                if appState.hasGroups {
                    DashboardView()
                        .navigationBarBackButtonHidden(true)
                        .interactiveDismissDisabled(true)
                } else {
                    GroupCreationView()
                        .navigationBarBackButtonHidden(true)
                        .interactiveDismissDisabled(true)
                }
            }
            .sheet(isPresented: $showSignInSheet) {
                SignInSheet(
                    isLoading: $isLoading,
                    showErrorAlert: $showErrorAlert,
                    errorMessage: $errorMessage,
                    onSuccess: { fetchGroups() }
                )
            }
            .sheet(isPresented: $showSignUpSheet) {
                SignUpSheet(
                    isLoading: $isLoading,
                    showErrorAlert: $showErrorAlert,
                    errorMessage: $errorMessage,
                    onSuccess: { fetchGroups() }
                )
            }
            .alert("Authentication Error", isPresented: $showErrorAlert) {
                Button("OK", role: .cancel) { }
            } message: {
                Text(errorMessage)
            }
        }
    }

    private func fetchGroups() {
        Task {
            await MainActor.run {
                isLoading = true
                errorMessage = ""
                showErrorAlert = false
            }

            // Use AuthViewModel to fetch groups and update appState
            await viewModel.fetchGroups(appState: appState)

            await MainActor.run {
                isLoading = false
                if let error = viewModel.errorMessage {
                    errorMessage = error
                    showErrorAlert = true
                } else {
                    navigateToNextView = true
                }
            }
        }
    }
}

struct LandingView_Previews: PreviewProvider {
    static var previews: some View {
        LandingView()
            .environmentObject(AppState())
    }
}
