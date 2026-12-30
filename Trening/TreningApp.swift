import SwiftData
import SwiftUI

@main
struct TreningApp: App {
    private let modelContainer: ModelContainer

    init() {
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
        let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)
        do {
            self.modelContainer = try ModelContainer(for: schema, configurations: [configuration])
        } catch {
            fatalError("Nie udało się utworzyć bazy danych SwiftData: \(error)")
        }

        ExerciseLibrarySeed.seedIfNeeded(in: modelContainer.mainContext)
    }

    var body: some Scene {
        WindowGroup {
            MainTabView()
        }
        .modelContainer(modelContainer)
    }
}
