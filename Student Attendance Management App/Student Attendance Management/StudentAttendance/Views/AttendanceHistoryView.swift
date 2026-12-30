import SwiftUI

/// Screen 7: Attendance History for viewing and editing past attendance by date.
struct AttendanceHistoryView: View {
    @EnvironmentObject private var store: AttendanceStore

    @State private var selectedDate = Date()
    @State private var isEditing = false
    @State private var showUpdatedAlert = false

    private var dayRecords: [AttendanceRecord] {
        store.records(on: selectedDate)
    }

    private var presentCount: Int {
        store.count(status: .present, on: selectedDate)
    }

    private var absentCount: Int {
        store.count(status: .absent, on: selectedDate)
    }

    private var dailyPercentage: Double {
        store.dailyAttendancePercentage(on: selectedDate)
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                VStack(spacing: 12) {
                    DatePicker(
                        "Select Date",
                        selection: $selectedDate,
                        in: ...Date(),
                        displayedComponents: .date
                    )
                    .font(.subheadline.weight(.medium))

                    HStack(spacing: 10) {
                        miniStatCard(title: "Present", value: "\(presentCount)", color: .green)
                        miniStatCard(title: "Absent", value: "\(absentCount)", color: .red)
                        miniStatCard(
                            title: "Rate",
                            value: String(format: "%.0f%%", dailyPercentage),
                            color: .blue
                        )
                    }
                }
                .padding()
                .background(Color(.systemBackground))

                if store.students.isEmpty {
                    ContentUnavailableView(
                        "No Students",
                        systemImage: "person.3",
                        description: Text("Add students first to view attendance history.")
                    )
                } else if dayRecords.isEmpty && !isEditing {
                    ContentUnavailableView(
                        "No Records for This Date",
                        systemImage: "calendar.badge.exclamationmark",
                        description: Text("Tap Edit to mark attendance for \(selectedDate.formatted(date: .abbreviated, time: .omitted)).")
                    )
                } else {
                    List {
                        ForEach(store.students) { student in
                            historyRow(for: student)
                        }
                    }
                    .listStyle(.insetGrouped)
                }
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Attendance History")
            .toolbar {
                if !store.students.isEmpty {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button(isEditing ? "Done" : "Edit") {
                            if isEditing {
                                showUpdatedAlert = true
                            }
                            isEditing.toggle()
                        }
                        .fontWeight(.semibold)
                    }
                }
            }
            .alert("Attendance Updated", isPresented: $showUpdatedAlert) {
                Button("OK", role: .cancel) {}
            } message: {
                Text("Attendance for \(selectedDate.formatted(date: .abbreviated, time: .omitted)) has been saved.")
            }
        }
    }

    private func miniStatCard(title: String, value: String, color: Color) -> some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.headline.bold())
                .foregroundStyle(color)
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 10)
        .background(color.opacity(0.1))
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    }

    @ViewBuilder
    private func historyRow(for student: Student) -> some View {
        let status = store.status(for: student.id, on: selectedDate)

        if isEditing || status != nil {
            HStack {
                VStack(alignment: .leading, spacing: 3) {
                    Text(student.name)
                        .font(.headline)
                    Text("Roll: \(student.rollNumber)")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                if isEditing {
                    Picker(
                        "Status",
                        selection: Binding(
                            get: { status ?? .present },
                            set: { newValue in
                                store.updateSingleAttendance(
                                    studentId: student.id,
                                    on: selectedDate,
                                    status: newValue
                                )
                            }
                        )
                    ) {
                        Text("Present").tag(AttendanceStatus.present)
                        Text("Absent").tag(AttendanceStatus.absent)
                    }
                    .pickerStyle(.segmented)
                    .frame(width: 160)
                } else if let status {
                    StatusBadgeView(status: status)
                }
            }
            .padding(.vertical, 4)
        }
    }
}
