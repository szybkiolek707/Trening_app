import Foundation

struct PlateCount: Identifiable, Equatable {
    var id: Double { weightKg }
    let weightKg: Double
    let countPerSide: Int
}

struct PlateCalculationResult: Equatable {
    let targetWeightKg: Double
    let barbellWeightKg: Double
    let platesPerSide: [PlateCount]
    let achievedWeightKg: Double
    let remainderPerSideKg: Double

    var isBelowBarbellWeight: Bool {
        targetWeightKg < barbellWeightKg - 0.001
    }

    var isExact: Bool {
        !isBelowBarbellWeight && abs(remainderPerSideKg) < 0.001
    }

    var weightPerSideKg: Double {
        max(0, (targetWeightKg - barbellWeightKg) / 2.0)
    }
}

enum PlateCalculator {
    static let defaultBarbellWeightKg: Double = 20
    static let defaultAvailablePlatesKg: [Double] = [25, 20, 15, 10, 5, 2.5, 1.25]

    static func calculate(
        targetWeightKg: Double,
        barbellWeightKg: Double,
        enabledPlatesKg: [Double]
    ) -> PlateCalculationResult {
        let safeBarbell = (barbellWeightKg.isFinite && barbellWeightKg >= 0)
            ? min(barbellWeightKg, Formatting.maxWeightKg)
            : 0
        let safeTarget = (targetWeightKg.isFinite && targetWeightKg >= 0)
            ? min(targetWeightKg, Formatting.maxWeightKg)
            : 0

        guard safeTarget >= safeBarbell - 0.001 else {
            return PlateCalculationResult(
                targetWeightKg: safeTarget,
                barbellWeightKg: safeBarbell,
                platesPerSide: [],
                achievedWeightKg: safeBarbell,
                remainderPerSideKg: 0
            )
        }

        // Deduplikacja po wadze w gramach i sortowanie malejąco.
        var platesByGrams: [Int: Double] = [:]
        for plate in enabledPlatesKg where plate.isFinite && plate > 0 && plate <= Formatting.maxWeightKg {
            let grams = Int((plate * 1000).rounded())
            if grams > 0 && platesByGrams[grams] == nil {
                platesByGrams[grams] = Double(grams) / 1000.0
            }
        }
        let sortedPlateGrams = platesByGrams.keys.sorted(by: >)

        // Obliczenia w gramach (całkowite) eliminują błędy zmiennoprzecinkowe.
        var remainingGrams = Int(((safeTarget - safeBarbell) / 2.0 * 1000).rounded())
        var result: [PlateCount] = []

        for plateGrams in sortedPlateGrams {
            let count = remainingGrams / plateGrams
            if count > 0, let plateWeight = platesByGrams[plateGrams] {
                result.append(PlateCount(weightKg: plateWeight, countPerSide: count))
                remainingGrams -= count * plateGrams
            }
        }

        let remainderPerSideKg = Double(remainingGrams) / 1000.0
        let achievedPerSideKg = result.reduce(0.0) { $0 + ($1.weightKg * Double($1.countPerSide)) }
        let achievedTotalKg = safeBarbell + (achievedPerSideKg * 2.0)

        return PlateCalculationResult(
            targetWeightKg: safeTarget,
            barbellWeightKg: safeBarbell,
            platesPerSide: result,
            achievedWeightKg: achievedTotalKg,
            remainderPerSideKg: remainderPerSideKg
        )
    }
}

enum PlateCalculatorSettingsStore {
    private static let barbellKey = "plate_calculator_barbell_weight_kg"
    private static let enabledPlatesKey = "plate_calculator_enabled_plates_kg"
    private static let lastTargetWeightKey = "plate_calculator_last_target_kg"

    static func loadBarbellWeight(from defaults: UserDefaults = .standard) -> Double {
        guard defaults.object(forKey: barbellKey) != nil else {
            return PlateCalculator.defaultBarbellWeightKg
        }
        let value = defaults.double(forKey: barbellKey)
        return value >= 0 ? value : PlateCalculator.defaultBarbellWeightKg
    }

    static func saveBarbellWeight(_ weight: Double, to defaults: UserDefaults = .standard) {
        defaults.set(max(0, weight), forKey: barbellKey)
    }

    static func loadEnabledPlates(from defaults: UserDefaults = .standard) -> Set<Double> {
        guard let saved = defaults.array(forKey: enabledPlatesKey) as? [Double] else {
            return Set(PlateCalculator.defaultAvailablePlatesKg)
        }
        return Set(saved)
    }

    static func saveEnabledPlates(_ plates: Set<Double>, to defaults: UserDefaults = .standard) {
        defaults.set(Array(plates).sorted(by: >), forKey: enabledPlatesKey)
    }

    static func loadLastTargetWeight(from defaults: UserDefaults = .standard) -> Double {
        guard defaults.object(forKey: lastTargetWeightKey) != nil else {
            return 60
        }
        let value = defaults.double(forKey: lastTargetWeightKey)
        return value >= 0 ? value : 60
    }

    static func saveLastTargetWeight(_ weight: Double, to defaults: UserDefaults = .standard) {
        defaults.set(max(0, weight), forKey: lastTargetWeightKey)
    }
}
