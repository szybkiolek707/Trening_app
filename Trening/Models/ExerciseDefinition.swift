import Foundation
import SwiftData

@Model
final class ExerciseDefinition {
    var id: UUID = UUID()
    var name: String = ""
    var equipmentRaw: String = EquipmentType.barbell.rawValue
    var muscleGroupRaw: String = MuscleGroup.other.rawValue
    var isCustom: Bool = false
    var createdAt: Date = Date.now

    init(
        name: String,
        equipment: EquipmentType = .barbell,
        muscleGroup: MuscleGroup = .other,
        isCustom: Bool = false
    ) {
        self.id = UUID()
        self.name = name
        self.equipmentRaw = equipment.rawValue
        self.muscleGroupRaw = muscleGroup.rawValue
        self.isCustom = isCustom
        self.createdAt = .now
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
