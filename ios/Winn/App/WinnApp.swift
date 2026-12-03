import SwiftUI
import UIKit
import UserNotifications

final class WinnAppDelegate: NSObject, UIApplicationDelegate, UNUserNotificationCenterDelegate {
    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil
    ) -> Bool {
        UNUserNotificationCenter.current().delegate = self
        return true
    }

    nonisolated func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification
    ) async -> UNNotificationPresentationOptions {
        return [.banner, .sound]
    }
}

@main
struct WinnApp: App {
    @UIApplicationDelegateAdaptor(WinnAppDelegate.self) private var appDelegate
    @Environment(\.scenePhase) private var scenePhase
    @State private var store = WinnStore()

    var body: some Scene {
        WindowGroup {
            ContentView(store: store)
                .preferredColorScheme(.dark)
                .task {
                    await NotificationManager.shared.refreshStatus()
                }
                .onChange(of: scenePhase) { _, phase in
                    if phase == .active {
                        store.rolloverDayIfNeeded()
                        store.syncActiveTimers()
                    }
                }
        }
    }
}
