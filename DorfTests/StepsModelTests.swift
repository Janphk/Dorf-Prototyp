import Foundation
import Testing
@testable import Dorf

@MainActor
struct StepsModelTests {
    @Test func showsTodaysStepsFromHealth() async {
        let model = StepsModel(service: FakeStepsService(steps: 1_234))
        await model.refresh()
        #expect(model.state == .loaded(todaySteps: 1_234))
    }

    @Test func zeroStepsIsNotAnError() async {
        let model = StepsModel(service: FakeStepsService(steps: 0))
        await model.refresh()
        #expect(model.state == .loaded(todaySteps: 0))
    }

    @Test func asksForPermissionBeforeReading() async {
        let fake = FakeStepsService()
        let model = StepsModel(service: fake)
        await model.refresh()
        #expect(fake.authorizationRequested)
    }

    @Test func deviceWithoutHealthShowsNotice() async {
        let fake = FakeStepsService(isAvailable: false)
        let model = StepsModel(service: fake)
        await model.refresh()
        #expect(model.state == .unavailable)
        #expect(fake.authorizationRequested == false)
    }

    @Test func failureShowsFriendlyErrorInsteadOfCrashing() async {
        let model = StepsModel(service: FakeStepsService(shouldFail: true))
        await model.refresh()
        #expect(model.state == .failed)
    }

    @Test func tryingAgainAfterAFailureWorks() async {
        let fake = FakeStepsService(steps: 500, shouldFail: true)
        let model = StepsModel(service: fake)
        await model.refresh()
        fake.shouldFail = false
        await model.refresh()
        #expect(model.state == .loaded(todaySteps: 500))
    }

    @Test func countsOnlyStepsSinceMidnight() async throws {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = try #require(TimeZone(identifier: "Europe/Berlin"))
        let afternoon = try #require(calendar.date(from: DateComponents(year: 2026, month: 12, day: 17, hour: 15, minute: 30)))
        let midnight = try #require(calendar.date(from: DateComponents(year: 2026, month: 12, day: 17)))

        let fake = FakeStepsService()
        let model = StepsModel(service: fake, calendar: calendar, now: { afternoon })
        await model.refresh()

        #expect(fake.lastRequestedStart == midnight)
        #expect(fake.lastRequestedEnd == afternoon)
    }
}
