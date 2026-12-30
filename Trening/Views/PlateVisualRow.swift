import SwiftUI

struct PlateVisualRow: View {
    let platesPerSide: [PlateCount]

    private var expandedPlates: [Double] {
        platesPerSide.flatMap { plate in
            Array(repeating: plate.weightKg, count: plate.countPerSide)
        }
    }

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 4) {
                // Część chwytna sztangi
                RoundedRectangle(cornerRadius: 3)
                    .fill(Color.secondary.opacity(0.45))
                    .frame(width: 28, height: 14)

                // Kołnierz sztangi
                RoundedRectangle(cornerRadius: 3)
                    .fill(Color.secondary.opacity(0.75))
                    .frame(width: 10, height: 28)

                if expandedPlates.isEmpty {
                    Text("Pusta sztanga")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .padding(.horizontal, 12)
                } else {
                    ForEach(Array(expandedPlates.enumerated()), id: \.offset) { _, weight in
                        RoundedRectangle(cornerRadius: 5)
                            .fill(plateColor(for: weight))
                            .frame(width: plateWidth(for: weight), height: plateHeight(for: weight))
                            .overlay {
                                Text(Formatting.weightText(weight))
                                    .font(.caption2.weight(.bold))
                                    .foregroundStyle(.white)
                                    .rotationEffect(.degrees(-90))
                                    .fixedSize()
                            }
                    }
                }

                // Koniec tulei
                RoundedRectangle(cornerRadius: 3)
                    .fill(Color.secondary.opacity(0.45))
                    .frame(width: 20, height: 14)
            }
            .padding(.vertical, 8)
            .frame(minHeight: 112)
        }
    }

    private func plateColor(for weight: Double) -> Color {
        switch weight {
        case 25:
            return .red
        case 20:
            return .blue
        case 15:
            return .yellow.opacity(0.9)
        case 10:
            return .green
        case 5:
            return .indigo
        case 2.5:
            return .orange
        default:
            return .gray
        }
    }

    private func plateHeight(for weight: Double) -> CGFloat {
        switch weight {
        case 25:
            return 96
        case 20:
            return 90
        case 15:
            return 80
        case 10:
            return 68
        case 5:
            return 56
        case 2.5:
            return 48
        default:
            return 42
        }
    }

    private func plateWidth(for weight: Double) -> CGFloat {
        switch weight {
        case 25:
            return 28
        case 20:
            return 26
        case 15:
            return 24
        case 10:
            return 22
        default:
            return 20
        }
    }
}
