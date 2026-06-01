import SwiftUI

struct MillionaireRoadAppShell: View {
    @EnvironmentObject private var MillionaireRoadStore: MillionaireRoadLocalStore
    var MillionaireRoadShowToast: (String) -> Void

    var body: some View {
        GeometryReader { proxy in
            ZStack {
                MillionaireRoadAppBackground()
                if MillionaireRoadStore.MillionaireRoadState.hasCompletedGoalBuilder {
                    VStack(spacing: 0) {
                        MillionaireRoadSelectedScreen(MillionaireRoadShowToast: MillionaireRoadShowToast)
                            .frame(width: proxy.size.width)
                            .frame(maxHeight: .infinity)
                            .background(MillionaireRoadTheme.deep.opacity(0.58))
                            .clipped()

                        MillionaireRoadTabBar()
                            .padding(.horizontal, 12)
                            .padding(.top, 12)
                            .padding(.bottom, 30)
                            .frame(width: proxy.size.width)
                            .background(MillionaireRoadTheme.asphalt.opacity(0.98))
                    }
                } else {
                    MillionaireRoadGoalBuilderScreen(MillionaireRoadShowToast: MillionaireRoadShowToast)
                }
            }
            .frame(width: proxy.size.width, height: proxy.size.height)
            .clipped()
        }
    }
}

struct MillionaireRoadSelectedScreen: View {
    @EnvironmentObject private var MillionaireRoadStore: MillionaireRoadLocalStore
    var MillionaireRoadShowToast: (String) -> Void

    var body: some View {
        switch MillionaireRoadStore.MillionaireRoadState.selectedTab {
        case .road:
            MillionaireRoadDashboardScreen(MillionaireRoadShowToast: MillionaireRoadShowToast)
        case .cashflow:
            MillionaireRoadCashflowScreen(MillionaireRoadShowToast: MillionaireRoadShowToast)
        case .simulate:
            MillionaireRoadSimulatorScreen(MillionaireRoadShowToast: MillionaireRoadShowToast)
        case .learn:
            MillionaireRoadLearnScreen()
        case .reports:
            MillionaireRoadReportsScreen(MillionaireRoadShowToast: MillionaireRoadShowToast)
        }
    }
}

struct MillionaireRoadTabBar: View {
    @EnvironmentObject private var MillionaireRoadStore: MillionaireRoadLocalStore

    var body: some View {
        GeometryReader { proxy in
            let itemWidth = max(54, (proxy.size.width - 32) / CGFloat(MillionaireRoadTab.allCases.count))
            HStack(spacing: 8) {
                ForEach(MillionaireRoadTab.allCases) { tab in
                    Button {
                        MillionaireRoadStore.MillionaireRoadSelectTab(tab)
                    } label: {
                        VStack(spacing: 5) {
                            Image(systemName: tab.icon)
                                .font(.system(size: 18, weight: .black))
                            Text(tab.rawValue)
                                .font(.system(size: 10, weight: .black))
                                .lineLimit(1)
                                .minimumScaleFactor(0.7)
                        }
                        .foregroundStyle(MillionaireRoadStore.MillionaireRoadState.selectedTab == tab ? MillionaireRoadTheme.abyss : MillionaireRoadTheme.frost.opacity(0.76))
                        .frame(width: itemWidth, height: 58)
                        .background(MillionaireRoadStore.MillionaireRoadState.selectedTab == tab ? MillionaireRoadTheme.gold : Color.white.opacity(0.10), in: RoundedRectangle(cornerRadius: 18))
                        .overlay(RoundedRectangle(cornerRadius: 18).stroke(Color.white.opacity(0.12), lineWidth: 1))
                    }
                    .buttonStyle(.plain)
                }
            }
            .frame(width: proxy.size.width, height: 58)
        }
        .frame(height: 58)
    }
}

private extension View {
    func MillionaireRoadScreenPadding() -> some View {
        padding(.horizontal, 18)
            .padding(.top, 108)
            .padding(.bottom, 36)
    }
}

