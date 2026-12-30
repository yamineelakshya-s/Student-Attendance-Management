import SwiftUI

@main
struct StudentAttendanceApp: App {
    @StateObject private var store = AttendanceStore()
    @State private var showSplash = true

    var body: some Scene {
        WindowGroup {
            ZStack {
                if showSplash {
                    SplashView()
                        .transition(.opacity)
                } else {
                    ContentView()
                        .environmentObject(store)
                        .transition(.opacity)
                }
            }
            .animation(.easeInOut(duration: 0.35), value: showSplash)
            .onAppear {
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.4) {
                    showSplash = false
                }
            }
        }
    }
}
