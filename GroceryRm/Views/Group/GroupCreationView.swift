// Sources/Views/Group/GroupCreationView.swift
import SwiftUI

struct GroupCreationView: View {
    @EnvironmentObject private var appState: AppState
    @StateObject private var viewModel = GroupViewModel()

    // Create Group Fields
    @State private var groupName = ""
    @State private var groupIcon = "👨‍👩‍👧"

    // Join Group Fields
    @State private var inviteCode = ""
    @State private var currentGroup: Group?

    // Common Fields (for both Create and Join)
    @State private var memberName = ""
    @State private var memberIcon = "😊"

    // Navigation and Dialog States
    @State private var showShareDialog = false // Changed to dialog
    @State private var navigateToDashboard = false
    @State private var showErrorAlert = false
    @State private var showGroupIconPicker = false
    @State private var showMemberIconPicker = false

    // Emoji Lists
    private let groupEmojis = [
        "👨‍👩‍👧", "👨‍👩‍👦", "👨‍👨‍👧", "👩‍👩‍👦", "👨‍👩‍👧‍👦", "👨‍👨‍👦‍👦", "👩‍👩‍👧‍👧",
        "🏠", "🏡", "🏢", "🏖️", "🏕️", "🌄", "🌅", "🎉", "🎄", "🏈", "🎮", "🍽️",
    ]

    private let memberEmojis = [
        "😊", "😂", "😍", "🤓", "😎", "🥳", "😇", "🤗", "😺", "🐶", "🐱", "🐻", "🦁",
        "👶", "👦", "👧", "👨", "👩", "🧑‍🦰", "🧑‍🦳", "🧑‍🦲",
    ]

