import Foundation

/// DEBUG only: fixed scenes for App Store screenshots, so every language shows the same
/// screens with the same (translated) questions instead of random ones.
///
/// Launch with `-screenshotScene home|wheel|cards|categories`. Premium is unlocked, the splash,
/// onboarding and swipe tutorial are skipped, the wheel lands on Spicy and the card deck
/// starts with the same Spicy question.
enum ScreenshotMode {
    static var scene: String? {
        #if DEBUG
        UserDefaults.standard.string(forKey: "screenshotScene")
        #else
        nil
        #endif
    }

    static var isActive: Bool { scene != nil }

    /// The category shown on the wheel and in the card deck.
    static let category: QuestionCategory = .spicy

    /// The first card of the deck (English source text; the app shows it translated).
    static let firstQuestionText = "What’s a secret fantasy you’ve never told anyone?"
}