struct MillionaireRoadGoalBuilderScreen: View {
    @EnvironmentObject private var MillionaireRoadStore: MillionaireRoadLocalStore
    @State private var MillionaireRoadCapital = "0"
    @State private var MillionaireRoadIncome = "5000"
    @State private var MillionaireRoadExpenses = "3200"
    @State private var MillionaireRoadSideIncome = "600"
    @State private var MillionaireRoadTargetDate = Calendar.current.date(byAdding: .year, value: 12, to: Date()) ?? Date()
    @State private var MillionaireRoadRisk = "Balanced"
    var MillionaireRoadShowToast: (String) -> Void

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                MillionaireRoadHeader(title: "Build Your Roadmap", subtitle: "PERSONAL CAPITAL PLAN", balance: "$1M")
                VStack(alignment: .leading, spacing: 14) {
                    Text("Create a starting plan")
                        .font(.system(size: 24, weight: .black))
                    Text("Enter rough monthly numbers. The app will turn them into a dashboard, route scenarios, milestones and reports.")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundStyle(MillionaireRoadTheme.muted)
                    MillionaireRoadMoneyField(title: "Starting capital", text: $MillionaireRoadCapital)
                    MillionaireRoadMoneyField(title: "Monthly income", text: $MillionaireRoadIncome)
                    MillionaireRoadMoneyField(title: "Monthly expenses", text: $MillionaireRoadExpenses)
                    MillionaireRoadMoneyField(title: "Side income", text: $MillionaireRoadSideIncome)
                    DatePicker("Target review date", selection: $MillionaireRoadTargetDate, displayedComponents: .date)
                    Picker("Planning style", selection: $MillionaireRoadRisk) {
                        ForEach(["Conservative", "Balanced", "Ambitious"], id: \.self) { Text($0).tag($0) }
                    }
                    .pickerStyle(.segmented)
                    Button {
                        MillionaireRoadStore.MillionaireRoadCompleteGoalBuilder(
                            startingCapital: Double(MillionaireRoadCapital) ?? 0,
                            monthlyIncome: Double(MillionaireRoadIncome) ?? 0,
                            monthlyExpenses: Double(MillionaireRoadExpenses) ?? 0,
                            sideIncome: Double(MillionaireRoadSideIncome) ?? 0,
                            targetDate: MillionaireRoadTargetDate,
                            riskStyle: MillionaireRoadRisk
                        )
                        MillionaireRoadShowToast("Roadmap created")
                    } label: {
                        Label("Create Roadmap", systemImage: "map.fill")
                    }
                    .buttonStyle(MillionaireRoadPrimaryButtonStyle())
                    Button("Use Default Plan") {
                        MillionaireRoadStore.MillionaireRoadSkipGoalBuilder()
                    }
                    .buttonStyle(MillionaireRoadSecondaryButtonStyle())
                }
                .padding(16)
                .MillionaireRoadPanel(cornerRadius: 24)
            }
            .MillionaireRoadScreenPadding()
        }
        .scrollIndicators(.hidden)
    }
}

struct MillionaireRoadDashboardScreen: View {
    @EnvironmentObject private var MillionaireRoadStore: MillionaireRoadLocalStore
    var MillionaireRoadShowToast: (String) -> Void

    var body: some View {
        MillionaireRoadScreen(title: "Capital Road", subtitle: "DASHBOARD", balance: MillionaireRoadStore.MillionaireRoadNetWorthText) {
            MillionaireRoadDashboardHero()
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                MillionaireRoadStatTile(title: "Monthly Surplus", value: MillionaireRoadStore.MillionaireRoadCurrency(MillionaireRoadStore.MillionaireRoadMonthlySurplus), icon: "arrow.up.forward.circle.fill", color: MillionaireRoadTheme.green)
                MillionaireRoadStatTile(title: "Savings Rate", value: "\(Int(MillionaireRoadStore.MillionaireRoadSavingsRate * 100))%", icon: "percent", color: MillionaireRoadTheme.gold)
                MillionaireRoadStatTile(title: "Projected Date", value: MillionaireRoadStore.MillionaireRoadProjectedTargetDateText, icon: "calendar", color: MillionaireRoadTheme.cyan)
                MillionaireRoadStatTile(title: "Next Milestone", value: MillionaireRoadStore.MillionaireRoadNextMilestone.title, icon: "flag.checkered", color: MillionaireRoadTheme.purple)
            }
            MillionaireRoadTrendCard()
            MillionaireRoadLevelRoad()
        }
    }
}

struct MillionaireRoadCashflowScreen: View {
    @EnvironmentObject private var MillionaireRoadStore: MillionaireRoadLocalStore
    @State private var MillionaireRoadKind = MillionaireRoadCashflowKind.income
    @State private var MillionaireRoadCategory = MillionaireRoadCashflowCategory.salary
    @State private var MillionaireRoadTitle = ""
    @State private var MillionaireRoadAmount = ""
    @State private var MillionaireRoadWithdrawTitle = ""
    @State private var MillionaireRoadWithdrawAmount = ""
    var MillionaireRoadShowToast: (String) -> Void

    var body: some View {
        MillionaireRoadScreen(title: "Cashflow", subtitle: "INCOME, EXPENSES, SAVINGS", balance: MillionaireRoadStore.MillionaireRoadCurrency(MillionaireRoadStore.MillionaireRoadMonthlySurplus)) {
            MillionaireRoadCashflowSummary()
            VStack(alignment: .leading, spacing: 14) {
                Text("Add monthly record")
                    .font(.system(size: 20, weight: .black))
                Picker("Type", selection: $MillionaireRoadKind) {
                    ForEach(MillionaireRoadCashflowKind.allCases) { Text($0.rawValue).tag($0) }
                }
                .pickerStyle(.segmented)
                Picker("Category", selection: $MillionaireRoadCategory) {
                    ForEach(MillionaireRoadCashflowCategory.allCases) { Text($0.rawValue).tag($0) }
                }
                TextField("Title", text: $MillionaireRoadTitle)
                    .MillionaireRoadInputSurface()
                TextField("Amount", text: $MillionaireRoadAmount)
                    .keyboardType(.decimalPad)
                    .MillionaireRoadInputSurface()
                Button {
                    let value = Double(MillionaireRoadAmount.replacingOccurrences(of: ",", with: ".")) ?? 0
                    MillionaireRoadShowToast(MillionaireRoadStore.MillionaireRoadAddCashflow(kind: MillionaireRoadKind, category: MillionaireRoadCategory, title: MillionaireRoadTitle, amount: value))
                    if value > 0 {
                        MillionaireRoadAmount = ""
                        MillionaireRoadTitle = ""
                    }
                } label: {
                    Label("Save Record", systemImage: "plus.circle.fill")
                }
                .buttonStyle(MillionaireRoadPrimaryButtonStyle())
            }
            .padding(16)
            .MillionaireRoadPanel(cornerRadius: 24)
            MillionaireRoadCapitalSubtractCard(
                MillionaireRoadTitle: $MillionaireRoadWithdrawTitle,
                MillionaireRoadAmount: $MillionaireRoadWithdrawAmount,
                MillionaireRoadShowToast: MillionaireRoadShowToast
            )
            MillionaireRoadCategoryBreakdownCard()
            MillionaireRoadCashflowList()
        }
        .onChange(of: MillionaireRoadCategory) { newValue in
            MillionaireRoadKind = newValue.defaultKind
        }
    }
}