    var body: some View {
        NavigationStack {
            ZStack {
                Colors.pink
                    .ignoresSafeArea()

                VStack(spacing: 30) {
                    Spacer()

                    Text("Explore Your Group")
                        .font(.custom("AvenirNext-Bold", size: 36))
                        .foregroundColor(.white)
                        .shadow(color: .black.opacity(0.3), radius: 5, x: 0, y: 2)

                    TabView {
                        VStack(spacing: 30) {
                            TextField("Group Name", text: $groupName)
                                .font(.custom("AvenirNext-Regular", size: 18))
                                .padding()
                                .background(.white)
                                .cornerRadius(15)
                                .shadow(color: .black.opacity(0.2), radius: 5, x: 0, y: 2)
                                .frame(height: 80)
                                .padding(.horizontal)

                            HStack {
                                Text("Group Icon: \(groupIcon)")
                                    .font(.custom("AvenirNext-Regular", size: 18))
                                    .foregroundColor(.black)
                                Spacer()
                                Button(action: { showGroupIconPicker = true }) {
                                    Image(systemName: "smiley")
                                        .foregroundColor(Colors.blue)
                                        .font(.system(size: 20))
                                }
                            }
                            .padding()
                            .background(.white)
                            .cornerRadius(15)
                            .shadow(color: .black.opacity(0.2), radius: 5, x: 0, y: 2)
                            .frame(height: 60)
                            .padding(.horizontal)

                            memberFields

                            Button(action: {
                                Task {
                                    currentGroup = await viewModel.createGroup(
                                        name: groupName,
                                        icon: groupIcon,
                                        member: Member(name: memberName, icon: memberIcon),
                                        appState: appState
                                    )
                                    if viewModel.errorMessage == nil {
                                        showShareDialog = true // Show dialog instead of sheet
                                    } else {
                                        showErrorAlert = true
                                    }
                                }
                            }) {
                                Text("Create Group")
                                    .font(.custom("AvenirNext-DemiBold", size: 20))
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity)
                                    .padding()
                                    .background(viewModel.isLoading ? Colors.darkPink : Colors.blue)
                                    .cornerRadius(15)
                                    .shadow(color: .black.opacity(0.3), radius: 8, x: 0, y: 4)
                            }
                            .disabled(viewModel.isLoading || !isCreateFormValid)
                            .padding(.horizontal)

                            Spacer()
                        }
                        .padding()
                        .tabItem {
                            Label("Create", systemImage: "plus.circle")
                                .foregroundColor(.white)
                        }
                        .background(Colors.pink)

                        VStack(spacing: 30) {
                            TextField("Invite Code", text: $inviteCode)
                                .font(.custom("AvenirNext-Regular", size: 18))
                                .padding()
                                .background(.white)
                                .cornerRadius(15)
                                .shadow(color: .black.opacity(0.2), radius: 5, x: 0, y: 2)
                                .frame(height: 80)
                                .padding(.horizontal)

                            memberFields

                            Button(action: {
                                Task {
                                    await viewModel.joinGroup(
                                        inviteCode: inviteCode,
                                        member: Member(name: memberName, icon: memberIcon),
                                        appState: appState
                                    )
                                    if viewModel.errorMessage == nil {
                                        navigateToDashboard = true
                                    } else {
                                        showErrorAlert = true
                                    }
                                }
                            }) {
                                Text("Join Group")
                                    .font(.custom("AvenirNext-DemiBold", size: 20))
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity)
                                    .padding()
                                    .background(viewModel.isLoading ? Colors.darkPink : Colors.blue)
                                    .cornerRadius(15)
                                    .shadow(color: .black.opacity(0.3), radius: 8, x: 0, y: 4)
                            }
                            .disabled(viewModel.isLoading || !isJoinFormValid)
                            .padding(.horizontal)

                            Spacer()
                        }
                        .padding()
                        .tabItem {
                            Label("Join", systemImage: "person.2")
                                .foregroundColor(.white)
                        }
                        .background(Colors.pink)
                    }
                    .accentColor(Colors.blue)
                    .onAppear {
                        let appearance = UITabBarAppearance()
                        appearance.configureWithOpaqueBackground()
                        appearance.backgroundColor = UIColor(Colors.darkPink)
                        appearance.stackedLayoutAppearance.normal.iconColor = UIColor.white
                        appearance.stackedLayoutAppearance.normal.titleTextAttributes = [.foregroundColor: UIColor.white]
                        appearance.stackedLayoutAppearance.selected.iconColor = UIColor(Color.yellow)
                        appearance.stackedLayoutAppearance.selected.titleTextAttributes = [.foregroundColor: UIColor(Color.yellow)]
                        UITabBar.appearance().standardAppearance = appearance
                        UITabBar.appearance().scrollEdgeAppearance = appearance
                    }
                }
            }
            .navigationDestination(isPresented: $navigateToDashboard) {
                DashboardView()
                    .navigationBarBackButtonHidden(true)
                    .interactiveDismissDisabled(true)
            }
            .confirmationDialog("Share Group Link", isPresented: $showShareDialog) {
                Button("Share Link") {
                    let inviteLink = "Join my group on GroceryShare with this code: \(viewModel.inviteCode ?? "")"
                    let activityController = UIActivityViewController(
                        activityItems: [inviteLink],
                        applicationActivities: nil
                    )
                    activityController.completionWithItemsHandler = { activity, completed, _, _ in
                        // Navigate after share sheet dismissal
                        updateAppStateAndNavigate()
                    }
                    if let windowScene = UIApplication.shared.connectedScenes.first(where: { $0.activationState == .foregroundActive }) as? UIWindowScene,
                       let window = windowScene.windows.first(where: { $0.isKeyWindow }) {
                        window.rootViewController?.present(activityController, animated: true, completion: nil)
                    }
                }
                Button("Done", role: .cancel) {
                    // Navigate if user cancels
                    updateAppStateAndNavigate()
                }
            } message: {
                Text("Invite others to join your group with this code: \(viewModel.inviteCode ?? "")")
            }
            .sheet(isPresented: $showGroupIconPicker) {
                EmojiPicker(selectedEmoji: $groupIcon, emojis: groupEmojis)
            }
            .sheet(isPresented: $showMemberIconPicker) {
                EmojiPicker(selectedEmoji: $memberIcon, emojis: memberEmojis)
            }
            .alert("Error", isPresented: $showErrorAlert) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(viewModel.errorMessage ?? "An unknown error occurred.")
            }
        }
    }

    private var memberFields: some View {
        SwiftUI.Group {
            TextField("Your Name", text: $memberName)
                .font(.custom("AvenirNext-Regular", size: 18))
                .padding()
                .background(.white)
                .cornerRadius(15)
                .shadow(color: .black.opacity(0.2), radius: 5, x: 0, y: 2)
                .frame(height: 60)
                .padding(.horizontal)

            HStack {
                Text("Your Icon: \(memberIcon)")
                    .font(.custom("AvenirNext-Regular", size: 18))
                    .foregroundColor(.black)
                Spacer()
                Button(action: { showMemberIconPicker = true }) {
                    Image(systemName: "smiley")
                        .foregroundColor(Colors.blue)
                        .font(.system(size: 20))
                }
            }
            .padding()
            .background(.white)
            .cornerRadius(15)
            .shadow(color: .black.opacity(0.2), radius: 5, x: 0, y: 2)
            .frame(height: 60)
            .padding(.horizontal)
        }
    }

    private var isCreateFormValid: Bool {
        !groupName.isEmpty && !groupIcon.isEmpty && !memberName.isEmpty && !memberIcon.isEmpty
    }

    private var isJoinFormValid: Bool {
        !inviteCode.isEmpty && !memberName.isEmpty && !memberIcon.isEmpty
    }

    private func updateAppStateAndNavigate() {
        guard let currentGroup = currentGroup else {
            print("⚠️ Cannot update state - currentGroup is nil")
            return
        }
        
        appState.hasGroups = true
        appState.groups.append(currentGroup)
        appState.currentGroup = currentGroup
        inviteCode = currentGroup.inviteCode // Corrected to use inviteCode, not name
        navigateToDashboard = true
    }
}
