import SwiftUI

/// Screen 8: Individual Student Attendance Report with < 75% warning indicator.
struct StudentReportView: View {
    @EnvironmentObject private var store: AttendanceStore

    let student: Student

    private var currentStudent: Student {
        store.students.first(where: { $0.id == student.id }) ?? student
    }

    private var summary: StudentAttendanceSummary {
        store.summary(for: currentStudent)
    }

    private var recentRecords: [AttendanceRecord] {
        store.attendanceRecords
            .filter { $0.studentId == currentStudent.id }
            .sorted { $0.date > $1.date }
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 18) {
                // Student Header Card
                VStack(alignment: .leading, spacing: 6) {
                    Text(currentStudent.name)
                        .font(.title2.bold())
                    Text("Roll Number: \(currentStudent.rollNumber)")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    Text("Class: \(currentStudent.className)")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding()
                .background(Color(.systemBackground))
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))

                // Warning Banner if below 75%
                if summary.isLowAttendance {
                    HStack(spacing: 12) {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .font(.title2)
                            .foregroundStyle(.red)
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Low Attendance Warning")
                                .font(.headline)
                                .foregroundStyle(.red)
                            Text("Attendance is below the 75% minimum requirement.")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        Spacer()
                    }
                    .padding()
                    .background(Color.red.opacity(0.1))
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                }

                // Percentage Progress Card
                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        Text("Attendance Percentage")
                            .font(.headline)
                        Spacer()
                        Text(String(format: "%.1f%%", summary.percentage))
                            .font(.title2.bold())
                            .foregroundStyle(summary.isLowAttendance ? .red : .green)
                    }

                    ProgressView(value: summary.percentage, total: 100)
                        .tint(summary.isLowAttendance ? .red : .green)
                }
                .padding()
                .background(Color(.systemBackground))
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))

                // Working Days Breakdown
                HStack(spacing: 12) {
                    SummaryCardView(
                        title: "Working Days",
                        value: "\(summary.totalWorkingDays)",
                        systemImage: "calendar",
                        accentColor: .blue
                    )
                    SummaryCardView(
                        title: "Present",
                        value: "\(summary.presentDays)",
                        systemImage: "checkmark.circle.fill",
                        accentColor: .green
                    )
                    SummaryCardView(
                        title: "Absent",
                        value: "\(summary.absentDays)",
                        systemImage: "xmark.circle.fill",
                        accentColor: .red
                    )
                }

                // Recent Day-by-Day Records
                VStack(alignment: .leading, spacing: 10) {
                    Text("Attendance Log")
                        .font(.headline)

                    if recentRecords.isEmpty {
                        Text("No attendance recorded for this student yet.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding()
                            .background(Color(.systemBackground))
                            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    } else {
                        VStack(spacing: 0) {
                            ForEach(recentRecords) { record in
                                HStack {
                                    Text(record.date.formatted(date: .abbreviated, time: .omitted))
                                        .font(.subheadline)
                                    Spacer()
                                    StatusBadgeView(status: record.status)
                                }
                                .padding()

                                if record.id != recentRecords.last?.id {
                                    Divider()
                                }
                            }
                        }
                        .background(Color(.systemBackground))
                        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    }
                }
            }
            .padding()
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle("Attendance Report")
        .navigationBarTitleDisplayMode(.inline)
    }
}
