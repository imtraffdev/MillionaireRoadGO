import Foundation

final class MillionaireRoadLocalStore: ObservableObject {
    private enum MillionaireRoadKeys {
        static let state = "millionaireroad_state_v1"
    }

    @Published var MillionaireRoadState: MillionaireRoadState {
        didSet { MillionaireRoadPersistState() }
    }

    init() {
        MillionaireRoadState = Self.MillionaireRoadRestoreState() ?? MillionaireRoad.MillionaireRoadState()
        MillionaireRoadNormalizeState()
    }

    var MillionaireRoadProgress: Double {
        min(1, max(0, MillionaireRoadState.currentNetWorth / MillionaireRoadState.targetAmount))
    }

    var MillionaireRoadProgressText: String {
        "\(Int(MillionaireRoadProgress * 100))%"
    }

    var MillionaireRoadNetWorthText: String {
        MillionaireRoadCurrency(MillionaireRoadState.currentNetWorth)
    }

    var MillionaireRoadRemainingText: String {
        MillionaireRoadCurrency(max(0, MillionaireRoadState.targetAmount - MillionaireRoadState.currentNetWorth))
    }

    var MillionaireRoadMonthlyLogged: Double {
        let calendar = Calendar.current
        return MillionaireRoadState.cashflowEntries
            .filter { calendar.isDate($0.date, equalTo: Date(), toGranularity: .month) && $0.kind != .expense }
            .reduce(0) { $0 + $1.amount }
    }

    var MillionaireRoadMonthlyIncome: Double {
        let logged = MillionaireRoadState.cashflowEntries.filter { $0.kind == .income }.reduce(0) { $0 + $1.amount }
        return logged > 0 ? logged : MillionaireRoadState.monthlyIncome + MillionaireRoadState.monthlySideIncome
    }

    var MillionaireRoadMonthlyExpenses: Double {
        let logged = MillionaireRoadState.cashflowEntries.filter { $0.kind == .expense }.reduce(0) { $0 + $1.amount }
        return logged > 0 ? logged : MillionaireRoadState.monthlyExpenses
    }

    var MillionaireRoadMonthlySavings: Double {
        let logged = MillionaireRoadState.cashflowEntries.filter { $0.kind == .saving }.reduce(0) { $0 + $1.amount }
        return logged > 0 ? logged : max(0, MillionaireRoadMonthlyIncome - MillionaireRoadMonthlyExpenses)
    }

    var MillionaireRoadMonthlySurplus: Double {
        max(0, MillionaireRoadMonthlyIncome - MillionaireRoadMonthlyExpenses)
    }

    var MillionaireRoadSavingsRate: Double {
        guard MillionaireRoadMonthlyIncome > 0 else { return 0 }
        return min(1, max(0, MillionaireRoadMonthlySurplus / MillionaireRoadMonthlyIncome))
    }

    var MillionaireRoadSourceSlices: [MillionaireRoadSourceSlice] {
        MillionaireRoadIncomeType.allCases.map { type in
            MillionaireRoadSourceSlice(
                type: type,
                value: MillionaireRoadState.entries.filter { $0.type == type }.reduce(0) { $0 + $1.amount }
            )
        }
    }

    var MillionaireRoadCategorySlices: [MillionaireRoadCategorySlice] {
        MillionaireRoadCashflowCategory.allCases.map { category in
            MillionaireRoadCategorySlice(
                category: category,
                value: MillionaireRoadState.cashflowEntries.filter { $0.category == category }.reduce(0) { $0 + $1.amount }
            )
        }
    }

    var MillionaireRoadMonthlyTrend: [MillionaireRoadMonthlyPoint] {
        let calendar = Calendar.current
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM"
        return (0..<6).reversed().map { offset in
            let date = calendar.date(byAdding: .month, value: -offset, to: Date()) ?? Date()
            let total = MillionaireRoadState.cashflowEntries
                .filter { calendar.isDate($0.date, equalTo: date, toGranularity: .month) }
                .reduce(0) { $0 + ($1.kind == .expense ? -$1.amount : $1.amount) }
            return MillionaireRoadMonthlyPoint(title: formatter.string(from: date), value: total)
        }
    }

