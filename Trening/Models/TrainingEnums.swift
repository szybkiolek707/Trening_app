import Foundation

enum EquipmentType: String, CaseIterable, Identifiable, Codable {
    case barbell
    case dumbbell
    case machine
    case bodyweight
    case other

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .barbell: return "Sztanga"
        case .dumbbell: return "Hantle"
        case .machine: return "Maszyna"
        case .bodyweight: return "Ciężar ciała"
        case .other: return "Inne"
        }
    }

    var shortName: String {
        switch self {
        case .barbell: return "Sztanga"
        case .dumbbell: return "Hantle"
        case .machine: return "Maszyna"
        case .bodyweight: return "BW"
        case .other: return "Inne"
        }
    }

    var iconName: String {
        switch self {
        case .barbell: return "figure.strengthtraining.traditional"
        case .dumbbell: return "dumbbell"
        case .machine: return "gearshape"
        case .bodyweight: return "figure.core.training"
        case .other: return "ellipsis.circle"
        }
    }
}

enum MuscleGroup: String, CaseIterable, Identifiable, Codable {
    case chest
    case back
    case shoulders
    case legs
    case biceps
    case triceps
    case core
    case other

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .chest: return "Klatka"
        case .back: return "Plecy"
        case .shoulders: return "Barki"
        case .legs: return "Nogi"
        case .biceps: return "Biceps"
        case .triceps: return "Triceps"
        case .core: return "Brzuch"
        case .other: return "Inne"
        }
    }
}

enum SetType: String, CaseIterable, Identifiable, Codable {
    case warmup
    case normal
    case failure

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .warmup: return "Rozgrzewka"
        case .normal: return "Normalna"
        case .failure: return "Do upadku"
        }
    }

    var shortLabel: String {
        switch self {
        case .warmup: return "R"
        case .normal: return "N"
        case .failure: return "U"
        }
    }

    var countsTowardStats: Bool {
        self != .warmup
    }
}