struct MillionaireRoadSimulatorScreen: View {
    @EnvironmentObject private var MillionaireRoadStore: MillionaireRoadLocalStore
    @State private var MillionaireRoadIncomeBoost = 0.0
    @State private var MillionaireRoadExpenseCut = 0.0
    @State private var MillionaireRoadExtraSide = 0.0
    var MillionaireRoadShowToast: (String) -> Void

    var customMonthly: Double {
        max(1, MillionaireRoadStore.MillionaireRoadMonthlySurplus + MillionaireRoadIncomeBoost + MillionaireRoadExpenseCut + MillionaireRoadExtraSide)
    }

    var customMonths: Int {
        Int(ceil(max(0, MillionaireRoadStore.MillionaireRoadState.targetAmount - MillionaireRoadStore.MillionaireRoadState.currentNetWorth) / customMonthly))
    }

    var body: some View {
        MillionaireRoadScreen(title: "Scenario Simulator", subtitle: "COMPARE ROUTES", balance: "\(customMonths)m") {
            VStack(alignment: .leading, spacing: 16) {
                Text("Custom route")
                    .font(.system(size: 22, weight: .black))
                MillionaireRoadSliderRow(title: "Increase income", value: $MillionaireRoadIncomeBoost, range: 0...50000)
                MillionaireRoadSliderRow(title: "Reduce expenses", value: $MillionaireRoadExpenseCut, range: 0...25000)
                MillionaireRoadSliderRow(title: "Add side income", value: $MillionaireRoadExtraSide, range: 0...50000)
                HStack {
                    MillionaireRoadMetricPill(title: "Monthly surplus", value: MillionaireRoadStore.MillionaireRoadCurrency(customMonthly))
                    MillionaireRoadMetricPill(title: "ETA", value: "\(customMonths) months")
                }
            }
            .padding(16)
            .MillionaireRoadPanel(cornerRadius: 24)

            ForEach(MillionaireRoadStore.MillionaireRoadScenarioResults) { scenario in
                MillionaireRoadScenarioRow(scenario: scenario)
            }
        }
    }
}

struct MillionaireRoadLearnScreen: View {
    var body: some View {
        MillionaireRoadScreen(title: "Knowledge Base", subtitle: "PLANNING BASICS", balance: "\(MillionaireRoadKnowledgeBase.count) guides") {
            ForEach(MillionaireRoadKnowledgeBase) { article in
                MillionaireRoadArticleCard(article: article)
            }
        }
    }
}

struct MillionaireRoadReportsScreen: View {
    @EnvironmentObject private var MillionaireRoadStore: MillionaireRoadLocalStore
    var MillionaireRoadShowToast: (String) -> Void

    var body: some View {
        MillionaireRoadScreen(title: "Road Report", subtitle: "MONTHLY REVIEW", balance: MillionaireRoadStore.MillionaireRoadProjectedTargetDateText) {
            MillionaireRoadReportHero()
            MillionaireRoadSourceMixCard()
            MillionaireRoadActionChecklist(MillionaireRoadShowToast: MillionaireRoadShowToast)
            MillionaireRoadPlanningInputsCard(MillionaireRoadShowToast: MillionaireRoadShowToast)
            MillionaireRoadInlineSettingsCard()
        }
    }
}

struct MillionaireRoadScreen<Content: View>: View {
    var title: String
    var subtitle: String
    var balance: String
    @ViewBuilder var content: Content

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                MillionaireRoadHeader(title: title, subtitle: subtitle, balance: balance)
                content
            }
            .MillionaireRoadScreenPadding()
        }
        .scrollIndicators(.hidden)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

struct MillionaireRoadDashboardHero: View {
    @EnvironmentObject private var MillionaireRoadStore: MillionaireRoadLocalStore

