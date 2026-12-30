import SwiftUI
import UIKit

struct WorkoutSetRow: View {
    @Bindable var workoutSet: WorkoutSet

    let setNumber: Int
    var isPersonalRecord: Bool = false
    let onChanged: () -> Void
    let onToggleCompleted: (Bool) -> Void
    let onDelete: () -> Void

    @State private var weightText: String
    @State private var repsText: String

    init(
        workoutSet: WorkoutSet,
        setNumber: Int,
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
                        workoutSet.setType = type
                        onChanged()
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
                    .frame(width: 28, height: 32)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Typ serii \(setNumber): \(workoutSet.setType.displayName)")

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
                    let clamped = max(0, parsed)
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
            .accessibilityLabel("Usuń serię \(setNumber)")
        }
        .padding(.vertical, 2)
    }

    @ViewBuilder
    private var setTypeBadge: some View {
        switch workoutSet.setType {
        case .warmup:
            Text("R")
                .font(.caption.weight(.bold))
                .foregroundStyle(.orange)
                .frame(width: 26, height: 26)
                .background(Color.orange.opacity(0.16), in: RoundedRectangle(cornerRadius: 6))
        case .failure:
            if isPersonalRecord {
                Image(systemName: "medal.fill")
                    .font(.subheadline)
                    .foregroundStyle(.orange)
            } else {
                Text("U")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(.red)
                    .frame(width: 26, height: 26)
                    .background(Color.red.opacity(0.16), in: RoundedRectangle(cornerRadius: 6))
            }
        case .normal:
            if isPersonalRecord {
                Image(systemName: "medal.fill")
                    .font(.subheadline)
                    .foregroundStyle(.orange)
            } else {
                Text("\(setNumber)")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(workoutSet.isCompleted ? .green : .secondary)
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
