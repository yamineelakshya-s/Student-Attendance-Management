import SwiftUI

/// Screen 6: Mark daily attendance for all registered students without duplicates.
struct MarkAttendanceView: View {
    @EnvironmentObject private var store: AttendanceStore

    @State private var selectedDate = Date()
    @State private var draftStatuses: [UUID: AttendanceStatus] = [:]
    @State private var showSavedAlert = false

    private var presentCount: Int {
        store.students.filter { draftStatuses[$0.id] == .present }.count
    }

    private var absentCount: Int {
        store.students.filter { draftStatuses[$0.id] == .absent }.count
    }

    var body: some View {
        NavigationStack {
            Group {
                if store.students.isEmpty {
                    ContentUnavailableView(
                        "No Students Registered",
                        systemImage: "person.crop.circle.badge.exclamationmark",
                        description: Text("Add students in the Students tab before marking attendance.")
                    )
                } else {
                    VStack(spacing: 0) {
                        controlsHeader

                        List {
                            ForEach(store.students) { student in
                                attendanceRow(for: student)
                            }
                        }
                        .listStyle(.insetGrouped)

                        saveFooter
                    }
                    .background(Color(.systemGroupedBackground))
                }
            }
            .navigationTitle("Mark Attendance")
            .onAppear(perform: loadDraftsForSelectedDate)
            .onChange(of: selectedDate) { _, _ in
                loadDraftsForSelectedDate()
            }
            .onChange(of: store.students) { _, _ in
                loadDraftsForSelectedDate()
            }
            .alert("Attendance Saved", isPresented: $showSavedAlert) {
                Button("OK", role: .cancel) {}
            } message: {
                Text("Saved attendance for \(selectedDate.formatted(date: .abbreviated, time: .omitted)): \(presentCount) Present, \(absentCount) Absent.")
            }
        }
    }

    private var controlsHeader: some View {
        VStack(spacing: 12) {
            DatePicker(
                "Attendance Date",
                selection: $selectedDate,
                in: ...Date(),
                displayedComponents: .date
            )
            .font(.subheadline.weight(.medium))

            HStack(spacing: 10) {
                Button {
                    markAll(.present)
                } label: {
                    Label("All Present", systemImage: "checkmark.circle")
                        .font(.subheadline.weight(.semibold))
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
                .tint(.green)

                Button {
                    markAll(.absent)
                } label: {
                    Label("All Absent", systemImage: "xmark.circle")
                        .font(.subheadline.weight(.semibold))
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
                .tint(.red)
            }
        }
        .padding()
        .background(Color(.systemBackground))
    }

    private func attendanceRow(for student: Student) -> some View {
        let currentStatus = draftStatuses[student.id] ?? .present

        return HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 3) {
                Text(student.name)
                    .font(.headline)
                Text("Roll: \(student.rollNumber) • \(student.className)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            HStack(spacing: 8) {
                statusButton(
                    title: "P",
                    isSelected: currentStatus == .present,
                    color: .green
                ) {
                    draftStatuses[student.id] = .present
                }

                statusButton(
                    title: "A",
                    isSelected: currentStatus == .absent,
                    color: .red
                ) {
                    draftStatuses[student.id] = .absent
                }
            }
        }
        .padding(.vertical, 4)
    }

    private func statusButton(
        title: String,
        isSelected: Bool,
        color: Color,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline.bold())
                .frame(width: 40, height: 34)
                .foregroundStyle(isSelected ? .white : color)
                .background(isSelected ? color : color.opacity(0.12))
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
        }
        .buttonStyle(.plain)
    }

    private var saveFooter: some View {
        VStack(spacing: 10) {
            HStack {
                Text("Present: \(presentCount)")
                    .foregroundStyle(.green)
                Spacer()
                Text("Absent: \(absentCount)")
                    .foregroundStyle(.red)
            }
            .font(.subheadline.weight(.semibold))

            Button {
                store.saveAttendance(for: selectedDate, statuses: draftStatuses)
                showSavedAlert = true
            } label: {
                Text("Save Attendance")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 6)
            }
            .buttonStyle(.borderedProminent)
            .tint(.blue)
        }
        .padding()
        .background(Color(.systemBackground))
    }

    private func loadDraftsForSelectedDate() {
        var loaded: [UUID: AttendanceStatus] = [:]
        for student in store.students {
            loaded[student.id] = store.status(for: student.id, on: selectedDate) ?? .present
        }
        draftStatuses = loaded
    }

    private func markAll(_ status: AttendanceStatus) {
        for student in store.students {
            draftStatuses[student.id] = status
        }
    }
}
