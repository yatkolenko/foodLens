import Foundation
import Observation
import os

@main
struct LocalizationChecks {
    @MainActor
    static func main() throws {
        let localization = AppLocalization.shared
        let previousLanguage = localization.language
        defer { localization.language = previousLanguage }

        let suite = "FoodLens.LocalizationChecks.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite)!
        defer { defaults.removePersistentDomain(forName: suite) }
        let preferences = AppLocalization(defaults: defaults)
        precondition(preferences.language == .russian, "Existing users should keep Russian by default")
        preferences.language = .english
        precondition(AppLocalization(defaults: defaults).language == .english, "Language should survive relaunch")
        defaults.set("unsupported", forKey: AppLanguage.defaultsKey)
        precondition(AppLocalization(defaults: defaults).language == .russian, "Unknown preferences need a supported fallback")

        localization.language = .english
        precondition(L10n.string("Профиль") == "Profile")
        precondition(L10n.string("Сейчас: %@, цель: %@.", "85 kg", "80 kg") == "Current: 85 kg, target: 80 kg.")
        precondition(L10n.string("Уверенность распознавания: %@%%", "95") == "Recognition confidence: 95%")
        precondition(String(format: L10n.string("%.1f кг"), 85.5) == "85.5 kg")
        precondition(MealType.secondBreakfast.title == "Morning snack")
        precondition(MealType.breakfast.rawValue == "breakfast")
        let backgroundError = DispatchQueue.global().sync {
            L10n.errorString("Не удалось начать диктовку.")
        }
        precondition(backgroundError == "Could not start dictation.", "Foundation errors must localize safely outside the main actor")

        // SwiftUI must observe translations even when they are returned by helper functions.
        let translationInvalidated = OSAllocatedUnfairLock(initialState: false)
        withObservationTracking {
            _ = L10n.string("Профиль")
        } onChange: {
            translationInvalidated.withLock { $0 = true }
        }
        localization.language = .russian
        precondition(translationInvalidated.withLock { $0 }, "Language changes must invalidate translated views")
        precondition(L10n.string("Профиль") == "Профиль")
        precondition(MealType.secondBreakfast.title == "Второй завтрак")

        let mealPhrases: [(String, MealType)] = [
            ("For breakfast I had eggs", .breakfast),
            ("Morning snack: yogurt", .secondBreakfast),
            ("Second breakfast: Skyr", .secondBreakfast),
            ("Lunch: chicken and rice", .lunch),
            ("Afternoon snack: an apple", .afternoonSnack),
            ("For dinner I had fish", .dinner),
            ("Late snack: cottage cheese", .lateSnack),
            ("На завтрак яйца", .breakfast),
            ("Второй завтрак: скайр", .secondBreakfast),
            ("На обед курица", .lunch),
            ("На ужин рыба", .dinner)
        ]
        for (phrase, expected) in mealPhrases {
            precondition(MealType.inferred(fromText: phrase) == expected, "Wrong meal type for: \(phrase)")
        }
        precondition(MealType.mentionedTypes(inText: "Breakfast: eggs. Lunch: chicken. Dinner: fish.") == [.breakfast, .lunch, .dinner])
        precondition(MealType.mentionedTypes(inText: "Breakfast: eggs. Morning snack: yogurt. Afternoon snack: fruit. Late snack: cottage cheese.") == [.breakfast, .secondBreakfast, .afternoonSnack, .lateSnack])
        precondition(MealType.mentionedTypes(inText: "Завтрак: яйца. Второй завтрак: скайр.") == [.breakfast, .secondBreakfast])
        precondition(MealType.inferred(fromText: "a lunchbox and breakfasting") == nil, "English meal names must match whole words")

        let referenceDate = Date(timeIntervalSince1970: 1_793_664_000)
        func plan() -> NutritionPlan {
            GoalsCalculator.plan(
                sex: .male, age: 30, heightCm: 180, weightKg: 85,
                activity: .light, goal: .lose, targetWeightKg: 80,
                referenceDate: referenceDate
            )
        }
        let russianPlan = plan()
        precondition(russianPlan.summary.contains("Базовый обмен"))
        localization.language = .english
        let englishPlan = plan()
        precondition(englishPlan.summary.contains("basal metabolic rate"))
        precondition(englishPlan.caloriesKcal == russianPlan.caloriesKcal)
        precondition(englishPlan.proteinG == russianPlan.proteinG)
        precondition(englishPlan.projection == russianPlan.projection, "Language must not change plan calculations")

        for language in AppLanguage.allCases {
            localization.language = language
            let csv = LegacyImportService.exampleCSV
            let payload = try LegacyImportService.parse(data: Data(csv.utf8), fileExtension: "csv")
            precondition(payload.entries.count == 2 && payload.weightLogs.count == 1 && payload.waterByDay.count == 1)
            precondition(payload.entries[0].mealType == .breakfast && payload.entries[1].mealType == .lunch)
            let exported = LegacyImportService.exportCSV(entries: payload.entries, weightLogs: payload.weightLogs, waterByDay: payload.waterByDay)
            localization.language = language == .english ? .russian : .english
            precondition(LegacyImportService.exportCSV(entries: payload.entries, weightLogs: payload.weightLogs, waterByDay: payload.waterByDay) == exported, "CSV serialization must stay independent of language")
            let roundTrip = try LegacyImportService.parse(data: Data(exported.utf8), fileExtension: "csv")
            precondition(roundTrip.entries.count == payload.entries.count)
            precondition(roundTrip.entries[0].analysis.foodName == payload.entries[0].analysis.foodName, "Existing meal names must be preserved")
        }

        localization.language = .english
        let russianCSV = "recordType,date,mealType,foodName,caloriesKcal\nentry,2026-03-14,завтрак,Яйца,150"
        let imported = try LegacyImportService.parse(data: Data(russianCSV.utf8), fileExtension: "csv")
        precondition(imported.entries.first?.mealType == .breakfast, "Russian imports must work with an English interface")
        precondition(LegacyImportService.ImportError.invalidEntry(2, "test").errorDescription == "Error in entries[2]: test")
        precondition(AppLanguage.english.aiOutputInstruction.contains("English"))
        precondition(AppLanguage.russian.aiOutputInstruction.contains("Russian"))
        precondition(AppLanguage.english.speechLocale.identifier == "en-US")

        let oldAdvice = Data(#"{"dayKey":"2026-11-03","generatedAt":0,"summary":"Совет","positives":[],"improvements":[],"nextStep":"Шаг"}"#.utf8)
        let decoded = try JSONDecoder().decode(DailyNutritionAdvice.self, from: oldAdvice)
        precondition(decoded.languageCode == nil && decoded.summary == "Совет", "Previously saved advice must remain readable")

        print("Localization behavior checks passed.")
    }
}
