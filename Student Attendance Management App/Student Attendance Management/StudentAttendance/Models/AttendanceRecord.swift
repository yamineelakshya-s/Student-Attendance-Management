import Foundation

/// Attendance status for a single student on a given day.
enum AttendanceStatus: String, Codable, CaseIterable {
    case present = "Present"
    case absent = "Absent"
}

/// Represents one student's attendance record for a specific calendar day.
struct AttendanceRecord: Identifiable, Codable, Hashable {
    let id: UUID
    let studentId: UUID
    let date: Date
    var status: AttendanceStatus

    init(id: UUID = UUID(), studentId: UUID, date: Date, status: AttendanceStatus) {
        self.id = id
        self.studentId = studentId
        // Normalize to start of day so each student has at most one record per date.
        self.date = Calendar.current.startOfDay(for: date)
        self.status = status
    }
}

/// Summary statistics for a single student's overall attendance.
struct StudentAttendanceSummary {
    let totalWorkingDays: Int
    let presentDays: Int
    let absentDays: Int

    /// Percentage calculated as (presentDays / totalWorkingDays) * 100.
    var percentage: Double {
        guard totalWorkingDays > 0 else { return 0 }
        return (Double(presentDays) / Double(totalWorkingDays)) * 100
    }

    /// True when the student has recorded working days and falls below the 75% threshold.
    var isLowAttendance: Bool {
        totalWorkingDays > 0 && percentage < 75
    }
}
