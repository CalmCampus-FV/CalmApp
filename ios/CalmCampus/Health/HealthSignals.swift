import Foundation
import HealthKit

/// One day of Apple Health data, kept in memory only. nil always means "no data", never zero.
struct HealthDay: Equatable {
    let day: Date            // start of day
    var steps: Int?
    var asleepHours: Double? // the night that ended that morning
}

/// Source of the two optional Apple Health signals (sleep and steps). Behind a protocol so the
/// app and the tests can run without Apple Health. Read only: nothing is ever written to Health.
/// None of these methods throws or crashes; a failure looks the same as "no data".
protocol HealthSignalProvider {
    /// False on devices without Apple Health (for example some iPads).
    var isAvailable: Bool { get }
    /// True while iOS has not shown its permission sheet for our two types yet.
    func needsAuthorizationRequest() async -> Bool
    /// Shows the system sheet if iOS still needs to ask. Only ever called from a button tap.
    func requestAccess() async
    /// One entry per day for the last `days` full days, ending yesterday. Today is left out
    /// because its steps are still partial.
    func dailySummaries(days: Int) async -> [HealthDay]
}

/// Reads only steps and sleep: exercise minutes are too patchy without an Apple Watch.
///
/// For read only types iOS deliberately does not tell the app whether access was denied: a
/// denied type simply returns no samples. So "denied" and "no data" cannot be told apart, and
/// the UI must treat them the same.
final class HealthKitSignals: HealthSignalProvider {
    private let store = HKHealthStore()
    private let steps = HKQuantityType(.stepCount)
    private let sleep = HKCategoryType(.sleepAnalysis)
    private var readTypes: Set<HKObjectType> { [steps, sleep] }

    var isAvailable: Bool { HKHealthStore.isHealthDataAvailable() }

    func needsAuthorizationRequest() async -> Bool {
        guard isAvailable else { return false }
        let status = try? await store.statusForAuthorizationRequest(toShare: [], read: readTypes)
        return status == .shouldRequest
    }

    func requestAccess() async {
        guard isAvailable else { return }
        try? await store.requestAuthorization(toShare: [], read: readTypes)
    }

    func dailySummaries(days: Int) async -> [HealthDay] {
        guard isAvailable, days > 0 else { return [] }
        let calendar = Calendar.current
        let end = calendar.startOfDay(for: .now) // start of today: today is left out
        guard let start = calendar.date(byAdding: .day, value: -days, to: end) else { return [] }
        let range = HKQuery.predicateForSamples(withStart: start, end: end)

        var byDay: [Date: HealthDay] = [:]
        for offset in 0..<days {
            if let day = calendar.date(byAdding: .day, value: offset, to: start) {
                byDay[day] = HealthDay(day: day)
            }
        }

        let stepsQuery = HKStatisticsCollectionQueryDescriptor(
            predicate: .quantitySample(type: steps, predicate: range),
            options: .cumulativeSum, anchorDate: start, intervalComponents: DateComponents(day: 1))
        if let collection = try? await stepsQuery.result(for: store) {
            collection.enumerateStatistics(from: start, to: end) { stats, _ in
                if let sum = stats.sumQuantity() {
                    byDay[stats.startDate]?.steps = Int(sum.doubleValue(for: .count()))
                }
            }
        }

        let sleepQuery = HKSampleQueryDescriptor(
            predicates: [.categorySample(type: sleep, predicate: range)],
            sortDescriptors: [SortDescriptor(\.startDate)])
        if let samples = try? await sleepQuery.result(for: store) {
            let asleep = Set(HKCategoryValueSleepAnalysis.allAsleepValues.map(\.rawValue))
            let segments = samples.filter { asleep.contains($0.value) }.map {
                SleepSegment(day: calendar.startOfDay(for: $0.endDate),
                             source: $0.sourceRevision.source.bundleIdentifier,
                             hours: $0.endDate.timeIntervalSince($0.startDate) / 3600)
            }
            // A night that ends this morning belongs to today and is left out with it.
            for (day, hours) in SleepSegment.nightlyTotals(segments) where byDay[day] != nil {
                byDay[day]?.asleepHours = hours
            }
        }

        return byDay.values.sorted { $0.day < $1.day }
    }
}

/// For previews, unit tests and devices without Apple Health: no data at all.
struct NoHealthSignals: HealthSignalProvider {
    var isAvailable: Bool { false }
    func needsAuthorizationRequest() async -> Bool { false }
    func requestAccess() async {}
    func dailySummaries(days: Int) async -> [HealthDay] { [] }
}
