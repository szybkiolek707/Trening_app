import Foundation
import SwiftData

@Model
final class RoutineExercise {
    var id: UUID
    var name: String
    var order: Int
    var defaultRestSeconds: Int
    var equipmentRaw: String = EquipmentType.other.rawValue
    var muscleGroupRaw: String = MuscleGroup.other.rawValue
    var exerciseDefinitionID: UUID?
    var routine: Routine?

    init(
        name: String,
        order: Int,
        defaultRestSeconds: Int = 90,
        equipment: EquipmentType = .other,
        muscleGroup: MuscleGroup = .other,
        exerciseDefinitionID: UUID? = nil,
        routine: Routine? = nil
    ) {
        self.id = UUID()
        self.name = name
        self.order = order
        self.defaultRestSeconds = defaultRestSeconds
        self.equipmentRaw = equipment.rawValue
        self.muscleGroupRaw = muscleGroup.rawValue
        self.exerciseDefinitionID = exerciseDefinitionID
        self.routine = routine
    }

    var equipment: EquipmentType {
        get { EquipmentType(rawValue: equipmentRaw) ?? .other }
        set { equipmentRaw = newValue.rawValue }
    }

    var muscleGroup: MuscleGroup {
        get { MuscleGroup(rawValue: muscleGroupRaw) ?? .other }
        set { muscleGroupRaw = newValue.rawValue }
    }
}
