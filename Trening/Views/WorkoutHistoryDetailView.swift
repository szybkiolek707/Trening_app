import SwiftData
import SwiftUI

struct WorkoutHistoryDetailView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    let session: WorkoutSession

    @State private var showDeleteConfirmation = false

    private var sortedExercises: [WorkoutExercise] {
        session.sortedExercises
    }

    var body: some View {
        List {
            Section("Podsumowanie") {
                LabeledContent("Rutyna", value: session.routineNameSnapshot)
                LabeledContent("Data", value: Formatting.dateTime(WorkoutStats.sessionDate(session)))
                LabeledContent(
                    "Czas trwania",
                    value: Formatting.duration(from: WorkoutStats.sessionDurationSeconds(session))
                )
                LabeledContent("Ćwiczenia", value: Formatting.polishExerciseCount(sortedExercises.count))
            }

            if sortedExercises.isEmpty {
                Section {
                    Text("Brak zapisanych ćwiczeń w tym treningu.")
                        .foregroundStyle(.secondary)
                }
            } else {
                ForEach(sortedExercises) { exercise in
                    Section {
                        let sets = exercise.sortedSets
                        if sets.isEmpty {
                            Text("Brak serii")
                                .foregroundStyle(.secondary)
                        } else {
                            let displayNumbers = workingSetNumbers(for: sets)
                            ForEach(sets) { workoutSet in
                                HStack {
                                    if workoutSet.setType == .warmup {
                                        Text("Rozgrzewka")
                                            .font(.caption.weight(.semibold))
                                            .padding(.horizontal, 8)
                                            .padding(.vertical, 3)
                                            .background(Color.orange.opacity(0.16), in: Capsule())
                                            .foregroundStyle(.orange)
                                    } else {
                                        Text("Seria \(displayNumbers[workoutSet.id] ?? (workoutSet.order + 1))")
                                            .foregroundStyle(.secondary)

                                        if workoutSet.setType == .failure {
                                            Text(workoutSet.setType.displayName)
                                                .font(.caption2.weight(.semibold))
                                                .padding(.horizontal, 6)
                                                .padding(.vertical, 2)
                                                .background(Color.red.opacity(0.16), in: Capsule())
                                                .foregroundStyle(.red)
                                        }
                                    }

                                    Spacer()

                                    Text(Formatting.setSummary(weightKg: workoutSet.weightKg, reps: workoutSet.reps))
                                        .font(.body.weight(.medium))
                                        .monospacedDigit()

                                    Image(systemName: workoutSet.isCompleted ? "checkmark.circle.fill" : "circle")
                                        .foregroundStyle(workoutSet.isCompleted ? .green : .secondary)
                                        .font(.subheadline)
                                }
                            }
                        }
                    } header: {
                        HStack {
                            Text(exercise.name)
                            if exercise.isDumbbell {
                                Spacer()
                                Text("kg/1 hantlę")
                                    .font(.caption2)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                }
            }
        }
        .navigationTitle(session.routineNameSnapshot)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button(role: .destructive) {
                    showDeleteConfirmation = true
                } label: {
                    Label("Usuń trening", systemImage: "trash")
                }
            }
        }
        .confirmationDialog(
            "Usunąć ten trening?",
            isPresented: $showDeleteConfirmation,
            titleVisibility: .visible
        ) {
            Button("Usuń trening", role: .destructive) {
                modelContext.delete(session)
                try? modelContext.save()
                dismiss()
            }
            Button("Anuluj", role: .cancel) {}
        } message: {
            Text("Trening z dnia \(Formatting.shortDate(WorkoutStats.sessionDate(session))) zostanie trwale usunięty.")
        }
    }

    private func workingSetNumbers(for sets: [WorkoutSet]) -> [UUID: Int] {
        var result: [UUID: Int] = [:]
        var count = 0
        for item in sets where item.setType != .warmup {
            count += 1
            result[item.id] = count
        }
        return result
    }
}
