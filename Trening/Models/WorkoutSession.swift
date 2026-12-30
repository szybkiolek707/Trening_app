import Foundation
import SwiftData

@Model
final class WorkoutSession {
    var id: UUID
    var routine: Routine?
    var routineNameSnapshot: String
    var startedAt: Date
    var finishedAt: Date?
    var lastSavedAt: Date
    var restEndDate: Date?
    var restDurationSeconds: Int

    @Relationship(deleteRule: .cascade, inverse: \WorkoutExercise.session)
    var exercises: [WorkoutExercise] = []

    init(
        routine: Routine?,
        routineNameSnapshot: String,
        restDurationSeconds: Int = 90
    ) {
        self.id = UUID()
        self.routine = routine
        self.routineNameSnapshot = routineNameSnapshot
        self.startedAt = .now
        self.finishedAt = nil
        self.lastSavedAt = .now
        self.restEndDate = nil
        self.restDurationSeconds = restDurationSeconds
    }

    var isActive: Bool {
        finishedAt == nil
    }

    var sortedExercises: [WorkoutExercise] {
        exercises.sorted { $0.order < $1.order }
    }

    func markUpdated() {
        lastSavedAt = .now
    }
}
