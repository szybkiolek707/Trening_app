import SwiftUI

struct MainTabView: View {
    var body: some View {
        TabView {
            RoutinesListView()
                .tabItem {
                    Label("Rutyny", systemImage: "dumbbell")
                }

            HistoryListView()
                .tabItem {
                    Label("Historia", systemImage: "clock.arrow.circlepath")
                }

            CalendarView()
                .tabItem {
                    Label("Kalendarz", systemImage: "calendar")
                }

            ProgressListView()
                .tabItem {
                    Label("Postępy", systemImage: "arrow.up.right")
                }

            MoreView()
                .tabItem {
                    Label("Więcej", systemImage: "ellipsis.circle")
                }
        }
    }
}

private struct MoreView: View {
    var body: some View {
        NavigationStack {
            List {
                NavigationLink {
                    PlateCalculatorView(isPresentedAsSheet: false)
                } label: {
                    Label("Kalkulator talerzy", systemImage: "scalemass")
                }

                NavigationLink {
                    BodyWeightView()
                } label: {
                    Label("Waga ciała", systemImage: "chart.line.uptrend.xyaxis")
                }
            }
            .navigationTitle("Więcej")
        }
    }
}
