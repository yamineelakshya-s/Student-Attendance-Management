# Student Attendance Management System (iOS)

A simple, beginner-friendly native iOS application built with **Swift** and **SwiftUI** to help teachers manage students, mark daily attendance, review attendance history, and track individual student attendance percentages offline.

## Features
- **Splash Screen**: Clean launch screen transitioning to the main dashboard.
- **Home Dashboard**: Displays Total Students, Present Today, Absent Today, Overall Attendance %, and quick navigation buttons.
- **Student Management**: Add, edit, delete, and search students by name or roll number with validation for empty fields and duplicate roll numbers.
- **Mark Attendance**: Mark Present/Absent for all students on any date, with bulk "All Present" / "All Absent" actions and duplicate prevention per date.
- **Attendance History**: Browse attendance records by date, view daily stats, and edit previously saved attendance.
- **Student Attendance Report**: Individual report showing working days, present/absent counts, percentage `(Present / Working Days) * 100`, and a warning indicator below `75%`.
- **Settings**: App info, sample data reset, and clear-all-data with confirmation dialogs.
- **Offline Local Storage**: Persists all data locally using `UserDefaults` (JSON-encoded), requiring no internet connection or external backend.

## Technology Stack
- **Language**: Swift
- **UI Framework**: SwiftUI (iOS 17.0+)
- **Local Storage**: `UserDefaults` (`JSONEncoder` / `JSONDecoder`)
- **Testing**: XCTest
- **IDE**: Xcode

## Project Structure
```text
StudentAttendance/
├── App/
│   ├── StudentAttendanceApp.swift
│   └── ContentView.swift
├── Models/
│   ├── Student.swift
│   └── AttendanceRecord.swift
├── Store/
│   └── AttendanceStore.swift
├── Components/
│   ├── SummaryCardView.swift
│   └── StatusBadgeView.swift
├── Views/
│   ├── SplashView.swift
│   ├── DashboardView.swift
│   ├── StudentListView.swift
│   ├── AddStudentView.swift
│   ├── EditStudentView.swift
│   ├── MarkAttendanceView.swift
│   ├── AttendanceHistoryView.swift
│   ├── StudentReportView.swift
│   └── SettingsView.swift
└── Resources/
    └── Assets.xcassets
StudentAttendanceTests/
└── AttendanceStoreTests.swift
```

## Setup & Running
1. Open `StudentAttendance.xcodeproj` in **Xcode**.
2. Select an iPhone simulator (e.g., **iPhone 17**).
3. Press **Cmd + R** to build and run the app, or **Cmd + U** to run unit tests.
