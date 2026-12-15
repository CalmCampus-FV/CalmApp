import Foundation

/// Which app this build is. CalmCampus is the student app; CalmTeams by CalmCampus is the app
/// for people at work, built from the same code with the CALMTEAMS flag (see project.yml).
/// The check-in, Apple Health, storage and privacy rules are the same in both: only the
/// wording, the name and where support comes from (an institution, or the person's company) differ.
enum Product: Equatable {
    case campus, teams

    #if CALMTEAMS
    static let current = Product.teams
    #else
    static let current = Product.campus
    #endif

    var name: String {
        switch self {
        case .campus: "CalmCampus"
        case .teams: "CalmTeams"
        }
    }
}
