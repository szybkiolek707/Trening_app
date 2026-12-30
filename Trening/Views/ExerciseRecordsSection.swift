import SwiftUI

struct ExerciseRecordsSection: View {
    let records: ExerciseRecords

    @State private var showAllWeights = false

    private var displayedRepsRecords: [RepsAtWeightRecord] {
        if showAllWeights || records.maxRepsByWeight.count <= 5 {
            return records.maxRepsByWeight
        }
        return Array(records.maxRepsByWeight.prefix(5))
    }

    var body: some View {
        if !records.isEmpty {
            Section("Rekordy") {
                if let maxWeight = records.maxWeight {
                    recordRow(
                        icon: "trophy.fill",
                        iconColor: .orange,
                        title: "Rekord ciężaru",
                        subtitle: "\(Formatting.setSummary(weightKg: maxWeight.weightKg, reps: maxWeight.reps)) • \(Formatting.shortDate(maxWeight.date))",
                        value: "\(Formatting.weightText(maxWeight.weightKg)) kg"
                    )
                }

                if let e1RM = records.bestOneRepMax {
                    recordRow(
                        icon: "flame.fill",
                        iconColor: .red,
                        title: "Szacowany 1RM (Epley)",
                        subtitle: "\(Formatting.setSummary(weightKg: e1RM.weightKg, reps: e1RM.reps)) • \(Formatting.shortDate(e1RM.date))",
                        value: "\(Formatting.weightText(e1RM.estimatedKg)) kg"
                    )
                }
            }

            if !records.maxRepsByWeight.isEmpty {
                Section("Rekord powtórzeń dla ciężaru") {
                    ForEach(displayedRepsRecords) { item in
                        HStack {
                            Text("\(Formatting.weightText(item.weightKg)) kg")
                                .font(.body.weight(.semibold))
                                .monospacedDigit()

                            Spacer()

                            VStack(alignment: .trailing, spacing: 2) {
                                Text("\(item.reps) powt.")
                                    .font(.body.weight(.semibold))
                                    .monospacedDigit()
                                Text(Formatting.shortDate(item.date))
                                    .font(.caption2)
                                    .foregroundStyle(.secondary)
                            }
                        }
                        .padding(.vertical, 2)
                    }

                    if records.maxRepsByWeight.count > 5 {
                        Button(showAllWeights ? "Pokaż mniej" : "Pokaż wszystkie (\(records.maxRepsByWeight.count))") {
                            showAllWeights.toggle()
                        }
                        .font(.subheadline)
                    }
                }
            }
        }
    }

    private func recordRow(
        icon: String,
        iconColor: Color,
        title: String,
        subtitle: String,
        value: String
    ) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(iconColor)
                .frame(width: 28)

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.subheadline.weight(.semibold))
                Text(subtitle)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Text(value)
                .font(.headline)
                .monospacedDigit()
        }
        .padding(.vertical, 2)
    }
}
