import SwiftUI

/// Screen 1: Splash Screen displayed briefly on launch.
struct SplashView: View {
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color.blue, Color.blue.opacity(0.8)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            VStack(spacing: 16) {
                Image(systemName: "person.badge.checkmark.fill")
                    .font(.system(size: 72))
                    .foregroundStyle(.white)
                    .padding(24)
                    .background(Color.white.opacity(0.18))
                    .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))

                Text("Student Attendance")
                    .font(.largeTitle.bold())
                    .foregroundStyle(.white)

                Text("Simple Daily Attendance Tracker")
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(0.9))
            }
            .padding()
        }
    }
}
