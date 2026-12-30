import Foundation

enum Formatting {
    static let polishLocale = Locale(identifier: "pl_PL")

    static func duration(from seconds: Int) -> String {
        let clamped = max(0, seconds)
        let hours = clamped / 3600
        let minutes = (clamped % 3600) / 60
        let secs = clamped % 60
        if hours > 0 {
            return String(format: "%d:%02d:%02d", hours, minutes, secs)
        }
        return String(format: "%02d:%02d", minutes, secs)
    }

    static func weightText(_ value: Double) -> String {
        if value == 0 {
            return "0"
        }
        if value.truncatingRemainder(dividingBy: 1) == 0 {
            return String(format: "%.0f", value)
        }
        return String(format: "%.2f", value)
            .replacingOccurrences(of: "0$", with: "", options: .regularExpression)
            .replacingOccurrences(of: ".", with: ",")
    }

    static func parseWeight(_ text: String) -> Double? {
        let normalized = text
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: ",", with: ".")
        if normalized.isEmpty {
            return 0
        }
        guard let value = Double(normalized), value >= 0 else {
            return nil
        }
        return value
    }

    static func setSummary(weightKg: Double, reps: Int) -> String {
        "\(weightText(weightKg)) kg × \(reps)"
    }

    static func shortDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = polishLocale
        formatter.dateFormat = "d MMM yyyy"
        return formatter.string(from: date)
    }

    static func dayAndMonth(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = polishLocale
        formatter.dateFormat = "d MMM"
        return formatter.string(from: date)
    }

    static func dateTime(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = polishLocale
        formatter.dateFormat = "d MMM yyyy, HH:mm"
        return formatter.string(from: date)
    }

    static func monthYear(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = polishLocale
        formatter.dateFormat = "LLLL yyyy"
        let text = formatter.string(from: date)
        return text.prefix(1).uppercased() + text.dropFirst()
    }

    static func polishExerciseCount(_ count: Int) -> String {
        switch count {
        case 1:
            return "1 ćwiczenie"
        case 2, 3, 4:
            return "\(count) ćwiczenia"
        default:
            let lastTwo = count % 100
            let last = count % 10
            if (12...14).contains(lastTwo) {
                return "\(count) ćwiczeń"
            }
            if (2...4).contains(last) {
                return "\(count) ćwiczenia"
            }
            return "\(count) ćwiczeń"
        }
    }

    static func polishSetCount(_ count: Int) -> String {
        switch count {
        case 1:
            return "1 seria"
        case 2, 3, 4:
            return "\(count) serie"
        default:
            let lastTwo = count % 100
            let last = count % 10
            if (12...14).contains(lastTwo) {
                return "\(count) serii"
            }
            if (2...4).contains(last) {
                return "\(count) serie"
            }
            return "\(count) serii"
        }
    }
}
