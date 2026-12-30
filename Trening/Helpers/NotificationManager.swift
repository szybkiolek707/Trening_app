import Foundation
import UserNotifications

nonisolated enum NotificationManager {
    private static let restTimerIdentifier = "trening.rest.timer"
    private static let generationLock = NSLock()
    private static var scheduleGeneration: UInt64 = 0

    private static func nextGeneration() -> UInt64 {
        generationLock.lock()
        defer { generationLock.unlock() }
        scheduleGeneration &+= 1
        return scheduleGeneration
    }

    private static func isCurrentGeneration(_ generation: UInt64) -> Bool {
        generationLock.lock()
        defer { generationLock.unlock() }
        return scheduleGeneration == generation
    }

    static func requestAuthorizationAndScheduleRest(endDate: Date) {
        let generation = nextGeneration()
        UNUserNotificationCenter.current().getNotificationSettings { settings in
            guard isCurrentGeneration(generation) else { return }
            switch settings.authorizationStatus {
            case .authorized, .provisional, .ephemeral:
                scheduleRestNotification(endDate: endDate, generation: generation)
            case .notDetermined:
                UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound]) { granted, _ in
                    guard granted, isCurrentGeneration(generation) else { return }
                    scheduleRestNotification(endDate: endDate, generation: generation)
                }
            case .denied:
                break
            @unknown default:
                break
            }
        }
    }

    static func scheduleRestNotification(endDate: Date) {
        let generation = nextGeneration()
        scheduleRestNotification(endDate: endDate, generation: generation)
    }

    private static func scheduleRestNotification(endDate: Date, generation: UInt64) {
        guard isCurrentGeneration(generation) else { return }
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [restTimerIdentifier])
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
        _ = nextGeneration()
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [restTimerIdentifier])
    }
}
