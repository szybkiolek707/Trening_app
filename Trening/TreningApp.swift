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
            WorkoutSet.self
        ])
        let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)
        do {
            self.modelContainer = try ModelContainer(for: schema, configurations: [configuration])
        } catch {
            fatalError("Nie udało się utworzyć bazy danych SwiftData: \(error)")
        }
    }

    var body: some Scene {
        WindowGroup {
            RoutinesListView()
        }
        .modelContainer(modelContainer)
    }
}
