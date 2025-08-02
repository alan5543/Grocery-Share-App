//
//  GroceryRmApp.swift
//  GroceryRm
//
//  Created by Alan Yang on 29/3/2025.
//

import SwiftUI

@main
struct GroceryRmApp: App {
    @StateObject private var appState = AppState()

//    init() {
//        APIClient.shared.configure(with: appState)
//    }
    
    init() {
        let state = AppState()
        APIClient.shared.configure(with: state)
        _appState = StateObject(wrappedValue: state)
    }

    var body: some Scene {
        WindowGroup {
            if appState.isLoading {
                ProgressView("Loading...")
                    .progressViewStyle(CircularProgressViewStyle())
            } else if appState.isAuthenticated {
                if appState.hasGroups {
                    DashboardView()
                        .environmentObject(appState)
                        .preferredColorScheme(.light)
                } else {
                    GroupCreationView()
                        .environmentObject(appState)
                        .preferredColorScheme(.light)
                }
            } else {
                LandingView()
                    .environmentObject(appState)
                    .preferredColorScheme(.light)
            }
        }
    }
}
