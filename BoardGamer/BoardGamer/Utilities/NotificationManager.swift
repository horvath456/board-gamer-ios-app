import UserNotifications
import Foundation

struct NotificationManager {
    static func requestPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound]) { _, _ in }
    }

    static func scheduleFoodReminder(for gameNight: GameNight, hostName: String) {
        let center = UNUserNotificationCenter.current()

        // Remove old food reminders for this night
        let identifier = "food-\(gameNight.id.uuidString)"
        center.removePendingNotificationRequests(withIdentifiers: [identifier])

        // Schedule reminder 24h before the game night
        let reminderDate = Calendar.current.date(byAdding: .hour, value: -24, to: gameNight.date) ?? gameNight.date

        // Don't schedule if reminder date is in the past
        guard reminderDate > Date() else { return }

        let content = UNMutableNotificationContent()
        content.title = "Essenswahl nicht vergessen!"
        content.body = "Der Spieleabend bei \(hostName) ist morgen. Wähle jetzt deine Essensrichtung."
        content.sound = .default

        let components = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: reminderDate)
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)

        let request = UNNotificationRequest(identifier: identifier, content: content, trigger: trigger)
        center.add(request)
    }

    static func scheduleGameNightReminder(for gameNight: GameNight, hostName: String) {
        let center = UNUserNotificationCenter.current()

        let identifier = "night-\(gameNight.id.uuidString)"
        center.removePendingNotificationRequests(withIdentifiers: [identifier])

        // 2 hours before
        let reminderDate = Calendar.current.date(byAdding: .hour, value: -2, to: gameNight.date) ?? gameNight.date
        guard reminderDate > Date() else { return }

        let content = UNMutableNotificationContent()
        content.title = "Spieleabend heute!"
        content.body = "In 2 Stunden geht's los bei \(hostName). Vergiss nicht, Bescheid zu geben falls du dich verspätest."
        content.sound = .default

        let components = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: reminderDate)
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)

        let request = UNNotificationRequest(identifier: identifier, content: content, trigger: trigger)
        center.add(request)
    }

    /// Quick test notification after 5 seconds (for demo/testing)
    static func scheduleTestNotification() {
        let content = UNMutableNotificationContent()
        content.title = "Essenswahl nicht vergessen!"
        content.body = "Der Spieleabend ist bald. Wähle jetzt deine Essensrichtung."
        content.sound = .default

        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 5, repeats: false)
        let request = UNNotificationRequest(identifier: "test-notification", content: content, trigger: trigger)
        UNUserNotificationCenter.current().add(request)
    }
}
