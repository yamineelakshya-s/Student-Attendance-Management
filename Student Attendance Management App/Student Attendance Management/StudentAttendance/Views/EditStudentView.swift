import SwiftUI

/// Screen 5: Edit Student form with validation and save confirmation.
struct EditStudentView: View {
    @EnvironmentObject private var store: AttendanceStore
    @Environment(\.dismiss) private var dismiss

    let student: Student

    @State private var name: String
    @State private var rollNumber: String
    @State private var className: String
    @State private var errorMessage: String?
    @State private var showSavedAlert = false

    init(student: Student) {
        self.student = student
        _name = State(initialValue: student.name)
        _rollNumber = State(initialValue: student.rollNumber)
        _className = State(initialValue: student.className)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Edit Student Details") {
                    TextField("Full Name", text: $name)
                        .textContentType(.name)
                    TextField("Roll Number", text: $rollNumber)
                        .autocorrectionDisabled()
                    TextField("Class Name", text: $className)
                }

                if let errorMessage {
                    Section {
                        Label(errorMessage, systemImage: "exclamationmark.triangle.fill")
                            .foregroundStyle(.red)
                            .font(.footnote)
                    }
                }

                Section {
                    Button {
                        updateStudent()
                    } label: {
                        Text("Update Student")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.blue)
                    .listRowBackground(Color.clear)
                }
            }
            .navigationTitle("Edit Student")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
                }
            }
            .alert("Student Updated", isPresented: $showSavedAlert) {
                Button("OK") { dismiss() }
            } message: {
                Text("Student details have been updated.")
            }
        }
    }

    private func updateStudent() {
        do {
            try store.updateStudent(student, name: name, rollNumber: rollNumber, className: className)
            errorMessage = nil
            showSavedAlert = true
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
