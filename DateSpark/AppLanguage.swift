import SwiftUI

enum AppLanguage {
    static let preferenceKey = "appLanguage"
    static let identifiers = [
        "ar", "bn", "ca", "cs", "da", "de", "el", "en", "en-AU", "en-CA",
        "en-GB", "es", "es-MX", "fi", "fr", "fr-CA", "gu", "he", "hi", "hr",
        "hu", "id", "it", "ja", "kn", "ko", "ml", "mr", "ms", "nb",
        "nl", "or", "pa", "pl", "pt-BR", "pt-PT", "ro", "ru", "sk", "sl",
        "sv", "ta", "te", "th", "tr", "uk", "ur", "vi", "zh-Hans", "zh-Hant",
    ]

    /// The identifier used for display names, so plain `en` reads "English (United States)".
    private static func displayIdentifier(_ identifier: String) -> String {
        switch identifier {
        case "en": "en-US"
        case "es": "es-ES"
        case "fr": "fr-FR"
        default: identifier
        }
    }

    /// The name of the language in itself, e.g. "Deutsch".
    static func name(for identifier: String) -> String {
        name(for: identifier, in: Locale(identifier: identifier))
    }

    /// The name of `identifier` written in `locale`'s language.
    static func name(for identifier: String, in locale: Locale) -> String {
        let name = locale.localizedString(forIdentifier: displayIdentifier(identifier)) ?? identifier
        return capitalizingFirstLetter(name, locale: locale)
    }

    /// The name of the language in itself ("Deutsch", "العربية"), with a capital first letter where the script has one.
    static func nativeName(for identifier: String) -> String {
        name(for: identifier, in: Locale(identifier: identifier))
    }

    private static func capitalizingFirstLetter(_ text: String, locale: Locale) -> String {
        guard let first = text.first else { return text }
        return String(first).uppercased(with: locale) + text.dropFirst()
    }

    /// Right-to-left for Arabic, Hebrew and Urdu.
    static func layoutDirection(for identifier: String) -> LayoutDirection {
        Locale.Language(identifier: identifier).characterDirection == .rightToLeft ? .rightToLeft : .leftToRight
    }
}

/// Sheets and full-screen covers get their own UIKit host and do not inherit the app's
/// layout direction, so presented screens apply it again.
struct AppLayoutDirection: ViewModifier {
    @AppStorage(AppLanguage.preferenceKey) private var appLanguage = ""
    @Environment(\.layoutDirection) private var inherited

    func body(content: Content) -> some View {
        content.environment(\.layoutDirection,
                            appLanguage.isEmpty ? inherited : AppLanguage.layoutDirection(for: appLanguage))
    }
}

extension View {
    func appLayoutDirection() -> some View { modifier(AppLayoutDirection()) }
}
