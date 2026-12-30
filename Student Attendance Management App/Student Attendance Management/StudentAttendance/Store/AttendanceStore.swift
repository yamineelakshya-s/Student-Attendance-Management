import Foundation
import Combine

/// Validation errors returned when adding or updating student records.
enum StudentValidationError: LocalizedError, Equatable {
    case emptyName
    case emptyRollNumber
    case emptyClassName
    case duplicateRollNumber(String)

    var errorDescription: String? {
        switch self {
        case .emptyName:
            return "Please enter the student's name."
        case .emptyRollNumber:
            return "Please enter a roll number."
        case .emptyClassName:
            return "Please enter the class name."
        case .duplicateRollNumber(let roll):
            return "Roll number \"\(roll)\" already exists."
        }
    }
}

/// Local data manager that persists students and attendance records using UserDefaults.
final class AttendanceStore: ObservableObject {
    @Published private(set) var students: [Student] = []
    @Published private(set) var attendanceRecords: [AttendanceRecord] = []

    private let defaults: UserDefaults
    private let studentsKey = "student_attendance_students_v1"
    private let recordsKey = "student_attendance_records_v1"
    private let seededKey = "student_attendance_seeded_v1"
    private let calendar = Calendar.current

    init(userDefaults: UserDefaults = .standard, seedIfNeeded: Bool = true) {
        self.defaults = userDefaults
        loadData()
        if seedIfNeeded && !defaults.bool(forKey: seededKey) && students.isEmpty {
            seedSampleData()
        }
    }

    // MARK: - Date Normalization

    func normalizedDay(_ date: Date) -> Date {
        calendar.startOfDay(for: date)
    }

    // MARK: - Student CRUD

    /// Validates and adds a new student. Throws `StudentValidationError` on invalid input.
    func addStudent(name: String, rollNumber: String, className: String) throws {
        let trimmed = try validateStudentFields(
            name: name,
            rollNumber: rollNumber,
            className: className,
            excludingStudentId: nil
        )
        let student = Student(
            name: trimmed.name,
            rollNumber: trimmed.rollNumber,
            className: trimmed.className
        )
        students.append(student)
        sortStudents()
        saveStudents()
    }

    /// Validates and updates an existing student's details.
    func updateStudent(_ student: Student, name: String, rollNumber: String, className: String) throws {
        let trimmed = try validateStudentFields(
            name: name,
            rollNumber: rollNumber,
            className: className,
            excludingStudentId: student.id
        )
        guard let index = students.firstIndex(where: { $0.id == student.id }) else { return }
        students[index].name = trimmed.name
        students[index].rollNumber = trimmed.rollNumber
        students[index].className = trimmed.className
        sortStudents()
        saveStudents()
    }

    /// Deletes a student and removes all attendance records linked to them.
    func deleteStudent(_ student: Student) {
        students.removeAll { $0.id == student.id }
        attendanceRecords.removeAll { $0.studentId == student.id }
        saveStudents()
        saveRecords()
    }

    private func validateStudentFields(
        name: String,
        rollNumber: String,
        className: String,
        excludingStudentId: UUID?
    ) throws -> (name: String, rollNumber: String, className: String) {
        let cleanName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let cleanRoll = rollNumber.trimmingCharacters(in: .whitespacesAndNewlines)
        let cleanClass = className.trimmingCharacters(in: .whitespacesAndNewlines)

        if cleanName.isEmpty { throw StudentValidationError.emptyName }
        if cleanRoll.isEmpty { throw StudentValidationError.emptyRollNumber }
        if cleanClass.isEmpty { throw StudentValidationError.emptyClassName }

        let duplicateExists = students.contains { existing in
            existing.id != excludingStudentId &&
            existing.rollNumber.compare(cleanRoll, options: .caseInsensitive) == .orderedSame
        }
        if duplicateExists {
            throw StudentValidationError.duplicateRollNumber(cleanRoll)
        }

        return (cleanName, cleanRoll, cleanClass)
    }

    private func sortStudents() {
        students.sort {
            $0.rollNumber.localizedStandardCompare($1.rollNumber) == .orderedAscending
        }
    }

    // MARK: - Attendance Marking & History

    /// Returns the saved attendance status for a student on a specific date, if marked.
    func status(for studentId: UUID, on date: Date) -> AttendanceStatus? {
        let day = normalizedDay(date)
        return attendanceRecords.first {
            $0.studentId == studentId && calendar.isDate($0.date, inSameDayAs: day)
        }?.status
    }

    /// Returns all attendance records for a given date.
    func records(on date: Date) -> [AttendanceRecord] {
        let day = normalizedDay(date)
        return attendanceRecords.filter { calendar.isDate($0.date, inSameDayAs: day) }
    }

    /// Saves or updates attendance for the given date without creating duplicate records.
    func saveAttendance(for date: Date, statuses: [UUID: AttendanceStatus]) {
        let day = normalizedDay(date)

        for (studentId, newStatus) in statuses {
            if let existingIndex = attendanceRecords.firstIndex(where: {
                $0.studentId == studentId && calendar.isDate($0.date, inSameDayAs: day)
            }) {
                attendanceRecords[existingIndex].status = newStatus
            } else {
                let record = AttendanceRecord(studentId: studentId, date: day, status: newStatus)
                attendanceRecords.append(record)
            }
        }
        saveRecords()
    }

