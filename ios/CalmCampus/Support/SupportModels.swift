import Foundation

/// A string in the three app languages. `fr` is optional because the copied support
/// service text only exists in Dutch and English; French falls back to English.
struct LocalizedText: Equatable {
    let en: String
    let nl: String
    var fr: String? = nil

    func resolve(_ language: AppLanguage) -> String {
        switch language {
        case .en: en
        case .nl: nl
        case .fr: fr ?? en
        }
    }

    var allValues: [String] { [en, nl] + (fr.map { [$0] } ?? []) }
}

struct SupportService: Identifiable, Equatable {
    let id: String
    let name: LocalizedText
    let purpose: LocalizedText
    let note: LocalizedText?
    let link: LocalizedText?
    let email: String?
    let phone: String?
    let hours: LocalizedText?
}

struct EmergencyLine: Identifiable, Equatable {
    let id: String
    let number: String
    let tel: String
    let label: LocalizedText
    let detail: LocalizedText
}

struct Institution: Identifiable, Equatable {
    let id: String
    let name: LocalizedText
    let hint: LocalizedText?
    let advice: LocalizedText?
    let services: [SupportService]
    /// Result level id ("notice", "support", "care") to the service id that fits it best.
    let serviceForLevel: [String: String]
    let campusLines: [EmergencyLine]
    /// ISO region code of the country the institution is in.
    var country = "BE"
}

extension SupportData {
    /// Every institution the app knows, in every country.
    static var institutions: [Institution] { belgium + abroad }

    static func institution(id: String?) -> Institution? {
        guard let id else { return nil }
        return institutions.first { $0.id == id }
    }

    /// The institutions offered in one country, sorted by name in the app language.
    static func institutions(in country: String?, language: AppLanguage) -> [Institution] {
        institutions.filter { $0.country == country }
            .sorted { $0.name.resolve(language).localizedStandardCompare($1.name.resolve(language)) == .orderedAscending }
    }

    static func hasInstitutions(in country: String?) -> Bool {
        institutions.contains { $0.country == country }
    }
}
