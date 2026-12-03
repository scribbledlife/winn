import Combine
import Foundation
import UserNotifications

@MainActor
final class NotificationManager: NSObject, ObservableObject {
    static let shared = NotificationManager()

    @Published private(set) var authorizationStatus: UNAuthorizationStatus = .notDetermined

    static let morningId = "winn.daily.morning"
    static let eveningId = "winn.daily.evening"
    static let movementTimerId = "winn.timer.movement"
    static let studyTimerId = "winn.timer.study"
    static let breakTimerId = "winn.timer.break"

    private override init() {
        super.init()
    }

    func refreshStatus() async {
        let settings = await UNUserNotificationCenter.current().notificationSettings()
        authorizationStatus = settings.authorizationStatus
    }

    @discardableResult
    func requestPermission() async -> Bool {
        do {
            let granted = try await UNUserNotificationCenter.current().requestAuthorization(
                options: [.alert, .sound, .badge]
            )
            await refreshStatus()
            return granted
        } catch {
            await refreshStatus()
            return false
        }
    }

    func scheduleDailyReminders(morningHour: Int, morningMinute: Int, eveningHour: Int, eveningMinute: Int) {
        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: [Self.morningId, Self.eveningId])

        let morningContent = UNMutableNotificationContent()
        morningContent.title = "WINN // MORNING PROTOCOL"
        morningContent.body = "LOCK PROTEIN AT BREAKFAST + FILL YOUR 2.5L DESK BOTTLE."
        morningContent.sound = .default

        var morningDate = DateComponents()
        morningDate.hour = morningHour
        morningDate.minute = morningMinute

        let morningTrigger = UNCalendarNotificationTrigger(dateMatching: morningDate, repeats: true)
        center.add(UNNotificationRequest(identifier: Self.morningId, content: morningContent, trigger: morningTrigger))

        let eveningContent = UNMutableNotificationContent()
        eveningContent.title = "WINN // EVENING CUT CHECK"
        eveningContent.body = "CHECK OFF YOUR 3 RULES + CLEAR 5M MOVEMENT TO PROTECT YOUR STREAK."
        eveningContent.sound = .default

        var eveningDate = DateComponents()
        eveningDate.hour = eveningHour
        eveningDate.minute = eveningMinute

        let eveningTrigger = UNCalendarNotificationTrigger(dateMatching: eveningDate, repeats: true)
        center.add(UNNotificationRequest(identifier: Self.eveningId, content: eveningContent, trigger: eveningTrigger))
    }

    func scheduleTimerAlert(id: String, title: String, body: String, afterSeconds: TimeInterval) {
        guard afterSeconds >= 1 else { return }
        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: [id])

        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = .default

        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: afterSeconds, repeats: false)
        center.add(UNNotificationRequest(identifier: id, content: content, trigger: trigger))
    }

    func cancelAlert(id: String) {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [id])
    }

    func sendTestLockScreenPush() async -> Bool {
        if authorizationStatus == .notDetermined {
            _ = await requestPermission()
        }
        guard authorizationStatus == .authorized || authorizationStatus == .provisional else {
            return false
        }
        scheduleTimerAlert(
            id: "winn.test.push",
            title: "WINN // EVENING CUT CHECK",
            body: "FILL 2.5L BOTTLE + LOCK PROTEIN AT DINNER. LOCK YOUR iPHONE TO PREVIEW.",
            afterSeconds: 3
        )
        return true
    }
}
