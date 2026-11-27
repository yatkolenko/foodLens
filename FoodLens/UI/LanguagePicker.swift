import SwiftUI

struct LanguagePicker: View {
    @Environment(AppLocalization.self) private var localization

    var body: some View {
        @Bindable var localization = localization

        Picker(L10n.string("Язык / Language"), selection: $localization.language) {
            ForEach(AppLanguage.allCases) { language in
                Text(language.title).tag(language)
            }
        }
        .pickerStyle(.segmented)
        .accessibilityIdentifier("appLanguagePicker")
    }
}
