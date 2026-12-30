import SwiftData
import XCTest
@testable import Trening

@MainActor
final class ExerciseRecordsTests: XCTestCase {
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

    func testEpleyOneRepMax() {
        XCTAssertEqual(ExerciseRecordsCalculator.epleyOneRepMax(weightKg: 100, reps: 1), 100, accuracy: 0.001)
        XCTAssertEqual(ExerciseRecordsCalculator.epleyOneRepMax(weightKg: 100, reps: 10), 100 * (1.0 + 10.0 / 30.0), accuracy: 0.001)
        XCTAssertEqual(ExerciseRecordsCalculator.epleyOneRepMax(weightKg: 0, reps: 10), 0)
        XCTAssertEqual(ExerciseRecordsCalculator.epleyOneRepMax(weightKg: 100, reps: 0), 0)
        XCTAssertEqual(ExerciseRecordsCalculator.epleyOneRepMax(weightKg: .nan, reps: 5), 0)
    }

    func testRecordsExcludeWarmupsAndDetectBreaks() throws {
        let container = try makeInMemoryContainer()
        let context = container.mainContext

        let session = WorkoutSession(routine: nil, routineNameSnapshot: "Push")
        session.startedAt = Date(timeIntervalSince1970: 1_700_000_000)
        session.finishedAt = Date(timeIntervalSince1970: 1_700_003_600)
        let exercise = WorkoutExercise(name: "Wyciskanie sztangi", order: 0, session: session)

        let warmup = WorkoutSet(order: 0, reps: 5, weightKg: 200, isCompleted: true, setType: .warmup, workoutExercise: exercise)
        let set1 = WorkoutSet(order: 1, reps: 5, weightKg: 100, isCompleted: true, setType: .normal, workoutExercise: exercise)
        let set2 = WorkoutSet(order: 2, reps: 8, weightKg: 90, isCompleted: true, setType: .failure, workoutExercise: exercise)
        exercise.sets = [warmup, set1, set2]
        session.exercises = [exercise]
        context.insert(session)

        let records = ExerciseRecordsCalculator.records(for: "wyciskanie sztangi", in: [session])
        XCTAssertEqual(records.maxWeight?.weightKg, 100)
        XCTAssertEqual(records.maxWeight?.reps, 5)
        XCTAssertNotNil(records.bestOneRepMax)
        XCTAssertEqual(
            records.bestOneRepMax?.estimatedKg ?? 0,
            ExerciseRecordsCalculator.epleyOneRepMax(weightKg: 100, reps: 5),
            accuracy: 0.001
        )
        XCTAssertEqual(records.maxRepsByWeight.count, 2)

        // New max weight
        XCTAssertTrue(records.breaksRecord(weightKg: 105, reps: 1))
        // New max reps at same weight
        XCTAssertTrue(records.breaksRecord(weightKg: 90, reps: 9))
        // Matching existing set is not a new record
        XCTAssertFalse(records.breaksRecord(weightKg: 100, reps: 5))
        // Invalid values
        XCTAssertFalse(records.breaksRecord(weightKg: .infinity, reps: 5))
        XCTAssertFalse(records.breaksRecord(weightKg: 0, reps: 5))
    }

    func testFilteredEntriesUsesReferenceDate() {
        let now = Date(timeIntervalSince1970: 1_750_000_000)
        let old = now.addingTimeInterval(-60 * 86_400)
        let recent = now.addingTimeInterval(-10 * 86_400)

        let entries = [
            ExerciseHistoryEntry(id: UUID(), date: recent, routineName: "A", bestWeightKg: 80, bestReps: 5, completedSetsCount: 3, totalVolumeKg: 1200),
            ExerciseHistoryEntry(id: UUID(), date: old, routineName: "B", bestWeightKg: 70, bestReps: 5, completedSetsCount: 3, totalVolumeKg: 1050)
        ]

        let oneMonth = ExerciseRecordsCalculator.filteredEntries(entries, range: .oneMonth, referenceDate: now)
        XCTAssertEqual(oneMonth.count, 1)
        XCTAssertEqual(oneMonth.first?.bestWeightKg, 80)

        let all = ExerciseRecordsCalculator.filteredEntries(entries, range: .all, referenceDate: now)
        XCTAssertEqual(all.count, 2)
        XCTAssertEqual(all.first?.bestWeightKg, 70) // sorted ascending
    }
}
