import SwiftUI

struct BodyWeightEditorSheet: View {
    @Environment(\.dismiss) private var dismiss

    let initialWeight: Double
    let onSave: (Date, Double) -> Void

    @State private var date: Date = .now
    @State private var weightText: String
    @FocusState private var isWeightFocused: Bool

    init(initialWeight: Double = 75, onSave: @escaping (Date, Double) -> Void) {
        self.initialWeight = initialWeight
        self.onSave = onSave
        _weightText = State(initialValue: initialWeight > 0 ? Formatting.weightText(initialWeight) : "")
    }

    private var parsedWeight: Double? {
        guard let value = Formatting.parseWeight(weightText), value > 0 else { return nil }
        return value
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Waga ciała") {
                    HStack {
                        TextField("np. 78,5", text: $weightText)
                            .keyboardType(.decimalPad)
                            .focused($isWeightFocused)
                            .monospacedDigit()
                        Text("kg")
                            .foregroundStyle(.secondary)
                    }
                }

                Section("Data pomiaru") {
                    DatePicker("Data", selection: $date, displayedComponents: [.date])
                        .environment(\.locale, Formatting.polishLocale)
                }
            }
            .navigationTitle("Nowy pomiar")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Anuluj") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Zapisz") {
                        guard let weight = parsedWeight else { return }
                        onSave(date, weight)
                        dismiss()
                    }
                    .disabled(parsedWeight == nil)
                }
            }
            .onAppear {
                isWeightFocused = true
            }
        }
    }
}
