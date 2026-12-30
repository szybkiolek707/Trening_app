import SwiftUI

struct RoutineEditorSheet: View {
    enum Mode {
        case create
        case edit(initialName: String)

        var title: String {
            switch self {
            case .create: return "Nowa rutyna"
            case .edit: return "Edytuj rutynę"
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
    let onSave: (String) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var name: String
    @FocusState private var isNameFocused: Bool

    init(mode: Mode, onSave: @escaping (String) -> Void) {
        self.mode = mode
        self.onSave = onSave
        switch mode {
        case .create:
            _name = State(initialValue: "")
        case .edit(let initialName):
            _name = State(initialValue: initialName)
        }
    }

    private var trimmedName: String {
        name.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Nazwa rutyny") {
                    TextField("np. Push, Pull, Nogi", text: $name)
                        .focused($isNameFocused)
                        .submitLabel(.done)
                        .onSubmit(saveIfValid)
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
                isNameFocused = true
            }
        }
    }

    private func saveIfValid() {
        guard !trimmedName.isEmpty else { return }
        onSave(trimmedName)
        dismiss()
    }
}
