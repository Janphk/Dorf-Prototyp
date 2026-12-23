import Foundation

/// A pretend step counter with sample numbers, used in previews and tests.
final class FakeStepsService: StepsService {
    struct FakeError: Error {}

    var isAvailable: Bool
    var stepsToReturn: Int
    var shouldFail: Bool

    /// Remembers what the app asked for, so tests can check it.
    private(set) var authorizationRequested = false
    private(set) var requestedStarts: [Date] = []
    private(set) var requestedEnds: [Date] = []

    init(isAvailable: Bool = true, steps: Int = 4_250, shouldFail: Bool = false) {
        self.isAvailable = isAvailable
        self.stepsToReturn = steps
        self.shouldFail = shouldFail
    }

    func requestAuthorization() async throws {
        authorizationRequested = true
        if shouldFail { throw FakeError() }
    }

    func steps(from start: Date, to end: Date) async throws -> Int {
        requestedStarts.append(start)
        requestedEnds.append(end)
        if shouldFail { throw FakeError() }
        return stepsToReturn
    }
}
