import SwiftUI

// Main DashboardView
struct DashboardView: View {
    @EnvironmentObject var appState: AppState
    @State private var showingGroupSheet = false
    @State private var showingAddReceiptSheet = false  // State for AddReceiptSheet
    @State private var scrollOffset: CGFloat = 0  // Track scroll offset from SummaryView
    @State private var selectedTab: Int = 0  // Track the selected tab (0: Summary, 1: Shopping List, 2: History, 3: Settings)
    @State private var previousSelectedTab: Int = 0  // Track previous tab

    var body: some View {
        NavigationView {
            if let currentGroup = appState.currentGroup {
                ZStack {
                    TabView(selection: $selectedTab) {
                        SummaryView(
                            groupId: currentGroup.id.uuidString.lowercased(),
                            scrollOffset: $scrollOffset
                        )
                        .tabItem {
                            Label("Summary", systemImage: "house")
                        }
                        .tag(0)  // Tag for Summary tab
                        .environmentObject(appState)  // Pass appState to SummaryView

                        ShoppingListView(
                            groupId: currentGroup.id.uuidString.lowercased()
                        )
                        .tabItem {
                            Label("Shopping List", systemImage: "list.bullet")
                        }
                        .tag(1)  // Tag for Shopping List tab
                        .environmentObject(appState)  // Pass appState to ShoppingListView

                        // Invisible placeholder tab
                        Color.clear
                            .tabItem {
                                // Empty label to create space
                                Text("")
                            }
                            .tag(-1)
                            .disabled(true)

                        HistoryView(
                            groupId: currentGroup.id.uuidString.lowercased()
                        )
                        .tabItem {
                            Label("History", systemImage: "clock")
                        }
                        .tag(2)  // Tag for History tab
                        .environmentObject(appState)  // Pass appState to HistoryView

                        SettingsView(
                            groupId: currentGroup.id.uuidString.lowercased()
                        )
                        .tabItem {
                            Label("Settings", systemImage: "gear")
                        }
                        .tag(3)  // Tag for Settings tab
                        .environmentObject(appState)  // Pass appState to SettingsView
                    }
                    .onChange(of: selectedTab) { oldValue, newValue in
                        if newValue == -1 {
                            // Revert to previous tab if placeholder is selected
                            selectedTab = oldValue
                            previousSelectedTab = oldValue
                        } else {
                            // Update previous tab when valid selection occurs
                            previousSelectedTab = newValue
                        }
                    }
                    .navigationTitle(currentGroup.name)  // Use currentGroup.name directly
                    .navigationBarTitleDisplayMode(
                        scrollOffset > -50 ? .inline : .large
                    )  // Switch between inline and large based on scroll
                    .navigationBarItems(
                        leading: Button(action: {
                            showingGroupSheet = true
                        }) {
                            Image(systemName: "line.horizontal.3")
                        })

                    // Custom "Add" button overlay in the middle of the tab bar
                    VStack {
                        Spacer()
                        HStack {
                            Spacer()
                            Button(action: {
                                // Scale down then up animation when pressed
                                withAnimation(.interactiveSpring(response: 0.3, dampingFraction: 0.6)) {
                                    showingAddReceiptSheet = true
                                }
                            }) {
                                Image(systemName: "plus.circle.fill")
                                    .font(.system(size: 50))
                                    .foregroundColor(Colors.darkPink)  // Changed to blue to match the screenshot
                                    .background(
                                        Circle()
                                            .fill(Color.white)
                                            .shadow(radius: 4)
                                            .frame(width: 60, height: 60)
                                    )
                            }
                            .buttonStyle(RippleButtonStyle(color: Colors.darkPink)) // Custom button style for press effect
                            .accessibilityLabel("Add Receipt")
                            Spacer()
                        }
                        .padding(.bottom, 10)  // Adjust to align with the tab bar height
                    }
                }
                .sheet(isPresented: $showingAddReceiptSheet) {
                    AddReceiptSheet(
                        groupId: currentGroup.id.uuidString.lowercased()
                    )
                    .environmentObject(appState)  // Pass appState to AddReceiptSheet
                    .presentationDetents([.medium, .large]) // Add this line
                }
                .tint(Colors.darkPink)  // Set the accent color for the TabView (affects selected tab color)
            } else {
                Text("No group selected")
                    .font(.headline)
                    .foregroundColor(.gray)
            }
        }
        .sheet(isPresented: $showingGroupSheet) {
            GroupSelectionSheet()
                .environmentObject(appState)  // Pass appState to GroupSelectionSheet
        }
    }
}


struct RippleButtonStyle: ButtonStyle {
    var color: Color
    
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .overlay(
                GeometryReader { geometry in
                    Circle()
                        .stroke(color, lineWidth: 2)
                        .scaleEffect(configuration.isPressed ? 2 : 0.0001)
                        .opacity(configuration.isPressed ? 0 : 1)
                        .animation(.easeOut(duration: 0.5), value: configuration.isPressed)
                        .frame(width: geometry.size.width, height: geometry.size.height)
                }
            )
            .scaleEffect(configuration.isPressed ? 0.9 : 1)
            .animation(.easeInOut(duration: 0.2), value: configuration.isPressed)
    }
}

// Sidebar as a Sheet
struct GroupSelectionSheet: View {
    @EnvironmentObject var appState: AppState
    @Environment(\.dismiss) var dismiss

    var body: some View {
        NavigationView {
            List {
                // Current Group Section
                Section(header: Text("Current Group")) {
                    Text(appState.currentGroup?.name ?? "No Group Selected")
                }

                // List of User's Groups
                Section(header: Text("Your Groups")) {
                    ForEach(appState.groups) { group in
                        Button(action: {
                            appState.currentGroup = group
                            dismiss()
                        }) {
                            Text(group.name)
                        }
                    }
                }

                // Actions Section
                Section {
                    NavigationLink(destination: GroupCreationView()) {
                        Text("Create New Group")
                    }
                    Button("Logout") {
                        Task {
                            appState.logout()
                        }
                    }
                }
            }
            .listStyle(InsetGroupedListStyle())
            .navigationTitle("Groups")
            .navigationBarItems(
                trailing: Button("Done") {
                    dismiss()
                })
        }
    }
}

// Preview
struct DashboardView_Previews: PreviewProvider {
    static var previews: some View {
        let appState = AppState()
        appState.currentGroup = Group(
            id: UUID(),
            name: "Family Groceries",
            icon: "fdd",
            creator: 0,
            inviteCode: "",
            createdAt: "2025-03-28T15:16:26.964259Z"
        )
        return DashboardView()
            .environmentObject(appState)
    }
}
