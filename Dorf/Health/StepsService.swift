import Foundation

/// Anything that can tell the app how many steps were walked.
///
/// The real app uses `HealthKitStepsService` (Apple Health).
/// Previews and tests use `FakeStepsService` with sample numbers,
/// so they never need real Health data.
protocol StepsService {
    /// `false` on devices without Apple Health (for example most iPads).
    var isAvailable: Bool { get }

    /// Asks the user once for permission to read steps.
    /// Calling it again later is harmless: iOS only shows the dialog the first time.
    func requestAuthorization() async throws

    /// Total steps walked between `start` and `end`.
    func steps(from start: Date, to end: Date) async throws -> Int
}
