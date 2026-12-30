import SwiftData
import SwiftUI

struct ExercisePickerSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    @Query(sort: \ExerciseDefinition.name)
    private var definitions: [ExerciseDefinition]

    let onSelect: (ExerciseDefinition, Int) -> Void

    @State private var searchText = ""
    @State private var selectedMuscle: MuscleGroup? = nil
    @State private var selectedEquipment: EquipmentType? = nil
    @State private var defaultRestSeconds = 90
    @State private var isPresentingCustom = false

    private var filteredDefinitions: [ExerciseDefinition] {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        return definitions.filter { item in
            if let selectedMuscle, item.muscleGroup != selectedMuscle {
                return false
            }
            if let selectedEquipment, item.equipment != selectedEquipment {
                return false
            }
            if !query.isEmpty {
                return item.name.localizedCaseInsensitiveContains(query)
            }
            return true
        }
        .sorted {
            $0.name.compare($1.name, options: [.caseInsensitive, .diacriticInsensitive], locale: Formatting.polishLocale) == .orderedAscending
        }
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            filterChip(title: "Wszystkie partie", isSelected: selectedMuscle == nil) {
                                selectedMuscle = nil
                            }
                            ForEach(MuscleGroup.allCases) { group in
                                filterChip(title: group.displayName, isSelected: selectedMuscle == group) {
                                    selectedMuscle = (selectedMuscle == group) ? nil : group
                                }
                            }
                        }
                        .padding(.vertical, 2)
                    }
                    .listRowInsets(EdgeInsets(top: 6, leading: 16, bottom: 4, trailing: 16))

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            filterChip(title: "Cały sprzęt", isSelected: selectedEquipment == nil) {
                                selectedEquipment = nil
                            }
                            ForEach(EquipmentType.allCases) { equipment in
                                filterChip(title: equipment.displayName, isSelected: selectedEquipment == equipment) {
                                    selectedEquipment = (selectedEquipment == equipment) ? nil : equipment
                                }
                            }
                        }
                        .padding(.vertical, 2)
                    }
                    .listRowInsets(EdgeInsets(top: 4, leading: 16, bottom: 6, trailing: 16))
                } header: {
                    Text("Filtry")
                }

                Section {
                    if filteredDefinitions.isEmpty {
                        ContentUnavailableView {
                            Label("Brak wyników", systemImage: "magnifyingglass")
                        } description: {
                            Text("Nie znaleziono ćwiczeń. Dodaj własne ćwiczenie przyciskiem „Własne”.")
                        } actions: {
                            Button("Dodaj własne ćwiczenie") {
                                isPresentingCustom = true
                            }
                            .buttonStyle(.borderedProminent)
                        }
                        .listRowBackground(Color.clear)
                    } else {
                        ForEach(filteredDefinitions) { definition in
                            Button {
                                onSelect(definition, defaultRestSeconds)
                                dismiss()
                            } label: {
                                HStack(spacing: 12) {
                                    Image(systemName: definition.equipment.iconName)
                                        .font(.title3)
                                        .foregroundStyle(Color.accentColor)
                                        .frame(width: 28)

                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(definition.name)
                                            .font(.body.weight(.medium))
                                            .foregroundStyle(.primary)

                                        HStack(spacing: 6) {
                                            Text(definition.muscleGroup.displayName)
                                            Text("•")
                                            Text(definition.equipment.displayName)
                                            if definition.equipment == .dumbbell {
                                                Text("(kg/szt.)")
                                            }
                                            if definition.isCustom {
                                                Text("• Własne")
                                            }
                                        }
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                    }

                                    Spacer()

                                    Image(systemName: "plus.circle")
                                        .foregroundStyle(Color.accentColor)
                                }
                                .padding(.vertical, 2)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                } header: {
                    Text("Biblioteka ćwiczeń (\(filteredDefinitions.count))")
                }
            }
            .searchable(text: $searchText, placement: .navigationBarDrawer(displayMode: .always), prompt: "Szukaj ćwiczenia")
            .navigationTitle("Wybierz ćwiczenie")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Anuluj") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        isPresentingCustom = true
                    } label: {
                        Label("Własne", systemImage: "plus")
                    }
                }
            }
            .sheet(isPresented: $isPresentingCustom) {
                ExerciseEditorSheet(mode: .create) { name, restSeconds, equipment, muscleGroup in
                    let custom = ExerciseDefinition(
                        name: name,
                        equipment: equipment,
                        muscleGroup: muscleGroup,
                        isCustom: true
                    )
                    modelContext.insert(custom)
                    try? modelContext.save()
                    onSelect(custom, restSeconds)
                    dismiss()
                }
            }
        }
    }

    private func filterChip(title: String, isSelected: Bool, action: @escaping () -> Void) -> some View {
        Button(title, action: action)
            .font(.caption.weight(.semibold))
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(
                isSelected ? Color.accentColor : Color(.tertiarySystemGroupedBackground),
                in: Capsule()
            )
            .foregroundStyle(isSelected ? .white : .primary)
            .buttonStyle(.plain)
    }
}
