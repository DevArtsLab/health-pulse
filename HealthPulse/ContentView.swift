import SwiftUI

struct ContentView: View {
    @EnvironmentObject var healthDataStore: HealthDataStore
    @State private var selectedTab = 0
    
    var body: some View {
        TabView(selection: $selectedTab) {
            DashboardView()
                .tabItem {
                    Label("Dashboard", systemImage: "heart.text.square")
                }
                .tag(0)
            
            LogEntryView()
                .tabItem {
                    Label("Log", systemImage: "plus.circle")
                }
                .tag(1)
            
            InsightsView()
                .tabItem {
                    Label("Insights", systemImage: "chart.line.uptrend.xyaxis")
                }
                .tag(2)
            
            SettingsView()
                .tabItem {
                    Label("Settings", systemImage: "gear")
                }
                .tag(3)
        }
        .tint(.teal)
    }
}

#Preview {
    ContentView()
        .environmentObject(HealthDataStore())
}
