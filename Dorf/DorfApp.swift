import SwiftUI

@main
struct DorfApp: App {
    @State private var stepsModel = StepsModel(service: DorfApp.makeStepsService())

    var body: some Scene {
        WindowGroup {
            HomeView(model: stepsModel)
        }
    }

    /// Uses real Apple Health data, except while the automatic tests are running.
    private static func makeStepsService() -> StepsService {
        let isRunningTests = ProcessInfo.processInfo.environment["XCTestConfigurationFilePath"] != nil
        return isRunningTests ? FakeStepsService() : HealthKitStepsService()
    }
}
