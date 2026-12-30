import SwiftData
import SwiftUI

struct WorkoutExerciseCard: View {
    @Environment(\.modelContext) private var modelContext

    let exercise: WorkoutExercise
    var lastResultText: String? = nil
    var lastSetSuggestion: (weightKg: Double, reps: Int)? = nil
    var historicalRecords: ExerciseRecords? = nil
    let onDataChanged: () -> Void
    let onSetCompleted: () -> Void

    private var sortedSets: [WorkoutSet] {
        exercise.sortedSets
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            VStack(alignment: .leading, spacing: 4) {
                HStack(alignment: .firstTextBaseline) {
                    Text(exercise.name)
                        .font(.headline)
                    Spacer()
                    Text("Przerwa \(Formatting.duration(from: exercise.defaultRestSeconds))")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .monospacedDigit()
                }

                if exercise.isDumbbell {
                    Label("Hantle • ciężar na 1 hantlę (kg)", systemImage: "dumbbell")
                        .font(.caption)
                        .foregroundStyle(Color.accentColor)
                }

                if let lastResultText {
                    Text(lastResultText)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .monospacedDigit()
                }
            }

            if !sortedSets.isEmpty {
                HStack(spacing: 8) {
                    Text("#")
                        .frame(width: 44, alignment: .center)
                    Text(exercise.isDumbbell ? "kg / 1 hantlę" : "Ciężar (kg)")
                        .frame(maxWidth: .infinity, alignment: .center)
                    Text("Powt.")
                        .frame(maxWidth: .infinity, alignment: .center)
                    Text("OK")
                        .frame(width: 40, alignment: .center)
                    Spacer()
                        .frame(width: 28)
                }
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)

                ForEach(sortedSets) { workoutSet in
                    WorkoutSetRow(
                        workoutSet: workoutSet,
                        setNumber: displaySetNumber(for: workoutSet),
                        isPersonalRecord: isPersonalRecord(workoutSet),
                        onChanged: onDataChanged,
                        onToggleCompleted: { isNowCompleted in
                            onDataChanged()
                            if isNowCompleted {
                                onSetCompleted()
                            }
                        },
                        onDelete: {
                            deleteSet(workoutSet)
                        }
                    )
                }
            }

            Button {
                addSet()
            } label: {
                Label("Dodaj serię", systemImage: "plus")
                    .font(.subheadline.weight(.semibold))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
            }
            .buttonStyle(.bordered)
            .tint(.accentColor)
        }
        .padding(14)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16))
    }

    private func displaySetNumber(for workoutSet: WorkoutSet) -> Int? {
        guard workoutSet.setType != .warmup else { return nil }
        var count = 0
        for item in sortedSets {
            if item.setType != .warmup {
                count += 1
            }
            if item.id == workoutSet.id {
                return count
            }
        }
        return count
    }

    private func isPersonalRecord(_ workoutSet: WorkoutSet) -> Bool {
        guard workoutSet.isCompleted,
              workoutSet.setType.countsTowardStats,
              let historicalRecords
        else { return false }
        return historicalRecords.breaksRecord(weightKg: workoutSet.weightKg, reps: workoutSet.reps)
    }

    private func addSet() {
        let lastSet = sortedSets.last
        let suggestedWeight = lastSet?.weightKg ?? lastSetSuggestion?.weightKg ?? 0
        let suggestedReps = lastSet?.reps ?? lastSetSuggestion?.reps ?? 10
        let nextOrder = (sortedSets.map(\.order).max() ?? -1) + 1
        let newSet = WorkoutSet(
            order: nextOrder,
            reps: suggestedReps,
            weightKg: suggestedWeight,
            isCompleted: false,
            setType: .normal,
            workoutExercise: exercise
        )
        modelContext.insert(newSet)
        onDataChanged()
    }

    private func deleteSet(_ workoutSet: WorkoutSet) {
        let remaining = sortedSets.filter { $0.id != workoutSet.id }
        modelContext.delete(workoutSet)
        for (index, item) in remaining.enumerated() {
            item.order = index
        }
        onDataChanged()
    }
}
