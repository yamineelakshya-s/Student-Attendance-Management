import XCTest
@testable import StudentAttendance

final class AttendanceStoreTests: XCTestCase {
    private var suiteName: String!
    private var defaults: UserDefaults!
    private var store: AttendanceStore!

    override func setUp() {
        super.setUp()
        suiteName = "AttendanceStoreTests.\(UUID().uuidString)"
        defaults = UserDefaults(suiteName: suiteName)!
        store = AttendanceStore(userDefaults: defaults, seedIfNeeded: false)
    }

    override func tearDown() {
        defaults.removePersistentDomain(forName: suiteName)
        defaults = nil
        store = nil
        super.tearDown()
    }

    func testAddStudentValidationRejectsEmptyAndDuplicateRoll() throws {
        XCTAssertThrowsError(try store.addStudent(name: " ", rollNumber: "101", className: "CS")) { error in
            XCTAssertEqual(error as? StudentValidationError, .emptyName)
        }
        XCTAssertThrowsError(try store.addStudent(name: "Asha", rollNumber: "", className: "CS")) { error in
            XCTAssertEqual(error as? StudentValidationError, .emptyRollNumber)
        }
        XCTAssertThrowsError(try store.addStudent(name: "Asha", rollNumber: "101", className: " ")) { error in
            XCTAssertEqual(error as? StudentValidationError, .emptyClassName)
        }

        try store.addStudent(name: "Asha", rollNumber: "101", className: "B.Sc CS")
        XCTAssertThrowsError(try store.addStudent(name: "Bala", rollNumber: "101", className: "B.Sc CS")) { error in
            XCTAssertEqual(error as? StudentValidationError, .duplicateRollNumber("101"))
        }
    }

    func testUpdateAndDeleteStudentCascadesAttendance() throws {
        try store.addStudent(name: "Asha", rollNumber: "101", className: "B.Sc CS")
        let student = try XCTUnwrap(store.students.first)

        try store.updateStudent(student, name: "Asha R", rollNumber: "101A", className: "B.Sc CS - B")
        XCTAssertEqual(store.students.first?.name, "Asha R")
        XCTAssertEqual(store.students.first?.rollNumber, "101A")

        store.saveAttendance(for: Date(), statuses: [student.id: .present])
        XCTAssertEqual(store.attendanceRecords.count, 1)

        store.deleteStudent(student)
        XCTAssertTrue(store.students.isEmpty)
        XCTAssertTrue(store.attendanceRecords.isEmpty)
    }

    func testSaveAttendancePreventsDuplicatesForSameDate() throws {
        try store.addStudent(name: "Asha", rollNumber: "101", className: "B.Sc CS")
        let student = try XCTUnwrap(store.students.first)
        let date = Date()

        store.saveAttendance(for: date, statuses: [student.id: .present])
        store.saveAttendance(for: date, statuses: [student.id: .absent])

        let records = store.records(on: date)
        XCTAssertEqual(records.count, 1)
        XCTAssertEqual(records.first?.status, .absent)
    }

    func testAttendancePercentageAndLowAttendanceWarning() throws {
        try store.addStudent(name: "Rohan", rollNumber: "105", className: "B.Sc CS")
        let student = try XCTUnwrap(store.students.first)
        let calendar = Calendar.current
        let today = Date()

        for offset in 0..<4 {
            let day = calendar.date(byAdding: .day, value: -offset, to: today)!
            let status: AttendanceStatus = (offset < 2) ? .present : .absent
            store.saveAttendance(for: day, statuses: [student.id: status])
        }

        let summary = store.summary(for: student)
        XCTAssertEqual(summary.totalWorkingDays, 4)
        XCTAssertEqual(summary.presentDays, 2)
        XCTAssertEqual(summary.absentDays, 2)
        XCTAssertEqual(summary.percentage, 50.0, accuracy: 0.01)
        XCTAssertTrue(summary.isLowAttendance)
    }
}
