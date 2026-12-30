import Foundation

enum ChartRange: String, CaseIterable, Identifiable {
    case oneMonth = "1 mies."
    case threeMonths = "3 mies."
    case all = "Wszystko"

    var id: String { rawValue }

    func cutoffDate(from referenceDate: Date = .now) -> Date? {
        let calendar = Calendar.current
        switch self {
        case .oneMonth:
            return calendar.date(byAdding: .month, value: -1, to: referenceDate)
        case .threeMonths:
            return calendar.date(byAdding: .month, value: -3, to: referenceDate)
        case .all:
            return nil
        }
    }
}

struct WeightRecord: Identifiable {
    var id: String { "\(weightKg)-\(reps)-\(date.timeIntervalSince1970)" }
    let weightKg: Double
    let reps: Int
    let date: Date
}

struct EstimatedOneRepMaxRecord {
    let estimatedKg: Double
    let weightKg: Double
    let reps: Int
    let date: Date
}

struct RepsAtWeightRecord: Identifiable {
    var id: Double { weightKg }
    let weightKg: Double
    let reps: Int
    let date: Date
}

struct ExerciseRecords {
    let maxWeight: WeightRecord?
    let bestOneRepMax: EstimatedOneRepMaxRecord?
    let maxRepsByWeight: [RepsAtWeightRecord]

    var isEmpty: Bool {
        maxWeight == nil && bestOneRepMax == nil && maxRepsByWeight.isEmpty
    }

    func breaksRecord(weightKg: Double, reps: Int) -> Bool {
        guard weightKg.isFinite, weightKg > 0, reps > 0 else { return false }

        if let maxWeight, weightKg > maxWeight.weightKg + 0.001 {
            return true
        }

        let estimated = ExerciseRecordsCalculator.epleyOneRepMax(weightKg: weightKg, reps: reps)
        if let bestOneRepMax, estimated > bestOneRepMax.estimatedKg + 0.001 {
            return true
        }

        if let existing = maxRepsByWeight.first(where: { abs($0.weightKg - weightKg) < 0.001 }),
           reps > existing.reps {
            return true
        }

        return false
    }
}

enum ExerciseRecordsCalculator {
    /// Szacowany 1RM według wzoru Epleya: w * (1 + r / 30). Dla 1 powtórzenia zwraca dokładnie ciężar w.
    static func epleyOneRepMax(weightKg: Double, reps: Int) -> Double {
        guard weightKg.isFinite, weightKg > 0, reps > 0 else { return 0 }
        if reps == 1 {
            return weightKg
        }
        return weightKg * (1.0 + Double(reps) / 30.0)
    }

    static func filteredEntries(
        _ entries: [ExerciseHistoryEntry],
        range: ChartRange,
        referenceDate: Date = .now
    ) -> [ExerciseHistoryEntry] {
        let ascending = entries.sorted { $0.date < $1.date }
        guard let cutoff = range.cutoffDate(from: referenceDate) else {
            return ascending
        }
        return ascending.filter { $0.date >= cutoff }
    }

    static func records(
        for exerciseName: String,
        in sessions: [WorkoutSession],
        excludingSessionID: UUID? = nil
    ) -> ExerciseRecords {
        let targetKey = WorkoutStats.normalizeName(exerciseName)
        guard !targetKey.isEmpty else {
            return ExerciseRecords(maxWeight: nil, bestOneRepMax: nil, maxRepsByWeight: [])
        }

        var maxWeightRecord: WeightRecord?
        var best1RMRecord: EstimatedOneRepMaxRecord?
        var bestRepsMap: [Double: RepsAtWeightRecord] = [:]

        for session in sessions where session.finishedAt != nil && session.id != excludingSessionID {
            let date = WorkoutStats.sessionDate(session)
            let matchingExercises = session.exercises.filter {
                WorkoutStats.normalizeName($0.name) == targetKey
            }

            for exercise in matchingExercises {
                let workingSets = exercise.sets.filter { $0.setType.countsTowardStats }
                let completedSets = workingSets.filter { $0.isCompleted && $0.weightKg > 0 && $0.reps > 0 }
                let candidateSets = completedSets.isEmpty
                    ? workingSets.filter { $0.weightKg > 0 && $0.reps > 0 }
                    : completedSets

                for workoutSet in candidateSets {
                    let weight = workoutSet.weightKg
                    let reps = workoutSet.reps
                    let normalizedWeightKey = (weight * 100).rounded() / 100

                    if let currentMax = maxWeightRecord {
                        if weight > currentMax.weightKg + 0.001 ||
                            (abs(weight - currentMax.weightKg) < 0.001 && reps > currentMax.reps) {
                            maxWeightRecord = WeightRecord(weightKg: weight, reps: reps, date: date)
                        }
                    } else {
                        maxWeightRecord = WeightRecord(weightKg: weight, reps: reps, date: date)
                    }

                    let e1RM = epleyOneRepMax(weightKg: weight, reps: reps)
                    if let currentBest1RM = best1RMRecord {
                        if e1RM > currentBest1RM.estimatedKg + 0.001 {
                            best1RMRecord = EstimatedOneRepMaxRecord(
                                estimatedKg: e1RM,
                                weightKg: weight,
                                reps: reps,
                                date: date
                            )
                        }
                    } else {
                        best1RMRecord = EstimatedOneRepMaxRecord(
                            estimatedKg: e1RM,
                            weightKg: weight,
                            reps: reps,
                            date: date
                        )
                    }

                    if let currentRepsRecord = bestRepsMap[normalizedWeightKey] {
                        if reps > currentRepsRecord.reps {
                            bestRepsMap[normalizedWeightKey] = RepsAtWeightRecord(
                                weightKg: normalizedWeightKey,
                                reps: reps,
                                date: date
                            )
                        }
                    } else {
                        bestRepsMap[normalizedWeightKey] = RepsAtWeightRecord(
                            weightKg: normalizedWeightKey,
                            reps: reps,
                            date: date
                        )
                    }
                }
            }
        }

        let sortedRepsRecords = bestRepsMap.values.sorted { $0.weightKg > $1.weightKg }

        return ExerciseRecords(
            maxWeight: maxWeightRecord,
            bestOneRepMax: best1RMRecord,
            maxRepsByWeight: sortedRepsRecords
        )
    }
}
