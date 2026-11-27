import SwiftUI

struct SettingsView: View {
    private var configuration: AIConfiguration {
        AIConfiguration.current
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(L10n.string("Настройки"))
                        .font(.largeTitle.bold())
                    Text(L10n.string("Секреты хранятся локально на устройстве."))
                        .foregroundStyle(DesignTokens.textSecondary)
                }

                CardView {
                    VStack(alignment: .leading, spacing: 10) {
                        Text(L10n.string("Язык приложения"))
                            .font(.headline)
                        LanguagePicker()
                    }
                }

                CardView {
                    VStack(alignment: .leading, spacing: 10) {
                        Text(L10n.string("Искусственный интеллект"))
                            .font(.headline)
                        statusRow(L10n.string("Статус"), configuration.isConfigured ? L10n.string("Настроен") : L10n.string("Не настроен"))
                        statusRow(L10n.string("Файл"), "AppConfig.env")
                        Text(
                            configuration.isConfigured
                            ? L10n.string("Ключ найден. Если захотите сменить сервис распознавания, обновите значения в AppConfig.env и пересоберите приложение.")
                            : configuration.setupInstructions
                        )
                            .font(.footnote)
                            .foregroundStyle(configuration.isConfigured ? DesignTokens.textSecondary : .red)
                    }
                }

                CardView {
                    VStack(alignment: .leading, spacing: 8) {
                        Text(L10n.string("Где используется фото-анализ"))
                            .font(.headline)
                        Text(L10n.string("Фото-анализ сейчас используется для разбора блюда по снимку: название, примерная порция, калории и БЖУ. План питания, пересчёт калорий и прогноз по сроку достижения веса считаются локально по формуле Миффлина-Сан Жеора."))
                            .font(.footnote)
                            .foregroundStyle(DesignTokens.textSecondary)
                    }
                }

                CardView {
                    VStack(alignment: .leading, spacing: 8) {
                        Text(L10n.string("Приватность"))
                            .font(.headline)
                        Text(L10n.string("Данные дневника, вес и вода хранятся на устройстве. При запуске распознавания отправляется только фото блюда и ваши текстовые уточнения к нему."))
                            .font(.footnote)
                            .foregroundStyle(DesignTokens.textSecondary)
                    }
                }

                Spacer(minLength: 20)
            }
            .padding(.horizontal, 16)
            .padding(.top, 18)
        }
        .background(DesignTokens.background)
        .navigationTitle(L10n.string("Настройки"))
    }

    private func statusRow(_ title: String, _ value: String) -> some View {
        HStack {
            Text(title)
            Spacer()
            Text(value)
                .foregroundStyle(.secondary)
        }
    }
}
