//
//  GroupViewModel.swift
//  GroceryRm
//
//  Created by Alan Yang on 29/3/2025.
//

// Sources/ViewModels/GroupViewModel.swift
import Foundation

class GroupViewModel: ObservableObject {
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var groups: [Group] = []
    @Published var inviteCode: String?  // Store the invite code for sharing

    func createGroup(name: String, icon: String, member: Member, appState: AppState) async -> Group? {
        await MainActor.run {
            isLoading = true
            errorMessage = nil
            inviteCode = nil
        }

        do {
            let body = try JSONEncoder().encode([
                "name": name,
                "icon": icon,
                "member_name": member.name,
                "member_icon": member.icon
            ])
            let group: Group = try await APIClient.shared.request(
                Endpoints.createGroup.url,
                method: Endpoints.createGroup.method,
                body: body
            )

            await MainActor.run {
//                appState.hasGroups = true
//                appState.groups.append(group)
//                appState.currentGroup = group
                inviteCode = group.inviteCode  // Store the invite code for sharing
                errorMessage = nil
            }
            isLoading = false
            return group
            
        } catch {
            await MainActor.run {
                errorMessage = (error as? APIError)?.errorDescription ?? error.localizedDescription
            }
            isLoading = false
            return nil
        }
    }

    func joinGroup(inviteCode: String, member: Member, appState: AppState) async {
        await MainActor.run {
            isLoading = true
            errorMessage = nil
        }

        do {
            let body = try JSONEncoder().encode([
                "invite_code": inviteCode,
                "member_name": member.name,
                "member_icon": member.icon
            ])
            let group: Group = try await APIClient.shared.request(
                Endpoints.joinGroup.url,
                method: Endpoints.joinGroup.method,
                body: body
            )

            await MainActor.run {
                appState.hasGroups = true
                appState.groups.append(group)
                appState.currentGroup = group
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
