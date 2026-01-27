import SwiftUI

@main
struct HealthPulseApp: App {
    @StateObject private var healthDataStore = HealthDataStore()
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(healthDataStore)
        }
    }
}