    var body: some View {
        GeometryReader { proxy in
            let width = proxy.size.width
            ZStack(alignment: .bottom) {
                Image("MillionaireRoadBackground")
                    .resizable()
                    .scaledToFill()
                    .frame(width: width, height: 292)
                    .clipped()
                    .clipShape(RoundedRectangle(cornerRadius: 26))
                LinearGradient(colors: [Color.black.opacity(0.76), Color.black.opacity(0.24), Color.black.opacity(0.80)], startPoint: .leading, endPoint: .trailing)
                    .frame(width: width, height: 292)
                    .clipShape(RoundedRectangle(cornerRadius: 26))
                Image("MillionaireRoadWalker")
                    .resizable()
                    .scaledToFit()
                    .frame(height: 180)
                    .frame(width: width, alignment: .trailing)
                    .padding(.trailing, 2)
                    .padding(.bottom, 48)
                VStack(alignment: .leading, spacing: 12) {
                    Image("MillionaireRoadLogo")
                        .resizable()
                        .scaledToFit()
                        .frame(width: min(164, width * 0.46))
                    Text(MillionaireRoadStore.MillionaireRoadNetWorthText)
                        .font(.system(size: 34, weight: .black))
                    Text("Current capital roadmap value")
                        .font(.system(size: 12, weight: .black))
                        .foregroundStyle(MillionaireRoadTheme.gold)
                    Spacer()
                    VStack(alignment: .leading, spacing: 7) {
                        HStack {
                            Text("\(MillionaireRoadStore.MillionaireRoadProgressText) complete")
                                .font(.system(size: 15, weight: .black))
                            Spacer()
                            Text(MillionaireRoadStore.MillionaireRoadRemainingText)
                                .font(.system(size: 13, weight: .black))
                                .foregroundStyle(MillionaireRoadTheme.gold)
                        }
                        ProgressView(value: MillionaireRoadStore.MillionaireRoadProgress)
                            .tint(MillionaireRoadTheme.gold)
                    }
                    .padding(12)
                    .background(Color.black.opacity(0.44), in: RoundedRectangle(cornerRadius: 16))
                }
                .padding(16)
                .frame(width: width, height: 292, alignment: .leading)
            }
            .overlay(RoundedRectangle(cornerRadius: 26).stroke(MillionaireRoadTheme.gold.opacity(0.45), lineWidth: 1.5))
        }
        .frame(height: 292)
    }
}

struct MillionaireRoadStatTile: View {
    var title: String
    var value: String
    var icon: String
    var color: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 9) {
            Image(systemName: icon)
                .font(.system(size: 18, weight: .black))
                .foregroundStyle(color)
            Text(value)
                .font(.system(size: 20, weight: .black))
                .lineLimit(2)
                .minimumScaleFactor(0.62)
            Text(title)
                .font(.system(size: 11, weight: .black))
                .foregroundStyle(MillionaireRoadTheme.muted)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .MillionaireRoadPanel()
    }
}

struct MillionaireRoadMoneyField: View {
    var title: String
    @Binding var text: String

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.system(size: 12, weight: .black))
                .foregroundStyle(MillionaireRoadTheme.muted)
            TextField(title, text: $text)
                .keyboardType(.decimalPad)
                .MillionaireRoadInputSurface()
        }
    }
}

struct MillionaireRoadCashflowSummary: View {
    @EnvironmentObject private var MillionaireRoadStore: MillionaireRoadLocalStore

    var body: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
            MillionaireRoadStatTile(title: "Income", value: MillionaireRoadStore.MillionaireRoadCurrency(MillionaireRoadStore.MillionaireRoadMonthlyIncome), icon: "arrow.down.circle.fill", color: MillionaireRoadTheme.green)
            MillionaireRoadStatTile(title: "Expenses", value: MillionaireRoadStore.MillionaireRoadCurrency(MillionaireRoadStore.MillionaireRoadMonthlyExpenses), icon: "arrow.up.circle.fill", color: MillionaireRoadTheme.orange)
            MillionaireRoadStatTile(title: "Savings", value: MillionaireRoadStore.MillionaireRoadCurrency(MillionaireRoadStore.MillionaireRoadMonthlySavings), icon: "banknote.fill", color: MillionaireRoadTheme.gold)
            MillionaireRoadStatTile(title: "Rate", value: "\(Int(MillionaireRoadStore.MillionaireRoadSavingsRate * 100))%", icon: "percent", color: MillionaireRoadTheme.cyan)
        }
    }
}

struct MillionaireRoadCategoryBreakdownCard: View {
    @EnvironmentObject private var MillionaireRoadStore: MillionaireRoadLocalStore

    var total: Double {
        max(1, MillionaireRoadStore.MillionaireRoadCategorySlices.reduce(0) { $0 + $1.value })
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 13) {
            Text("Category Breakdown")
                .font(.system(size: 20, weight: .black))
            ForEach(MillionaireRoadStore.MillionaireRoadCategorySlices.filter { $0.value > 0 }) { slice in
                HStack(spacing: 10) {
                    Image(systemName: slice.category.icon)
                        .foregroundStyle(MillionaireRoadTheme.gold)
                        .frame(width: 28)
                    VStack(alignment: .leading, spacing: 5) {
                        HStack {
                            Text(slice.category.rawValue)
                                .font(.system(size: 13, weight: .black))
                            Spacer()
                            Text(MillionaireRoadStore.MillionaireRoadCurrency(slice.value))
                                .font(.system(size: 13, weight: .black))
                        }
                        ProgressView(value: slice.value / total)
                            .tint(MillionaireRoadTheme.gold)
                    }
                }
            }
            if MillionaireRoadStore.MillionaireRoadCategorySlices.allSatisfy({ $0.value == 0 }) {
                Text("Add income, expenses or savings to build your category report.")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundStyle(MillionaireRoadTheme.muted)
            }
        }
        .padding(16)
        .MillionaireRoadPanel()
    }
}

