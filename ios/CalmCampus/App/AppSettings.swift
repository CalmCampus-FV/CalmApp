import Foundation
import Observation

/// Small on-device preferences, kept in UserDefaults. Nothing here is sent anywhere.
@Observable
final class AppSettings {
    private enum Key {
        static let language = "settings.language"
        static let institution = "settings.institution"
        static let country = "settings.country"
        static let welcomeSeen = "settings.welcomeSeen"
        static let reminder = "settings.reminder"
        static let health = "settings.health"
        static let all = [language, institution, country, welcomeSeen, reminder, health]
    }

    private let defaults: UserDefaults
    private let deviceLanguage: () -> AppLanguage
    private let deviceRegion: () -> String?

    /// nil means "follow the device".
    var languageOverride: AppLanguage? {
        didSet { defaults.set(languageOverride?.rawValue, forKey: Key.language) }
    }
    var institutionID: String? {
        didSet { defaults.set(institutionID, forKey: Key.institution) }
    }
    /// A region code such as "BE", or `Countries.otherCode`. nil means "follow the iPhone's region".
    var countryOverride: String? {
        didSet { defaults.set(countryOverride, forKey: Key.country) }
    }
    var welcomeSeen: Bool {
        didSet { defaults.set(welcomeSeen, forKey: Key.welcomeSeen) }
    }
    var reminderEnabled: Bool {
        didSet { defaults.set(reminderEnabled, forKey: Key.reminder) }
    }
    /// The person chose to connect Apple Health. Only this choice is stored, never a Health
    /// value. The permission itself stays under iOS control.
    var healthConnected: Bool {
        didSet { defaults.set(healthConnected, forKey: Key.health) }
    }

    init(defaults: UserDefaults = .standard,
         deviceLanguage: @escaping () -> AppLanguage = { AppLanguage.fromDevice() },
         deviceRegion: @escaping () -> String? = { Countries.deviceRegion() }) {
        self.defaults = defaults
        self.deviceLanguage = deviceLanguage
        self.deviceRegion = deviceRegion
        languageOverride = defaults.string(forKey: Key.language).flatMap(AppLanguage.init(rawValue:))
        institutionID = defaults.string(forKey: Key.institution)
        countryOverride = defaults.string(forKey: Key.country)
        welcomeSeen = defaults.bool(forKey: Key.welcomeSeen)
        reminderEnabled = defaults.bool(forKey: Key.reminder)
        healthConnected = defaults.bool(forKey: Key.health)
    }

    var language: AppLanguage { languageOverride ?? deviceLanguage() }

    /// The chosen country, else the iPhone's region. nil when that country has no numbers in
    /// the app yet: the Support tab then shows the "another country" page.
    var country: Country? {
        if let countryOverride { return Countries.country(code: countryOverride) }
        return Countries.country(code: deviceRegion())
    }

    /// The value the country picker shows: a code from `Countries.all` or `Countries.otherCode`.
    var countrySelection: String {
        get { country?.code ?? Countries.otherCode }
        set { countryOverride = newValue }
    }

    /// Institutions are offered for the countries the app lists them for.
    var showsInstitutions: Bool { SupportData.hasInstitutions(in: country?.code) }

    /// The chosen institution, while it is in the chosen country. A choice made for another
    /// country is kept, so switching back brings it back.
    var institution: Institution? {
        guard let found = SupportData.institution(id: institutionID), found.country == country?.code else { return nil }
        return found
    }

    /// The helpline to offer first: the first one in the app language, else the country's first.
    var firstHelpLine: HelpLine? {
        guard let lines = country?.lines else { return nil }
        let code = language.rawValue
        return lines.first { $0.languages.isEmpty || $0.languages.contains(code) } ?? lines.first
    }

    func text(_ key: S) -> String { key.text(language) }
    func text(_ key: S, _ args: CVarArg...) -> String {
        String(format: key.text(language), locale: language.locale, arguments: args)
    }

    /// Back to a fresh install: language and country follow the device, no institution, no reminder,
    /// Apple Health not connected (the iOS permission itself is managed in Settings).
    /// The welcome screen is not shown again, so the student sees the "deleted" confirmation.
    func reset() {
        languageOverride = nil
        institutionID = nil
        countryOverride = nil
        reminderEnabled = false
        healthConnected = false
        Key.all.forEach(defaults.removeObject(forKey:))
        defaults.set(welcomeSeen, forKey: Key.welcomeSeen)
    }
}
