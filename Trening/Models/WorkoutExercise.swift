import Foundation
import SwiftData

@Model
final class WorkoutExercise {
    var id: UUID
    var name: String
    var order: Int
    var routineExerciseID: UUID?
    var defaultRestSeconds: Int
    var equipmentRaw: String = EquipmentType.other.rawValue
    var session: WorkoutSession?

    @Relationship(deleteRule: .cascade, inverse: \WorkoutSet.workoutExercise)
    var sets: [WorkoutSet] = []

    init(
        name: String,
        order: Int,
        routineExerciseID: UUID? = nil,
        defaultRestSeconds: Int = 90,
        equipment: EquipmentType = .other,
        session: WorkoutSession? = nil
    ) {
        self.id = UUID()
        self.name = name
        self.order = order
        self.routineExerciseID = routineExerciseID
        self.defaultRestSeconds = defaultRestSeconds
        self.equipmentRaw = equipment.rawValue
        self.session = session
    }

    var equipment: EquipmentType {
        get { EquipmentType(rawValue: equipmentRaw) ?? .other }
        set { equipmentRaw = newValue.rawValue }
    }

    var isDumbbell: Bool {
        equipment == .dumbbell
    }

    var sortedSets: [WorkoutSet] {
        sets.sorted { $0.order < $1.order }
    }
}
