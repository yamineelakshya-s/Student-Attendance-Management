import SwiftUI

/// Tabs available in the main application.
enum AppTab: Hashable {
    case dashboard
    case students
    case markAttendance
    case history
}

struct ContentView: View {
    @State private var selectedTab: AppTab = .dashboard

    var body: some View {
        TabView(selection: $selectedTab) {
            DashboardView(selectedTab: $selectedTab)
                .tabItem {
                    Label("Dashboard", systemImage: "house.fill")
                }
                .tag(AppTab.dashboard)

            StudentListView()
                .tabItem {
                    Label("Students", systemImage: "person.3.fill")
                }
                .tag(AppTab.students)

            MarkAttendanceView()
                .tabItem {
                    Label("Mark", systemImage: "checklist")
                }
                .tag(AppTab.markAttendance)

            AttendanceHistoryView()
                .tabItem {
                    Label("History", systemImage: "calendar")
                }
                .tag(AppTab.history)
        }
        .tint(.blue)
    }
}
