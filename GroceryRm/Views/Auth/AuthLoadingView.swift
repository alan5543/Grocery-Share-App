//
//  AuthLoadingView.swift
//  GroceryRm
//
//  Created by Alan Yang on 8/4/2025.
//

import SwiftUI

struct AuthLoadingView: View {
    let message: String
    
    var body: some View {
        ZStack {
            // Dimmed background
            Color.black.opacity(0.3)
                .ignoresSafeArea()
            
            // Loading content
            loadingContent
        }
    }
    
    private var loadingContent: some View {
        VStack(spacing: 20) {
            ProgressView()
                .progressViewStyle(CircularProgressViewStyle(tint: .white))
                .scaleEffect(1.5)
            
            Text(message)
                .font(.system(.body, design: .rounded))
                .foregroundColor(.white)
        }
        .padding(30)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Colors.pink)
        )
        .shadow(radius: 10)
    }
}
