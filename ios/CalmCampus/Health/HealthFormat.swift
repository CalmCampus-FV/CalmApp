import Foundation

/// Turns Apple Health numbers into short, rounded, localised text. Pure and testable.
enum HealthFormat {
    /// "6 h 40 min", rounded to the nearest 10 minutes.
    static func sleep(hours: Double, language: AppLanguage) -> String {
        let minutes = Int((hours * 60 / 10).rounded()) * 10
        return String(format: S.healthHoursMinutes.text(language), locale: language.locale,
                      minutes / 60, minutes % 60)
    }

    /// "7,200" in English, rounded to the nearest hundred, with the language's thousands separator.
    static func steps(_ count: Double, language: AppLanguage) -> String {
        let rounded = Int((count / 100).rounded()) * 100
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
}
