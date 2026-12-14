import XCTest
@testable import CalmCampus

final class WeekPictureTests: XCTestCase {
    private let calendar = HealthFixtures.calendar
    private let now = HealthFixtures.now
    private func make(_ days: [HealthDay]) -> WeekPicture { WeekPicture.make(days: days, now: now, calendar: calendar) }
    private func day(_ offset: Int) -> Date { HealthFixtures.day(offset) }

    func testNormalWeekIsAboutUsual() {
        let picture = make(HealthFixtures.days(week: 7, 8000, usual: 7, 8000))
        XCTAssertEqual(picture.sleep, .init(thisWeek: 7, usual: 7, relation: .about))
        XCTAssertEqual(picture.steps, .init(thisWeek: 8000, usual: 8000, relation: .about))
    }

    func testLowerWeek() {
        let picture = make(HealthFixtures.days(week: 5, 3000, usual: 7.5, 8000))
        XCTAssertEqual(picture.sleep?.relation, .lower)
        XCTAssertEqual(picture.steps?.relation, .lower)
        XCTAssertEqual(picture.steps?.thisWeek, 3000)
        XCTAssertEqual(picture.steps?.usual, 8000)
    }

    func testHigherWeek() {
        let picture = make(HealthFixtures.days(week: 9, 12000, usual: 7, 8000))
        XCTAssertEqual(picture.sleep?.relation, .higher)
        XCTAssertEqual(picture.steps?.relation, .higher)
    }

    func testBoundariesReadAsAbout() {
        XCTAssertEqual(make(HealthFixtures.days(week: nil, 8500, usual: nil, 10000)).steps?.relation, .about)
        XCTAssertEqual(make(HealthFixtures.days(week: nil, 11500, usual: nil, 10000)).steps?.relation, .about)
        XCTAssertEqual(make(HealthFixtures.days(week: nil, 8499, usual: nil, 10000)).steps?.relation, .lower)
        XCTAssertEqual(make(HealthFixtures.days(week: nil, 11501, usual: nil, 10000)).steps?.relation, .higher)
        XCTAssertEqual(WeekPicture.relation(0.85, 1), .about)
        XCTAssertEqual(WeekPicture.relation(1.15, 1), .about)
        XCTAssertEqual(WeekPicture.tolerance, 0.15)
    }

    func testUsualOfZeroGivesNoRelation() {
        XCTAssertNil(WeekPicture.relation(5, 0))
        let picture = make(HealthFixtures.days(week: nil, 4000, usual: nil, 0))
        XCTAssertEqual(picture.steps?.usual, 0)
        XCTAssertNil(picture.steps?.relation)
    }

    func testEmptyInputGivesNothing() {
        let picture = make([])
        XCTAssertTrue(picture.metrics.isEmpty)
        XCTAssertTrue(picture.daily.isEmpty)
    }

    func testFewerThanFourDaysInTheWeekHidesThatMetric() {
        var days = HealthFixtures.days(week: 7, 8000, usual: 7, 8000)
        for back in 1...4 { days[back - 1].asleepHours = nil } // 3 sleep days left this week
        let picture = make(days)
        XCTAssertNil(picture.sleep)
        XCTAssertNotNil(picture.steps)
    }

    func testOnlySleepPresentGivesOnlySleep() {
        let picture = make(HealthFixtures.days(week: 7, nil, usual: 7, nil))
        XCTAssertNotNil(picture.sleep)
        XCTAssertNil(picture.steps)
    }

    func testFewerThanSevenUsualDaysGivesNoComparison() {
        XCTAssertEqual(WeekPicture.minimumUsualDays, 7)
        let week = (1...7).map { HealthDay(day: day(-$0), steps: 8000, asleepHours: 7) }
        let usual = (8...13).map { HealthDay(day: day(-$0), steps: 8000, asleepHours: 7) } // 6 days
        let picture = make(week + usual)
        XCTAssertEqual(picture.sleep, .init(thisWeek: 7, usual: nil, relation: nil))
        XCTAssertEqual(picture.steps, .init(thisWeek: 8000, usual: nil, relation: nil))
    }

