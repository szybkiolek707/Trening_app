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

    @Query(sort: \OtherActivity.date, order: .reverse)
    private var otherActivities: [OtherActivity]

    @State private var displayedMonth: Date = CalendarView.startOfMonth(for: .now)
    @State private var selectedDate: Date = CalendarView.polishCalendar.startOfDay(for: .now)
    @State private var isPresentingAddActivity = false
    @State private var activityToEdit: OtherActivity?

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

    private var activitiesByDay: [Date: [OtherActivity]] {
        Dictionary(grouping: otherActivities) { activity in
            calendar.startOfDay(for: activity.date)
        }
    }

    private var selectedDaySessions: [WorkoutSession] {
        sessionsByDay[calendar.startOfDay(for: selectedDate)] ?? []
    }

    private var selectedDayActivities: [OtherActivity] {
        activitiesByDay[calendar.startOfDay(for: selectedDate)] ?? []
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
                                        hasWorkout: sessionsByDay[dayKey] != nil,
                                        hasOtherActivity: activitiesByDay[dayKey] != nil
                                    ) {
                                        selectedDate = dayKey
                                    }
                                } else {
                                    Color.clear
                                        .frame(height: 44)
                                }
                            }
                        }
                        HStack(spacing: 14) {
                            HStack(spacing: 5) {
                                Circle().fill(Color.accentColor).frame(width: 7, height: 7)
                                Text("Siłowy")
                            }
                            HStack(spacing: 5) {
                                Circle().fill(Color.orange).frame(width: 7, height: 7)
                                Text("Inny sport")
                            }
                            Spacer()
                        }
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                        .padding(.top, 2)
                    }
                    .padding(.vertical, 6)
                }

                Section {
                    if selectedDaySessions.isEmpty && selectedDayActivities.isEmpty {
                        Text("Brak treningów i aktywności w wybranym dniu.")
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

                        ForEach(selectedDayActivities) { activity in
                            Button {
                                activityToEdit = activity
                            } label: {
                                VStack(alignment: .leading, spacing: 4) {
                                    HStack {
                                        Label(activity.sportName, systemImage: "figure.run")
                                            .font(.headline)
                                            .foregroundStyle(.primary)
                                        Spacer()
                                        Text("\(activity.durationMinutes) min")
                                            .font(.subheadline)
                                            .foregroundStyle(.orange)
                                            .monospacedDigit()
                                    }
                                    if !activity.note.isEmpty {
                                        Text(activity.note)
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                    }
                                }
                                .padding(.vertical, 2)
                            }
                            .buttonStyle(.plain)
                            .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                Button(role: .destructive) {
                                    modelContext.delete(activity)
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
                ToolbarItemGroup(placement: .topBarTrailing) {
                    if !isDisplayingCurrentMonth || !calendar.isDateInToday(selectedDate) {
                        Button("Dziś") {
                            let today = calendar.startOfDay(for: .now)
                            selectedDate = today
                            displayedMonth = Self.startOfMonth(for: today)
                        }
                    }
                    Button {
                        isPresentingAddActivity = true
                    } label: {
                        Label("Dodaj aktywność", systemImage: "plus")
                    }
                }
            }
            .sheet(isPresented: $isPresentingAddActivity) {
                OtherActivityEditorSheet(mode: .create(defaultDate: selectedDate)) { sportName, date, duration, note in
                    let activity = OtherActivity(
                        sportName: sportName,
                        date: date,
                        durationMinutes: duration,
                        note: note
                    )
                    modelContext.insert(activity)
                    try? modelContext.save()
                }
            }
            .sheet(item: $activityToEdit) { activity in
                OtherActivityEditorSheet(mode: .edit(activity: activity)) { sportName, date, duration, note in
                    activity.sportName = sportName
                    activity.date = date
                    activity.durationMinutes = duration
                    activity.note = note
                    try? modelContext.save()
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
