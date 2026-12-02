import SwiftUI

@main
struct DateSparkApp: App {

    @Environment(\.locale) private var systemLocale
    @Environment(\.layoutDirection) private var systemLayoutDirection
    @AppStorage(AppLanguage.preferenceKey) private var appLanguage = ""
    @State private var appState = AppState()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(appState)
                .environment(\.locale, appLanguage.isEmpty ? systemLocale : Locale(identifier: appLanguage))
                // A language chosen in the app also sets the reading direction (Arabic, Hebrew, Urdu);
                // with System Default iOS already does this.
                .environment(\.layoutDirection, appLanguage.isEmpty ? systemLayoutDirection : AppLanguage.layoutDirection(for: appLanguage))
                .onAppear {
                    // Sync SoundManager with AppState on launch
                    SoundManager.shared.isSoundEnabled = appState.soundEnabled
                }
        }
    }
}
