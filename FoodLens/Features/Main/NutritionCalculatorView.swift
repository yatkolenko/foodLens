import SwiftUI

struct NutritionCalculatorView: View {
    @State private var sex: Sex = .male
    @State private var ageIndex = 15
    @State private var heightIndex = 50
    @State private var weightIndex = 92
    @State private var activity: ActivityLevel = .light
    @State private var goal: GoalType = .lose
    @State private var targetWeightIndex = 80
    @State private var targetDate = Calendar.current.date(byAdding: .month, value: 3, to: Date()) ?? Date()

    private let ages = Array(15...90)
    private let heightsCm = Array(130...220)
    private let weightsDisplay = (80...300).map { Double($0) / 2.0 }

    private var currentAge: Int { ages[ageIndex] }
    private var currentHeightCm: Double { Double(heightsCm[heightIndex]) }
    private var currentWeightKg: Double { weightsDisplay[weightIndex] }

    private var selectedTargetWeightKg: Double? {
        guard goal != .maintain else { return nil }
        return weightsDisplay[targetWeightIndex]
    }

    private var recommendedPlan: NutritionPlan {
        GoalsCalculator.plan(
            sex: sex,
            age: currentAge,
            heightCm: currentHeightCm,
            weightKg: currentWeightKg,
            activity: activity,
            goal: goal,
            targetWeightKg: goal != .maintain ? selectedTargetWeightKg : nil
        )
    }

    private var targetDateResult: TargetDatePlan? {
        guard let selectedTargetWeightKg else { return nil }
        return GoalsCalculator.targetDatePlan(
            sex: sex,
            age: currentAge,
            heightCm: currentHeightCm,
            weightKg: currentWeightKg,
            activity: activity,
            goal: goal,
            targetWeightKg: selectedTargetWeightKg,
            targetDate: targetDate
        )
    }

