import SwiftUI

struct PlateCalculatorView: View {
    @Environment(\.dismiss) private var dismiss

    let isPresentedAsSheet: Bool

    @State private var targetWeightKg: Double
    @State private var targetWeightText: String
    @State private var barbellWeightKg: Double
    @State private var barbellWeightText: String
    @State private var enabledPlates: Set<Double>

    init(isPresentedAsSheet: Bool = false) {
        self.isPresentedAsSheet = isPresentedAsSheet
        let initialTarget = PlateCalculatorSettingsStore.loadLastTargetWeight()
        let initialBarbell = PlateCalculatorSettingsStore.loadBarbellWeight()
        let initialPlates = PlateCalculatorSettingsStore.loadEnabledPlates()

        _targetWeightKg = State(initialValue: initialTarget)
        _targetWeightText = State(initialValue: Formatting.weightText(initialTarget))
        _barbellWeightKg = State(initialValue: initialBarbell)
        _barbellWeightText = State(initialValue: Formatting.weightText(initialBarbell))
        _enabledPlates = State(initialValue: initialPlates)
    }

    private var calculation: PlateCalculationResult {
        PlateCalculator.calculate(
            targetWeightKg: targetWeightKg,
            barbellWeightKg: barbellWeightKg,
            enabledPlatesKg: Array(enabledPlates)
        )
    }

    var body: some View {
        NavigationStack {
            Form {
                targetWeightSection
                resultSection
                settingsSection
            }
            .scrollDismissesKeyboard(.interactively)
            .navigationTitle("Kalkulator talerzy")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                if isPresentedAsSheet {
                    ToolbarItem(placement: .topBarLeading) {
                        Button("Zamknij") {
                            dismiss()
                        }
                    }
                }
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("Gotowe") {
                        dismissKeyboard()
                    }
                }
            }
        }
    }

    private var targetWeightSection: some View {
        Section("Docelowy ciężar sztangi") {
            HStack {
                Text("Ciężar całkowity")
                Spacer()
                TextField("0", text: $targetWeightText)
                    .keyboardType(.decimalPad)
                    .multilineTextAlignment(.trailing)
                    .font(.title3.weight(.semibold))
                    .monospacedDigit()
                    .frame(maxWidth: 110)
                    .onChange(of: targetWeightText) { _, newValue in
                        guard let parsed = Formatting.parseWeight(newValue) else { return }
                        if targetWeightKg != parsed {
                            targetWeightKg = parsed
                            PlateCalculatorSettingsStore.saveLastTargetWeight(parsed)
                        }
                    }
                Text("kg")
                    .foregroundStyle(.secondary)
            }

            HStack(spacing: 8) {
                quickAdjustButton(delta: -5, label: "-5 kg")
                quickAdjustButton(delta: -2.5, label: "-2,5 kg")
                quickAdjustButton(delta: 2.5, label: "+2,5 kg")
                quickAdjustButton(delta: 5, label: "+5 kg")
            }
        }
    }

    private var resultSection: some View {
        Section("Na jedną stronę") {
            if calculation.isBelowBarbellWeight {
                Label(
                    "Docelowy ciężar jest mniejszy niż waga sztangi (\(Formatting.weightText(barbellWeightKg)) kg).",
                    systemImage: "exclamationmark.triangle.fill"
                )
                .font(.subheadline)
                .foregroundStyle(.orange)
            } else {
                PlateVisualRow(platesPerSide: calculation.platesPerSide)

                if calculation.platesPerSide.isEmpty {
                    Text(
                        calculation.isExact
                            ? "Brak talerzy do założenia — sama sztanga."
                            : "Brak pasujących talerzy dla wybranego ciężaru."
                    )
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                } else {
                    ForEach(calculation.platesPerSide) { item in
                        HStack {
                            Text("\(item.countPerSide) × \(Formatting.weightText(item.weightKg)) kg")
                                .font(.body.weight(.semibold))
                                .monospacedDigit()
                            Spacer()
                            Text("razem \(Formatting.weightText(item.weightKg * Double(item.countPerSide))) kg")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                                .monospacedDigit()
                        }
                    }
                }

                HStack {
                    Text("Po jednej stronie")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    Spacer()
                    Text("\(Formatting.weightText((calculation.achievedWeightKg - barbellWeightKg) / 2.0)) kg")
                        .font(.subheadline.weight(.semibold))
                        .monospacedDigit()
                }

                if !calculation.isExact {
                    Label(
                        "Osiągalny ciężar: \(Formatting.weightText(calculation.achievedWeightKg)) kg (brakuje \(Formatting.weightText(calculation.remainderPerSideKg)) kg na stronę).",
                        systemImage: "info.circle"
                    )
                    .font(.caption)
                    .foregroundStyle(.orange)
                }
            }
        }
    }

    private var settingsSection: some View {
        Section("Ustawienia sztangi i talerzy") {
            HStack {
                Text("Waga sztangi")
                Spacer()
                TextField("20", text: $barbellWeightText)
                    .keyboardType(.decimalPad)
                    .multilineTextAlignment(.trailing)
                    .monospacedDigit()
                    .frame(maxWidth: 90)
                    .onChange(of: barbellWeightText) { _, newValue in
                        guard let parsed = Formatting.parseWeight(newValue) else { return }
                        if barbellWeightKg != parsed {
                            barbellWeightKg = parsed
                            PlateCalculatorSettingsStore.saveBarbellWeight(parsed)
                        }
                    }
                Text("kg")
                    .foregroundStyle(.secondary)
            }

            ForEach(PlateCalculator.defaultAvailablePlatesKg, id: \.self) { plate in
                Toggle(isOn: plateBinding(for: plate)) {
                    Text("Talerz \(Formatting.weightText(plate)) kg")
                        .monospacedDigit()
                }
            }
        }
    }

    private func quickAdjustButton(delta: Double, label: String) -> some View {
        Button {
            let updated = max(0, targetWeightKg + delta)
            targetWeightKg = updated
            targetWeightText = Formatting.weightText(updated)
            PlateCalculatorSettingsStore.saveLastTargetWeight(updated)
        } label: {
            Text(label)
                .font(.caption.weight(.semibold))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 6)
        }
        .buttonStyle(.bordered)
        .monospacedDigit()
    }

    private func plateBinding(for plate: Double) -> Binding<Bool> {
        Binding(
            get: { enabledPlates.contains(plate) },
            set: { isEnabled in
                if isEnabled {
                    enabledPlates.insert(plate)
                } else {
                    enabledPlates.remove(plate)
                }
                PlateCalculatorSettingsStore.saveEnabledPlates(enabledPlates)
            }
        )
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
