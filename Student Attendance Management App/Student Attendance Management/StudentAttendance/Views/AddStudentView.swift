import SwiftUI

/// Screen 4: Add Student form with empty-field and duplicate roll number validation.
struct AddStudentView: View {
    @EnvironmentObject private var store: AttendanceStore
    @Environment(\.dismiss) private var dismiss

    @State private var name = ""
    @State private var rollNumber = ""
    @State private var className = ""
    @State private var errorMessage: String?
    @State private var showSavedAlert = false

    var body: some View {
        NavigationStack {
            Form {
                Section("Student Details") {
                    TextField("Full Name", text: $name)
                        .textContentType(.name)
                    TextField("Roll Number (e.g. 107)", text: $rollNumber)
                        .autocorrectionDisabled()
                    TextField("Class Name (e.g. B.Sc CS - A)", text: $className)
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
                        saveStudent()
                    } label: {
                        Text("Save Student")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.blue)
                    .listRowBackground(Color.clear)
                }
            }
            .navigationTitle("Add Student")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
                }
            }
            .alert("Student Added", isPresented: $showSavedAlert) {
                Button("OK") { dismiss() }
            } message: {
                Text("\(name.trimmingCharacters(in: .whitespacesAndNewlines)) has been added.")
            }
        }
    }

    private func saveStudent() {
        do {
            try store.addStudent(name: name, rollNumber: rollNumber, className: className)
            errorMessage = nil
            showSavedAlert = true
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
