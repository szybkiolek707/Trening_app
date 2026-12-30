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
        guard targetWeightKg >= barbellWeightKg - 0.001 else {
            return PlateCalculationResult(
                targetWeightKg: targetWeightKg,
                barbellWeightKg: barbellWeightKg,
                platesPerSide: [],
                achievedWeightKg: barbellWeightKg,
                remainderPerSideKg: 0
            )
        }

        let sortedPlates = enabledPlatesKg
            .filter { $0 > 0 }
            .sorted(by: >)

        // Obliczenia w gramach (całkowite) eliminują błędy zmiennoprzecinkowe.
        var remainingGrams = Int(((targetWeightKg - barbellWeightKg) / 2.0 * 1000).rounded())
        var result: [PlateCount] = []

        for plate in sortedPlates {
            let plateGrams = Int((plate * 1000).rounded())
            guard plateGrams > 0 else { continue }
            let count = remainingGrams / plateGrams
            if count > 0 {
                result.append(PlateCount(weightKg: plate, countPerSide: count))
                remainingGrams -= count * plateGrams
            }
        }

        let remainderPerSideKg = Double(remainingGrams) / 1000.0
        let achievedPerSideKg = result.reduce(0.0) { $0 + ($1.weightKg * Double($1.countPerSide)) }
        let achievedTotalKg = barbellWeightKg + (achievedPerSideKg * 2.0)

        return PlateCalculationResult(
            targetWeightKg: targetWeightKg,
            barbellWeightKg: barbellWeightKg,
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
