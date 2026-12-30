import SwiftUI

/// Screen 3: Student List with search, add, edit, delete, and navigation to individual reports.
struct StudentListView: View {
    @EnvironmentObject private var store: AttendanceStore

    @State private var searchText = ""
    @State private var showAddStudent = false
    @State private var studentToEdit: Student?
    @State private var studentToDelete: Student?

    private var filteredStudents: [Student] {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !query.isEmpty else { return store.students }
        return store.students.filter {
            $0.name.localizedCaseInsensitiveContains(query) ||
            $0.rollNumber.localizedCaseInsensitiveContains(query)
        }
    }

    var body: some View {
        NavigationStack {
            Group {
                if store.students.isEmpty {
                    ContentUnavailableView(
                        "No Students Yet",
                        systemImage: "person.3",
                        description: Text("Tap the + button to add your first student.")
                    )
                } else if filteredStudents.isEmpty {
                    ContentUnavailableView.search(text: searchText)
                } else {
                    List {
                        ForEach(filteredStudents) { student in
                            NavigationLink(value: student) {
                                studentRow(student)
                            }
                            .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                                Button(role: .destructive) {
                                    studentToDelete = student
                                } label: {
                                    Label("Delete", systemImage: "trash")
                                }

                                Button {
                                    studentToEdit = student
                                } label: {
                                    Label("Edit", systemImage: "pencil")
                                }
                                .tint(.blue)
                            }
                        }
                    }
                    .listStyle(.insetGrouped)
                }
            }
            .navigationTitle("Students")
            .searchable(text: $searchText, prompt: "Search by name or roll number")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showAddStudent = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.title3)
                            .foregroundStyle(.blue)
                    }
                    .accessibilityLabel("Add Student")
                }
            }
            .navigationDestination(for: Student.self) { student in
                StudentReportView(student: student)
            }
            .sheet(isPresented: $showAddStudent) {
                AddStudentView()
            }
            .sheet(item: $studentToEdit) { student in
                EditStudentView(student: student)
            }
            .confirmationDialog(
                "Delete Student?",
                isPresented: Binding(
                    get: { studentToDelete != nil },
                    set: { if !$0 { studentToDelete = nil } }
                ),
                titleVisibility: .visible
            ) {
                if let student = studentToDelete {
                    Button("Delete \(student.name)", role: .destructive) {
                        store.deleteStudent(student)
                        studentToDelete = nil
                    }
                }
                Button("Cancel", role: .cancel) {
                    studentToDelete = nil
                }
            } message: {
                Text("This will also remove all attendance records for this student.")
            }
        }
    }

    private func studentRow(_ student: Student) -> some View {
        let summary = store.summary(for: student)

        return HStack(spacing: 12) {
            Text(student.rollNumber)
                .font(.subheadline.bold())
                .foregroundStyle(.blue)
                .frame(minWidth: 44)
                .padding(.vertical, 8)
                .padding(.horizontal, 6)
                .background(Color.blue.opacity(0.12))
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))

            VStack(alignment: .leading, spacing: 3) {
                Text(student.name)
                    .font(.headline)
                Text(student.className)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            if summary.totalWorkingDays > 0 {
                VStack(alignment: .trailing, spacing: 2) {
                    Text(String(format: "%.0f%%", summary.percentage))
                        .font(.subheadline.bold())
                        .foregroundStyle(summary.isLowAttendance ? .red : .green)
                    if summary.isLowAttendance {
                        Text("Low")
                            .font(.caption2.weight(.semibold))
                            .foregroundStyle(.red)
                    }
                }
            }
        }
        .padding(.vertical, 4)
    }
}
