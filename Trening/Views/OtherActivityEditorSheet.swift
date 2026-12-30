import SwiftUI

struct OtherActivityEditorSheet: View {
    enum Mode {
        case create(defaultDate: Date)
        case edit(activity: OtherActivity)

        var title: String {
            switch self {
            case .create: return "Nowa aktywność"
            case .edit: return "Edytuj aktywność"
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
    let onSave: (String, Date, Int, String) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var sportName: String
    @State private var date: Date
    @State private var durationMinutes: Int
    @State private var note: String

    private let suggestions = ["Bieganie", "Rower", "Pływanie", "Spacer", "Piłka nożna", "Joga", "Koszykówka"]

    init(mode: Mode, onSave: @escaping (String, Date, Int, String) -> Void) {
        self.mode = mode
        self.onSave = onSave
        switch mode {
        case .create(let defaultDate):
            _sportName = State(initialValue: "")
            _date = State(initialValue: defaultDate)
            _durationMinutes = State(initialValue: 45)
            _note = State(initialValue: "")
        case .edit(let activity):
            _sportName = State(initialValue: activity.sportName)
            _date = State(initialValue: activity.date)
            _durationMinutes = State(initialValue: activity.durationMinutes)
            _note = State(initialValue: activity.note)
        }
    }

    private var trimmedSport: String {
        sportName.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Sport") {
                    TextField("np. Bieganie, Rower, Basen", text: $sportName)

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(suggestions, id: \.self) { suggestion in
                                Button(suggestion) {
                                    sportName = suggestion
                                }
                                .buttonStyle(.bordered)
                                .tint(sportName == suggestion ? .orange : .secondary)
                                .controlSize(.small)
                            }
                        }
                        .padding(.vertical, 2)
                    }
                }

                Section("Szczegóły") {
                    DatePicker("Data", selection: $date, displayedComponents: [.date])
                        .environment(\.locale, Formatting.polishLocale)

                    Stepper(value: $durationMinutes, in: 5...600, step: 5) {
                        HStack {
                            Text("Czas trwania")
                            Spacer()
                            Text("\(durationMinutes) min")
                                .foregroundStyle(.secondary)
                                .monospacedDigit()
                        }
                    }
                }

                Section("Notatka") {
                    TextField("Opcjonalna notatka...", text: $note, axis: .vertical)
                        .lineLimit(3...6)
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
                        guard !trimmedSport.isEmpty else { return }
                        onSave(
                            trimmedSport,
                            date,
                            durationMinutes,
                            note.trimmingCharacters(in: .whitespacesAndNewlines)
                        )
                        dismiss()
                    }
                    .disabled(trimmedSport.isEmpty)
                }
            }
        }
    }
}
