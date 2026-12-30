import SwiftData
import SwiftUI

struct CalendarView: View {
    @Environment(\.modelContext) private var modelContext

    @Query(
        filter: #Predicate<WorkoutSession> { $0.finishedAt != nil },
        sort: \WorkoutSession.finishedAt,
        order: .reverse
    )
    private var completedSessions: [WorkoutSession]

    @State private var displayedMonth: Date = CalendarView.startOfMonth(for: .now)
    @State private var selectedDate: Date = CalendarView.polishCalendar.startOfDay(for: .now)

    private static let polishCalendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.locale = Formatting.polishLocale
        calendar.firstWeekday = 2 // Monday
        return calendar
    }()

    private let weekdaySymbols = ["Pn", "Wt", "Śr", "Cz", "Pt", "So", "Nd"]
    private let columns = Array(repeating: GridItem(.flexible(), spacing: 4), count: 7)

    private var calendar: Calendar {
        Self.polishCalendar
    }

    private var sessionsByDay: [Date: [WorkoutSession]] {
        Dictionary(grouping: completedSessions) { session in
            calendar.startOfDay(for: WorkoutStats.sessionDate(session))
        }
    }

    private var selectedDaySessions: [WorkoutSession] {
        sessionsByDay[calendar.startOfDay(for: selectedDate)] ?? []
    }

    private var monthDays: [Date?] {
        guard let range = calendar.range(of: .day, in: .month, for: displayedMonth),
              let firstDay = calendar.date(from: calendar.dateComponents([.year, .month], from: displayedMonth))
        else {
            return []
        }

        let weekday = calendar.component(.weekday, from: firstDay)
        // Monday-based index: Monday = 0, ..., Sunday = 6
        let leadingEmptySlots = (weekday - calendar.firstWeekday + 7) % 7

        var days: [Date?] = Array(repeating: nil, count: leadingEmptySlots)
        for day in range {
            if let date = calendar.date(byAdding: .day, value: day - 1, to: firstDay) {
                days.append(date)
            }
        }
        return days
    }

    private var isDisplayingCurrentMonth: Bool {
        calendar.isDate(displayedMonth, equalTo: .now, toGranularity: .month)
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    VStack(spacing: 12) {
                        monthHeader

                        LazyVGrid(columns: columns, spacing: 4) {
                            ForEach(weekdaySymbols, id: \.self) { symbol in
                                Text(symbol)
                                    .font(.caption.weight(.semibold))
                                    .foregroundStyle(.secondary)
                                    .frame(maxWidth: .infinity)
                            }
                        }

                        LazyVGrid(columns: columns, spacing: 6) {
                            ForEach(Array(monthDays.enumerated()), id: \.offset) { _, date in
                                if let date {
                                    let dayKey = calendar.startOfDay(for: date)
                                    CalendarDayCell(
                                        dayNumber: calendar.component(.day, from: date),
                                        isSelected: calendar.isDate(date, inSameDayAs: selectedDate),
                                        isToday: calendar.isDateInToday(date),
                                        hasWorkout: sessionsByDay[dayKey] != nil
                                    ) {
                                        selectedDate = dayKey
                                    }
                                } else {
                                    Color.clear
                                        .frame(height: 44)
                                }
                            }
                        }
                    }
                    .padding(.vertical, 6)
                }

                Section {
                    if selectedDaySessions.isEmpty {
                        Text("Brak treningów w wybranym dniu.")
                            .foregroundStyle(.secondary)
                    } else {
                        ForEach(selectedDaySessions) { session in
                            NavigationLink {
                                WorkoutHistoryDetailView(session: session)
                            } label: {
                                HistoryRowView(session: session)
                            }
                            .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                Button(role: .destructive) {
                                    modelContext.delete(session)
                                    try? modelContext.save()
                                } label: {
                                    Label("Usuń", systemImage: "trash")
                                }
                            }
                        }
                    }
                } header: {
                    Text(Formatting.shortDate(selectedDate))
                }
            }
            .navigationTitle("Kalendarz")
            .toolbar {
                if !isDisplayingCurrentMonth || !calendar.isDateInToday(selectedDate) {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button("Dziś") {
                            let today = calendar.startOfDay(for: .now)
                            selectedDate = today
                            displayedMonth = Self.startOfMonth(for: today)
                        }
                    }
                }
            }
        }
    }

    private var monthHeader: some View {
        HStack {
            Button {
                changeMonth(by: -1)
            } label: {
                Image(systemName: "chevron.left")
                    .font(.headline)
                    .frame(width: 36, height: 36)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Poprzedni miesiąc")

            Spacer()

            Text(Formatting.monthYear(displayedMonth))
                .font(.headline)

            Spacer()

            Button {
                changeMonth(by: 1)
            } label: {
                Image(systemName: "chevron.right")
                    .font(.headline)
                    .frame(width: 36, height: 36)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Następny miesiąc")
        }
    }

    private func changeMonth(by offset: Int) {
        guard let next = calendar.date(byAdding: .month, value: offset, to: displayedMonth) else { return }
        displayedMonth = Self.startOfMonth(for: next)
    }

    private static func startOfMonth(for date: Date) -> Date {
        let components = polishCalendar.dateComponents([.year, .month], from: date)
        return polishCalendar.date(from: components) ?? date
    }
}
