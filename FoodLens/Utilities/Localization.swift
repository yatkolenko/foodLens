import Foundation
import Observation

enum AppLanguage: String, CaseIterable, Identifiable {
    case russian = "ru"
    case english = "en"

    nonisolated static let defaultsKey = "appLanguage"

    var id: String { rawValue }

    // Keep both options recognizable regardless of the current interface language.
    var title: String {
        switch self {
        case .russian: return "Русский"
        case .english: return "English"
        }
    }

    var locale: Locale {
        Locale(identifier: self == .russian ? "ru_RU" : "en_US")
    }

    var speechLocale: Locale {
        Locale(identifier: self == .russian ? "ru-RU" : "en-US")
    }

    var aiOutputInstruction: String {
        switch self {
        case .russian:
            return "Return every human-readable text field in Russian. Keep JSON property names and enum values exactly as specified in the schema."
        case .english:
            return "Return every human-readable text field in English. Keep JSON property names and enum values exactly as specified in the schema."
        }
    }
}

@Observable
final class AppLocalization {
    static let shared = AppLocalization()

    var language: AppLanguage {
        didSet {
            defaults.set(language.rawValue, forKey: AppLanguage.defaultsKey)
        }
    }

    @ObservationIgnored private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        language = defaults.string(forKey: AppLanguage.defaultsKey)
            .flatMap(AppLanguage.init(rawValue:)) ?? .russian
    }
}

enum L10n {
    static var language: AppLanguage { AppLocalization.shared.language }
    static var locale: Locale { language.locale }

    static func string(_ key: String, _ arguments: CVarArg...) -> String {
        localized(key, arguments: arguments, languageCode: language.rawValue)
    }

    // LocalizedError can be read outside the main actor by Foundation.
    nonisolated static func errorString(_ key: String, _ arguments: CVarArg...) -> String {
        let stored = UserDefaults.standard.string(forKey: AppLanguage.defaultsKey)
        return localized(key, arguments: arguments, languageCode: stored == "en" ? "en" : "ru")
    }

    private nonisolated static func localized(_ key: String, arguments: [CVarArg], languageCode: String) -> String {
        let bundle = Bundle.main.path(forResource: languageCode, ofType: "lproj")
            .flatMap(Bundle.init(path:)) ?? .main
        let format = bundle.localizedString(forKey: key, value: key, table: "Localizable")
        guard !arguments.isEmpty else { return format }
        let locale = Locale(identifier: languageCode == "en" ? "en_US" : "ru_RU")
        return String(format: format, locale: locale, arguments: arguments)
    }
}
