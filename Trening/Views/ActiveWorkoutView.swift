import SwiftData
import SwiftUI

struct ActiveWorkoutView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Environment(\.scenePhase) private var scenePhase

    @Bindable var session: WorkoutSession

    @Query(
        filter: #Predicate<WorkoutSession> { $0.finishedAt != nil },
        sort: \WorkoutSession.finishedAt,
        order: .reverse
    )
    private var completedSessions: [WorkoutSession]

    @State private var showFinishConfirmation = false
    @State private var showDiscardConfirmation = false
    @State private var showPlateCalculator = false

    private var sortedExercises: [WorkoutExercise] {
        session.sortedExercises
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVStack(spacing: 14) {
                    headerCard

                    if sortedExercises.isEmpty {
                        ContentUnavailableView {
                            Label("Brak ćwiczeń", systemImage: "figure.strengthtraining.traditional")
                        } description: {
                            Text("Ta rutyna nie ma jeszcze żadnych ćwiczeń. Dodaj je w widoku rutyny.")
                        }
                        .padding(.top, 24)
                    } else {
                        ForEach(sortedExercises) { exercise in
                            WorkoutExerciseCard(
                                exercise: exercise,
                                lastResultText: lastResultText(for: exercise.name),
                                historicalRecords: historicalRecords(for: exercise.name),
                                onDataChanged: saveSession,
                                onSetCompleted: {
                                    startRestTimer(seconds: exercise.defaultRestSeconds)
                                }
                            )
                        }
                    }

                    Button(role: .destructive) {
                        showDiscardConfirmation = true
                    } label: {
                        Text("Anuluj trening")
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 10)
                    }
                    .buttonStyle(.bordered)
                    .padding(.top, 8)
                }
                .padding(.horizontal, 16)
                .padding(.top, 12)
                .padding(.bottom, 120)
            }
            .scrollDismissesKeyboard(.interactively)
            .background(Color(.systemGroupedBackground))
            .navigationTitle(session.routineNameSnapshot)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Zamknij") {
                        saveSession()
                        dismiss()
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    HStack(spacing: 12) {
                        Button {
                            showPlateCalculator = true
                        } label: {
                            Image(systemName: "scalemass")
                        }
                        .accessibilityLabel("Kalkulator talerzy")

                        Button("Zakończ") {
                            showFinishConfirmation = true
                        }
                        .fontWeight(.semibold)
                    }
                }
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("Gotowe") {
                        dismissKeyboard()
                    }
                }
            }
            .safeAreaInset(edge: .bottom) {
                RestTimerBar(
                    restEndDate: session.restEndDate,
                    defaultDurationSeconds: session.restDurationSeconds,
                    onStart: { seconds in
                        startRestTimer(seconds: seconds)
                    },
                    onAdjust: { delta in
                        adjustRestTimer(by: delta)
                    },
                    onStop: {
                        stopRestTimer()
                    }
                )
            }
            .onChange(of: scenePhase) { _, newPhase in
                if newPhase == .inactive || newPhase == .background {
                    saveSession()
                }
            }
            .confirmationDialog(
                "Zakończyć trening?",
                isPresented: $showFinishConfirmation,
                titleVisibility: .visible
            ) {
                Button("Zakończ i zapisz") {
                    finishWorkout()
                }
                Button("Wróć do treningu", role: .cancel) {}
            } message: {
                Text("Trening zostanie zapisany lokalnie na urządzeniu.")
            }
            .confirmationDialog(
                "Anulować trening?",
                isPresented: $showDiscardConfirmation,
                titleVisibility: .visible
            ) {
                Button("Odrzuć trening", role: .destructive) {
                    discardWorkout()
                }
                Button("Wróć do treningu", role: .cancel) {}
            } message: {
                Text("Wszystkie niezakończone serie z tej sesji zostaną usunięte.")
            }
            .sheet(isPresented: $showPlateCalculator) {
                PlateCalculatorView(isPresentedAsSheet: true)
            }
        }
    }

    private var headerCard: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("Czas treningu")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                TimelineView(.periodic(from: .now, by: 1)) { context in
                    let elapsed = Int(context.date.timeIntervalSince(session.startedAt))
                    Text(Formatting.duration(from: elapsed))
                        .font(.title2.weight(.semibold))
                        .monospacedDigit()
                }
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 4) {
                Text("Autozapis")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Label("Aktywny", systemImage: "checkmark.circle.fill")
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(.green)
            }
        }
        .padding(14)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16))
    }

    private func historicalRecords(for exerciseName: String) -> ExerciseRecords {
        ExerciseRecordsCalculator.records(
            for: exerciseName,
            in: completedSessions,
            excludingSessionID: session.id
        )
    }

    private func lastResultText(for exerciseName: String) -> String? {
        guard let entry = WorkoutStats.lastResult(
            for: exerciseName,
            in: completedSessions,
            excludingSessionID: session.id
        ) else {
            return nil
        }
        let summary = Formatting.setSummary(weightKg: entry.bestWeightKg, reps: entry.bestReps)
        return "Ostatnio: \(summary) (\(Formatting.dayAndMonth(entry.date)))"
    }

    private func startRestTimer(seconds: Int) {
        let duration = max(15, seconds)
        session.restDurationSeconds = duration
        session.restEndDate = Date.now.addingTimeInterval(TimeInterval(duration))
        saveSession()
    }

    private func adjustRestTimer(by delta: Int) {
        guard let currentEnd = session.restEndDate else {
            let newDuration = max(15, session.restDurationSeconds + delta)
            session.restDurationSeconds = newDuration
            saveSession()
            return
        }
        let updated = currentEnd.addingTimeInterval(TimeInterval(delta))
        if updated <= .now {
            session.restEndDate = nil
        } else {
            session.restEndDate = updated
        }
        saveSession()
    }

    private func stopRestTimer() {
        session.restEndDate = nil
        saveSession()
    }

    private func saveSession() {
        session.markUpdated()
        try? modelContext.save()
    }

    private func finishWorkout() {
        session.finishedAt = .now
        session.restEndDate = nil
        saveSession()
        dismiss()
    }

    private func discardWorkout() {
        modelContext.delete(session)
        try? modelContext.save()
        dismiss()
    }

    private func dismissKeyboard() {
        UIApplication.shared.sendAction(
            #selector(UIResponder.resignFirstResponder),
            to: nil,
            from: nil,
            for: nil
        )
    }
}
