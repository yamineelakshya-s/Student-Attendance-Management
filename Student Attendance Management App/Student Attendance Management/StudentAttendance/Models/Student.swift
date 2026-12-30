import Foundation

/// Represents a registered student in the attendance system.
struct Student: Identifiable, Codable, Hashable {
    let id: UUID
    var name: String
    var rollNumber: String
    var className: String

    init(id: UUID = UUID(), name: String, rollNumber: String, className: String) {
        self.id = id
        self.name = name
        self.rollNumber = rollNumber
        self.className = className
    }
}
