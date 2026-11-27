import SwiftUI

struct ProfileView: View {
    @EnvironmentObject private var store: FoodStore

    private var profile: UserProfile? {
        store.profile
    }

    private var appVersion: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "1.0.0"
    }

    private var currentPlan: NutritionPlan? {
        guard let profile else { return nil }
        return GoalsCalculator.plan(
            sex: profile.sex,
            age: profile.age,
            heightCm: profile.heightCm,
            weightKg: profile.weightKg,
            activity: profile.activity,
            goal: profile.goal,
            targetWeightKg: profile.goalTargetWeightKg,
            customCaloriesKcalPerDay: profile.customCaloriesKcalPerDay
        )
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    if let profile {
                        profileSummaryCard(profile)

                        if let plan = currentPlan, let targetWeight = profile.goalTargetWeightKg, let projection = plan.projection {
                            CardView {
                                VStack(alignment: .leading, spacing: 8) {
                                    Text(L10n.string("Прогноз по цели"))
                                        .font(.headline)
                                    Text(L10n.string("При %@ ккал/день цель %@ ориентировочно достигается к %@.", "\(Int(plan.caloriesKcal))", "\(formattedWeight(targetWeight))", "\(longDate(projection.estimatedDate))"))
                                        .font(.footnote)
                                        .foregroundStyle(DesignTokens.textSecondary)
                                }
                            }
                        }

                        NavigationLink {
                            EditProfileView(profile: profile)
                        } label: {
                            Text(L10n.string("Изменить параметры и цель"))
                        }
                        .buttonStyle(PrimaryButtonStyle())
                    } else {
                        CardView {
                            Text(L10n.string("Профиль ещё не создан."))
                                .foregroundStyle(DesignTokens.textSecondary)
                        }
                    }

                    NavigationLink {
                        SettingsView()
                    } label: {
                        HStack {
                            Text(L10n.string("Настройки приложения"))
                            Spacer()
                            Image(systemName: "chevron.right")
                                .foregroundStyle(.secondary)
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 18)
                        .background(
                            RoundedRectangle(cornerRadius: 20, style: .continuous)
                                .fill(DesignTokens.cardElevated)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                                        .stroke(DesignTokens.cardStroke, lineWidth: 1)
                                )
                                .shadow(color: DesignTokens.cardShadow, radius: 12, x: 0, y: 4)
                        )
                    }
                    .buttonStyle(.plain)

                    NavigationLink {
                        DataTransferView()
                    } label: {
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(L10n.string("Перенос данных"))
                                Text(L10n.string("Импорт истории из другого приложения через CSV"))
                                    .font(.caption)
                                    .foregroundStyle(DesignTokens.textSecondary)
                            }
                            Spacer()
                            Image(systemName: "chevron.right")
                                .foregroundStyle(.secondary)
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 18)
                        .background(
                            RoundedRectangle(cornerRadius: 20, style: .continuous)
                                .fill(DesignTokens.cardElevated)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                                        .stroke(DesignTokens.cardStroke, lineWidth: 1)
                                )
                                .shadow(color: DesignTokens.cardShadow, radius: 12, x: 0, y: 4)
                        )
                    }
                    .buttonStyle(.plain)

                    CardView {
                        VStack(alignment: .center, spacing: 8) {
                            Text(L10n.string("О приложении"))
                                .font(.headline)
                            Text("Dmytro Yatkolenko")
                            .font(.footnote)
                            .foregroundStyle(DesignTokens.textSecondary)
                            .multilineTextAlignment(.center)
                            Text(L10n.string("Версия %@", "\(appVersion)"))
                                .font(.footnote)
                                .foregroundStyle(DesignTokens.textSecondary)
                        }
                        .frame(maxWidth: .infinity)
                    }
                }
                .padding(16)
                .padding(.bottom, 32)
            }
            .background(DesignTokens.background)
            .navigationTitle(L10n.string("Профиль"))
        }
    }

    private func profileSummaryCard(_ profile: UserProfile) -> some View {
        CardView {
            VStack(alignment: .leading, spacing: 12) {
                Text(L10n.string("Параметры"))
                    .font(.headline)

                row(L10n.string("Цель"), profile.goal.title)
                if let targetWeight = profile.goalTargetWeightKg, profile.goal == .lose {
                    row(L10n.string("Цель по весу"), formattedWeight(targetWeight))
                }
                row(L10n.string("Вес"), formattedWeight(profile.weightKg))
                row(L10n.string("Активность"), profile.activity.title)
                row(L10n.string("Ккал/день"), "\(Int(profile.targetCaloriesKcalPerDay))")
                row(L10n.string("Белок"), L10n.string("%@ г", "\(Int(profile.targetProteinGPerDay))"))
                row(L10n.string("Углеводы"), L10n.string("%@ г", "\(Int(profile.targetCarbsGPerDay))"))
                row(L10n.string("Жиры"), L10n.string("%@ г", "\(Int(profile.targetFatGPerDay))"))

                if let summary = currentPlan?.summary, !summary.isEmpty {
                    Divider().padding(.top, 4)
                    Text(L10n.string("Как рассчитан план"))
                        .font(.headline)
                        .padding(.top, 4)
                    Text(summary)
                        .font(.footnote)
                        .foregroundStyle(DesignTokens.textSecondary)
                }
            }
        }
    }

    private func row(_ title: String, _ value: String) -> some View {
        HStack {
            Text(title)
            Spacer()
            Text(value)
                .foregroundStyle(.secondary)
        }
    }

    private func formattedWeight(_ value: Double) -> String {
        if value.truncatingRemainder(dividingBy: 1) == 0 {
            return String(format: L10n.string("%.0f кг"), value)
        }
        return String(format: L10n.string("%.1f кг"), value)
    }

    private func longDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = L10n.locale
        formatter.dateStyle = .long
        return formatter.string(from: date)
    }
}
