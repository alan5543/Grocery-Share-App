//
//  SummaryView.swift
//  GroceryRm
//
//  Created by Alan Yang on 29/3/2025.
//

// Sources/Views/Dashboard/SummaryView.swift
import SwiftUI

// Custom PreferenceKey to track scroll offset
struct ScrollOffsetPreferenceKey: PreferenceKey {
    static var defaultValue: CGFloat = 0

    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = nextValue()
    }
}

struct SummaryView: View {
    @EnvironmentObject private var appState: AppState
    @StateObject private var viewModel = SummaryViewModel()
    
    let groupId: String

    @Binding var scrollOffset: CGFloat  // Binding to pass scroll offset to DashboardView
    @State private var lastFetchedGroupId: String?  // Track the last fetched group ID
    @State private var showingExpenseDetails = false  // State to control sheet presentation
    @State private var isRefreshing = false


    var body: some View {
        ZStack {
            // Gradient background for better contrast
            LinearGradient(
                gradient: Gradient(colors: [
                    Color.gray.opacity(0.1), Color.gray.opacity(0.3),
                ]),
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack(spacing: 0) {
                // Fixed Header (using SummaryHeader component)
                if let dashboard = viewModel.dashboard {
                    SummaryHeader(
                        groupName: appState.currentGroup?.name ?? "Group",
                        month: dashboard.month,
                        year: dashboard.year
                    )
                }

                // Scrollable Content
                ScrollView {
                    // Use GeometryReader to track scroll position
                    GeometryReader { geometry in
                        Color.clear
                            .preference(
                                key: ScrollOffsetPreferenceKey.self,
                                value: geometry.frame(in: .global).minY)
                    }
                    .frame(height: 0)

                    VStack(spacing: 20) {
                        // Component 1: My Total Expense Card
                        if let dashboard = viewModel.dashboard {
                            ExpenseCard(
                                title: "My Total Expense",
                                amount: dashboard.my_total_expense,
                                color: Colors.pink,
                                isPresented: $showingExpenseDetails,
                                fetchExpenseDetails: {
                                    await viewModel.fetchExpenseDetails(
                                        groupId: groupId)
                                }
                            )
                            .padding(.horizontal)
                        }

                        // Component 2: Group Expense Card with Ranking
                        if let dashboard = viewModel.dashboard {
                            GroupExpenseCard(
                                total: dashboard.group_expenses.total,
                                members: dashboard.group_expenses.members,
                                isPresented: $showingExpenseDetails,
                                fetchOtherExpenseDetails: { userId in
                                    await viewModel.fetchOtherExpenseDetails(
                                        groupId: groupId,
                                        userId: userId
                                    )
                                }
                            )
                            .padding(.horizontal)
                        }

                        // Component 3: Money Transfer Relationships
                        if let dashboard = viewModel.dashboard,
                            !dashboard.debts.isEmpty
                        {
                            MoneyTransferCard(
                                debts: dashboard.debts,
                                myMemberId: dashboard.my_member_id,
                                payDebt: { debtId, amount in
                                    await viewModel.payDebt(
                                        groupId: groupId,
                                        debtId: debtId,
                                        amount: amount
                                    )
                                }
                            )
                            .padding(.horizontal)
                        }

                        // Component 4: Expense Calendar View
                        if let dashboard = viewModel.dashboard {
                            ExpenseCalendarView(
                                groupId: groupId,
                                year: dashboard.year,
                                month: dashboard.month,
                                isPresented: $showingExpenseDetails,
                                fetchExpenseDetailsByDate: { year, month, day in
                                    await viewModel.fetchExpenseDetailsByDate(
                                        groupId: groupId,
                                        year: year,
                                        month: month,
                                        day: day)
                                }
                            )
                            .padding(.horizontal)
                        }

                        // Component 5: Swipeable Graph Area
                        if let dashboard = viewModel.dashboard {
                            GraphArea(
                                sevenDayExpenses: dashboard.charts
                                    .seven_day_expenses,
                                monthlyExpenses: dashboard.charts
                                    .monthly_expenses,
                                categoryExpenses: dashboard.charts
                                    .category_expenses
                            )
                            .padding(.horizontal)
                        }

                        // Spacer to ensure content doesn’t get cut off at the bottom
                        Spacer(minLength: 50)
                    }
                    .padding(.top, 10)  // Space between header and content
                }
                .refreshable {
                    await fetchDashboardIfNeeded(forceRefresh: true)
                }
                .onPreferenceChange(ScrollOffsetPreferenceKey.self) { value in
                    scrollOffset = value  // Update the binding with the scroll offset
                    // Optional pull-down detection
                    if value > 100 && !isRefreshing {
                        isRefreshing = true
                        Task {
                            await fetchDashboardIfNeeded(forceRefresh: true)
                            isRefreshing = false
                        }
                    }
                }
            }
        }
        .navigationTitle("Summary")
        .navigationBarTitleDisplayMode(.inline)
        .task {
            // Initial fetch when the view appears
            await fetchDashboardIfNeeded()
        }
        .onChange(of: appState.currentGroup?.id) { oldValue, newValue in
            // Fetch new data when the group changes
            Task {
                await fetchDashboardIfNeeded()
            }
        }
        .sheet(isPresented: $showingExpenseDetails) {
            ExpenseDetailBreakdownSheet(
                expenseDetailData: viewModel.expenseDetailData
            )
        }
    }

    private func fetchDashboardIfNeeded(forceRefresh: Bool = false) async {
        guard let currentGroupId = appState.currentGroup?.id else {
            // No group selected, clear the dashboard
            await MainActor.run {
                viewModel.dashboard = nil
                lastFetchedGroupId = nil
            }
            return
        }

        // Only fetch if the group ID has changed
        if forceRefresh || lastFetchedGroupId?.lowercased()
            != currentGroupId.uuidString.lowercased()
        {
            await viewModel.fetchDashboard(
                groupId: currentGroupId.uuidString.lowercased())
            await MainActor.run {
                lastFetchedGroupId = currentGroupId.uuidString.lowercased()
            }
        }
    }
}

struct SummaryView_Previews: PreviewProvider {
    static var previews: some View {

        return SummaryView(
            groupId: "78ccc2e7-9509-4cfa-a7e4-ff2f67b04a55",
            scrollOffset: .constant(0)
        )
        //            .environmentObject(appState)
        .previewDevice(PreviewDevice(rawValue: "iPhone 14 Pro"))
        .previewDisplayName("iPhone 14 Pro")
    }
}
