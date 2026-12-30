import Charts
import SwiftData
import SwiftUI

struct BodyWeightView: View {
    @Environment(\.modelContext) private var modelContext

    @Query(sort: \BodyWeightEntry.date, order: .reverse)
    private var entries: [BodyWeightEntry]

    @State private var selectedRange: ChartRange = .threeMonths
    @State private var isPresentingAdd = false

    private var filteredAscending: [BodyWeightEntry] {
        let ascending = entries.sorted { $0.date < $1.date }
        guard let cutoff = selectedRange.cutoffDate() else {
            return ascending
        }
        return ascending.filter { $0.date >= cutoff }
    }

    private var yDomain: ClosedRange<Double> {
        let values = filteredAscending.map(\.weightKg)
        guard let minValue = values.min(), let maxValue = values.max() else {
            return 0...100
        }
        let padding = max(1.0, (maxValue - minValue) * 0.2)
        return (minValue - padding)...(maxValue + padding)
    }

    var body: some View {
        NavigationStack {
            List {
                if entries.isEmpty {
                    ContentUnavailableView {
                        Label("Brak pomiarów wagi", systemImage: "chart.line.uptrend.xyaxis")
                    } description: {
                        Text("Dodaj pierwszy wpis, aby śledzić zmiany wagi ciała w czasie.")
                    } actions: {
                        Button("Dodaj pomiar") {
                            isPresentingAdd = true
                        }
                        .buttonStyle(.borderedProminent)
                    }
                    .listRowBackground(Color.clear)
                } else {
                    Section("Wykres") {
                        Picker("Zakres", selection: $selectedRange) {
                            ForEach(ChartRange.allCases) { range in
                                Text(range.rawValue).tag(range)
                            }
                        }
                        .pickerStyle(.segmented)
                        .listRowInsets(EdgeInsets(top: 10, leading: 16, bottom: 10, trailing: 16))

                        if filteredAscending.isEmpty {
                            Text("Brak wpisów w wybranym zakresie.")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                                .frame(maxWidth: .infinity, alignment: .center)
                                .padding(.vertical, 20)
                        } else {
                            Chart(filteredAscending) { entry in
                                LineMark(
                                    x: .value("Data", entry.date),
                                    y: .value("Waga", entry.weightKg)
                                )
                                .interpolationMethod(.catmullRom)
                                .foregroundStyle(Color.accentColor)

                                PointMark(
                                    x: .value("Data", entry.date),
                                    y: .value("Waga", entry.weightKg)
                                )
                                .foregroundStyle(Color.accentColor)
                                .symbolSize(48)
                            }
                            .chartYScale(domain: yDomain)
                            .chartYAxis {
                                AxisMarks(position: .leading) { value in
                                    AxisGridLine()
                                    AxisValueLabel {
                                        if let kg = value.as(Double.self) {
                                            Text(Formatting.weightText(kg))
                                                .monospacedDigit()
                                        }
                                    }
                                }
                            }
                            .chartXAxis {
                                AxisMarks(values: .automatic(desiredCount: 4)) { value in
                                    AxisGridLine()
                                    AxisValueLabel {
                                        if let date = value.as(Date.self) {
                                            Text(Formatting.dayAndMonth(date))
                                        }
                                    }
                                }
                            }
                            .frame(height: 200)
                            .padding(.vertical, 6)
                        }
                    }

                    Section("Historia pomiarów") {
                        ForEach(entries) { entry in
                            HStack {
                                Text(Formatting.shortDate(entry.date))
                                    .foregroundStyle(.primary)
                                Spacer()
                                Text("\(Formatting.weightText(entry.weightKg)) kg")
                                    .font(.body.weight(.semibold))
                                    .monospacedDigit()
                            }
                        }
                        .onDelete(perform: deleteEntries)
                    }
                }
            }
            .navigationTitle("Waga ciała")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        isPresentingAdd = true
                    } label: {
                        Label("Dodaj pomiar", systemImage: "plus")
                    }
                }
            }
            .sheet(isPresented: $isPresentingAdd) {
                BodyWeightEditorSheet(initialWeight: entries.first?.weightKg ?? 75) { date, weight in
                    let entry = BodyWeightEntry(date: date, weightKg: weight)
                    modelContext.insert(entry)
                    try? modelContext.save()
                }
            }
        }
    }

    private func deleteEntries(at offsets: IndexSet) {
        for index in offsets where entries.indices.contains(index) {
            modelContext.delete(entries[index])
        }
        try? modelContext.save()
    }
}
