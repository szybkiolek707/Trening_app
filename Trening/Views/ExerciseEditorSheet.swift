import SwiftUI

struct ExerciseEditorSheet: View {
    enum Mode {
        case create
        case edit(
            initialName: String,
            initialRestSeconds: Int,
            initialEquipment: EquipmentType,
            initialMuscleGroup: MuscleGroup
        )

        var title: String {
            switch self {
            case .create: return "Własne ćwiczenie"
            case .edit: return "Edytuj ćwiczenie"
            }
        }

        var actionTitle: String {
            switch self {
            case .create: return "Dodaj"
            case .edit: return "Zapisz"
            }
        }
    }

    let mode: Mode
    let onSave: (String, Int, EquipmentType, MuscleGroup) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var name: String
    @State private var restSeconds: Int
    @State private var equipment: EquipmentType
    @State private var muscleGroup: MuscleGroup
    @FocusState private var isNameFocused: Bool

    private let restPresets = [45, 60, 90, 120, 150, 180]

    init(mode: Mode, onSave: @escaping (String, Int, EquipmentType, MuscleGroup) -> Void) {
        self.mode = mode
        self.onSave = onSave
        switch mode {
        case .create:
            _name = State(initialValue: "")
            _restSeconds = State(initialValue: 90)
            _equipment = State(initialValue: .barbell)
            _muscleGroup = State(initialValue: .other)
        case .edit(let initialName, let initialRestSeconds, let initialEquipment, let initialMuscleGroup):
            _name = State(initialValue: initialName)
            _restSeconds = State(initialValue: initialRestSeconds)
            _equipment = State(initialValue: initialEquipment)
            _muscleGroup = State(initialValue: initialMuscleGroup)
        }
    }

    private var trimmedName: String {
        name.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Nazwa ćwiczenia") {
                    TextField("np. Wyciskanie sztangi", text: $name)
                        .focused($isNameFocused)
                        .submitLabel(.done)
                        .onSubmit(saveIfValid)
                }

                Section {
                    Picker("Sprzęt", selection: $equipment) {
                        ForEach(EquipmentType.allCases) { item in
                            Text(item.displayName).tag(item)
                        }
                    }

                    Picker("Grupa mięśniowa", selection: $muscleGroup) {
                        ForEach(MuscleGroup.allCases) { group in
                            Text(group.displayName).tag(group)
                        }
                    }
                } header: {
                    Text("Szczegóły")
                } footer: {
                    if equipment == .dumbbell {
                        Text("Dla ćwiczeń z hantlami ciężar wpisujesz w kg na jedną hantlę.")
                    }
                }

                Section("Domyślna przerwa") {
                    Stepper(
                        value: $restSeconds,
                        in: 15...600,
                        step: 15
                    ) {
                        HStack {
                            Text("Czas przerwy")
                            Spacer()
                            Text(Formatting.duration(from: restSeconds))
                                .monospacedDigit()
                                .foregroundStyle(.secondary)
                        }
                    }

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(restPresets, id: \.self) { preset in
                                Button(Formatting.duration(from: preset)) {
                                    restSeconds = preset
                                }
                                .buttonStyle(.bordered)
                                .tint(restSeconds == preset ? .accentColor : .secondary)
                            }
                        }
                        .padding(.vertical, 2)
                    }
                }
            }
            .navigationTitle(mode.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Anuluj") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(mode.actionTitle) {
                        saveIfValid()
                    }
                    .disabled(trimmedName.isEmpty)
                }
            }
            .onAppear {
                if case .create = mode {
                    isNameFocused = true
                }
            }
        }
    }

    private func saveIfValid() {
        guard !trimmedName.isEmpty else { return }
        onSave(trimmedName, restSeconds, equipment, muscleGroup)
        dismiss()
    }
}
