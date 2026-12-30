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

            PlateCalculatorView()
                .tabItem {
                    Label("Talerze", systemImage: "scalemass")
                }

            BodyWeightView()
                .tabItem {
                    Label("Waga", systemImage: "chart.line.uptrend.xyaxis")
                }
        }
    }
}
