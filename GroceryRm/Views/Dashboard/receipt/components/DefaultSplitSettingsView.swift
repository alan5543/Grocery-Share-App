//
//  DefaultSplitSettingsView.swift
//  GroceryRm
//
//  Created by Alan Yang on 6/4/2025.
//

import SwiftUI


// Updated Default Split Settings View with three options
struct DefaultSplitSettingsView: View {
    @Binding var splitPreference: SplitPreference
    @Binding var defaultSplitUserId: String?
    let groupMembers: [GroupMember]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "arrow.triangle.2.circlepath")
                    .foregroundColor(.blue)
                Text("Default Split Settings")
                    .font(.headline)
                    .foregroundColor(.primary)
            }
            Divider()
            Picker("Split Preference", selection: $splitPreference) {
                ForEach(SplitPreference.allCases) { preference in
                    Text(preference.rawValue).tag(preference)
                }
            }
            .pickerStyle(SegmentedPickerStyle())
            .padding(.vertical, 4)
            if splitPreference == .defaultByUser {
                Picker("Default Split User", selection: $defaultSplitUserId) {
                    Text("Select a member").tag(String?.none)
                    ForEach(groupMembers) { member in
                        Text(member.name).tag(String?.some(member.id))
                    }
                }
                .pickerStyle(MenuPickerStyle())
                .padding(.vertical, 8)
                .padding(.horizontal, 12)
                .background(
                    RoundedRectangle(cornerRadius: 8)
                        .fill(Color(.systemGray6))
                )
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 10)
                .fill(Color(.systemBackground))
                .shadow(radius: 2)
        )
        .padding(.horizontal)
    }
}


#Preview {
    struct PreviewWrapper: View {
        @State private var splitPreference: SplitPreference = .selectIndividually
        @State private var defaultSplitUserId: String? = nil
        
        let sampleMembers = [
            GroupMember(
                id: "1",
                group: "group",
                user: 1,
                name: "Alice",
                icon: "icon",
                joined_at: "joined_at"
            ),
            GroupMember(
                id: "2",
                group: "group",
                user: 2,
                name: "Peter",
                icon: "icon",
                joined_at: "joined_at"
            ),
            GroupMember(
                id: "3",
                group: "group",
                user: 3,
                name: "Alan",
                icon: "icon",
                joined_at: "joined_at"
            )
        ]
        
        var body: some View {
            ScrollView {
                VStack(spacing: 20) {
                    // Light mode preview
                    DefaultSplitSettingsView(
                        splitPreference: $splitPreference,
                        defaultSplitUserId: $defaultSplitUserId,
                        groupMembers: sampleMembers
                    )
                    .environment(\.colorScheme, .light)
                    
                    // Dark mode preview
                    DefaultSplitSettingsView(
                        splitPreference: $splitPreference,
                        defaultSplitUserId: $defaultSplitUserId,
                        groupMembers: sampleMembers
                    )
                    .environment(\.colorScheme, .dark)
                    .background(Color(.systemBackground))
                    
                    // Debug panel
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Current Values:")
                            .font(.headline)
                        Text("Split Preference: \(splitPreference.rawValue)")
                        Text("Selected User: \(defaultSplitUserId ?? "None")")
                            .foregroundColor(defaultSplitUserId == nil ? .red : .primary)
                    }
                    .padding()
                    .background(
                        RoundedRectangle(cornerRadius: 8)
                            .fill(Color(.secondarySystemBackground))
                    )
                    .padding()
                }
            }
        }
    }
    
    return PreviewWrapper()
}
