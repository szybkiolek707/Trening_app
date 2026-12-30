import SwiftUI

struct CalendarDayCell: View {
    let dayNumber: Int
    let isSelected: Bool
    let isToday: Bool
    let hasWorkout: Bool
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 4) {
                Text("\(dayNumber)")
                    .font(.subheadline.weight(isSelected || isToday ? .bold : .regular))
                    .foregroundStyle(textColor)
                    .monospacedDigit()

                Circle()
                    .fill(dotColor)
                    .frame(width: 5, height: 5)
                    .opacity(hasWorkout ? 1 : 0)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 44)
            .background(backgroundView)
        }
        .buttonStyle(.plain)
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

    private var dotColor: Color {
        isSelected ? .white : .accentColor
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
