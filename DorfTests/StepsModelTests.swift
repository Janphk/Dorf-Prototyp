import Foundation
import Testing
@testable import Dorf

@MainActor
struct StepsModelTests {
    private let longAgo = Date(timeIntervalSince1970: 0)

    /// A fresh, empty settings store per test, so tests don't affect each other or the app.
    private func freshDefaults() -> UserDefaults {
        UserDefaults(suiteName: "DorfTests-\(UUID().uuidString)")!
    }

    @Test func showsStepsFromHealth() async {
        let model = StepsModel(health: FakeStepsService(steps: 1_234), defaults: freshDefaults())
        await model.refresh(since: longAgo)
        #expect(model.state == .loaded(todaySteps: 1_234, lifetimeSteps: 1_234))
    }

    @Test func zeroStepsIsNotAnError() async {
        let model = StepsModel(health: FakeStepsService(steps: 0), defaults: freshDefaults())
        await model.refresh(since: longAgo)
        #expect(model.state == .loaded(todaySteps: 0, lifetimeSteps: 0))
    }

    @Test func asksForPermissionBeforeReading() async {
        let fake = FakeStepsService()
        let model = StepsModel(health: fake, defaults: freshDefaults())
        await model.refresh(since: longAgo)
        #expect(fake.authorizationRequested)
    }

    @Test func deviceWithoutHealthShowsNotice() async {
        let fake = FakeStepsService(isAvailable: false)
        let model = StepsModel(health: fake, defaults: freshDefaults())
        await model.refresh(since: longAgo)
        #expect(model.state == .unavailable)
        #expect(fake.authorizationRequested == false)
    }

    @Test func failureShowsFriendlyErrorInsteadOfCrashing() async {
        let model = StepsModel(health: FakeStepsService(shouldFail: true), defaults: freshDefaults())
        await model.refresh(since: longAgo)
        #expect(model.state == .failed)
    }

    @Test func tryingAgainAfterAFailureWorks() async {
        let fake = FakeStepsService(steps: 500, shouldFail: true)
        let model = StepsModel(health: fake, defaults: freshDefaults())
        await model.refresh(since: longAgo)
        fake.shouldFail = false
        await model.refresh(since: longAgo)
        #expect(model.state == .loaded(todaySteps: 500, lifetimeSteps: 500))
    }

    @Test func readsTodayFromMidnightAndLifetimeFromStartDate() async throws {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = try #require(TimeZone(identifier: "Europe/Berlin"))
        let afternoon = try #require(calendar.date(from: DateComponents(year: 2026, month: 12, day: 17, hour: 15, minute: 30)))
        let midnight = try #require(calendar.date(from: DateComponents(year: 2026, month: 12, day: 17)))
        let startDate = try #require(calendar.date(from: DateComponents(year: 2026, month: 12, day: 1, hour: 9)))

        let fake = FakeStepsService()
        let model = StepsModel(health: fake, defaults: freshDefaults(), calendar: calendar, now: { afternoon })
        await model.refresh(since: startDate)

        #expect(fake.requestedStarts == [midnight, startDate])
        #expect(fake.requestedEnds == [afternoon, afternoon])
    }

    // MARK: - Demo mode

    @Test func demoModeIsOffOnARealIPhone() {
        let model = StepsModel(health: FakeStepsService(), demo: nil, defaults: freshDefaults())
        model.startDemo()
        #expect(model.canUseDemo == false)
        #expect(model.isDemo == false)
    }

    @Test func demoModeUsesSampleStepsInsteadOfHealth() async {
        let defaults = freshDefaults()
        let health = FakeStepsService(shouldFail: true)
        let model = StepsModel(health: health, demo: DemoStepsService(defaults: defaults), defaults: defaults)

        model.startDemo()
        await model.refresh(since: longAgo)

        let start = DemoStepsService.startingSteps
        #expect(model.state == .loaded(todaySteps: start, lifetimeSteps: start))
        #expect(health.authorizationRequested == false)
    }

    @Test func addingDemoStepsRaisesTheNumber() async {
        let defaults = freshDefaults()
        let model = StepsModel(health: FakeStepsService(), demo: DemoStepsService(defaults: defaults), defaults: defaults)

        model.startDemo()
        model.addDemoSteps(1_000)
        await model.refresh(since: longAgo)

        let expected = DemoStepsService.startingSteps + 1_000
        #expect(model.state == .loaded(todaySteps: expected, lifetimeSteps: expected))
    }

    @Test func demoModeIsRememberedAfterRestart() {
        let defaults = freshDefaults()
        let first = StepsModel(health: FakeStepsService(), demo: DemoStepsService(defaults: defaults), defaults: defaults)
        first.startDemo()

        let afterRestart = StepsModel(health: FakeStepsService(), demo: DemoStepsService(defaults: defaults), defaults: defaults)
        #expect(afterRestart.isDemo)
    }

    @Test func leavingDemoModeGoesBackToHealth() async {
        let defaults = freshDefaults()
        let model = StepsModel(health: FakeStepsService(steps: 42), demo: DemoStepsService(defaults: defaults), defaults: defaults)

        model.startDemo()
        model.stopDemo()
        await model.refresh(since: longAgo)

        #expect(model.state == .loaded(todaySteps: 42, lifetimeSteps: 42))
    }
}
