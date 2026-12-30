import SwiftData
import SwiftUI

struct HistoryListView: View {
    @Environment(\.modelContext) private var modelContext

    @Query(
        filter: #Predicate<WorkoutSession> { $0.finishedAt != nil },
        sort: \WorkoutSession.finishedAt,
        order: .reverse
    )
    private var completedSessions: [WorkoutSession]

    var body: some View {
        NavigationStack {
            List {
                if completedSessions.isEmpty {
                    ContentUnavailableView {
                        Label("Brak historii", systemImage: "clock.arrow.circlepath")
                    } description: {
                        Text("Zakończone treningi pojawią się w tym miejscu.")
                    }
                    .listRowBackground(Color.clear)
                } else {
                    ForEach(completedSessions) { session in
                        NavigationLink {
                            WorkoutHistoryDetailView(session: session)
                        } label: {
                            HistoryRowView(session: session)
                        }
                        .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                            Button(role: .destructive) {
                                deleteSession(session)
                            } label: {
                                Label("Usuń", systemImage: "trash")
                            }
                        }
                    }
                }
            }
            .navigationTitle("Historia")
        }
    }

    private func deleteSession(_ session: WorkoutSession) {
        modelContext.delete(session)
        try? modelContext.save()
    }
}
