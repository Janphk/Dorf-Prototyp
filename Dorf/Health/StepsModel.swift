import Foundation
import Observation

/// Keeps track of today's steps for the screen.
/// It contains no UI code, so it can be tested on its own.
@MainActor
@Observable
final class StepsModel {
    enum State: Equatable {
        /// Still asking Apple Health.
        case loading
        /// This device has no Apple Health (for example an iPad).
        case unavailable
        /// Asking for permission or reading the steps went wrong.
        case failed
        /// Everything worked.
        case loaded(todaySteps: Int)
    }

    private(set) var state: State = .loading

    private let service: StepsService
    private let calendar: Calendar
    private let now: () -> Date

    init(
        service: StepsService,
        calendar: Calendar = .current,
        now: @escaping () -> Date = { Date() }
    ) {
        self.service = service
        self.calendar = calendar
        self.now = now
    }

    /// Asks for permission (only shows a dialog the first time) and reads today's steps.
    func refresh() async {
        guard service.isAvailable else {
            state = .unavailable
            return
        }

        do {
            try await service.requestAuthorization()
            let end = now()
            let startOfToday = calendar.startOfDay(for: end)
            let steps = try await service.steps(from: startOfToday, to: end)
            state = .loaded(todaySteps: max(0, steps))
        } catch {
            state = .failed
        }
    }
}