    func testMissingDaysAreNeverZero() {
        // Four real days at 8000 and three missing days: the week is 8000, not dragged down.
        var days = HealthFixtures.days(week: nil, 8000, usual: nil, 8000)
        for back in 1...3 { days[back - 1].steps = nil }
        for back in 8...20 { days[back - 1].steps = nil } // 8 usual days left
        let picture = make(days)
        XCTAssertEqual(picture.steps, .init(thisWeek: 8000, usual: 8000, relation: .about))
        // Absent days (no entry at all) behave the same.
        let sparse = [1, 3, 5, 7].map { HealthDay(day: day(-$0), steps: 8000, asleepHours: nil) }
            + (8...15).map { HealthDay(day: day(-$0), steps: 8000, asleepHours: nil) }
        XCTAssertEqual(make(sparse).steps?.thisWeek, 8000)
    }

    func testWeekIsTheDailyAverageLikeAppleHealth() {
        var days = HealthFixtures.days(week: nil, 8000, usual: nil, 8000)
        days[0].steps = 15000 // yesterday
        days[1].steps = 1000
        let picture = make(days)
        XCTAssertEqual(picture.steps?.thisWeek, 8000)
        days[0].steps = 22000
        XCTAssertEqual(try XCTUnwrap(make(days).steps?.thisWeek), 9000, accuracy: 0.001)
        XCTAssertEqual(make(days).steps?.relation, .about)
    }

    func testDailyValuesAreKeptOldestFirstWithGaps() {
        var days = HealthFixtures.days(week: nil, 8000, usual: nil, 8000)
        days[0].steps = 9100 // yesterday
        days[6].steps = nil  // seven days ago
        let picture = make(days)
        let daily = picture.daily[.steps] ?? []
        XCTAssertEqual(daily.count, 7)
        XCTAssertNil(daily.first ?? 0)
        XCTAssertEqual(daily.last ?? nil, 9100)
        XCTAssertEqual(picture.windowStart, day(-7))
        XCTAssertNil(picture.daily[.heartRate], "no bars for a metric that is not shown")
    }

    func testTodaysPartialDayIsIgnored() {
        var days = HealthFixtures.days(week: nil, 8000, usual: nil, 8000)
        days.append(HealthDay(day: HealthFixtures.today, steps: 100, asleepHours: 2))
        let picture = make(days)
        XCTAssertEqual(picture.steps?.thisWeek, 8000)
        XCTAssertNil(picture.sleep)
    }

    func testDaysOlderThanTheUsualAreIgnored() {
        let old = (29...40).map { HealthDay(day: day(-$0), steps: 100, asleepHours: 1) }
        let picture = make(HealthFixtures.days(week: 7, 8000, usual: 7, 8000) + old)
        XCTAssertEqual(picture.steps?.usual, 8000)
        XCTAssertEqual(picture.sleep?.usual, 7)
    }

    func testSeveralSleepSourcesOnOneNightAreNotDoubleCounted() {
        let night = day(-1)
        let totals = SleepSegment.nightlyTotals([
            SleepSegment(day: night, source: "com.whoop", hours: 4),
            SleepSegment(day: night, source: "com.whoop", hours: 3),
            SleepSegment(day: night, source: "com.apple.health", hours: 6.5),
        ])
        XCTAssertEqual(totals[night], 7)
        var days = HealthFixtures.days(week: 7, nil, usual: 7, nil)
        days[0].asleepHours = totals[night]
        XCTAssertEqual(make(days).sleep?.thisWeek, 7)
    }

    func testFormatting() {
        XCTAssertEqual(HealthFormat.sleep(hours: 6 + 40.0 / 60, language: .en), "6 h 40 min")
        XCTAssertEqual(HealthFormat.sleep(hours: 7.02, language: .nl), "7 u 00 min")
        XCTAssertEqual(HealthFormat.sleep(hours: 7 + 47.0 / 60, language: .fr), "7 h 45 min")
        XCTAssertEqual(HealthFormat.steps(7212, language: .en), "7,210")
        XCTAssertEqual(HealthFormat.steps(7212, language: .nl), "7.210")
        XCTAssertTrue(HealthFormat.steps(7212, language: .fr).hasSuffix("210"))
        XCTAssertEqual(HealthFormat.distance(kilometres: 5.04, language: .en, region: "BE"), "5.0 km")
        XCTAssertEqual(HealthFormat.distance(kilometres: 5.04, language: .nl, region: "NL"), "5,0 km")
        XCTAssertEqual(HealthFormat.distance(kilometres: 8.0467, language: .en, region: "US"), "5.0 mi")
        XCTAssertEqual(HealthFormat.value(.activeEnergy, 432.4, language: .en), "432 kcal")
        XCTAssertFalse(HealthFormat.steps(7212, language: .fr).contains(","))
    }

