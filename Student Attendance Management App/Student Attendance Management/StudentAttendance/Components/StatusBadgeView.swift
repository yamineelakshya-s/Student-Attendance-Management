import SwiftUI

/// Pill badge displaying Present (green) or Absent (red) status.
struct StatusBadgeView: View {
    let status: AttendanceStatus

    private var badgeColor: Color {
        status == .present ? .green : .red
    }

    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: status == .present ? "checkmark.circle.fill" : "xmark.circle.fill")
                .font(.caption)
            Text(status.rawValue)
                .font(.caption.weight(.semibold))
        }
        .foregroundStyle(badgeColor)
        .padding(.horizontal, 10)
        .padding(.vertical, 5)
        .background(badgeColor.opacity(0.14))
        .clipShape(Capsule())
    }
}
