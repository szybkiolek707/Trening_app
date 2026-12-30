import Foundation
import SwiftData

@Model
final class WorkoutExercise {
    var id: UUID
    var name: String
    var order: Int
    var routineExerciseID: UUID?
    var defaultRestSeconds: Int
    var session: WorkoutSession?

    @Relationship(deleteRule: .cascade, inverse: \WorkoutSet.workoutExercise)
    var sets: [WorkoutSet] = []

    init(
        name: String,
        order: Int,
        routineExerciseID: UUID? = nil,
        defaultRestSeconds: Int = 90,
        session: WorkoutSession? = nil
    ) {
        self.id = UUID()
        self.name = name
        self.order = order
        self.routineExerciseID = routineExerciseID
        self.defaultRestSeconds = defaultRestSeconds
        self.session = session
    }

    var sortedSets: [WorkoutSet] {
        sets.sorted { $0.order < $1.order }
    }
}
