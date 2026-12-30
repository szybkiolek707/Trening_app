import SwiftData
import SwiftUI

struct RoutinesListView: View {
    @Environment(\.modelContext) private var modelContext

    @Query(sort: \Routine.sortOrder)
    private var routines: [Routine]

    @Query(
        filter: #Predicate<WorkoutSession> { $0.finishedAt == nil },
        sort: \WorkoutSession.startedAt,
        order: .reverse
    )
    private var activeSessions: [WorkoutSession]

    @Query(
        filter: #Predicate<WorkoutSession> { $0.finishedAt != nil },
        sort: \WorkoutSession.finishedAt,
        order: .reverse
    )
    private var completedSessions: [WorkoutSession]

    @State private var isPresentingNewRoutine = false
    @State private var routineToEdit: Routine?
    @State private var activeSessionToOpen: WorkoutSession?
    @State private var pendingRoutineToStart: Routine?
    @State private var showActiveWorkoutAlert = false

    private var currentActiveSession: WorkoutSession? {
        activeSessions.first
    }

    var body: some View {
        NavigationStack {
            List {
                if let session = currentActiveSession {
                    Section {
                        Button {
                            activeSessionToOpen = session
                        } label: {
                            HStack(spacing: 14) {
                                Image(systemName: "figure.strengthtraining.traditional")
                                    .font(.title2)
                                    .foregroundStyle(.white)
                                    .frame(width: 44, height: 44)
                                    .background(Color.accentColor, in: RoundedRectangle(cornerRadius: 12))

                                VStack(alignment: .leading, spacing: 4) {
                                    Text("Trwający trening")
                                        .font(.caption.weight(.semibold))
                                        .foregroundStyle(Color.accentColor)
                                    Text(session.routineNameSnapshot)
                                        .font(.headline)
                                        .foregroundStyle(.primary)
                                    TimelineView(.periodic(from: .now, by: 1)) { context in
                                        let elapsed = Int(context.date.timeIntervalSince(session.startedAt))
                                        Text("Czas: \(Formatting.duration(from: elapsed))")
                                            .font(.subheadline)
                                            .foregroundStyle(.secondary)
                                            .monospacedDigit()
                                    }
                                }

                                Spacer()

                                Text("Wznów")
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundStyle(.white)
                                    .padding(.horizontal, 14)
                                    .padding(.vertical, 8)
                                    .background(Color.accentColor, in: Capsule())
                            }
                            .padding(.vertical, 4)
                        }
                        .buttonStyle(.plain)
                    }
                }

                Section {
                    if routines.isEmpty {
                        ContentUnavailableView {
                            Label("Brak rutyn", systemImage: "dumbbell")
                        } description: {
                            Text("Dodaj swoją pierwszą rutynę, np. Push, Pull albo Nogi.")
                        } actions: {
                            Button("Dodaj rutynę") {
                                isPresentingNewRoutine = true
                            }
                            .buttonStyle(.borderedProminent)
                        }
                        .listRowBackground(Color.clear)
                    } else {
                        ForEach(routines) { routine in
                            NavigationLink {
                                RoutineDetailView(routine: routine) {
                                    requestStartWorkout(for: routine)
                                }
                            } label: {
                                HStack(spacing: 12) {
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(routine.name)
                                            .font(.headline)
                                        Text(Formatting.polishExerciseCount(routine.exercises.count))
                                            .font(.subheadline)
                                            .foregroundStyle(.secondary)
                                    }

                                    Spacer()

                                    Button {
                                        requestStartWorkout(for: routine)
                                    } label: {
                                        Image(systemName: "play.fill")
                                            .font(.subheadline.weight(.semibold))
                                            .frame(width: 36, height: 36)
                                            .background(Color.accentColor.opacity(0.14), in: Circle())
                                            .foregroundStyle(Color.accentColor)
                                    }
                                    .buttonStyle(.borderless)
                                    .accessibilityLabel("Rozpocznij trening \(routine.name)")
                                }
                                .padding(.vertical, 4)
                            }
                            .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                Button(role: .destructive) {
                                    deleteRoutine(routine)
                                } label: {
                                    Label("Usuń", systemImage: "trash")
                                }
                                Button {
                                    routineToEdit = routine
                                } label: {
                                    Label("Edytuj", systemImage: "pencil")
                                }
                                .tint(.orange)
                            }
                        }
                        .onMove(perform: moveRoutines)
                    }
                } header: {
                    if !routines.isEmpty {
                        Text("Rutyny")
                    }
                }
            }
            .navigationTitle("Trening")
            .toolbar {
                if !routines.isEmpty {
                    ToolbarItem(placement: .topBarLeading) {
                        EditButton()
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        isPresentingNewRoutine = true
                    } label: {
                        Label("Nowa rutyna", systemImage: "plus")
                    }
                }
            }
            .sheet(isPresented: $isPresentingNewRoutine) {
                RoutineEditorSheet(mode: .create) { name in
                    createRoutine(name: name)
                }
            }
            .sheet(item: $routineToEdit) { routine in
                RoutineEditorSheet(mode: .edit(initialName: routine.name)) { name in
                    renameRoutine(routine, to: name)
                }
            }
            .fullScreenCover(item: $activeSessionToOpen) { session in
                ActiveWorkoutView(session: session)
            }
            .alert("Masz trwający trening", isPresented: $showActiveWorkoutAlert) {
                Button("Wznów obecny") {
                    activeSessionToOpen = currentActiveSession
                    pendingRoutineToStart = nil
                }
                Button("Zastąp nowym", role: .destructive) {
                    NotificationManager.cancelRestNotification()
                    for active in activeSessions {
                        modelContext.delete(active)
                    }
                    if let routine = pendingRoutineToStart {
                        startWorkout(from: routine)
                    }
                    pendingRoutineToStart = nil
                }
                Button("Anuluj", role: .cancel) {
                    pendingRoutineToStart = nil
                }
            } message: {
                if let current = currentActiveSession {
                    Text("Trwa trening „\(current.routineNameSnapshot)”. Czy chcesz go wznowić, czy odrzucić i zacząć nowy?")
                }
            }
        }
    }

    private func createRoutine(name: String) {
        let nextOrder = (routines.map(\.sortOrder).max() ?? -1) + 1
        let routine = Routine(name: name, sortOrder: nextOrder)
        modelContext.insert(routine)
        try? modelContext.save()
    }

    private func renameRoutine(_ routine: Routine, to name: String) {
        routine.name = name
        routine.updatedAt = .now
        try? modelContext.save()
    }

    private func deleteRoutine(_ routine: Routine) {
        modelContext.delete(routine)
        try? modelContext.save()
    }

    private func moveRoutines(from source: IndexSet, to destination: Int) {
        var updated = routines
        updated.move(fromOffsets: source, toOffset: destination)
        for (index, routine) in updated.enumerated() {
            routine.sortOrder = index
        }
        try? modelContext.save()
    }

    private func requestStartWorkout(for routine: Routine) {
        if currentActiveSession != nil {
            pendingRoutineToStart = routine
            showActiveWorkoutAlert = true
        } else {
            startWorkout(from: routine)
        }
    }

    private func startWorkout(from routine: Routine) {
        let defaultRest = routine.sortedExercises.first?.defaultRestSeconds ?? 90
        let session = WorkoutSession(
            routine: routine,
            routineNameSnapshot: routine.name,
            restDurationSeconds: defaultRest
        )
        modelContext.insert(session)

        for (index, exercise) in routine.sortedExercises.enumerated() {
            let workoutExercise = WorkoutExercise(
                name: exercise.name,
                order: index,
                routineExerciseID: exercise.id,
                defaultRestSeconds: exercise.defaultRestSeconds,
                equipment: exercise.equipment,
                session: session
            )
            modelContext.insert(workoutExercise)

            let suggestion = WorkoutStats.lastSetSuggestion(
                for: exercise.name,
                in: completedSessions
            )
            let firstSet = WorkoutSet(
                order: 0,
                reps: suggestion?.reps ?? 10,
                weightKg: suggestion?.weightKg ?? 0,
                isCompleted: false,
                setType: .normal,
                workoutExercise: workoutExercise
            )
            modelContext.insert(firstSet)
        }

        try? modelContext.save()
        activeSessionToOpen = session
    }
}
