import SwiftData
import SwiftUI

struct ProgressListView: View {
    @Query(
        filter: #Predicate<WorkoutSession> { $0.finishedAt != nil },
        sort: \WorkoutSession.finishedAt,
        order: .reverse
    )
    private var completedSessions: [WorkoutSession]

    @State private var searchText = ""

    private var exerciseNames: [String] {
        let all = WorkoutStats.uniqueExerciseNames(in: completedSessions)
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !query.isEmpty else { return all }
        return all.filter { $0.localizedCaseInsensitiveContains(query) }
    }

    var body: some View {
        NavigationStack {
            List {
                if exerciseNames.isEmpty {
                    ContentUnavailableView {
                        Label(
                            completedSessions.isEmpty ? "Brak danych" : "Brak wyników",
                            systemImage: "arrow.up.right"
                        )
                    } description: {
                        Text(
                            completedSessions.isEmpty
                                ? "Zakończ pierwszy trening, aby śledzić postępy w ćwiczeniach."
                                : "Nie znaleziono ćwiczenia pasującego do wyszukiwania."
                        )
                    }
                    .listRowBackground(Color.clear)
                } else {
                    ForEach(exerciseNames, id: \.self) { name in
                        let last = WorkoutStats.lastResult(for: name, in: completedSessions)
                        NavigationLink {
                            ExerciseProgressView(exerciseName: name)
                        } label: {
                            HStack(spacing: 12) {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(name)
                                        .font(.headline)
                                    if let last {
                                        Text("Ostatnio: \(Formatting.shortDate(last.date))")
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                    }
                                }

                                Spacer()

                                if let last {
                                    Text(Formatting.setSummary(weightKg: last.bestWeightKg, reps: last.bestReps))
                                        .font(.subheadline.weight(.medium))
                                        .foregroundStyle(.secondary)
                                        .monospacedDigit()
                                }
                            }
                            .padding(.vertical, 2)
                        }
                    }
                }
            }
            .navigationTitle("Postępy")
            .searchable(text: $searchText, prompt: "Szukaj ćwiczenia")
        }
    }
}
