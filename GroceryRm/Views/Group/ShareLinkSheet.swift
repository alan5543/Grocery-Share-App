//
//  ShareLinkSheet.swift
//  GroceryRm
//
//  Created by Alan Yang on 29/3/2025.
//

// Sources/Views/Group/ShareLinkSheet.swift
import SwiftUI
import UIKit

struct ShareLinkSheet: View {
    let inviteCode: String
    let onShare: () -> Void
    let onDismiss: () -> Void
    
    var body: some View {
        VStack(spacing: 20) {
            Text("Share your group invite code:")
                .font(.headline)
                .foregroundColor(.black)
            
            Text(inviteCode)
                .font(.title2)
                .padding()
                .background(Color.gray.opacity(0.1))
                .cornerRadius(8)
            
            ShareActivityView(
                inviteCode: inviteCode,
                onShare: onShare,
                onDismiss: onDismiss
            )
            .frame(height: 0) // Invisible, just triggers presentation
        }
        .padding()
    }
}

struct ShareActivityView: UIViewControllerRepresentable {
    let inviteCode: String
    let onShare: () -> Void
    let onDismiss: () -> Void
    
    func makeUIViewController(context: Context) -> UIViewController {
        // Use a transparent controller to present the activity view
        let controller = UIViewController()
        let shareText = "Join my group on GroceryShare with this code: \(inviteCode)"
        let activityController = UIActivityViewController(
            activityItems: [shareText],
            applicationActivities: nil
        )
        
        // Set the coordinator as the completion handler
        activityController.completionWithItemsHandler = { activity, completed, _, _ in
            if completed, activity != nil {
                // User successfully shared
                context.coordinator.parent.onShare()
            } else {
                // User dismissed without sharing
                context.coordinator.parent.onDismiss()
            }
        }
        
        // Present immediately
        DispatchQueue.main.async {
            if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
               let rootViewController = windowScene.windows.first?.rootViewController {
                rootViewController.present(activityController, animated: true, completion: nil)
            }
        }
        
        return controller
    }
    
    func updateUIViewController(_ uiViewController: UIViewController, context: Context) {
        // No updates needed
    }
    
    func makeCoordinator() -> Coordinator {
        Coordinator(parent: self)
    }
    
    class Coordinator {
        let parent: ShareActivityView
        
        init(parent: ShareActivityView) {
            self.parent = parent
        }
    }
}

struct ShareLinkSheet_Previews: PreviewProvider {
    static var previews: some View {
        ShareLinkSheet(
            inviteCode: "ABC123",
            onShare: { print("Shared") },
            onDismiss: { print("Dismissed") }
        )
    }
}
