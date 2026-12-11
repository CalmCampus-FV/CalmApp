import Foundation

/// The Apple Health data CalmCampus reads, in the order the app shows it. Each one is shown on
/// screen next to the person's own usual; Apple only allows reading what the app shows.
/// Adding one here changes what the app reads: update the privacy policy (CalmDocs) first.
enum HealthMetric: String, CaseIterable, Hashable {
    case sleep, steps, distance, exercise, activeEnergy, daylight, mindful
    case heartRate, restingHeartRate, heartRateVariability, respiratoryRate
    case stateOfMind

    /// How "this week" is compared with the usual. Most values compare as a ratio; State of
    /// Mind valence runs from -1 to 1, so it compares by difference.
    enum Comparison { case ratio, difference }

    var comparison: Comparison { self == .stateOfMind ? .difference : .ratio }
}
