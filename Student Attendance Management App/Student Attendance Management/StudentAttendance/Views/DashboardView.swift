import SwiftUI

/// Screen 2: Home Dashboard with summary cards and quick navigation buttons.
struct DashboardView: View {
    @EnvironmentObject private var store: AttendanceStore
    @Binding var selectedTab: AppTab
    @State private var showSettings = false

    private let columns = [
        GridItem(.flexible(), spacing: 14),
        GridItem(.flexible(), spacing: 14)
    ]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    // Header Banner
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Today's Overview")
                            .font(.headline)
                            .foregroundStyle(.white.opacity(0.9))
                        Text(Date.now.formatted(date: .complete, time: .omitted))
                            .font(.title3.bold())
                            .foregroundStyle(.white)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(18)
                    .background(
                        LinearGradient(
                            colors: [Color.blue, Color.blue.opacity(0.82)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))

                    // Summary Cards Grid
                    LazyVGrid(columns: columns, spacing: 14) {
                        SummaryCardView(
                            title: "Total Students",
                            value: "\(store.totalStudentsCount)",
                            systemImage: "person.3.fill",
                            accentColor: .blue
                        )
                        SummaryCardView(
                            title: "Present Today",
                            value: "\(store.presentTodayCount)",
                            systemImage: "checkmark.circle.fill",
                            accentColor: .green
                        )
                        SummaryCardView(
                            title: "Absent Today",
                            value: "\(store.absentTodayCount)",
                            systemImage: "xmark.circle.fill",
                            accentColor: .red
                        )
                        SummaryCardView(
                            title: "Overall Attendance",
                            value: String(format: "%.1f%%", store.overallAttendancePercentage),
                            systemImage: "chart.pie.fill",
                            accentColor: .blue
                        )
                    }

                    // Quick Navigation Buttons
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Quick Actions")
                            .font(.headline)
                            .foregroundStyle(.primary)

                        dashboardButton(
                            title: "Manage Students",
                            subtitle: "Add, edit, search, or view reports",
                            systemImage: "person.text.rectangle.fill",
                            color: .blue
                        ) {
                            selectedTab = .students
                        }

                        dashboardButton(
                            title: "Mark Attendance",
                            subtitle: "Record today's Present & Absent list",
                            systemImage: "checklist",
                            color: .green
                        ) {
                            selectedTab = .markAttendance
                        }

                        dashboardButton(
                            title: "Attendance History",
                            subtitle: "View or update past attendance by date",
                            systemImage: "calendar",
                            color: .blue
                        ) {
                            selectedTab = .history
                        }
                    }
                }
                .padding()
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Dashboard")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showSettings = true
                    } label: {
                        Image(systemName: "gearshape.fill")
                            .foregroundStyle(.blue)
                    }
                    .accessibilityLabel("Settings")
                }
            }
            .sheet(isPresented: $showSettings) {
                SettingsView()
            }
        }
    }

    private func dashboardButton(
        title: String,
        subtitle: String,
        systemImage: String,
        color: Color,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            HStack(spacing: 14) {
                Image(systemName: systemImage)
                    .font(.title3)
                    .foregroundStyle(.white)
                    .frame(width: 44, height: 44)
                    .background(color)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))

                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.headline)
                        .foregroundStyle(.primary)
                    Text(subtitle)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.tertiary)
            }
            .padding(14)
            .background(Color(.systemBackground))
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .shadow(color: .black.opacity(0.04), radius: 6, x: 0, y: 2)
        }
        .buttonStyle(.plain)
    }
}
