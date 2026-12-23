import SwiftData
import SwiftUI

@main
struct DorfApp: App {
    @State private var stepsModel = DorfApp.makeStepsModel()

    var body: some Scene {
        WindowGroup {
            HomeView(model: stepsModel)
        }
        .modelContainer(for: [GameState.self, PlacedBuilding.self])
    }

    /// Real Apple Health on an iPhone. In the simulator, demo mode with sample steps is offered too.
    /// While the automatic tests run, a pretend step counter is used.
    private static func makeStepsModel() -> StepsModel {
        let isRunningTests = ProcessInfo.processInfo.environment["XCTestConfigurationFilePath"] != nil
        if isRunningTests {
            return StepsModel(health: FakeStepsService())
        }

        #if targetEnvironment(simulator)
        let demo: DemoStepsService? = DemoStepsService()
        #else
        let demo: DemoStepsService? = nil
        #endif

        return StepsModel(health: HealthKitStepsService(), demo: demo)
    }
}
