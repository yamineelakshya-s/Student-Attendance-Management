import SwiftUI

/// Screen 9: Settings screen with app info and data management actions.
struct SettingsView: View {
    @EnvironmentObject private var store: AttendanceStore
    @Environment(\.dismiss) private var dismiss

    @State private var showClearConfirm = false
    @State private var showSampleConfirm = false
    @State private var statusMessage: String?

    var body: some View {
        NavigationStack {
            List {
                Section("Application Information") {
                    LabeledContent("App Name", value: "Student Attendance")
                    LabeledContent("Version", value: "1.0.0")
                    LabeledContent("Storage", value: "Local (Offline)")
                    LabeledContent("Registered Students", value: "\(store.students.count)")
                    LabeledContent("Attendance Records", value: "\(store.attendanceRecords.count)")
                }

                Section("Data Management") {
                    Button {
                        showSampleConfirm = true
                    } label: {
                        Label("Reset to Sample Data", systemImage: "arrow.clockwise.circle")
                            .foregroundStyle(.blue)
                    }

                    Button(role: .destructive) {
                        showClearConfirm = true
                    } label: {
                        Label("Clear All Data", systemImage: "trash")
                    }
                }

                if let statusMessage {
                    Section {
                        Text(statusMessage)
                            .font(.footnote)
                            .foregroundStyle(.green)
                    }
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
            .confirmationDialog(
                "Clear All Data?",
                isPresented: $showClearConfirm,
                titleVisibility: .visible
            ) {
                Button("Delete All Students & Records", role: .destructive) {
                    store.clearAllData()
                    statusMessage = "All student and attendance records have been cleared."
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("This will permanently remove every student and attendance record from this device.")
            }
            .confirmationDialog(
                "Load Sample Data?",
                isPresented: $showSampleConfirm,
                titleVisibility: .visible
            ) {
                Button("Replace with Sample Data", role: .destructive) {
                    store.seedSampleData()
                    statusMessage = "Sample students and attendance records have been loaded."
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("This replaces current records with 6 sample students and 3 days of attendance.")
            }
        }
    }
}
