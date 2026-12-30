import SwiftData
import SwiftUI

struct RoutineDetailView: View {
    @Environment(\.modelContext) private var modelContext

    @Bindable var routine: Routine
    let onStartWorkout: () -> Void

    @State private var isPresentingAddExercise = false
    @State private var exerciseToEdit: RoutineExercise?
    @State private var isPresentingRenameRoutine = false

    private var sortedExercises: [RoutineExercise] {
        routine.sortedExercises
    }

    var body: some View {
        List {
            Section {
                Button {
                    onStartWorkout()
                } label: {
                    HStack {
                        Spacer()
                        Label("Rozpocznij trening", systemImage: "play.fill")
                            .font(.headline)
                        Spacer()
                    }
                    .padding(.vertical, 8)
                }
                .buttonStyle(.borderedProminent)
                .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
                .listRowBackground(Color.clear)
            }

            Section {
                if sortedExercises.isEmpty {
                    Text("Brak ćwiczeń. Dodaj pierwsze ćwiczenie przyciskiem „+” u góry.")
                        .foregroundStyle(.secondary)
                        .padding(.vertical, 8)
                } else {
                    ForEach(sortedExercises) { exercise in
                        Button {
                            exerciseToEdit = exercise
                        } label: {
                            HStack(spacing: 12) {
                                Text("\(exercise.order + 1)")
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundStyle(.secondary)
                                    .frame(width: 24)

                                VStack(alignment: .leading, spacing: 2) {
                                    Text(exercise.name)
                                        .font(.body.weight(.medium))
                                        .foregroundStyle(.primary)
                                    HStack(spacing: 6) {
                                        Text("Przerwa: \(Formatting.duration(from: exercise.defaultRestSeconds))")
                                            .monospacedDigit()
                                        if exercise.equipment != .other {
                                            Text("• \(exercise.equipment.displayName)")
                                        }
                                        if exercise.equipment == .dumbbell {
                                            Text("(kg/szt.)")
                                        }
                                    }
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                                }

                                Spacer()
                            }
                            .padding(.vertical, 2)
                        }
                        .buttonStyle(.plain)
                    }
                    .onDelete(perform: deleteExercises)
                    .onMove(perform: moveExercises)
                }
            } header: {
                Text("Ćwiczenia")
            } footer: {
                if !sortedExercises.isEmpty {
                    Text("Użyj przycisku „Edytuj”, aby zmienić kolejność ćwiczeń.")
                }
            }
        }
        .navigationTitle(routine.name)
        .toolbar {
            ToolbarItemGroup(placement: .topBarTrailing) {
                EditButton()
                Menu {
                    Button {
                        isPresentingAddExercise = true
                    } label: {
                        Label("Dodaj ćwiczenie", systemImage: "plus")
                    }
                    Button {
                        isPresentingRenameRoutine = true
                    } label: {
                        Label("Zmień nazwę rutyny", systemImage: "pencil")
                    }
                } label: {
                    Image(systemName: "plus.circle.fill")
                }
                .accessibilityLabel("Opcje rutyny")
            }
        }
        .safeAreaInset(edge: .bottom) {
            Button {
                isPresentingAddExercise = true
            } label: {
                Label("Dodaj ćwiczenie", systemImage: "plus")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
            }
            .buttonStyle(.bordered)
            .background(.ultraThinMaterial)
            .padding(.horizontal, 16)
            .padding(.bottom, 8)
        }
        .sheet(isPresented: $isPresentingAddExercise) {
            ExercisePickerSheet { definition, restSeconds in
                addExercise(from: definition, defaultRestSeconds: restSeconds)
            }
        }
        .sheet(item: $exerciseToEdit) { exercise in
            ExerciseEditorSheet(
                mode: .edit(
                    initialName: exercise.name,
                    initialRestSeconds: exercise.defaultRestSeconds,
                    initialEquipment: exercise.equipment,
                    initialMuscleGroup: exercise.muscleGroup
                )
            ) { name, restSeconds, equipment, muscleGroup in
                exercise.name = name
                exercise.defaultRestSeconds = restSeconds
                exercise.equipment = equipment
                exercise.muscleGroup = muscleGroup
                routine.updatedAt = .now
                try? modelContext.save()
            }
        }
        .sheet(isPresented: $isPresentingRenameRoutine) {
            RoutineEditorSheet(mode: .edit(initialName: routine.name)) { newName in
                routine.name = newName
                routine.updatedAt = .now
                try? modelContext.save()
            }
        }
    }

    private func addExercise(from definition: ExerciseDefinition, defaultRestSeconds: Int) {
        let nextOrder = (routine.exercises.map(\.order).max() ?? -1) + 1
        let exercise = RoutineExercise(
            name: definition.name,
            order: nextOrder,
            defaultRestSeconds: defaultRestSeconds,
            equipment: definition.equipment,
            muscleGroup: definition.muscleGroup,
            exerciseDefinitionID: definition.id,
            routine: routine
        )
        modelContext.insert(exercise)
        routine.updatedAt = .now
        try? modelContext.save()
    }

    private func deleteExercises(at offsets: IndexSet) {
        let current = sortedExercises
        var deletedIDs = Set<UUID>()
        for index in offsets where current.indices.contains(index) {
            let exercise = current[index]
            deletedIDs.insert(exercise.id)
            modelContext.delete(exercise)
        }
        let remaining = current.filter { !deletedIDs.contains($0.id) }
        for (index, exercise) in remaining.enumerated() {
            exercise.order = index
        }
        routine.updatedAt = .now
        try? modelContext.save()
    }

    private func moveExercises(from source: IndexSet, to destination: Int) {
        var current = sortedExercises
        current.move(fromOffsets: source, toOffset: destination)
        for (index, exercise) in current.enumerated() {
            exercise.order = index
        }
        routine.updatedAt = .now
        try? modelContext.save()
    }
}