    /// Updates a single student's attendance status on a specific date.
    func updateSingleAttendance(studentId: UUID, on date: Date, status: AttendanceStatus) {
        saveAttendance(for: date, statuses: [studentId: status])
    }

    // MARK: - Dashboard & Reports

    var totalStudentsCount: Int {
        students.count
    }

    var presentTodayCount: Int {
        count(status: .present, on: Date())
    }

    var absentTodayCount: Int {
        count(status: .absent, on: Date())
    }

    func count(status: AttendanceStatus, on date: Date) -> Int {
        let registeredIds = Set(students.map(\.id))
        return records(on: date).filter {
            registeredIds.contains($0.studentId) && $0.status == status
        }.count
    }

    /// Overall attendance percentage across all recorded attendance entries.
    var overallAttendancePercentage: Double {
        let registeredIds = Set(students.map(\.id))
        let validRecords = attendanceRecords.filter { registeredIds.contains($0.studentId) }
        guard !validRecords.isEmpty else { return 0 }
        let presentCount = validRecords.filter { $0.status == .present }.count
        return (Double(presentCount) / Double(validRecords.count)) * 100
    }

    /// Daily attendance percentage for a specific date.
    func dailyAttendancePercentage(on date: Date) -> Double {
        let dayRecords = records(on: date)
        guard !dayRecords.isEmpty else { return 0 }
        let present = dayRecords.filter { $0.status == .present }.count
        return (Double(present) / Double(dayRecords.count)) * 100
    }

    /// Computes individual attendance statistics for a student.
    func summary(for student: Student) -> StudentAttendanceSummary {
        let studentRecords = attendanceRecords.filter { $0.studentId == student.id }
        let presentDays = studentRecords.filter { $0.status == .present }.count
        let absentDays = studentRecords.filter { $0.status == .absent }.count
        return StudentAttendanceSummary(
            totalWorkingDays: studentRecords.count,
            presentDays: presentDays,
            absentDays: absentDays
        )
    }

    // MARK: - Sample Data & Reset

    /// Populates sample students and 3 days of attendance for demonstration.
    func seedSampleData() {
        let sampleStudents = [
            Student(name: "Aarav Sharma", rollNumber: "101", className: "B.Sc CS - A"),
            Student(name: "Diya Patel", rollNumber: "102", className: "B.Sc CS - A"),
            Student(name: "Karthik Nair", rollNumber: "103", className: "B.Sc CS - A"),
            Student(name: "Meera Krishnan", rollNumber: "104", className: "B.Sc CS - A"),
            Student(name: "Rohan Verma", rollNumber: "105", className: "B.Sc CS - A"),
            Student(name: "Sneha Reddy", rollNumber: "106", className: "B.Sc CS - A")
        ]

        students = sampleStudents
        sortStudents()

        var generatedRecords: [AttendanceRecord] = []
        let today = normalizedDay(Date())

        // Create 3 days of sample attendance (2 days ago, yesterday, today)
        for dayOffset in [-2, -1, 0] {
            guard let targetDate = calendar.date(byAdding: .day, value: dayOffset, to: today) else { continue }
            for (index, student) in sampleStudents.enumerated() {
                // Give student index 4 (Rohan) lower attendance (< 75%) to demonstrate the warning badge
                let status: AttendanceStatus
                if index == 4 {
                    status = (dayOffset == 0) ? .present : .absent
                } else if index == 2 && dayOffset == -1 {
                    status = .absent
                } else {
                    status = .present
                }
                generatedRecords.append(
                    AttendanceRecord(studentId: student.id, date: targetDate, status: status)
                )
            }
        }

        attendanceRecords = generatedRecords
        defaults.set(true, forKey: seededKey)
        saveStudents()
        saveRecords()
    }

    /// Removes all students and attendance records from local storage.
    func clearAllData() {
        students = []
        attendanceRecords = []
        defaults.set(true, forKey: seededKey)
        saveStudents()
        saveRecords()
    }

    // MARK: - Persistence

    private func loadData() {
        if let studentData = defaults.data(forKey: studentsKey),
           let decodedStudents = try? JSONDecoder().decode([Student].self, from: studentData) {
            students = decodedStudents
            sortStudents()
        }

        if let recordData = defaults.data(forKey: recordsKey),
           let decodedRecords = try? JSONDecoder().decode([AttendanceRecord].self, from: recordData) {
            attendanceRecords = decodedRecords
        }
    }

    private func saveStudents() {
        if let data = try? JSONEncoder().encode(students) {
            defaults.set(data, forKey: studentsKey)
        }
    }

    private func saveRecords() {
        if let data = try? JSONEncoder().encode(attendanceRecords) {
            defaults.set(data, forKey: recordsKey)
        }
    }
}
