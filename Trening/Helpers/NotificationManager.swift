import Foundation
import UserNotifications

enum NotificationManager {
    private static let restTimerIdentifier = "trening.rest.timer"

    static func requestAuthorizationAndScheduleRest(endDate: Date) {
        let center = UNUserNotificationCenter.current()
        center.getNotificationSettings { settings in
            switch settings.authorizationStatus {
            case .authorized, .provisional, .ephemeral:
                scheduleRestNotification(endDate: endDate)
            case .notDetermined:
                center.requestAuthorization(options: [.alert, .sound]) { granted, _ in
                    if granted {
                        scheduleRestNotification(endDate: endDate)
                    }
                }
            case .denied:
                break
            @unknown default:
                break
            }
        }
    }

    static func scheduleRestNotification(endDate: Date) {
        cancelRestNotification()
        let interval = endDate.timeIntervalSinceNow
        guard interval > 1 else { return }

        let content = UNMutableNotificationContent()
        content.title = "Koniec przerwy"
        content.body = "Czas na kolejną serię!"
        content.sound = .default

        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: interval, repeats: false)
        let request = UNNotificationRequest(
            identifier: restTimerIdentifier,
            content: content,
            trigger: trigger
        )
        UNUserNotificationCenter.current().add(request)
    }

    static func cancelRestNotification() {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [restTimerIdentifier])
    }
}
