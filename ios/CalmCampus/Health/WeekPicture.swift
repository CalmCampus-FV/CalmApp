import Foundation

/// The past 7 days of sleep and steps next to the person's own usual. Pure and testable.
/// It only describes numbers; it never feeds into the check-in result.
struct WeekPicture: Equatable {
    enum Relation: Equatable { case lower, about, higher }

    struct Metric: Equatable {
        var thisWeek: Double
        var usual: Double?
        var relation: Relation?
    }

    var sleep: Metric?
    var steps: Metric?

    /// Days in "this week": the 7 full days ending yesterday.
    static let windowDays = 7
    /// Days in "usual": the 21 days before that window.
    static let usualDays = 21
    /// Everything `make` looks at.
    static var daysNeeded: Int { windowDays + usualDays }
    /// A week needs this many days with a real value, else the metric is not shown.
    static let minimumWindowDays = 4
    /// The usual needs this many days with a real value, else there is no comparison.
    static let minimumUsualDays = 7
    /// Within 15 percent of the usual reads as "about your usual".
    static let tolerance = 0.15

    static func make(days: [HealthDay], now: Date, calendar: Calendar) -> WeekPicture {
        let today = calendar.startOfDay(for: now)
        guard let windowStart = calendar.date(byAdding: .day, value: -windowDays, to: today),
              let usualStart = calendar.date(byAdding: .day, value: -usualDays, to: windowStart)
        else { return WeekPicture() }

        // One entry per calendar day; the first one wins if a day appears twice.
        var byDay: [Date: HealthDay] = [:]
        for day in days {
            let key = calendar.startOfDay(for: day.day)
            if byDay[key] == nil { byDay[key] = day }
        }
        let window = byDay.filter { $0.key >= windowStart && $0.key < today }.map(\.value)
        let usual = byDay.filter { $0.key >= usualStart && $0.key < windowStart }.map(\.value)

        return WeekPicture(
            sleep: metric(window.compactMap(\.asleepHours), usual.compactMap(\.asleepHours)),
            steps: metric(window.compactMap(\.steps).map(Double.init), usual.compactMap(\.steps).map(Double.init)))
    }

    /// Missing days are simply absent from these arrays: they are never counted as zero.
    static func metric(_ week: [Double], _ usualValues: [Double]) -> Metric? {
        guard week.count >= minimumWindowDays, let thisWeek = median(week) else { return nil }
        guard usualValues.count >= minimumUsualDays, let usual = median(usualValues) else {
            return Metric(thisWeek: thisWeek, usual: nil, relation: nil)
        }
        return Metric(thisWeek: thisWeek, usual: usual, relation: relation(thisWeek, usual))
    }

    static func relation(_ thisWeek: Double, _ usual: Double) -> Relation? {
        guard usual > 0 else { return nil }
        let ratio = thisWeek / usual
        // A small epsilon so values exactly on the 0.85 and 1.15 boundaries read as "about".
        let epsilon = 1e-9
        if ratio < 1 - tolerance - epsilon { return .lower }
        if ratio > 1 + tolerance + epsilon { return .higher }
        return .about
    }

    /// The median, so one very long walk or one short night does not distort the picture.
    static func median(_ values: [Double]) -> Double? {
        guard !values.isEmpty else { return nil }
        let sorted = values.sorted()
        let mid = sorted.count / 2
        return sorted.count.isMultiple(of: 2) ? (sorted[mid - 1] + sorted[mid]) / 2 : sorted[mid]
    }
}
