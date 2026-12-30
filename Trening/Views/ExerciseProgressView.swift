import SwiftData
import SwiftUI

struct ExerciseProgressView: View {
    let exerciseName: String

    @Query(
        filter: #Predicate<WorkoutSession> { $0.finishedAt != nil },
        sort: \WorkoutSession.finishedAt,
        order: .reverse
    )
    private var completedSessions: [WorkoutSession]

    @State private var selectedRange: ChartRange = .threeMonths

    private var entries: [ExerciseHistoryEntry] {
        WorkoutStats.history(for: exerciseName, in: completedSessions)
    }

    private var records: ExerciseRecords {
        ExerciseRecordsCalculator.records(for: exerciseName, in: completedSessions)
    }

    var body: some View {
        List {
            if entries.isEmpty {
                ContentUnavailableView {
                    Label("Brak wyników", systemImage: "figure.strengthtraining.traditional")
                } description: {
                    Text("Nie zapisano jeszcze żadnych serii dla tego ćwiczenia.")
                }
                .listRowBackground(Color.clear)
            } else {
                ExerciseChartsSection(entries: entries, selectedRange: $selectedRange)

                ExerciseRecordsSection(records: records)

                Section("Poprzednie wyniki (najlepsza seria)") {
                    ForEach(entries) { entry in
                        HStack(alignment: .center) {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(Formatting.shortDate(entry.date))
                                    .font(.headline)
                                HStack(spacing: 8) {
                                    Text(entry.routineName)
                                    if entry.completedSetsCount > 0 {
                                        Text("• \(Formatting.polishSetCount(entry.completedSetsCount))")
                                    }
                                }
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            }

                            Spacer()

                            VStack(alignment: .trailing, spacing: 2) {
                                Text(Formatting.setSummary(weightKg: entry.bestWeightKg, reps: entry.bestReps))
                                    .font(.body.weight(.semibold))
                                    .monospacedDigit()
                                Text("Najlepsza seria")
                                    .font(.caption2)
                                    .foregroundStyle(.secondary)
                            }
                        }
                        .padding(.vertical, 2)
                    }
                }
            }
        }
        .navigationTitle(exerciseName)
        .navigationBarTitleDisplayMode(.inline)
    }
}
