import Foundation
import SwiftData

@Model
final class RoutineExercise {
    var id: UUID
    var name: String
    var order: Int
    var defaultRestSeconds: Int
    var routine: Routine?

    init(
        name: String,
        order: Int,
        defaultRestSeconds: Int = 90,
        routine: Routine? = nil
    ) {
        self.id = UUID()
        self.name = name
        self.order = order
        self.defaultRestSeconds = defaultRestSeconds
        self.routine = routine
    }
}
