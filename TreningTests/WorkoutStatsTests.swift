import SwiftData
import XCTest
@testable import Trening

@MainActor
final class WorkoutStatsTests: XCTestCase {
    private func makeInMemoryContainer() throws -> ModelContainer {
        let schema = Schema([
            Routine.self,
            RoutineExercise.self,
            WorkoutSession.self,
            WorkoutExercise.self,
            WorkoutSet.self,
            ExerciseDefinition.self,
            BodyWeightEntry.self,
            OtherActivity.self
        ])
        let config = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
        return try ModelContainer(for: schema, configurations: [config])
    }

    func testBestSetExcludesWarmup() throws {
        let container = try makeInMemoryContainer()
        let context = container.mainContext

        let session = WorkoutSession(routine: nil, routineNameSnapshot: "Push")
        context.insert(session)

        let exercise = WorkoutExercise(name: "Wyciskanie", order: 0, session: session)
        context.insert(exercise)

        let warmup = WorkoutSet(order: 0, reps: 10, weightKg: 120, isCompleted: true, setType: .warmup, workoutExercise: exercise)
        let normal1 = WorkoutSet(order: 1, reps: 8, weightKg: 80, isCompleted: true, setType: .normal, workoutExercise: exercise)
        let failure = WorkoutSet(order: 2, reps: 6, weightKg: 90, isCompleted: true, setType: .failure, workoutExercise: exercise)
        context.insert(warmup)
        context.insert(normal1)
        context.insert(failure)
        exercise.sets = [warmup, normal1, failure]

        let best = WorkoutStats.bestSet(in: exercise)
        XCTAssertEqual(best?.weightKg, 90)
        XCTAssertEqual(best?.reps, 6)
    }

    func testHistoryVolumeAndSorting() throws {
        let container = try makeInMemoryContainer()
        let context = container.mainContext

        let day1 = Date(timeIntervalSince1970: 1_700_000_000)
        let day2 = day1.addingTimeInterval(86_400 * 3)

        let s1 = WorkoutSession(routine: nil, routineNameSnapshot: "Push")
        s1.startedAt = day1
        s1.finishedAt = day1.addingTimeInterval(3600)
        let e1 = WorkoutExercise(name: "Przysiad ze sztangą", order: 0, session: s1)
        let s1w = WorkoutSet(order: 0, reps: 10, weightKg: 60, isCompleted: true, setType: .warmup, workoutExercise: e1)
        let s1a = WorkoutSet(order: 1, reps: 5, weightKg: 100, isCompleted: true, setType: .normal, workoutExercise: e1)
        let s1b = WorkoutSet(order: 2, reps: 5, weightKg: 100, isCompleted: true, setType: .normal, workoutExercise: e1)
        e1.sets = [s1w, s1a, s1b]
        s1.exercises = [e1]

        let s2 = WorkoutSession(routine: nil, routineNameSnapshot: "Nogi")
        s2.startedAt = day2
        s2.finishedAt = day2.addingTimeInterval(2400)
        let e2 = WorkoutExercise(name: "  przysiad ze sztangą  ", order: 0, session: s2)
        let s2a = WorkoutSet(order: 0, reps: 5, weightKg: 105, isCompleted: true, setType: .normal, workoutExercise: e2)
        e2.sets = [s2a]
        s2.exercises = [e2]

        // Active (unfinished) session should be ignored
        let active = WorkoutSession(routine: nil, routineNameSnapshot: "Active")
        let eActive = WorkoutExercise(name: "Przysiad ze sztangą", order: 0, session: active)
        let activeSet = WorkoutSet(order: 0, reps: 1, weightKg: 200, isCompleted: true, setType: .normal, workoutExercise: eActive)
        eActive.sets = [activeSet]
        active.exercises = [eActive]

        context.insert(s1)
        context.insert(s2)
        context.insert(active)

        let entries = WorkoutStats.history(for: "Przysiad ze sztangą", in: [s1, s2, active])
        XCTAssertEqual(entries.count, 2)
        XCTAssertEqual(entries[0].bestWeightKg, 105)
        XCTAssertEqual(entries[1].bestWeightKg, 100)
        XCTAssertEqual(entries[1].completedSetsCount, 2)
        // Warmup excluded: 5*100 + 5*100 = 1000
        XCTAssertEqual(entries[1].totalVolumeKg, 1000, accuracy: 0.001)
    }

    func testLastSetSuggestionIgnoresExcludedAndWarmup() throws {
        let container = try makeInMemoryContainer()
        let context = container.mainContext

        let s1 = WorkoutSession(routine: nil, routineNameSnapshot: "Push")
        s1.startedAt = Date(timeIntervalSince1970: 1_700_000_000)
        s1.finishedAt = Date(timeIntervalSince1970: 1_700_003_600)
        let e1 = WorkoutExercise(name: "OHP", order: 0, session: s1)
        let w1 = WorkoutSet(order: 0, reps: 8, weightKg: 50, isCompleted: true, setType: .normal, workoutExercise: e1)
        let w2 = WorkoutSet(order: 1, reps: 10, weightKg: 20, isCompleted: true, setType: .warmup, workoutExercise: e1)
        e1.sets = [w1, w2]
        s1.exercises = [e1]
        context.insert(s1)

        let suggestion = WorkoutStats.lastSetSuggestion(for: "ohp", in: [s1])
        XCTAssertEqual(suggestion?.weightKg, 50)
        XCTAssertEqual(suggestion?.reps, 8)

        let excluded = WorkoutStats.lastSetSuggestion(for: "ohp", in: [s1], excludingSessionID: s1.id)
        XCTAssertNil(excluded)
    }
}