struct MillionaireRoadCashflowList: View {
    @EnvironmentObject private var MillionaireRoadStore: MillionaireRoadLocalStore

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Recent Records")
                .font(.system(size: 20, weight: .black))
            if MillionaireRoadStore.MillionaireRoadState.cashflowEntries.isEmpty {
                Text("No records yet. Add your first cashflow entry.")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundStyle(MillionaireRoadTheme.muted)
            } else {
                ForEach(MillionaireRoadStore.MillionaireRoadState.cashflowEntries.prefix(10)) { entry in
                    MillionaireRoadCashflowRow(entry: entry)
                }
            }
        }
        .padding(16)
        .MillionaireRoadPanel()
    }
}

struct MillionaireRoadCashflowRow: View {
    @EnvironmentObject private var MillionaireRoadStore: MillionaireRoadLocalStore
    var entry: MillionaireRoadCashflowEntry

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: entry.category.icon)
                .foregroundStyle(entry.kind == .expense ? MillionaireRoadTheme.orange : MillionaireRoadTheme.green)
                .frame(width: 34, height: 34)
                .background(Color.white.opacity(0.08), in: Circle())
            VStack(alignment: .leading, spacing: 3) {
                Text(entry.title)
                    .font(.system(size: 14, weight: .black))
                Text("\(entry.category.rawValue) · \(entry.kind.rawValue)")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundStyle(MillionaireRoadTheme.muted)
            }
            Spacer()
            Text((entry.kind == .expense ? "-" : "+") + MillionaireRoadStore.MillionaireRoadCurrency(entry.amount))
                .font(.system(size: 14, weight: .black))
                .foregroundStyle(entry.kind == .expense ? MillionaireRoadTheme.orange : MillionaireRoadTheme.gold)
        }
        .padding(10)
        .background(Color.white.opacity(0.055), in: RoundedRectangle(cornerRadius: 14))
    }
}

struct MillionaireRoadCapitalSubtractCard: View {
    @EnvironmentObject private var MillionaireRoadStore: MillionaireRoadLocalStore
    @Binding var MillionaireRoadTitle: String
    @Binding var MillionaireRoadAmount: String
    var MillionaireRoadShowToast: (String) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 13) {
            HStack(spacing: 10) {
                Image(systemName: "minus.circle.fill")
                    .foregroundStyle(MillionaireRoadTheme.orange)
                    .font(.system(size: 22, weight: .black))
                VStack(alignment: .leading, spacing: 3) {
                    Text("Subtract from capital")
                        .font(.system(size: 20, weight: .black))
                    Text("Use this for withdrawals from money already accumulated on the road.")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(MillionaireRoadTheme.muted)
                }
            }
            TextField("Reason, e.g. emergency repair", text: $MillionaireRoadTitle)
                .MillionaireRoadInputSurface()
            TextField("Amount", text: $MillionaireRoadAmount)
                .keyboardType(.decimalPad)
                .MillionaireRoadInputSurface()
            Button {
                let value = Double(MillionaireRoadAmount.replacingOccurrences(of: ",", with: ".")) ?? 0
                let message = MillionaireRoadStore.MillionaireRoadSubtractCapital(category: .lifestyle, title: MillionaireRoadTitle, amount: value)
                MillionaireRoadShowToast(message)
                if value > 0 {
                    MillionaireRoadTitle = ""
                    MillionaireRoadAmount = ""
                }
            } label: {
                Label("Record Withdrawal", systemImage: "minus")
            }
            .buttonStyle(MillionaireRoadSecondaryButtonStyle())
        }
        .padding(16)
        .MillionaireRoadPanel(cornerRadius: 24)
    }
}

struct MillionaireRoadTrendCard: View {
    @EnvironmentObject private var MillionaireRoadStore: MillionaireRoadLocalStore

    var maxValue: Double {
        max(1, MillionaireRoadStore.MillionaireRoadMonthlyTrend.map { abs($0.value) }.max() ?? 1)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text("Momentum Chart")
                    .font(.system(size: 20, weight: .black))
                Spacer()
                MillionaireRoadSmallPill(text: "6 months", color: MillionaireRoadTheme.cyan)
            }
            HStack(alignment: .bottom, spacing: 10) {
                ForEach(MillionaireRoadStore.MillionaireRoadMonthlyTrend) { point in
                    VStack(spacing: 7) {
                        RoundedRectangle(cornerRadius: 8)
                            .fill(LinearGradient(colors: [MillionaireRoadTheme.gold, MillionaireRoadTheme.orange], startPoint: .top, endPoint: .bottom))
                            .frame(height: max(8, CGFloat(abs(point.value) / maxValue) * 104))
                        Text(point.title)
                            .font(.system(size: 10, weight: .black))
                            .foregroundStyle(MillionaireRoadTheme.muted)
                    }
                    .frame(maxWidth: .infinity)
                }
            }
            .frame(height: 142, alignment: .bottom)
        }
        .padding(16)
        .MillionaireRoadPanel()
    }
}

