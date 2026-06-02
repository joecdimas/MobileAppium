import SwiftUI

@main
struct MaintenanceTrackerApp: App {
    @StateObject private var store = MaintenanceStore()
    @StateObject private var notifications = NotificationManager()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(store)
                .environmentObject(notifications)
                .task {
                    await notifications.requestAuthorization()
                }
        }
    }
}
