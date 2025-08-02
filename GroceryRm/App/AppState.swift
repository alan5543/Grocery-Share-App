// Sources/App/AppState.swift
import Foundation

class AppState: ObservableObject {
    @Published var isAuthenticated: Bool = false
    @Published var hasGroups: Bool = false
    @Published var groups: [Group] = []
    @Published var currentGroup: Group?
    @Published var isLoading: Bool = true // New loading state

    init() {
        Task {
            await initialize()
        }
    }

    // Asynchronous initialization
    private func initialize() async {
        if let refreshToken = KeychainManager.shared.getRefreshToken() {
            do {
                if try !JWTDecoder.isTokenExpired(refreshToken) {
                    // Refresh token is valid, user is authenticated
                    await MainActor.run {
                        self.isAuthenticated = true
                    }

                    // Check and update group status
                    await fetchGroups()
                } else {
                    // Refresh token is expired, log out
                    await logoutOnMainThread()
                }
            } catch {
                // Error decoding token, assume invalid and log out
                await logoutOnMainThread()
            }
        } else {
            // No refresh token, user is not authenticated
            await logoutOnMainThread()
        }
        // Mark loading as complete after initialization
                await MainActor.run {
                    self.isLoading = false
                }
    }

    func logout() {
        isLoading = true
        KeychainManager.shared.deleteTokens()  // assuming this is async
        // Other cleanup that might be async
        
        // These will automatically be on main thread
        isAuthenticated = false
        hasGroups = false
        currentGroup = nil
        groups = []
        isLoading = false
    }

    // Helper to ensure logout updates happen on the main thread
    private func logoutOnMainThread() async {
        await MainActor.run {
            KeychainManager.shared.deleteTokens()
            self.isAuthenticated = false
            self.hasGroups = false
            self.groups = []
            self.currentGroup = nil
        }
    }

    // Fetch groups from the API and update state
    private func fetchGroups() async {
        do {
            let fetchedGroups: [Group] = try await APIClient.shared.request(
                Endpoints.myGroups.url,
                method: Endpoints.myGroups.method
            )
            await MainActor.run {
                self.groups = fetchedGroups
                self.hasGroups = !fetchedGroups.isEmpty
                self.currentGroup = fetchedGroups.first  // Optionally set the first group as current
            }
        } catch {
            print("Failed to fetch groups: \(error)")
            // If fetching fails, assume no groups (e.g., network error or unauthorized)
            await MainActor.run {
                self.groups = []
                self.hasGroups = false
                self.currentGroup = nil
            }
        }
    }
}