struct MillionaireRoadLevelRoad: View {
    @EnvironmentObject private var MillionaireRoadStore: MillionaireRoadLocalStore

    var body: some View {
        VStack(alignment: .leading, spacing: 13) {
            Text("Milestone Map")
                .font(.system(size: 20, weight: .black))
            ForEach(MillionaireRoadLevels) { level in
                HStack(spacing: 12) {
                    ZStack {
                        Circle()
                            .fill(Color(hex: level.colorHex).opacity(MillionaireRoadStore.MillionaireRoadState.currentNetWorth >= level.amount ? 1 : 0.26))
                            .frame(width: 46, height: 46)
                        Text("\(level.id)")
                            .font(.system(size: 18, weight: .black))
                            .foregroundStyle(MillionaireRoadTheme.abyss)
                    }
                    VStack(alignment: .leading, spacing: 4) {
                        Text(level.title)
                            .font(.system(size: 15, weight: .black))
                        Text("\(MillionaireRoadStore.MillionaireRoadCurrency(level.amount)) · \(level.note)")
                            .font(.system(size: 11, weight: .bold))
                            .foregroundStyle(MillionaireRoadTheme.muted)
                    }
                    Spacer()
                    if MillionaireRoadStore.MillionaireRoadState.currentNetWorth >= level.amount {
                        Image(systemName: "checkmark.seal.fill")
                            .foregroundStyle(MillionaireRoadTheme.green)
                    }
                }
                .padding(12)
                .background(Color.white.opacity(0.055), in: RoundedRectangle(cornerRadius: 16))
            }
        }
        .padding(16)
        .MillionaireRoadPanel()
    }
}

struct MillionaireRoadSliderRow: View {
    @EnvironmentObject private var MillionaireRoadStore: MillionaireRoadLocalStore
    var title: String
    @Binding var value: Double
    var range: ClosedRange<Double>
    @State private var MillionaireRoadManualValue = ""

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(title)
                    .font(.system(size: 13, weight: .black))
                Spacer()
                Text(MillionaireRoadStore.MillionaireRoadCurrency(value))
                    .font(.system(size: 13, weight: .black))
                    .foregroundStyle(MillionaireRoadTheme.gold)
            }
            Slider(value: $value, in: range, step: 100)
                .tint(MillionaireRoadTheme.gold)
            HStack(spacing: 8) {
                TextField("Manual amount", text: $MillionaireRoadManualValue)
                    .keyboardType(.decimalPad)
                    .MillionaireRoadInputSurface()
                Button("Apply") {
                    let typed = Double(MillionaireRoadManualValue.replacingOccurrences(of: ",", with: ".")) ?? value
                    value = min(range.upperBound, max(range.lowerBound, typed))
                }
                .font(.system(size: 12, weight: .black))
                .foregroundStyle(MillionaireRoadTheme.abyss)
                .padding(.horizontal, 12)
                .padding(.vertical, 10)
                .background(MillionaireRoadTheme.gold, in: RoundedRectangle(cornerRadius: 12))
            }
        }
    }
}

struct MillionaireRoadMetricPill: View {
    var title: String
    var value: String

    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(value)
                .font(.system(size: 18, weight: .black))
            Text(title)
                .font(.system(size: 11, weight: .black))
                .foregroundStyle(MillionaireRoadTheme.muted)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(Color.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 14))
    }
}

struct MillionaireRoadScenarioRow: View {
    @EnvironmentObject private var MillionaireRoadStore: MillionaireRoadLocalStore
    var scenario: MillionaireRoadScenarioResult

    var body: some View {
        HStack(spacing: 12) {
            Circle()
                .fill(Color(hex: scenario.colorHex))
                .frame(width: 18, height: 18)
            VStack(alignment: .leading, spacing: 4) {
                Text(scenario.title)
                    .font(.system(size: 16, weight: .black))
                Text(scenario.note)
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(MillionaireRoadTheme.muted)
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 3) {
                Text("\(scenario.months)m")
                    .font(.system(size: 18, weight: .black))
                Text(MillionaireRoadStore.MillionaireRoadCurrency(scenario.monthlySurplus))
                    .font(.system(size: 11, weight: .black))
                    .foregroundStyle(MillionaireRoadTheme.gold)
            }
        }
        .padding(14)
        .MillionaireRoadPanel(cornerRadius: 18)
    }
}

struct MillionaireRoadArticleCard: View {
    var article: MillionaireRoadKnowledgeArticle

    var body: some View {
        DisclosureGroup {
            VStack(alignment: .leading, spacing: 10) {
                ForEach(article.body, id: \.self) { paragraph in
                    Text(paragraph)
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(MillionaireRoadTheme.muted)
                        .lineSpacing(3)
                }
            }
            .padding(.top, 10)
        } label: {
            HStack(spacing: 12) {
                Image(systemName: article.icon)
                    .foregroundStyle(MillionaireRoadTheme.gold)
                    .frame(width: 34, height: 34)
                    .background(Color.white.opacity(0.08), in: Circle())
                VStack(alignment: .leading, spacing: 5) {
                    Text(article.title)
                        .font(.system(size: 17, weight: .black))
                    Text("\(article.readTime) · \(article.summary)")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(MillionaireRoadTheme.muted)
                        .lineLimit(2)
                }
            }
        }
        .padding(16)
        .MillionaireRoadPanel(cornerRadius: 20)
    }
}

