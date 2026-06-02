# Maintenance Tracker (iOS)

A SwiftUI app for tracking home, car, and office maintenance with local reminders.

## Features

- **Home screen**: House, Car, and Office category icons
- **Category screens**: Grid of maintenance items (A/C, dishwasher, oil, tires, etc.)
- **Completion flow**: Tap an item → confirm you finished the task → pick when to be reminded next
- **Notifications**: Schedules a local iOS notification for the next service date
- **History**: Shows last completed date and next due date per item

## Requirements

- Xcode 15 or later (tested with Xcode 26.1)
- iOS 17.0+
- iPhone or iPad simulator / device
- **iOS Simulator runtime** installed (Xcode → Settings → Platforms → iOS). If builds fail with “No available simulator runtimes”, run in Terminal: `xcodebuild -downloadPlatform iOS`

## Run the app

1. Open `MaintenanceTracker/MaintenanceTracker.xcodeproj` in Xcode.
2. Select your **Development Team** under Signing & Capabilities for the MaintenanceTracker target (required for a physical device; simulators may build with automatic signing).
3. Choose an iPhone simulator (or your device).
4. Press **Run** (⌘R).
5. When prompted, allow **Notifications** so reminders can fire.

### Command-line build (optional)

```bash
cd MaintenanceTracker
xcodebuild -scheme MaintenanceTracker \
  -destination 'platform=iOS Simulator,name=iPhone 17' \
  build
```

## Project structure

```
MaintenanceTracker/
├── MaintenanceTracker.xcodeproj
└── MaintenanceTracker/
    ├── MaintenanceTrackerApp.swift
    ├── Models/
    ├── Views/
    ├── Services/
    └── Assets.xcassets
```

## Customizing items

Edit `MaintenanceItem.swift` to add or change icons, names, and default service intervals (in days).
