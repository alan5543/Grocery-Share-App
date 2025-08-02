//
//  AuthViewModel.swift
//  GroceryRm
//
//  Created by Alan Yang on 29/3/2025.
//

// Sources/ViewModels/AuthViewModel.swift
import Foundation

class AuthViewModel: ObservableObject {
    @Published var isLoading = false
    @Published var errorMessage: String?

    func login(username: String, password: String, appState: AppState) async {
        await MainActor.run {
            isLoading = true
            errorMessage = nil
        }

        do {
            let body = try JSONEncoder().encode([
                "username": username,
                "password": password,
            ])
            let response: TokenResponse = try await APIClient.shared.request(
                Endpoints.login.url,
                method: Endpoints.login.method,
                body: body,
                requiresAuth: false
            )
            KeychainManager.shared.saveAccessToken(response.access)
            KeychainManager.shared.saveRefreshToken(response.refresh)

            await MainActor.run {
                appState.isAuthenticated = true
                appState.hasGroups = false
            }
        } catch {
            await MainActor.run {
                errorMessage = (error as? APIError)?.errorDescription ?? error.localizedDescription
            }
        }
        await MainActor.run {
            isLoading = false
        }
    }

    func signup(username: String, email: String, password: String, appState: AppState) async {
        await MainActor.run {
            isLoading = true
            errorMessage = nil
        }

        do {
            let body = try JSONEncoder().encode([
                "username": username,
                "email": email,
                "password": password
            ])
            let response: TokenResponse = try await APIClient.shared.request(
                Endpoints.signup.url,
                method: Endpoints.signup.method,
                body: body,
                requiresAuth: false
            )

            KeychainManager.shared.saveAccessToken(response.access)
            KeychainManager.shared.saveRefreshToken(response.refresh)

            await MainActor.run {
                appState.isAuthenticated = true
                appState.hasGroups = false
            }
        } catch {
            await MainActor.run {
                errorMessage = (error as? APIError)?.errorDescription ?? error.localizedDescription
            }
        }

        await MainActor.run {
            isLoading = false
        }
    }

    func fetchGroups(appState: AppState) async {
        await MainActor.run {
            isLoading = true
            errorMessage = nil
        }

        do {
            let fetchedGroups: [Group] = try await APIClient.shared.request(
                Endpoints.myGroups.url,
                method: Endpoints.myGroups.method
            )
        

            await MainActor.run {
                appState.hasGroups = !fetchedGroups.isEmpty
                appState.groups = fetchedGroups
                appState.currentGroup = fetchedGroups.first
            }
        } catch {
            await MainActor.run {
                errorMessage = (error as? APIError)?.errorDescription ?? error.localizedDescription
            }
        }

        await MainActor.run {
            isLoading = false
        }
    }
}
