import SwiftUI

struct CalendarDayCell: View {
    let dayNumber: Int
    let isSelected: Bool
    let isToday: Bool
    let hasWorkout: Bool
    var hasOtherActivity: Bool = false
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 4) {
                Text("\(dayNumber)")
                    .font(.subheadline.weight(isSelected || isToday ? .bold : .regular))
                    .foregroundStyle(textColor)
                    .monospacedDigit()

                HStack(spacing: 3) {
                    if hasWorkout {
                        Circle()
                            .fill(workoutDotColor)
                            .frame(width: 5, height: 5)
                    }
                    if hasOtherActivity {
                        Circle()
                            .fill(otherDotColor)
                            .frame(width: 5, height: 5)
                    }
                }
                .frame(height: 5)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 44)
            .background(backgroundView)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(accessibilityDescription)
    }

    private var accessibilityDescription: String {
        var parts = ["Dzień \(dayNumber)"]
        if isToday {
            parts.append("dzisiaj")
        }
        if hasWorkout {
            parts.append("trening siłowy")
        }
        if hasOtherActivity {
            parts.append("inna aktywność")
        }
        return parts.joined(separator: ", ")
    }

    private var textColor: Color {
        if isSelected {
            return .white
        }
        if isToday {
            return .accentColor
        }
        return .primary
    }

    private var workoutDotColor: Color {
        isSelected ? .white : .accentColor
    }

    private var otherDotColor: Color {
        isSelected ? .yellow : .orange
    }

    @ViewBuilder
    private var backgroundView: some View {
        if isSelected {
            RoundedRectangle(cornerRadius: 10)
                .fill(Color.accentColor)
        } else if isToday {
            RoundedRectangle(cornerRadius: 10)
                .stroke(Color.accentColor.opacity(0.6), lineWidth: 1.5)
        } else {
            Color.clear
        }
    }
}
