import Foundation
import Observation

/// Keeps track of the steps for the screen: today's steps and all steps since the start date.
/// It contains no UI code, so it can be tested on its own.
@MainActor
@Observable
final class StepsModel {
    enum State: Equatable {
        /// Still asking for the steps.
        case loading
        /// This device has no Apple Health (for example an iPad).
        case unavailable
        /// Asking for permission or reading the steps went wrong.
        case failed
        /// Everything worked.
        case loaded(todaySteps: Int, lifetimeSteps: Int)
    }

    private static let demoFlagKey = "demoModeOn"

    private(set) var state: State = .loading
    /// `true` while the app uses made-up steps instead of Apple Health.
    private(set) var isDemo: Bool

    private let healthService: StepsService
    private let demoService: DemoStepsService?
    private let defaults: UserDefaults
    private let calendar: Calendar
    private let now: () -> Date

    /// - Parameter demo: the made-up step counter, or `nil` where demo mode isn't offered (real iPhones).
    init(
        health: StepsService,
        demo: DemoStepsService? = nil,
        defaults: UserDefaults = .standard,
        calendar: Calendar = .current,
        now: @escaping () -> Date = { Date() }
    ) {
        self.healthService = health
        self.demoService = demo
        self.defaults = defaults
        self.calendar = calendar
        self.now = now
        self.isDemo = demo != nil && defaults.bool(forKey: Self.demoFlagKey)
    }

    /// Whether the demo buttons should be shown at all.
    var canUseDemo: Bool { demoService != nil }

    private var activeService: StepsService {
        if isDemo, let demoService { return demoService }
        return healthService
    }

    /// Reads today's steps and all steps since `startDate`.
    /// Asks for permission first (iOS only shows that dialog the first time).
    func refresh(since startDate: Date) async {
        let service = activeService
        guard service.isAvailable else {
            state = .unavailable
            return
        }

        do {
            try await service.requestAuthorization()
            let end = now()
            let todaySteps = try await service.steps(from: calendar.startOfDay(for: end), to: end)
            let lifetimeSteps = try await service.steps(from: startDate, to: end)
            state = .loaded(todaySteps: max(0, todaySteps), lifetimeSteps: max(0, lifetimeSteps))
        } catch {
            state = .failed
        }
    }

    func startDemo() {
        guard canUseDemo else { return }
        isDemo = true
        defaults.set(true, forKey: Self.demoFlagKey)
    }

    func stopDemo() {
        isDemo = false
        defaults.set(false, forKey: Self.demoFlagKey)
    }

    func addDemoSteps(_ steps: Int) {
        guard isDemo else { return }
        demoService?.addSteps(steps)
    }
}