struct MillionaireRoadReportHero: View {
    @EnvironmentObject private var MillionaireRoadStore: MillionaireRoadLocalStore

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Monthly Road Report")
                .font(.system(size: 24, weight: .black))
            Text("A local summary based on your user-entered planning records.")
                .font(.system(size: 13, weight: .bold))
                .foregroundStyle(MillionaireRoadTheme.muted)
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                MillionaireRoadMetricPill(title: "Current capital", value: MillionaireRoadStore.MillionaireRoadNetWorthText)
                MillionaireRoadMetricPill(title: "Target gap", value: MillionaireRoadStore.MillionaireRoadRemainingText)
                MillionaireRoadMetricPill(title: "Best entry", value: MillionaireRoadStore.MillionaireRoadCurrency(MillionaireRoadStore.MillionaireRoadState.stats.bestEntry))
                MillionaireRoadMetricPill(title: "Records", value: "\(MillionaireRoadStore.MillionaireRoadState.stats.logCount)")
            }
        }
        .padding(16)
        .MillionaireRoadPanel(cornerRadius: 24)
    }
}

struct MillionaireRoadSourceMixCard: View {
    @EnvironmentObject private var MillionaireRoadStore: MillionaireRoadLocalStore

    private var total: Double {
        max(1, MillionaireRoadStore.MillionaireRoadCategorySlices.reduce(0) { $0 + $1.value })
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 13) {
            Text("Activity Mix")
                .font(.system(size: 20, weight: .black))
            let activeSlices = MillionaireRoadStore.MillionaireRoadCategorySlices.filter { $0.value > 0 }
            if activeSlices.isEmpty {
                Text("Cashflow records will appear here as a category mix for review.")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundStyle(MillionaireRoadTheme.muted)
            }
            ForEach(activeSlices) { slice in
                VStack(alignment: .leading, spacing: 7) {
                    HStack {
                        HStack(spacing: 7) {
                            Image(systemName: slice.category.icon)
                                .foregroundStyle(MillionaireRoadTheme.gold)
                            Text(slice.category.rawValue)
                        }
                            .font(.system(size: 13, weight: .black))
                        Spacer()
                        Text(MillionaireRoadStore.MillionaireRoadCurrency(slice.value))
                            .font(.system(size: 13, weight: .black))
                            .foregroundStyle(MillionaireRoadTheme.gold)
                    }
                    GeometryReader { proxy in
                        ZStack(alignment: .leading) {
                            Capsule().fill(Color.white.opacity(0.08))
                            Capsule()
                                .fill(MillionaireRoadColorForCategory(slice.category))
                                .frame(width: proxy.size.width * CGFloat(slice.value / total))
                        }
                    }
                    .frame(height: 9)
                }
            }
        }
        .padding(16)
        .MillionaireRoadPanel()
    }
}

struct MillionaireRoadActionChecklist: View {
    @EnvironmentObject private var MillionaireRoadStore: MillionaireRoadLocalStore
    var MillionaireRoadShowToast: (String) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Weekly Operating Board")
                .font(.system(size: 20, weight: .black))
            ForEach(MillionaireRoadStore.MillionaireRoadState.goals) { goal in
                HStack(spacing: 12) {
                    Image(systemName: goal.id.icon)
                        .foregroundStyle(goal.isComplete ? MillionaireRoadTheme.green : MillionaireRoadTheme.gold)
                        .frame(width: 34, height: 34)
                        .background(Color.white.opacity(0.08), in: Circle())
                    VStack(alignment: .leading, spacing: 4) {
                        Text(goal.id.rawValue)
                            .font(.system(size: 14, weight: .black))
                        ProgressView(value: Double(goal.progress), total: Double(goal.target))
                            .tint(goal.isComplete ? MillionaireRoadTheme.green : MillionaireRoadTheme.gold)
                    }
                    Button(goal.isComplete ? "Done" : "+1") {
                        MillionaireRoadShowToast(MillionaireRoadStore.MillionaireRoadIncrementGoal(goal.id))
                    }
                    .font(.system(size: 12, weight: .black))
                    .foregroundStyle(goal.isComplete ? MillionaireRoadTheme.muted : MillionaireRoadTheme.abyss)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(goal.isComplete ? Color.white.opacity(0.08) : MillionaireRoadTheme.gold, in: Capsule())
                    .disabled(goal.isComplete)
                }
                .padding(12)
                .background(Color.white.opacity(0.055), in: RoundedRectangle(cornerRadius: 16))
            }
        }
        .padding(16)
        .MillionaireRoadPanel()
    }
}

