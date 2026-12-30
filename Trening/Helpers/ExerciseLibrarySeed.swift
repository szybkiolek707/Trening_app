import Foundation
import SwiftData

enum ExerciseLibrarySeed {
    struct Item {
        let name: String
        let equipment: EquipmentType
        let muscleGroup: MuscleGroup
    }

    static let defaultExercises: [Item] = [
        // Klatka
        Item(name: "Wyciskanie sztangi na ławce płaskiej", equipment: .barbell, muscleGroup: .chest),
        Item(name: "Wyciskanie sztangi na ławce skośnej", equipment: .barbell, muscleGroup: .chest),
        Item(name: "Wyciskanie hantli na ławce płaskiej", equipment: .dumbbell, muscleGroup: .chest),
        Item(name: "Wyciskanie hantli na ławce skośnej", equipment: .dumbbell, muscleGroup: .chest),
        Item(name: "Wyciskanie hantli na ławce skośnej w dół", equipment: .dumbbell, muscleGroup: .chest),
        Item(name: "Wyciskanie hantli chwytem neutralnym", equipment: .dumbbell, muscleGroup: .chest),
        Item(name: "Rozpiętki z hantlami", equipment: .dumbbell, muscleGroup: .chest),
        Item(name: "Rozpiętki z hantlami na ławce skośnej", equipment: .dumbbell, muscleGroup: .chest),
        Item(name: "Przenoszenie hantla za głowę (Pullover)", equipment: .dumbbell, muscleGroup: .chest),
        Item(name: "Rozpiętki na maszynie (Butterfly)", equipment: .machine, muscleGroup: .chest),
        Item(name: "Wyciskanie na maszynie (Chest Press)", equipment: .machine, muscleGroup: .chest),
        Item(name: "Pompki", equipment: .bodyweight, muscleGroup: .chest),
        Item(name: "Pompki na poręczach (Dipy)", equipment: .bodyweight, muscleGroup: .chest),

        // Plecy
        Item(name: "Martwy ciąg klasyczny", equipment: .barbell, muscleGroup: .back),
        Item(name: "Martwy ciąg z hantlami", equipment: .dumbbell, muscleGroup: .back),
        Item(name: "Wiosłowanie sztangą w opadzie", equipment: .barbell, muscleGroup: .back),
        Item(name: "Wiosłowanie hantlem jednorącz", equipment: .dumbbell, muscleGroup: .back),
        Item(name: "Wiosłowanie hantlami na ławce skośnej", equipment: .dumbbell, muscleGroup: .back),
        Item(name: "Wiosłowanie hantlami w opadzie tułowia", equipment: .dumbbell, muscleGroup: .back),
        Item(name: "Wiosłowanie hantlami z rotacją", equipment: .dumbbell, muscleGroup: .back),
        Item(name: "Wiosłowanie Renegade z hantlami", equipment: .dumbbell, muscleGroup: .back),
        Item(name: "Ściąganie drążka wyciągu górnego", equipment: .machine, muscleGroup: .back),
        Item(name: "Przyciąganie linki wyciągu dolnego", equipment: .machine, muscleGroup: .back),
        Item(name: "Podciąganie na drążku", equipment: .bodyweight, muscleGroup: .back),
        Item(name: "Szrugsy z hantlami", equipment: .dumbbell, muscleGroup: .back),

        // Barki
        Item(name: "Wyciskanie żołnierskie (OHP)", equipment: .barbell, muscleGroup: .shoulders),
        Item(name: "Wyciskanie hantli nad głowę", equipment: .dumbbell, muscleGroup: .shoulders),
        Item(name: "Wyciskanie Arnolda (Arnold Press)", equipment: .dumbbell, muscleGroup: .shoulders),
        Item(name: "Wznosy hantli bokiem", equipment: .dumbbell, muscleGroup: .shoulders),
        Item(name: "Wznosy hantli bokiem jednorącz w pochyleniu", equipment: .dumbbell, muscleGroup: .shoulders),
        Item(name: "Wznosy hantli bokiem w opadzie tułowia", equipment: .dumbbell, muscleGroup: .shoulders),
        Item(name: "Wznosy hantli przodem", equipment: .dumbbell, muscleGroup: .shoulders),
        Item(name: "Odwrotne rozpiętki z hantlami", equipment: .dumbbell, muscleGroup: .shoulders),
        Item(name: "Podciąganie hantli wzdłuż tułowia", equipment: .dumbbell, muscleGroup: .shoulders),
        Item(name: "Face pull", equipment: .machine, muscleGroup: .shoulders),
        Item(name: "Wyciskanie na maszynie na barki", equipment: .machine, muscleGroup: .shoulders),

        // Nogi
        Item(name: "Przysiad ze sztangą", equipment: .barbell, muscleGroup: .legs),
        Item(name: "Przysiad przedni ze sztangą", equipment: .barbell, muscleGroup: .legs),
        Item(name: "Przysiad goblet z hantlem", equipment: .dumbbell, muscleGroup: .legs),
        Item(name: "Martwy ciąg rumuński (RDL)", equipment: .barbell, muscleGroup: .legs),
        Item(name: "Martwy ciąg rumuński z hantlami", equipment: .dumbbell, muscleGroup: .legs),
        Item(name: "Przysiad bułgarski z hantlami", equipment: .dumbbell, muscleGroup: .legs),
        Item(name: "Wykroki z hantlami", equipment: .dumbbell, muscleGroup: .legs),
        Item(name: "Wykroki chodzone z hantlami", equipment: .dumbbell, muscleGroup: .legs),
        Item(name: "Zakroki z hantlami", equipment: .dumbbell, muscleGroup: .legs),
        Item(name: "Wspięcia na palce z hantlami", equipment: .dumbbell, muscleGroup: .legs),
        Item(name: "Hip thrust ze sztangą", equipment: .barbell, muscleGroup: .legs),
        Item(name: "Wypychanie nóg na suwnicy", equipment: .machine, muscleGroup: .legs),
        Item(name: "Wyprosty nóg na maszynie", equipment: .machine, muscleGroup: .legs),
        Item(name: "Uginanie nóg na maszynie", equipment: .machine, muscleGroup: .legs),
        Item(name: "Wspięcia na palce na maszynie", equipment: .machine, muscleGroup: .legs),

        // Pośladki
        Item(name: "Hip thrust z hantlą", equipment: .dumbbell, muscleGroup: .legs),
        Item(name: "Mostek pośladkowy z hantlą", equipment: .dumbbell, muscleGroup: .legs),
        Item(name: "Wejścia na skrzynię z hantlami (Step-up)", equipment: .dumbbell, muscleGroup: .legs),
        Item(name: "Martwy ciąg rumuński jednonóż z hantlą", equipment: .dumbbell, muscleGroup: .legs),

        // Biceps
        Item(name: "Uginanie ramion ze sztangą", equipment: .barbell, muscleGroup: .biceps),
        Item(name: "Uginanie ramion z hantlami", equipment: .dumbbell, muscleGroup: .biceps),
        Item(name: "Uginanie ramion z hantlami z supinacją", equipment: .dumbbell, muscleGroup: .biceps),
        Item(name: "Uginanie ramion z hantlami na ławce skośnej", equipment: .dumbbell, muscleGroup: .biceps),
        Item(name: "Uginanie młotkowe z hantlami", equipment: .dumbbell, muscleGroup: .biceps),
        Item(name: "Uginanie koncentryczne z hantlą", equipment: .dumbbell, muscleGroup: .biceps),
        Item(name: "Uginanie Zottmana z hantlami", equipment: .dumbbell, muscleGroup: .biceps),
        Item(name: "Uginanie ramion na modlitewniku", equipment: .machine, muscleGroup: .biceps),

        // Triceps
        Item(name: "Wyciskanie francuskie ze sztangą", equipment: .barbell, muscleGroup: .triceps),
        Item(name: "Wyciskanie francuskie z hantlami", equipment: .dumbbell, muscleGroup: .triceps),
        Item(name: "Wyprosty ramion z hantlem za głową", equipment: .dumbbell, muscleGroup: .triceps),
        Item(name: "Wyprosty ramienia z hantlą jednorącz za głową", equipment: .dumbbell, muscleGroup: .triceps),
        Item(name: "Wyprosty przedramienia z hantlą w opadzie (Kickback)", equipment: .dumbbell, muscleGroup: .triceps),
        Item(name: "Wyciskanie hantli wąskim chwytem", equipment: .dumbbell, muscleGroup: .triceps),
        Item(name: "Tate press z hantlami", equipment: .dumbbell, muscleGroup: .triceps),
        Item(name: "Prostowanie ramion na wyciągu górnym", equipment: .machine, muscleGroup: .triceps),

        // Brzuch
        Item(name: "Deska (Plank)", equipment: .bodyweight, muscleGroup: .core),
        Item(name: "Brzuszki na wyciągu (Allahy)", equipment: .machine, muscleGroup: .core),
        Item(name: "Unoszenie nóg w zwisie", equipment: .bodyweight, muscleGroup: .core),
        Item(name: "Russian twist z hantlem", equipment: .dumbbell, muscleGroup: .core),
        Item(name: "Spacer farmera z hantlami", equipment: .dumbbell, muscleGroup: .core),
        Item(name: "Skłony boczne z hantlem", equipment: .dumbbell, muscleGroup: .core),
        Item(name: "Brzuszki z hantlem na klatce", equipment: .dumbbell, muscleGroup: .core),
        Item(name: "Woodchopper z hantlem", equipment: .dumbbell, muscleGroup: .core)
    ]

    static func seedIfNeeded(in context: ModelContext) {
        let descriptor = FetchDescriptor<ExerciseDefinition>()
        let existing = (try? context.fetch(descriptor)) ?? []
        var existingNames = Set(
            existing.map { $0.name.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() }
        )

        var insertedAny = false
        for item in defaultExercises {
            let normalizedName = item.name.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
            guard !existingNames.contains(normalizedName) else { continue }

            let definition = ExerciseDefinition(
                name: item.name,
                equipment: item.equipment,
                muscleGroup: item.muscleGroup,
                isCustom: false
            )
            context.insert(definition)
            existingNames.insert(normalizedName)
            insertedAny = true
        }

        if insertedAny {
            try? context.save()
        }
    }
}