    var MillionaireRoadAverageEntry: Double {
        guard MillionaireRoadState.stats.logCount > 0 else { return 0 }
        return MillionaireRoadState.stats.totalLogged / Double(MillionaireRoadState.stats.logCount)
    }

    var MillionaireRoadProjectedMonths: Int {
        let monthly = max(1, MillionaireRoadMonthlyLogged > 0 ? MillionaireRoadMonthlyLogged : MillionaireRoadState.monthlyProfitTarget)
        return Int(ceil(max(0, MillionaireRoadState.targetAmount - MillionaireRoadState.currentNetWorth) / monthly))
    }

    var MillionaireRoadProjectedTargetDateText: String {
        let date = Calendar.current.date(byAdding: .month, value: MillionaireRoadProjectedMonths, to: Date()) ?? Date()
        return date.formatted(date: .abbreviated, time: .omitted)
    }

    var MillionaireRoadNextMilestone: MillionaireRoadLevel {
        MillionaireRoadLevels.first(where: { MillionaireRoadState.currentNetWorth < $0.amount }) ?? MillionaireRoadLevels.last!
    }

    var MillionaireRoadScenarioResults: [MillionaireRoadScenarioResult] {
        let remaining = max(0, MillionaireRoadState.targetAmount - MillionaireRoadState.currentNetWorth)
        let base = max(1, MillionaireRoadMonthlySurplus)
        let scenarios: [(String, Double, String, String)] = [
            ("Current Pace", base, "Based on current income minus expenses.", "#35BDF2"),
            ("Save +10%", base + MillionaireRoadMonthlyIncome * 0.10, "If savings rate improves by ten points.", "#FFD042"),
            ("Side Income", base + max(400, MillionaireRoadState.monthlySideIncome), "If a repeatable extra income lane is added.", "#A95CFF"),
            ("Expense Cut", base + max(250, MillionaireRoadMonthlyExpenses * 0.08), "If recurring expenses are trimmed.", "#74D66A")
        ]
        return scenarios.map { title, monthly, note, color in
            MillionaireRoadScenarioResult(title: title, monthlySurplus: monthly, months: Int(ceil(remaining / max(1, monthly))), note: note, colorHex: color)
        }
    }

    var MillionaireRoadCurrentLevel: MillionaireRoadLevel {
        MillionaireRoadLevels.last(where: { MillionaireRoadState.currentNetWorth >= $0.amount }) ?? MillionaireRoadLevels[0]
    }

    func MillionaireRoadSelectTab(_ tab: MillionaireRoadTab) {
        MillionaireRoadState.selectedTab = tab
    }

    func MillionaireRoadAddEntry(type: MillionaireRoadIncomeType, title: String, amount: Double) -> String {
        guard amount > 0 else { return "Enter a positive amount." }
        let entry = MillionaireRoadProfitEntry(id: UUID(), type: type, title: title.isEmpty ? type.rawValue : title, amount: amount, date: Date())
        MillionaireRoadState.entries.insert(entry, at: 0)
        MillionaireRoadState.entries = Array(MillionaireRoadState.entries.prefix(80))
        MillionaireRoadState.currentNetWorth += amount
        MillionaireRoadState.stats.totalLogged += amount
        MillionaireRoadState.stats.bestEntry = max(MillionaireRoadState.stats.bestEntry, amount)
        MillionaireRoadState.stats.logCount += 1
        MillionaireRoadUpdateStreak()
        MillionaireRoadAdvanceGoal(.monthlyIncome, by: MillionaireRoadMonthlyLogged >= MillionaireRoadState.monthlyProfitTarget ? 1 : 0)
        if type == .investment { MillionaireRoadAdvanceGoal(.investingHabit, by: 1) }
        if type == .saving { MillionaireRoadAdvanceGoal(.emergencyFund, by: 1) }
        if type == .sideProject || type == .business { MillionaireRoadAdvanceGoal(.skillGrowth, by: 1) }
        return "+\(MillionaireRoadCurrency(amount)) added to the road."
    }