struct MillionaireRoadInlineSettingsCard: View {
    @EnvironmentObject private var MillionaireRoadStore: MillionaireRoadLocalStore

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("App Controls")
                .font(.system(size: 20, weight: .black))
            Toggle("Sound effects", isOn: $MillionaireRoadStore.MillionaireRoadState.sounds)
            Toggle("Haptics", isOn: $MillionaireRoadStore.MillionaireRoadState.haptics)
            Toggle("Reduced motion", isOn: $MillionaireRoadStore.MillionaireRoadState.reducedMotion)
            Button(role: .destructive) {
                MillionaireRoadStore.MillionaireRoadResetProgress()
            } label: {
                Label("Reset road data", systemImage: "arrow.counterclockwise")
            }
            .buttonStyle(MillionaireRoadSecondaryButtonStyle())
            Text("Millionaire Road GO is a personal planning utility. It tracks user-entered progress only and does not provide financial advice, investment services, purchases, or cash rewards.")
                .font(.system(size: 12, weight: .bold))
                .foregroundStyle(MillionaireRoadTheme.muted)
        }
        .padding(16)
        .MillionaireRoadPanel()
    }
}

struct MillionaireRoadPlanningInputsCard: View {
    @EnvironmentObject private var MillionaireRoadStore: MillionaireRoadLocalStore
    @State private var MillionaireRoadIncome = ""
    @State private var MillionaireRoadExpenses = ""
    @State private var MillionaireRoadSideIncome = ""
    @State private var MillionaireRoadTargetDate = Date()
    @State private var MillionaireRoadRisk = "Balanced"
    @State private var MillionaireRoadDidLoad = false
    var MillionaireRoadShowToast: (String) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 10) {
                Image(systemName: "slider.horizontal.below.rectangle")
                    .foregroundStyle(MillionaireRoadTheme.cyan)
                    .font(.system(size: 22, weight: .black))
                VStack(alignment: .leading, spacing: 3) {
                    Text("Planning Inputs")
                        .font(.system(size: 20, weight: .black))
                    Text("Update salary, expenses and target assumptions without resetting progress.")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(MillionaireRoadTheme.muted)
                }
            }
            MillionaireRoadMoneyField(title: "Monthly income", text: $MillionaireRoadIncome)
            MillionaireRoadMoneyField(title: "Monthly expenses", text: $MillionaireRoadExpenses)
            MillionaireRoadMoneyField(title: "Side income", text: $MillionaireRoadSideIncome)
            DatePicker("Target review date", selection: $MillionaireRoadTargetDate, displayedComponents: .date)
                .font(.system(size: 13, weight: .bold))
            Picker("Planning style", selection: $MillionaireRoadRisk) {
                ForEach(["Conservative", "Balanced", "Ambitious"], id: \.self) { Text($0).tag($0) }
            }
            .pickerStyle(.segmented)
            Button {
                let message = MillionaireRoadStore.MillionaireRoadUpdatePlanningInputs(
                    monthlyIncome: Double(MillionaireRoadIncome.replacingOccurrences(of: ",", with: ".")) ?? MillionaireRoadStore.MillionaireRoadState.monthlyIncome,
                    monthlyExpenses: Double(MillionaireRoadExpenses.replacingOccurrences(of: ",", with: ".")) ?? MillionaireRoadStore.MillionaireRoadState.monthlyExpenses,
                    sideIncome: Double(MillionaireRoadSideIncome.replacingOccurrences(of: ",", with: ".")) ?? MillionaireRoadStore.MillionaireRoadState.monthlySideIncome,
                    targetDate: MillionaireRoadTargetDate,
                    riskStyle: MillionaireRoadRisk
                )
                MillionaireRoadShowToast(message)
            } label: {
                Label("Update Plan", systemImage: "checkmark.circle.fill")
            }
            .buttonStyle(MillionaireRoadPrimaryButtonStyle())
        }
        .padding(16)
        .MillionaireRoadPanel(cornerRadius: 24)
        .onAppear {
            guard !MillionaireRoadDidLoad else { return }
            MillionaireRoadIncome = String(Int(MillionaireRoadStore.MillionaireRoadState.monthlyIncome))
            MillionaireRoadExpenses = String(Int(MillionaireRoadStore.MillionaireRoadState.monthlyExpenses))
            MillionaireRoadSideIncome = String(Int(MillionaireRoadStore.MillionaireRoadState.monthlySideIncome))
            MillionaireRoadTargetDate = MillionaireRoadStore.MillionaireRoadState.targetDate
            MillionaireRoadRisk = MillionaireRoadStore.MillionaireRoadState.riskStyle
            MillionaireRoadDidLoad = true
        }
    }
}

private func MillionaireRoadColorForCategory(_ category: MillionaireRoadCashflowCategory) -> Color {
    switch category.defaultKind {
    case .income: return MillionaireRoadTheme.green
    case .expense: return MillionaireRoadTheme.orange
    case .saving: return MillionaireRoadTheme.gold
    }
}

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let r, g, b: UInt64
        switch hex.count {
        case 6:
            (r, g, b) = ((int >> 16) & 0xff, (int >> 8) & 0xff, int & 0xff)
        default:
            (r, g, b) = (255, 255, 255)
        }
        self.init(.sRGB, red: Double(r) / 255, green: Double(g) / 255, blue: Double(b) / 255, opacity: 1)
    }
}