    private var isTargetWeightValid: Bool {
        guard let selectedTargetWeightKg else { return true }

        switch goal {
        case .lose:
            return selectedTargetWeightKg < currentWeightKg
        case .gain:
            return selectedTargetWeightKg > currentWeightKg
        case .maintain:
            return true
        }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                CardView {
                    VStack(alignment: .leading, spacing: 8) {
                        Text(L10n.string("Калькулятор плана"))
                            .font(.headline)
                        Text(L10n.string("Можно прикинуть норму калорий и БЖУ по своим параметрам, а для похудения или набора массы — ещё и посмотреть, сколько калорий потребуется к выбранной дате."))
                            .font(.footnote)
                            .foregroundStyle(DesignTokens.textSecondary)
                    }
                }

                pickerCard(title: L10n.string("Пол")) {
                    Picker(L10n.string("Пол"), selection: $sex) {
                        ForEach(Sex.allCases, id: \.self) { value in
                            Text(value.title).tag(value)
                        }
                    }
                    .pickerStyle(.segmented)
                }

                compactMetricsGrid

                pickerCard(title: L10n.string("Активность")) {
                    VStack(alignment: .leading, spacing: 10) {
                        Picker(L10n.string("Активность"), selection: $activity) {
                            ForEach(ActivityLevel.allCases, id: \.self) { value in
                                Text(value.title).tag(value)
                            }
                        }
                        .pickerStyle(.menu)
                        .frame(maxWidth: .infinity, alignment: .leading)

                        Text(activity.description)
                            .font(.footnote)
                            .foregroundStyle(DesignTokens.textSecondary)
                    }
                }

                pickerCard(title: L10n.string("Цель")) {
                    VStack(alignment: .leading, spacing: 10) {
                        Picker(L10n.string("Цель"), selection: $goal) {
                            ForEach(GoalType.allCases, id: \.self) { value in
                                Text(value.title).tag(value)
                            }
                        }
                        .pickerStyle(.menu)
                        .frame(maxWidth: .infinity, alignment: .leading)

                        Text(goal.description)
                            .font(.footnote)
                            .foregroundStyle(DesignTokens.textSecondary)
                    }
                }

                recommendedPlanCard

                if goal != .maintain {
                    targetDatePickerCard
                }

                if goal != .maintain, isTargetWeightValid, let targetDateResult {
                    targetDateCard(targetDateResult)
                }
            }
            .padding(16)
            .padding(.bottom, 32)
        }
        .background(DesignTokens.background)
        .navigationTitle(L10n.string("Калькулятор"))
        .navigationBarTitleDisplayMode(.inline)
        .onChange(of: weightIndex) { _, _ in
            adjustTargetWeightIfNeeded()
        }
        .onChange(of: goal) { _, _ in
            adjustTargetWeightIfNeeded()
        }
    }

    private var minimumTargetDate: Date {
        Calendar.current.date(byAdding: .day, value: 1, to: Date().startOfDay) ?? Date()
    }

    private var compactMetricsGrid: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 10) {
                compactPickerCard(title: L10n.string("Возраст")) {
                    Picker(L10n.string("Возраст"), selection: $ageIndex) {
                        ForEach(ages.indices, id: \.self) { index in
                            Text(L10n.string("%@ лет", "\(ages[index])")).tag(index)
                        }
                    }
                    .pickerStyle(.wheel)
                    .frame(height: 82)
                    .clipped()
                }

                compactPickerCard(title: L10n.string("Рост")) {
                    Picker(L10n.string("Рост"), selection: $heightIndex) {
                        ForEach(heightsCm.indices, id: \.self) { index in
                            Text(L10n.string("%@ см", "\(heightsCm[index])")).tag(index)
                        }
                    }
                    .pickerStyle(.wheel)
                    .frame(height: 82)
                    .clipped()
                }
            }

            if goal == .maintain {
                compactPickerCard(title: L10n.string("Текущий вес")) {
                    weightPicker(selection: $weightIndex, label: L10n.string("Вес"))
                }
            } else {
                HStack(spacing: 10) {
                    compactPickerCard(title: L10n.string("Текущий вес")) {
                        weightPicker(selection: $weightIndex, label: L10n.string("Вес"))
                    }

                    compactPickerCard(title: L10n.string("Целевой вес")) {
                        weightPicker(selection: $targetWeightIndex, label: L10n.string("Целевой вес"))
                    }
                }

                if !isTargetWeightValid {
                    Text(goal == .lose ? L10n.string("Целевой вес должен быть ниже текущего.") : L10n.string("Целевой вес должен быть выше текущего."))
                        .font(.footnote)
                        .foregroundStyle(.red)
                        .padding(.horizontal, 2)
                }
            }
        }
    }

    private var recommendedPlanCard: some View {
        CardView {
            VStack(alignment: .leading, spacing: 12) {
                Text(L10n.string("Рекомендованный план"))
                    .font(.headline)

                statRow(L10n.string("Калории"), L10n.string("%@ ккал", "\(Int(recommendedPlan.caloriesKcal))"))
                statRow(L10n.string("Белок"), L10n.string("%@ г", "\(Int(recommendedPlan.proteinG))"))
                statRow(L10n.string("Углеводы"), L10n.string("%@ г", "\(Int(recommendedPlan.carbsG))"))
                statRow(L10n.string("Жиры"), L10n.string("%@ г", "\(Int(recommendedPlan.fatG))"))
                statRow(L10n.string("Клетчатка"), L10n.string("%@ г", "\(Int(recommendedPlan.fiberG))"))
                statRow(L10n.string("Вода"), String(format: L10n.string("%.1f л"), recommendedPlan.waterLiters))

                Divider().padding(.top, 4)
                Text(recommendedPlanDescription)
                    .font(.footnote)
                    .foregroundStyle(DesignTokens.textSecondary)
            }
        }
    }

    private var targetDatePickerCard: some View {
        pickerCard(title: L10n.string("Дата результата")) {
            VStack(alignment: .leading, spacing: 10) {
                DatePicker(
                    L10n.string("Хочу увидеть результат к дате"),
                    selection: $targetDate,
                    in: minimumTargetDate...,
                    displayedComponents: .date
                )
                .environment(\.locale, L10n.locale)

                Text(targetDateHelperText)
                    .font(.footnote)
                    .foregroundStyle(targetDateHelperColor)
            }
        }
    }

    private var recommendedPlanDescription: String {
        if let projectionText = recommendedProjectionText {
            return "\(recommendedPlan.summary) \(projectionText)"
        }
        return recommendedPlan.summary
    }

    private var recommendedProjectionText: String? {
        guard goal != .maintain else { return nil }
        guard isTargetWeightValid else {
            return L10n.string("Выберите корректный целевой вес, чтобы увидеть примерную дату достижения цели.")
        }
        guard let targetWeight = selectedTargetWeightKg,
              let projection = recommendedPlan.projection else {
            return nil
        }

        let direction = goal == .lose ? L10n.string("снижения") : L10n.string("набора")
        return L10n.string("При таком темпе цель %@ для %@ веса ориентировочно достижима к %@.", "\(formattedWeight(targetWeight))", "\(direction)", "\(longDate(projection.estimatedDate))")
    }

    private var targetDateHelperText: String {
        guard isTargetWeightValid else {
            return goal == .lose
                ? L10n.string("Сначала выберите целевой вес ниже текущего.")
                : L10n.string("Сначала выберите целевой вес выше текущего.")
        }
        guard let targetDateResult else {
            return L10n.string("Выберите дату после сегодняшнего дня, и калькулятор покажет план под этот срок.")
        }

        let weeklyChange = String(format: "%.2f", targetDateResult.weeklyWeightChangeKg)
        if targetDateResult.achievableWithinSafeRange {
            return L10n.string("К выбранной дате нужен темп около %@ кг в неделю. План выглядит реалистично для стартового ориентира.", "\(weeklyChange)")
        }
        return L10n.string("К выбранной дате нужен слишком резкий темп: около %@ кг в неделю. Ниже показан более мягкий вариант.", "\(weeklyChange)")
    }

    private var targetDateHelperColor: Color {
        guard isTargetWeightValid else { return .red }
        guard let targetDateResult else { return DesignTokens.textSecondary }
        return targetDateResult.achievableWithinSafeRange ? DesignTokens.textSecondary : .orange
    }

    private func targetDateCard(_ result: TargetDatePlan) -> some View {
        CardView {
            VStack(alignment: .leading, spacing: 12) {
                Text(L10n.string("План к выбранной дате"))
                    .font(.headline)

                Text(targetDateVerdict(for: result))
                    .font(.footnote)
                    .foregroundStyle(result.achievableWithinSafeRange ? DesignTokens.textSecondary : .orange)

                if result.achievableWithinSafeRange {
                    Text(L10n.string("Чтобы прийти к %@ к %@, ориентир — около %@ ккал/день.", "\(formattedWeight(result.targetWeightKg))", "\(longDate(result.targetDate))", "\(Int(result.plan.caloriesKcal))"))
                        .font(.footnote)
                        .foregroundStyle(DesignTokens.textSecondary)
                } else {
                    Text(L10n.string("Чтобы прийти к %@ к %@, потребовалось бы около %@ ккал/день, что выходит за безопасный диапазон.", "\(formattedWeight(result.targetWeightKg))", "\(longDate(result.targetDate))", "\(Int(result.requiredCaloriesKcal.rounded()))"))
                        .font(.footnote)
                        .foregroundStyle(.orange)

                    if let projection = result.plan.projection {
                        Text(L10n.string("При реалистичном плане %@ ккал/день ближайшая ориентировочная дата — %@.", "\(Int(result.plan.caloriesKcal))", "\(longDate(projection.estimatedDate))"))
                            .font(.footnote)
                            .foregroundStyle(DesignTokens.textSecondary)
                    } else {
                        Text(L10n.string("Калькулятор показывает ближайший безопасный вариант: %@ ккал/день.", "\(Int(result.plan.caloriesKcal))"))
                            .font(.footnote)
                            .foregroundStyle(DesignTokens.textSecondary)
                    }
                }

                statRow(goal == .lose ? L10n.string("Дефицит в день") : L10n.string("Профицит в день"), L10n.string("%@ ккал", "\(Int(result.dailyEnergyDeltaKcal))"))
                statRow(L10n.string("Ориентир в неделю"), String(format: L10n.string("%.2f кг"), result.weeklyWeightChangeKg))
                statRow(L10n.string("Белок"), L10n.string("%@ г", "\(Int(result.plan.proteinG))"))
                statRow(L10n.string("Углеводы"), L10n.string("%@ г", "\(Int(result.plan.carbsG))"))
                statRow(L10n.string("Жиры"), L10n.string("%@ г", "\(Int(result.plan.fatG))"))
            }
        }
    }

    private func targetDateVerdict(for result: TargetDatePlan) -> String {
        let weeklyChange = String(format: "%.2f", result.weeklyWeightChangeKg)
        if result.achievableWithinSafeRange {
            return L10n.string("Выбранная дата требует темп около %@ кг в неделю. Это нормальный ориентир, если самочувствие и прогресс остаются стабильными.", "\(weeklyChange)")
        }
        return L10n.string("Выбранная дата слишком близко для спокойного темпа: расчёт выходит за безопасный диапазон калорий.")
    }

    private func compactPickerCard<Content: View>(title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.caption.weight(.semibold))
                .foregroundStyle(DesignTokens.textSecondary)
            content()
        }
        .padding(.horizontal, 10)
        .padding(.top, 10)
        .padding(.bottom, 8)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(DesignTokens.cardElevated)
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(DesignTokens.cardStroke, lineWidth: 1)
                )
        )
        .shadow(color: DesignTokens.cardShadow, radius: 6, x: 0, y: 2)
    }

    private func weightPicker(selection: Binding<Int>, label: String) -> some View {
        Picker(label, selection: selection) {
            ForEach(weightsDisplay.indices, id: \.self) { index in
                Text(formattedWeight(weightsDisplay[index])).tag(index)
            }
        }
        .pickerStyle(.wheel)
        .frame(height: 82)
        .clipped()
    }

    private func pickerCard<Content: View>(title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title)
                .font(.headline)
            content()
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 18)
                .fill(DesignTokens.cardElevated)
                .overlay(
                    RoundedRectangle(cornerRadius: 18)
                        .stroke(DesignTokens.cardStroke, lineWidth: 1)
                )
        )
        .shadow(color: DesignTokens.cardShadow, radius: 8, x: 0, y: 2)
    }

    private func statRow(_ title: String, _ value: String) -> some View {
        HStack {
            Text(title)
            Spacer()
            Text(value)
                .foregroundStyle(.secondary)
        }
    }

    private func adjustTargetWeightIfNeeded() {
        guard goal != .maintain else { return }

        let currentWeight = currentWeightKg
        let targetWeight = weightsDisplay[targetWeightIndex]

        switch goal {
        case .lose where targetWeight >= currentWeight:
            let adjustedTarget = max(weightsDisplay.first ?? 40.0, currentWeight - 0.5)
            if let newIndex = weightsDisplay.firstIndex(where: { abs($0 - adjustedTarget) < 0.001 }) {
                targetWeightIndex = newIndex
            }
        case .gain where targetWeight <= currentWeight:
            let adjustedTarget = min(weightsDisplay.last ?? 150.0, currentWeight + 0.5)
            if let newIndex = weightsDisplay.firstIndex(where: { abs($0 - adjustedTarget) < 0.001 }) {
                targetWeightIndex = newIndex
            }
        default:
            break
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