    func MillionaireRoadAddCashflow(kind: MillionaireRoadCashflowKind, category: MillionaireRoadCashflowCategory, title: String, amount: Double) -> String {
        guard amount > 0 else { return "Enter a positive amount." }
        let entry = MillionaireRoadCashflowEntry(
            id: UUID(),
            kind: kind,
            category: category,
            title: title.isEmpty ? category.rawValue : title,
            amount: amount,
            date: Date()
        )
        MillionaireRoadState.cashflowEntries.insert(entry, at: 0)
        MillionaireRoadState.cashflowEntries = Array(MillionaireRoadState.cashflowEntries.prefix(140))
        if kind != .expense {
            MillionaireRoadState.currentNetWorth += amount
            MillionaireRoadState.stats.totalLogged += amount
            MillionaireRoadState.stats.bestEntry = max(MillionaireRoadState.stats.bestEntry, amount)
        }
        MillionaireRoadState.stats.logCount += 1
        MillionaireRoadUpdateStreak()
        if kind == .saving { MillionaireRoadAdvanceGoal(.emergencyFund, by: 1) }
        if category == .investment { MillionaireRoadAdvanceGoal(.investingHabit, by: 1) }
        if category == .sideIncome || category == .business { MillionaireRoadAdvanceGoal(.skillGrowth, by: 1) }
        return "\(kind.rawValue) saved."
    }

    func MillionaireRoadSubtractCapital(category: MillionaireRoadCashflowCategory, title: String, amount: Double) -> String {
        guard amount > 0 else { return "Enter a positive amount." }
        let entry = MillionaireRoadCashflowEntry(
            id: UUID(),
            kind: .expense,
            category: category,
            title: title.isEmpty ? "Capital withdrawal" : title,
            amount: amount,
            date: Date()
        )
        MillionaireRoadState.cashflowEntries.insert(entry, at: 0)
        MillionaireRoadState.cashflowEntries = Array(MillionaireRoadState.cashflowEntries.prefix(140))
        MillionaireRoadState.currentNetWorth = max(0, MillionaireRoadState.currentNetWorth - amount)
        MillionaireRoadState.stats.logCount += 1
        MillionaireRoadUpdateStreak()
        return "-\(MillionaireRoadCurrency(amount)) removed from capital."
    }

    func MillionaireRoadCompleteGoalBuilder(startingCapital: Double, monthlyIncome: Double, monthlyExpenses: Double, sideIncome: Double, targetDate: Date, riskStyle: String) {
        MillionaireRoadState.startingCapital = max(0, startingCapital)
        MillionaireRoadState.currentNetWorth = max(0, startingCapital)
        MillionaireRoadState.monthlyIncome = max(0, monthlyIncome)
        MillionaireRoadState.monthlyExpenses = max(0, monthlyExpenses)
        MillionaireRoadState.monthlySideIncome = max(0, sideIncome)
        MillionaireRoadState.monthlyProfitTarget = max(100, monthlyIncome + sideIncome - monthlyExpenses)
        MillionaireRoadState.targetDate = targetDate
        MillionaireRoadState.riskStyle = riskStyle
        MillionaireRoadState.hasCompletedGoalBuilder = true
    }

    func MillionaireRoadUpdatePlanningInputs(monthlyIncome: Double, monthlyExpenses: Double, sideIncome: Double, targetDate: Date, riskStyle: String) -> String {
        MillionaireRoadState.monthlyIncome = max(0, monthlyIncome)
        MillionaireRoadState.monthlyExpenses = max(0, monthlyExpenses)
        MillionaireRoadState.monthlySideIncome = max(0, sideIncome)
        MillionaireRoadState.monthlyProfitTarget = max(100, monthlyIncome + sideIncome - monthlyExpenses)
        MillionaireRoadState.targetDate = targetDate
        MillionaireRoadState.riskStyle = riskStyle
        return "Planning inputs updated."
    }

    func MillionaireRoadSkipGoalBuilder() {
        MillionaireRoadState.hasCompletedGoalBuilder = true
    }

    func MillionaireRoadAdjustTarget(_ value: Double) {
        MillionaireRoadState.monthlyProfitTarget = max(100, value)
    }

