import Charts
import SwiftUI

struct ExerciseChartsSection: View {
    let entries: [ExerciseHistoryEntry]
    @Binding var selectedRange: ChartRange

    private var filteredEntries: [ExerciseHistoryEntry] {
        ExerciseRecordsCalculator.filteredEntries(entries, range: selectedRange)
    }

    var body: some View {
        Section("Wykresy") {
            Picker("Zakres", selection: $selectedRange) {
                ForEach(ChartRange.allCases) { range in
                    Text(range.rawValue).tag(range)
                }
            }
            .pickerStyle(.segmented)
            .listRowInsets(EdgeInsets(top: 10, leading: 16, bottom: 10, trailing: 16))

            if filteredEntries.isEmpty {
                Text("Brak danych w wybranym zakresie czasu.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.vertical, 20)
            } else {
                bestWeightChart
                    .padding(.vertical, 6)

                volumeChart
                    .padding(.vertical, 6)
            }
        }
    }

    private var bestWeightChart: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Ciężar najlepszej serii (kg)")
                .font(.subheadline.weight(.semibold))

            Chart(filteredEntries) { entry in
                LineMark(
                    x: .value("Data", entry.date),
                    y: .value("Ciężar", entry.bestWeightKg)
                )
                .interpolationMethod(.catmullRom)
                .foregroundStyle(Color.accentColor)

                PointMark(
                    x: .value("Data", entry.date),
                    y: .value("Ciężar", entry.bestWeightKg)
                )
                .foregroundStyle(Color.accentColor)
                .symbolSize(48)
            }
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
            .frame(height: 180)
        }
    }

    private var volumeChart: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Objętość treningowa (kg)")
                .font(.subheadline.weight(.semibold))

            Chart(filteredEntries) { entry in
                BarMark(
                    x: .value("Data", entry.date, unit: .day),
                    y: .value("Objętość", entry.totalVolumeKg)
                )
                .foregroundStyle(Color.accentColor.opacity(0.8))
                .cornerRadius(4)
            }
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
            .frame(height: 180)
        }
    }
}
