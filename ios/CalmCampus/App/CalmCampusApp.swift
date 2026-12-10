import SwiftData
import SwiftUI

@main
struct CalmCampusApp: App {
    @Environment(\.scenePhase) private var scenePhase
    @State private var settings = AppSettings()
    @State private var health = HealthModel(provider: CalmCampusApp.healthProvider())

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(settings)
                .environment(health)
                .environment(\.locale, settings.language.locale)
        }
        .modelContainer(for: WeeklyAnswer.self)
        .onChange(of: scenePhase) { _, phase in
            // Read again when the app comes to the front. Never asks for permission.
            guard phase == .active, settings.healthConnected else { return }
            Task { await health.refresh(connected: true) }
        }
    }

    /// Hosted unit tests never touch real Apple Health.
    private static func healthProvider() -> HealthSignalProvider {
        if ProcessInfo.processInfo.environment["XCTestConfigurationFilePath"] != nil {
            return NoHealthSignals()
        }
        return HealthKitSignals()
    }
}
