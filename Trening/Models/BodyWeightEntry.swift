import Foundation
import SwiftData

@Model
final class BodyWeightEntry {
    var id: UUID = UUID()
    var date: Date = Date.now
    var weightKg: Double = 0

    init(date: Date = .now, weightKg: Double) {
        self.id = UUID()
        self.date = date
        self.weightKg = weightKg
    }
}
