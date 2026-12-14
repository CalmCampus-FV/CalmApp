import Foundation

/// Turns Apple Health numbers into short, rounded, localised text. Pure and testable.
enum HealthFormat {
    /// "6 h 45 min", rounded to the nearest 5 minutes.
    static func sleep(hours: Double, language: AppLanguage) -> String {
        let minutes = Int((hours * 60 / 5).rounded()) * 5
        return String(format: S.healthHoursMinutes.text(language), locale: language.locale,
                      minutes / 60, minutes % 60)
    }

    /// "7,210" in English, rounded to the nearest ten, with the language's thousands separator.
    static func steps(_ count: Double, language: AppLanguage) -> String {
        let rounded = Int((count / 10).rounded()) * 10
        let formatter = NumberFormatter()
        formatter.locale = language.locale
        formatter.numberStyle = .decimal
        formatter.usesGroupingSeparator = true
        formatter.maximumFractionDigits = 0
        return formatter.string(from: NSNumber(value: rounded)) ?? String(rounded)
    }

    static func relation(_ relation: WeekPicture.Relation) -> S {
        switch relation {
        case .lower: .healthLower
        case .about: .healthAbout
        case .higher: .healthHigher
        }
    }

    static func relation(_ relation: WeekPicture.Relation, for metric: HealthMetric) -> S {
        guard metric == .stateOfMind else { return self.relation(relation) }
        switch relation {
        case .lower: return .healthMoodLower
        case .about: return .healthAbout
        case .higher: return .healthMoodHigher
        }
    }

    /// The sentence a value sits in, for example "Steps: about %@ a day".
    static func line(_ metric: HealthMetric) -> S {
        switch metric {
        case .sleep: .healthSleepLine
        case .steps: .healthStepsLine
        case .distance: .healthDistanceLine
        case .exercise: .healthExerciseLine
        case .activeEnergy: .healthEnergyLine
        case .daylight: .healthDaylightLine
        case .mindful: .healthMindfulLine
        case .heartRate: .healthHeartRateLine
        case .restingHeartRate: .healthRestingLine
        case .heartRateVariability: .healthVariabilityLine
        case .respiratoryRate: .healthRespiratoryLine
        case .stateOfMind: .healthMoodLine
        }
    }

    static func usualLine(_ metric: HealthMetric) -> S {
        metric == .stateOfMind ? .healthMoodUsualLine : .healthUsualLine
    }

    /// One value, rounded and with its unit, in the person's language.
    static func value(_ metric: HealthMetric, _ value: Double, language: AppLanguage) -> String {
        func unit(_ key: S, _ number: String) -> String {
            String(format: key.text(language), locale: language.locale, number)
        }
        switch metric {
        case .sleep: return sleep(hours: value, language: language)
        case .steps: return steps(value, language: language)
        case .distance: return distance(kilometres: value, language: language)
        case .exercise, .daylight, .mindful:
            return unit(.healthMinutes, number(value.rounded(), fractionDigits: 0, language: language))
        case .activeEnergy:
            return unit(.healthKilocalories, number(value.rounded(), fractionDigits: 0, language: language))
        case .heartRate, .restingHeartRate:
            return unit(.healthBeatsPerMinute, number(value.rounded(), fractionDigits: 0, language: language))
        case .heartRateVariability:
            return unit(.healthMilliseconds, number(value.rounded(), fractionDigits: 0, language: language))
        case .respiratoryRate:
            return unit(.healthBreathsPerMinute, number(value.rounded(), fractionDigits: 0, language: language))
        case .stateOfMind:
            return mood(valence: value).text(language)
        }
    }

    /// Kilometres, or miles where the iPhone's region uses them (United States, United Kingdom).
    static func distance(kilometres: Double, language: AppLanguage,
                         region: String? = Locale.current.region?.identifier) -> String {
        if let region, ["US", "GB", "LR", "MM"].contains(region) {
            return String(format: S.healthMiles.text(language), locale: language.locale,
                          number(kilometres / 1.609344, fractionDigits: 1, language: language))
        }
        return String(format: S.healthKilometres.text(language), locale: language.locale,
                      number(kilometres, fractionDigits: 1, language: language))
    }

    /// Apple's seven valence classes, from very unpleasant to very pleasant: -1 to 1 cut into
    /// seven equal parts.
    static func mood(valence: Double) -> S {
        let labels: [S] = [.healthMood1, .healthMood2, .healthMood3, .healthMood4, .healthMood5, .healthMood6, .healthMood7]
        let index = Int(((min(max(valence, -1), 1) + 1) / 2 * 7).rounded(.down))
        return labels[min(index, labels.count - 1)]
    }

    static func number(_ value: Double, fractionDigits: Int, language: AppLanguage) -> String {
        let formatter = NumberFormatter()
        formatter.locale = language.locale
        formatter.numberStyle = .decimal
        formatter.usesGroupingSeparator = true
        formatter.minimumFractionDigits = fractionDigits
        formatter.maximumFractionDigits = fractionDigits
        return formatter.string(from: NSNumber(value: value)) ?? String(value)
    }
}

extension HealthMetric {
    /// The short name shown on a Health row.
    var name: S {
        switch self {
        case .sleep: .healthNameSleep
        case .steps: .healthNameSteps
        case .distance: .healthNameDistance
        case .exercise: .healthNameExercise
        case .activeEnergy: .healthNameEnergy
        case .daylight: .healthNameDaylight
        case .mindful: .healthNameMindful
        case .heartRate: .healthNameHeartRate
        case .restingHeartRate: .healthNameResting
        case .heartRateVariability: .healthNameVariability
        case .respiratoryRate: .healthNameRespiratory
        case .stateOfMind: .healthNameMood
        }
    }

    /// What the number is per, shown under the value.
    var period: S {
        switch self {
        case .sleep: .healthPerNight
        case .mindful: .healthPerSession
        case .steps, .distance, .exercise, .activeEnergy, .daylight: .healthPerDay
        case .heartRate, .restingHeartRate, .heartRateVariability, .respiratoryRate, .stateOfMind: .healthOnAverage
        }
    }

    /// An SF Symbol close to the one Apple Health uses.
    var symbol: String {
        switch self {
        case .sleep: "bed.double.fill"
        case .steps: "figure.walk"
        case .distance: "figure.run"
        case .exercise: "stopwatch.fill"
        case .activeEnergy: "flame.fill"
        case .daylight: "sun.max.fill"
        case .mindful: "brain.head.profile"
        case .heartRate: "heart.fill"
        case .restingHeartRate: "heart.circle.fill"
        case .heartRateVariability: "waveform.path.ecg"
        case .respiratoryRate: "lungs.fill"
        case .stateOfMind: "face.smiling"
        }
    }
}
