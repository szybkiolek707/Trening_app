import SwiftData
import SwiftUI
import UIKit

struct WorkoutSetRow: View {
    @Environment(\.modelContext) private var modelContext
    @Bindable var workoutSet: WorkoutSet

    let setNumber: Int?
    var isPersonalRecord: Bool = false
    let onChanged: () -> Void
    let onToggleCompleted: (Bool) -> Void
    let onDelete: () -> Void

    @State private var weightText: String
    @State private var repsText: String

    init(
        workoutSet: WorkoutSet,
        setNumber: Int?,
        isPersonalRecord: Bool = false,
        onChanged: @escaping () -> Void,
        onToggleCompleted: @escaping (Bool) -> Void,
        onDelete: @escaping () -> Void
    ) {
        self.workoutSet = workoutSet
        self.setNumber = setNumber
        self.isPersonalRecord = isPersonalRecord
        self.onChanged = onChanged
        self.onToggleCompleted = onToggleCompleted
        self.onDelete = onDelete
        _weightText = State(initialValue: Formatting.weightText(workoutSet.weightKg))
        _repsText = State(initialValue: String(workoutSet.reps))
    }

    var body: some View {
        HStack(spacing: 8) {
            Menu {
                ForEach(SetType.allCases) { type in
                    Button {
                        selectSetType(type)
                    } label: {
                        if workoutSet.setType == type {
                            Label(type.displayName, systemImage: "checkmark")
                        } else {
                            Text(type.displayName)
                        }
                    }
                }
            } label: {
                setTypeBadge
                    .frame(minWidth: 44, minHeight: 44)
                    .contentShape(Rectangle())
            }
            .accessibilityLabel(setTypeAccessibilityLabel)
            .accessibilityHint("Dotknij, aby zmienić typ serii")

            TextField("0", text: $weightText)
                .keyboardType(.decimalPad)
                .multilineTextAlignment(.center)
                .padding(.vertical, 8)
                .padding(.horizontal, 6)
                .background(fieldBackground, in: RoundedRectangle(cornerRadius: 10))
                .monospacedDigit()
                .onChange(of: weightText) { _, newValue in
                    guard let parsed = Formatting.parseWeight(newValue) else { return }
                    if workoutSet.weightKg != parsed {
                        workoutSet.weightKg = parsed
                        onChanged()
                    }
                }

            TextField("0", text: $repsText)
                .keyboardType(.numberPad)
                .multilineTextAlignment(.center)
                .padding(.vertical, 8)
                .padding(.horizontal, 6)
                .background(fieldBackground, in: RoundedRectangle(cornerRadius: 10))
                .monospacedDigit()
                .onChange(of: repsText) { _, newValue in
                    let trimmed = newValue.trimmingCharacters(in: .whitespacesAndNewlines)
                    let parsed = trimmed.isEmpty ? 0 : (Int(trimmed) ?? workoutSet.reps)
                    let clamped = min(9999, max(0, parsed))
                    if workoutSet.reps != clamped {
                        workoutSet.reps = clamped
                        onChanged()
                    }
                }

            Button {
                let nextState = !workoutSet.isCompleted
                workoutSet.isCompleted = nextState
                workoutSet.completedAt = nextState ? .now : nil
                let generator = UIImpactFeedbackGenerator(style: .medium)
                generator.impactOccurred()
                onToggleCompleted(nextState)
            } label: {
                Image(systemName: workoutSet.isCompleted ? "checkmark.circle.fill" : "circle")
                    .font(.title2)
                    .foregroundStyle(workoutSet.isCompleted ? .green : .secondary)
                    .frame(width: 40, height: 40)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(workoutSet.isCompleted ? "Oznacz serię jako niewykonaną" : "Oznacz serię jako wykonaną")

            Button(role: .destructive) {
                onDelete()
            } label: {
                Image(systemName: "trash")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .frame(width: 28, height: 36)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(setDeleteAccessibilityLabel)
        }
        .padding(.vertical, 2)
    }

    private func selectSetType(_ type: SetType) {
        guard workoutSet.setType != type else { return }
        workoutSet.setTypeRaw = type.rawValue
        try? modelContext.save()
        let generator = UISelectionFeedbackGenerator()
        generator.selectionChanged()
        onChanged()
    }

    private var setTypeAccessibilityLabel: String {
        if let setNumber {
            return "Typ serii \(setNumber): \(workoutSet.setType.displayName)"
        }
        return "Typ serii: \(workoutSet.setType.displayName)"
    }

    private var setDeleteAccessibilityLabel: String {
        if let setNumber {
            return "Usuń serię \(setNumber)"
        }
        return "Usuń serię rozgrzewkową"
    }

    @ViewBuilder
    private var setTypeBadge: some View {
        switch workoutSet.setType {
        case .warmup:
            Text("R")
                .font(.subheadline.weight(.bold))
                .foregroundStyle(.orange)
                .frame(width: 34, height: 34)
                .background(Color.orange.opacity(0.18), in: RoundedRectangle(cornerRadius: 8))
        case .failure:
            ZStack(alignment: .topTrailing) {
                Text("U")
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(.red)
                    .frame(width: 34, height: 34)
                    .background(Color.red.opacity(0.18), in: RoundedRectangle(cornerRadius: 8))

                if isPersonalRecord {
                    Image(systemName: "medal.fill")
                        .font(.system(size: 11))
                        .foregroundStyle(.orange)
                        .offset(x: 4, y: -4)
                }
            }
        case .normal:
            if isPersonalRecord {
                Image(systemName: "medal.fill")
                    .font(.subheadline)
                    .foregroundStyle(.orange)
                    .frame(width: 34, height: 34)
                    .background(Color.orange.opacity(0.14), in: RoundedRectangle(cornerRadius: 8))
            } else {
                Text("\(setNumber ?? (workoutSet.order + 1))")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(workoutSet.isCompleted ? .green : .primary)
                    .frame(width: 34, height: 34)
                    .background(
                        (workoutSet.isCompleted ? Color.green.opacity(0.14) : Color(.tertiarySystemFill)),
                        in: RoundedRectangle(cornerRadius: 8)
                    )
            }
        }
    }

    private var fieldBackground: Color {
        if workoutSet.isCompleted {
            return workoutSet.setType == .warmup ? Color.orange.opacity(0.12) : Color.green.opacity(0.14)
        }
        return Color(.tertiarySystemGroupedBackground)
    }
}
