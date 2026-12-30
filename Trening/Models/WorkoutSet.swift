import Foundation
import SwiftData

@Model
final class WorkoutSet {
    var id: UUID
    var order: Int
    var reps: Int
    var weightKg: Double
    var isCompleted: Bool
    var completedAt: Date?
    var setTypeRaw: String = SetType.normal.rawValue
    var workoutExercise: WorkoutExercise?

    init(
        order: Int,
        reps: Int = 10,
        weightKg: Double = 0,
        isCompleted: Bool = false,
        setType: SetType = .normal,
        workoutExercise: WorkoutExercise? = nil
    ) {
        self.id = UUID()
        self.order = order
        self.reps = reps
        self.weightKg = weightKg
        self.isCompleted = isCompleted
        self.completedAt = isCompleted ? .now : nil
        self.setTypeRaw = setType.rawValue
        self.workoutExercise = workoutExercise
    }

    var setType: SetType {
        get { SetType(rawValue: setTypeRaw) ?? .normal }
        set { setTypeRaw = newValue.rawValue }
    }
}