    func MillionaireRoadResetProgress() {
        var state = MillionaireRoad.MillionaireRoadState()
        state.sounds = MillionaireRoadState.sounds
        state.haptics = MillionaireRoadState.haptics
        state.reducedMotion = MillionaireRoadState.reducedMotion
        MillionaireRoadState = state
    }

    func MillionaireRoadCompleteGoal(_ goal: MillionaireRoadGoalType) -> String {
        guard let index = MillionaireRoadState.goals.firstIndex(where: { $0.id == goal }) else { return "Goal not found." }
        MillionaireRoadState.goals[index].progress = MillionaireRoadState.goals[index].target
        MillionaireRoadState.goals[index].isComplete = true
        return "\(goal.rawValue) marked complete."
    }

    func MillionaireRoadIncrementGoal(_ goal: MillionaireRoadGoalType) -> String {
        guard let index = MillionaireRoadState.goals.firstIndex(where: { $0.id == goal }) else { return "Goal not found." }
        guard !MillionaireRoadState.goals[index].isComplete else { return "\(goal.rawValue) is already complete." }
        MillionaireRoadState.goals[index].progress = min(MillionaireRoadState.goals[index].target, MillionaireRoadState.goals[index].progress + 1)
        MillionaireRoadState.goals[index].isComplete = MillionaireRoadState.goals[index].progress >= MillionaireRoadState.goals[index].target
        return "\(goal.rawValue) progress updated."
    }

    func MillionaireRoadCurrency(_ value: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.groupingSeparator = ","
        formatter.maximumFractionDigits = 0
        formatter.locale = Locale(identifier: "en_US_POSIX")
        let amount = formatter.string(from: NSNumber(value: value)) ?? "\(Int(value))"
        return "$\(amount)"
    }

    private func MillionaireRoadAdvanceGoal(_ goal: MillionaireRoadGoalType, by amount: Int) {
        guard amount > 0, let index = MillionaireRoadState.goals.firstIndex(where: { $0.id == goal }) else { return }
        MillionaireRoadState.goals[index].progress = min(MillionaireRoadState.goals[index].target, MillionaireRoadState.goals[index].progress + amount)
        MillionaireRoadState.goals[index].isComplete = MillionaireRoadState.goals[index].progress >= MillionaireRoadState.goals[index].target
    }

    private func MillionaireRoadUpdateStreak() {
        let calendar = Calendar.current
        if let last = MillionaireRoadState.stats.lastLogDate {
            if calendar.isDateInYesterday(last) {
                MillionaireRoadState.stats.streak += 1
            } else if !calendar.isDateInToday(last) {
                MillionaireRoadState.stats.streak = 1
            }
        } else {
            MillionaireRoadState.stats.streak = 1
        }
        MillionaireRoadState.stats.lastLogDate = Date()
    }

    private func MillionaireRoadNormalizeState() {
        if MillionaireRoadState.entries.isEmpty && MillionaireRoadState.stats.logCount == 0 && MillionaireRoadState.currentNetWorth == 24_500 {
            MillionaireRoadState.currentNetWorth = 0
        }
        if MillionaireRoadState.cashflowEntries.isEmpty && !MillionaireRoadState.entries.isEmpty {
            MillionaireRoadState.cashflowEntries = MillionaireRoadState.entries.map {
                MillionaireRoadCashflowEntry(id: $0.id, kind: .income, category: .business, title: $0.title, amount: $0.amount, date: $0.date)
            }
        }
        for type in MillionaireRoadGoalType.allCases where !MillionaireRoadState.goals.contains(where: { $0.id == type }) {
            MillionaireRoadState.goals.append(MillionaireRoadGoal(id: type, progress: 0, target: type == .monthlyIncome ? 12 : 5, isComplete: false))
        }
    }

    private func MillionaireRoadPersistState() {
        guard let data = try? JSONEncoder().encode(MillionaireRoadState) else { return }
        UserDefaults.standard.set(data, forKey: MillionaireRoadKeys.state)
    }

    private static func MillionaireRoadRestoreState() -> MillionaireRoadState? {
        guard let data = UserDefaults.standard.data(forKey: MillionaireRoadKeys.state) else { return nil }
        return try? JSONDecoder().decode(MillionaireRoad.MillionaireRoadState.self, from: data)
    }
}
