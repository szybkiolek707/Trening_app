import Foundation

struct ExerciseHistoryEntry: Identifiable {
    let id: UUID
    let date: Date
    let routineName: String
    let bestWeightKg: Double
    let bestReps: Int
    let completedSetsCount: Int
    let totalVolumeKg: Double
}

enum WorkoutStats {
    static func normalizeName(_ name: String) -> String {
        name.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
    }

    static func sessionDate(_ session: WorkoutSession) -> Date {
        session.finishedAt ?? session.startedAt
    }

    static func sessionDurationSeconds(_ session: WorkoutSession) -> Int {
        guard let finishedAt = session.finishedAt else {
            return max(0, Int(Date.now.timeIntervalSince(session.startedAt)))
        }
        return max(0, Int(finishedAt.timeIntervalSince(session.startedAt)))
    }

    static func bestSet(in exercise: WorkoutExercise) -> WorkoutSet? {
        let workingSets = exercise.sets.filter { $0.setType.countsTowardStats }
        let completedSets = workingSets.filter { $0.isCompleted }
        let candidates = completedSets.isEmpty
            ? workingSets.filter { $0.reps > 0 || $0.weightKg > 0 }
            : completedSets

        return candidates.max { lhs, rhs in
            if lhs.weightKg != rhs.weightKg {
                return lhs.weightKg < rhs.weightKg
            }
            return lhs.reps < rhs.reps
        }
    }

    static func lastSetSuggestion(
        for exerciseName: String,
        in sessions: [WorkoutSession],
        excludingSessionID: UUID? = nil
    ) -> (weightKg: Double, reps: Int)? {
        let targetKey = normalizeName(exerciseName)
        guard !targetKey.isEmpty else { return nil }

        let sortedSessions = sessions
            .filter { $0.finishedAt != nil && $0.id != excludingSessionID }
            .sorted { sessionDate($0) > sessionDate($1) }

        for session in sortedSessions {
            let matchingExercises = session.exercises.filter { normalizeName($0.name) == targetKey }
            guard let exercise = matchingExercises.first else { continue }
            let workingSets = exercise.sortedSets.filter { $0.setType.countsTowardStats }
            if let lastCompleted = workingSets.last(where: { $0.isCompleted && ($0.weightKg > 0 || $0.reps > 0) }) {
                return (lastCompleted.weightKg, lastCompleted.reps)
            }
            if let lastWorking = workingSets.last(where: { $0.weightKg > 0 || $0.reps > 0 }) {
                return (lastWorking.weightKg, lastWorking.reps)
            }
        }

        return nil
    }

    static func uniqueExerciseNames(in sessions: [WorkoutSession]) -> [String] {
        var namesByKey: [String: String] = [:]
        for session in sessions where session.finishedAt != nil {
            for exercise in session.exercises {
                let trimmed = exercise.name.trimmingCharacters(in: .whitespacesAndNewlines)
                guard !trimmed.isEmpty else { continue }
                let key = normalizeName(trimmed)
                if namesByKey[key] == nil {
                    namesByKey[key] = trimmed
                }
            }
        }
        return namesByKey.values.sorted {
            $0.compare($1, options: [.caseInsensitive, .diacriticInsensitive], locale: Formatting.polishLocale) == .orderedAscending
        }
    }

    static func history(for exerciseName: String, in sessions: [WorkoutSession]) -> [ExerciseHistoryEntry] {
        let targetKey = normalizeName(exerciseName)
        guard !targetKey.isEmpty else { return [] }

        var entries: [ExerciseHistoryEntry] = []
        for session in sessions where session.finishedAt != nil {
            let matchingExercises = session.exercises.filter { normalizeName($0.name) == targetKey }
            guard !matchingExercises.isEmpty else { continue }

            let allBestSets = matchingExercises.compactMap { bestSet(in: $0) }
            guard let topSet = allBestSets.max(by: { lhs, rhs in
                if lhs.weightKg != rhs.weightKg {
                    return lhs.weightKg < rhs.weightKg
                }
                return lhs.reps < rhs.reps
            }) else {
                continue
            }

            let allSets = matchingExercises.flatMap(\.sets).filter { $0.setType.countsTowardStats }
            let completedSets = allSets.filter(\.isCompleted)
            let completedCount = completedSets.count
            let volumeSourceSets = completedSets.isEmpty
                ? allSets.filter { $0.reps > 0 && $0.weightKg > 0 }
                : completedSets
            let totalVolume = volumeSourceSets.reduce(0.0) { partial, workoutSet in
                partial + (workoutSet.weightKg * Double(workoutSet.reps))
            }

            entries.append(
                ExerciseHistoryEntry(
                    id: session.id,
                    date: sessionDate(session),
                    routineName: session.routineNameSnapshot,
                    bestWeightKg: topSet.weightKg,
                    bestReps: topSet.reps,
                    completedSetsCount: completedCount,
                    totalVolumeKg: totalVolume
                )
            )
        }

        return entries.sorted { $0.date > $1.date }
    }

    static func lastResult(
        for exerciseName: String,
        in sessions: [WorkoutSession],
        excludingSessionID: UUID? = nil
    ) -> ExerciseHistoryEntry? {
        let filtered = sessions.filter { $0.id != excludingSessionID }
        return history(for: exerciseName, in: filtered).first
    }
}
