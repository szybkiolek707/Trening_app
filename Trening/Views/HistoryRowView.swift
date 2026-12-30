import SwiftUI

struct HistoryRowView: View {
    let session: WorkoutSession

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .firstTextBaseline) {
                Text(session.routineNameSnapshot)
                    .font(.headline)
                    .foregroundStyle(.primary)

                Spacer()

                Text(Formatting.shortDate(WorkoutStats.sessionDate(session)))
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            HStack(spacing: 14) {
                Label(
                    Formatting.duration(from: WorkoutStats.sessionDurationSeconds(session)),
                    systemImage: "clock"
                )
                .monospacedDigit()

                Label(
                    Formatting.polishExerciseCount(session.exercises.count),
                    systemImage: "figure.strengthtraining.traditional"
                )
            }
            .font(.subheadline)
            .foregroundStyle(.secondary)
        }
        .padding(.vertical, 4)
    }
}
