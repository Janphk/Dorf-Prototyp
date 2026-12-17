import Foundation
import HealthKit

/// Reads steps from Apple Health. Read-only: the app never writes anything to Health.
final class HealthKitStepsService: StepsService {
    private let store = HKHealthStore()
    private let stepType = HKQuantityType(.stepCount)

    var isAvailable: Bool {
        HKHealthStore.isHealthDataAvailable()
    }

    func requestAuthorization() async throws {
        try await store.requestAuthorization(toShare: [], read: [stepType])
    }

    func steps(from start: Date, to end: Date) async throws -> Int {
        let predicate = HKQuery.predicateForSamples(withStart: start, end: end)
        let query = HKStatisticsQueryDescriptor(
            predicate: HKSamplePredicate.quantitySample(type: stepType, predicate: predicate),
            options: .cumulativeSum
        )

        do {
            let statistics: HKStatistics? = try await query.result(for: store)
            let total = statistics?.sumQuantity()?.doubleValue(for: .count()) ?? 0
            return Int(total)
        } catch let error as HKError where error.code == .errorNoData {
            // No steps recorded in this time span: that simply means 0 steps.
            return 0
        }
    }
}