    // MARK: The wider Apple Health set

    /// 28 days ending yesterday with one value for the week and one for the usual.
    private func days(_ metric: HealthMetric, week: Double, usual: Double) -> [HealthDay] {
        (1...28).map { HealthDay(day: day(-$0), values: [metric: $0 <= 7 ? week : usual]) }
    }

    func testEveryMetricIsComparedOnItsOwn() {
        for metric in HealthMetric.allCases where metric != .stateOfMind {
            let picture = make(days(metric, week: 50, usual: 100))
            XCTAssertEqual(picture.metrics[metric]?.relation, .lower, "\(metric)")
            XCTAssertEqual(picture.metrics.count, 1, "\(metric) leaked into other metrics")
        }
    }

    func testRestingHeartRateOnlyIsReady() {
        let picture = make(days(.restingHeartRate, week: 60, usual: 60))
        XCTAssertNil(picture.sleep)
        XCTAssertEqual(picture.metrics[.restingHeartRate], .init(thisWeek: 60, usual: 60, relation: .about))
        XCTAssertEqual(picture.shown.map(\.metric), [.restingHeartRate])
    }

    func testStateOfMindComparesByDifference() {
        // A ratio would break around zero and for negative valence.
        XCTAssertEqual(make(days(.stateOfMind, week: -0.1, usual: 0.1)).metrics[.stateOfMind]?.relation, .lower)
        XCTAssertEqual(make(days(.stateOfMind, week: 0.05, usual: 0)).metrics[.stateOfMind]?.relation, .about)
        XCTAssertEqual(make(days(.stateOfMind, week: -0.2, usual: -0.6)).metrics[.stateOfMind]?.relation, .higher)
        XCTAssertEqual(WeekPicture.differenceRelation(0.15, 0), .about)
    }

    func testShownKeepsDisplayOrder() {
        let mixed = (1...28).map {
            HealthDay(day: day(-$0), values: [.stateOfMind: 0.2, .steps: 8000, .heartRate: 70, .sleep: 7])
        }
        XCTAssertEqual(make(mixed).shown.map(\.metric), [.sleep, .steps, .heartRate, .stateOfMind])
    }

    func testMoodClasses() {
        XCTAssertEqual(HealthFormat.mood(valence: -1), .healthMood1)
        XCTAssertEqual(HealthFormat.mood(valence: 0), .healthMood4)
        XCTAssertEqual(HealthFormat.mood(valence: 0.2), .healthMood5)
        XCTAssertEqual(HealthFormat.mood(valence: 1), .healthMood7)
        XCTAssertEqual(HealthFormat.mood(valence: 3), .healthMood7)
    }

    func testFormattingOfTheWiderSet() {
        XCTAssertEqual(HealthFormat.distance(kilometres: 5.24, language: .en, region: "IE"), "5.2 km")
        XCTAssertEqual(HealthFormat.distance(kilometres: 5.24, language: .nl, region: "BE"), "5,2 km")
        XCTAssertEqual(HealthFormat.value(.exercise, 31.6, language: .en), "32 min")
        XCTAssertEqual(HealthFormat.value(.activeEnergy, 436, language: .en), "436 kcal")
        XCTAssertEqual(HealthFormat.value(.restingHeartRate, 58.4, language: .en), "58 beats a minute")
        XCTAssertEqual(HealthFormat.value(.heartRateVariability, 41.7, language: .fr), "42 ms")
        XCTAssertEqual(HealthFormat.value(.respiratoryRate, 14.2, language: .nl), "14 ademhalingen per minuut")
        XCTAssertEqual(HealthFormat.value(.stateOfMind, 0.5, language: .en), "pleasant")
        for metric in HealthMetric.allCases {
            XCTAssertTrue(S.allCases.contains(HealthFormat.line(metric)))
        }
    }
}
