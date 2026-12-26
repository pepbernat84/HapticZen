import Foundation
import UserNotifications

/// Optional daily local notification at the time the user picks. Nothing is sent from a server.
@MainActor
enum DailyReminder {
    nonisolated static let identifier = "daily-reminder"

    static func makeRequest(minuteOfDay: Int) -> UNNotificationRequest {
        let content = UNMutableNotificationContent()
        // Resolved when delivered, so the text follows the device language
        content.title = NSString.localizedUserNotificationString(forKey: "reminder.notification.title", arguments: nil)
        content.body = NSString.localizedUserNotificationString(forKey: "reminder.notification.body", arguments: nil)
        content.sound = .default

        let trigger = UNCalendarNotificationTrigger(
            dateMatching: DateComponents(hour: minuteOfDay / 60, minute: minuteOfDay % 60),
            repeats: true
        )
        return UNNotificationRequest(identifier: identifier, content: content, trigger: trigger)
    }

    /// Asks for permission if needed. Returns whether the app may send notifications.
    static func requestPermission() async -> Bool {
        (try? await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound])) ?? false
    }

    /// Makes the scheduled notification match the preferences.
    static func sync(with preferences: UserPreferences) async {
        let center = UNUserNotificationCenter.current()
        guard preferences.isReminderEnabled else {
            center.removePendingNotificationRequests(withIdentifiers: [identifier])
            return
        }
        // Permission may have been removed in the iPhone settings
        guard await center.notificationSettings().authorizationStatus != .denied else {
            preferences.isReminderEnabled = false
            center.removePendingNotificationRequests(withIdentifiers: [identifier])
            return
        }
        // The switch may have been turned off while waiting
        guard preferences.isReminderEnabled else { return }
        try? await center.add(makeRequest(minuteOfDay: preferences.reminderMinuteOfDay))
    }
}

/// Opens guided breathing when the user taps the reminder.
final class NotificationTapHandler: NSObject, UNUserNotificationCenterDelegate {
    static let shared = NotificationTapHandler()

    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        didReceive response: UNNotificationResponse
    ) async {
        guard response.notification.request.identifier == DailyReminder.identifier,
              response.actionIdentifier == UNNotificationDefaultActionIdentifier else { return }
        await ExternalActions.shared.send(.startBreathing(minutes: nil))
    }
}
