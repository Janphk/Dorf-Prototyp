import Foundation

/// Made-up steps for trying the app in the simulator without Apple Health.
/// The number is remembered between launches, and the "+1,000 steps" button adds to it.
final class DemoStepsService: StepsService {
    static let startingSteps = 5_000
    private static let storageKey = "demoSteps"

    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    var isAvailable: Bool { true }

    private(set) var totalSteps: Int {
        get { defaults.object(forKey: Self.storageKey) as? Int ?? Self.startingSteps }
        set { defaults.set(newValue, forKey: Self.storageKey) }
    }

    func addSteps(_ steps: Int) {
        totalSteps += max(0, steps)
    }

    func requestAuthorization() async throws {
        // Nothing to ask for: these steps are made up.
    }

    func steps(from start: Date, to end: Date) async throws -> Int {
        // In demo mode all sample steps count as "today" and "since the start".
        totalSteps
    }
}
