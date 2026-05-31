import SwiftUI

struct MillionaireRoadAppShell: View {
    @EnvironmentObject private var MillionaireRoadStore: MillionaireRoadLocalStore
    var MillionaireRoadShowToast: (String) -> Void

    var body: some View {
        GeometryReader { proxy in
            ZStack {
                MillionaireRoadAppBackground()

                VStack(spacing: 0) {
                    Group {
                        switch MillionaireRoadStore.MillionaireRoadState.selectedTab {
                        case .road:
                            MillionaireRoadDashboardScreen(MillionaireRoadShowToast: MillionaireRoadShowToast)
                        case .log:
                            MillionaireRoadLogScreen(MillionaireRoadShowToast: MillionaireRoadShowToast)
                        case .plan:
                            MillionaireRoadPlanScreen(MillionaireRoadShowToast: MillionaireRoadShowToast)
                        case .insights:
                            MillionaireRoadInsightsScreen()
                        case .profile:
                            MillionaireRoadProfileScreen()
                        }
                    }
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
                .frame(width: proxy.size.width, height: proxy.size.height)
            }
            .frame(width: proxy.size.width, height: proxy.size.height)
            .clipped()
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
                                .minimumScaleFactor(0.72)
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

struct MillionaireRoadDashboardScreen: View {
    @EnvironmentObject private var MillionaireRoadStore: MillionaireRoadLocalStore
    var MillionaireRoadShowToast: (String) -> Void

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                MillionaireRoadHeader(title: "Millionaire Road GO", subtitle: "TRACK THE ROAD TO $1M", balance: MillionaireRoadStore.MillionaireRoadNetWorthText)
                MillionaireRoadDashboardHero()

                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                    MillionaireRoadStatTile(title: "Current Level", value: MillionaireRoadStore.MillionaireRoadCurrentLevel.title, icon: "flag.checkered", color: MillionaireRoadTheme.gold)
                    MillionaireRoadStatTile(title: "This Month", value: MillionaireRoadStore.MillionaireRoadCurrency(MillionaireRoadStore.MillionaireRoadMonthlyLogged), icon: "calendar", color: MillionaireRoadTheme.green)
                    MillionaireRoadStatTile(title: "ETA", value: "\(MillionaireRoadStore.MillionaireRoadProjectedMonths)m", icon: "timer", color: MillionaireRoadTheme.cyan)
                    MillionaireRoadStatTile(title: "Logs", value: "\(MillionaireRoadStore.MillionaireRoadState.stats.logCount)", icon: "list.bullet.clipboard", color: MillionaireRoadTheme.purple)
                }

                MillionaireRoadTrendCard()
                MillionaireRoadSourceMixCard()
                MillionaireRoadLevelRoad()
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

                LinearGradient(
                    colors: [Color.black.opacity(0.76), Color.black.opacity(0.22), Color.black.opacity(0.80)],
                    startPoint: .leading,
                    endPoint: .trailing
                )
                .frame(width: width, height: 292)
                .clipShape(RoundedRectangle(cornerRadius: 26))

                Image("MillionaireRoadWalker")
                    .resizable()
                    .scaledToFit()
                    .frame(height: 188)
                    .frame(width: width, alignment: .trailing)
                    .padding(.trailing, 4)
                    .padding(.bottom, 46)
                    .allowsHitTesting(false)

                VStack(alignment: .leading, spacing: 12) {
                    Image("MillionaireRoadLogo")
                        .resizable()
                        .scaledToFit()
                        .frame(width: min(164, width * 0.46))
                    VStack(alignment: .leading, spacing: 4) {
                        Text(MillionaireRoadStore.MillionaireRoadNetWorthText)
                            .font(.system(size: 31, weight: .black))
                            .lineLimit(1)
                            .minimumScaleFactor(0.65)
                        Text("Current road value")
                            .font(.system(size: 11, weight: .black))
                            .foregroundStyle(MillionaireRoadTheme.gold)
                    }
                    Spacer(minLength: 0)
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
                    .background(Color.black.opacity(0.42), in: RoundedRectangle(cornerRadius: 16))
                }
                .padding(16)
                .frame(width: width, height: 292, alignment: .leading)
            }
            .frame(width: width, height: 292)
            .overlay(RoundedRectangle(cornerRadius: 26).stroke(MillionaireRoadTheme.gold.opacity(0.45), lineWidth: 1.5))
        }
        .frame(height: 292)
    }
}

struct MillionaireRoadLogScreen: View {
    @EnvironmentObject private var MillionaireRoadStore: MillionaireRoadLocalStore
    @State private var MillionaireRoadAmount = ""
    @State private var MillionaireRoadTitle = ""
    @State private var MillionaireRoadType = MillionaireRoadIncomeType.business
    var MillionaireRoadShowToast: (String) -> Void

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                MillionaireRoadHeader(title: "Profit Log", subtitle: "ADD PROGRESS", balance: MillionaireRoadStore.MillionaireRoadNetWorthText)
                VStack(alignment: .leading, spacing: 14) {
                    Text("Add income, savings, or investment growth")
                        .font(.system(size: 20, weight: .black))
                    Picker("Type", selection: $MillionaireRoadType) {
                        ForEach(MillionaireRoadIncomeType.allCases) { type in
                            Text(type.rawValue).tag(type)
                        }
                    }
                    .pickerStyle(.segmented)
                    TextField("Title, e.g. freelance project", text: $MillionaireRoadTitle)
                        .MillionaireRoadInputSurface()
                    TextField("Amount", text: $MillionaireRoadAmount)
                        .keyboardType(.decimalPad)
                        .MillionaireRoadInputSurface()
                    Button {
                        let value = Double(MillionaireRoadAmount.replacingOccurrences(of: ",", with: ".")) ?? 0
                        MillionaireRoadShowToast(MillionaireRoadStore.MillionaireRoadAddEntry(type: MillionaireRoadType, title: MillionaireRoadTitle, amount: value))
                        if value > 0 {
                            MillionaireRoadAmount = ""
                            MillionaireRoadTitle = ""
                        }
                    } label: {
                        Label("Add to Road", systemImage: "plus.circle.fill")
                    }
                    .buttonStyle(MillionaireRoadPrimaryButtonStyle())
                }
                .padding(16)
                .MillionaireRoadPanel(cornerRadius: 24)

                MillionaireRoadEntryList()
            }
            .MillionaireRoadScreenPadding()
        }
        .scrollIndicators(.hidden)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

struct MillionaireRoadPlanScreen: View {
    @EnvironmentObject private var MillionaireRoadStore: MillionaireRoadLocalStore
    var MillionaireRoadShowToast: (String) -> Void

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                MillionaireRoadHeader(title: "Road Plan", subtitle: "BUILD MONEY SYSTEMS", balance: MillionaireRoadStore.MillionaireRoadNetWorthText)
                VStack(alignment: .leading, spacing: 14) {
                    Text("Monthly profit target")
                        .font(.system(size: 20, weight: .black))
                    Slider(value: Binding(get: {
                        MillionaireRoadStore.MillionaireRoadState.monthlyProfitTarget
                    }, set: {
                        MillionaireRoadStore.MillionaireRoadAdjustTarget($0)
                    }), in: 500...50_000, step: 500)
                    .tint(MillionaireRoadTheme.gold)
                    Text(MillionaireRoadStore.MillionaireRoadCurrency(MillionaireRoadStore.MillionaireRoadState.monthlyProfitTarget))
                        .font(.system(size: 30, weight: .black))
                        .foregroundStyle(MillionaireRoadTheme.gold)
                }
                .padding(16)
                .MillionaireRoadPanel()

                MillionaireRoadScenarioCard()
                MillionaireRoadActionChecklist(MillionaireRoadShowToast: MillionaireRoadShowToast)
            }
            .MillionaireRoadScreenPadding()
        }
        .scrollIndicators(.hidden)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

struct MillionaireRoadInsightsScreen: View {
    @EnvironmentObject private var MillionaireRoadStore: MillionaireRoadLocalStore

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                MillionaireRoadHeader(title: "Insights", subtitle: "READ YOUR MOMENTUM", balance: MillionaireRoadStore.MillionaireRoadNetWorthText)
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                    MillionaireRoadStatTile(title: "Best Entry", value: MillionaireRoadStore.MillionaireRoadCurrency(MillionaireRoadStore.MillionaireRoadState.stats.bestEntry), icon: "crown.fill", color: MillionaireRoadTheme.gold)
                    MillionaireRoadStatTile(title: "Streak", value: "\(MillionaireRoadStore.MillionaireRoadState.stats.streak)d", icon: "flame.fill", color: MillionaireRoadTheme.orange)
                    MillionaireRoadStatTile(title: "Total Logged", value: MillionaireRoadStore.MillionaireRoadCurrency(MillionaireRoadStore.MillionaireRoadState.stats.totalLogged), icon: "sum", color: MillionaireRoadTheme.green)
                    MillionaireRoadStatTile(title: "Remaining", value: MillionaireRoadStore.MillionaireRoadRemainingText, icon: "map.fill", color: MillionaireRoadTheme.cyan)
                }
                MillionaireRoadTrendCard()
                MillionaireRoadSourceMixCard()
                MillionaireRoadAdviceCard()
            }
            .MillionaireRoadScreenPadding()
        }
        .scrollIndicators(.hidden)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

struct MillionaireRoadProfileScreen: View {
    @EnvironmentObject private var MillionaireRoadStore: MillionaireRoadLocalStore

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                MillionaireRoadHeader(title: "Profile", subtitle: "ROAD CONTROL CENTER", balance: MillionaireRoadStore.MillionaireRoadNetWorthText)
                VStack(spacing: 12) {
                    Image("MillionaireRoadMan")
                        .resizable()
                        .scaledToFit()
                        .frame(height: 178)
                    Text("Road Builder")
                        .font(.system(size: 26, weight: .black))
                    MillionaireRoadSmallPill(text: MillionaireRoadStore.MillionaireRoadCurrentLevel.title, color: MillionaireRoadTheme.gold)
                }
                .frame(maxWidth: .infinity)
                .padding(16)
                .MillionaireRoadPanel(cornerRadius: 28)

                MillionaireRoadProfileStatsCard()
                MillionaireRoadInlineSettingsCard()
            }
            .MillionaireRoadScreenPadding()
        }
        .scrollIndicators(.hidden)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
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

struct MillionaireRoadLevelRoad: View {
    @EnvironmentObject private var MillionaireRoadStore: MillionaireRoadLocalStore

    var body: some View {
        VStack(alignment: .leading, spacing: 13) {
            Text("Millionaire Map")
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

struct MillionaireRoadEntryList: View {
    @EnvironmentObject private var MillionaireRoadStore: MillionaireRoadLocalStore

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Recent Progress")
                .font(.system(size: 20, weight: .black))
            if MillionaireRoadStore.MillionaireRoadState.entries.isEmpty {
                Text("No entries yet. Add your first profit, saving, or investment growth.")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundStyle(MillionaireRoadTheme.muted)
            } else {
                ForEach(MillionaireRoadStore.MillionaireRoadState.entries.prefix(8)) { entry in
                    HStack {
                        Image("MillionaireRoadCoin")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 34, height: 34)
                        VStack(alignment: .leading, spacing: 3) {
                            Text(entry.title)
                                .font(.system(size: 14, weight: .black))
                            Text(entry.type.rawValue)
                                .font(.system(size: 11, weight: .bold))
                                .foregroundStyle(MillionaireRoadTheme.muted)
                        }
                        Spacer()
                        Text(MillionaireRoadStore.MillionaireRoadCurrency(entry.amount))
                            .font(.system(size: 14, weight: .black))
                            .foregroundStyle(MillionaireRoadTheme.gold)
                    }
                    .padding(10)
                    .background(Color.white.opacity(0.055), in: RoundedRectangle(cornerRadius: 14))
                }
            }
        }
        .padding(16)
        .MillionaireRoadPanel()
    }
}

struct MillionaireRoadAdviceCard: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Next Smart Moves")
                .font(.system(size: 20, weight: .black))
            MillionaireRoadAdviceRow(icon: "1.circle.fill", text: "Log every profit source so your trend line stays honest.")
            MillionaireRoadAdviceRow(icon: "2.circle.fill", text: "Push one scalable lane: business, side project, or investing.")
            MillionaireRoadAdviceRow(icon: "3.circle.fill", text: "Review your monthly target and raise it when it becomes easy.")
        }
        .padding(16)
        .MillionaireRoadPanel()
    }
}

struct MillionaireRoadAdviceRow: View {
    var icon: String
    var text: String

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: icon)
                .foregroundStyle(MillionaireRoadTheme.gold)
            Text(text)
                .font(.system(size: 13, weight: .bold))
                .foregroundStyle(MillionaireRoadTheme.muted)
        }
    }
}

struct MillionaireRoadTrendCard: View {
    @EnvironmentObject private var MillionaireRoadStore: MillionaireRoadLocalStore

    private var maxValue: Double {
        max(1, MillionaireRoadStore.MillionaireRoadMonthlyTrend.map(\.value).max() ?? 1)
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
                            .fill(
                                LinearGradient(colors: [MillionaireRoadTheme.gold, MillionaireRoadTheme.orange], startPoint: .top, endPoint: .bottom)
                            )
                            .frame(height: max(8, CGFloat(point.value / maxValue) * 104))
                            .overlay(alignment: .top) {
                                if point.value > 0 {
                                    Text(MillionaireRoadStore.MillionaireRoadCurrency(point.value))
                                        .font(.system(size: 9, weight: .black))
                                        .foregroundStyle(MillionaireRoadTheme.abyss)
                                        .lineLimit(1)
                                        .minimumScaleFactor(0.55)
                                        .padding(.top, 4)
                                }
                            }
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

struct MillionaireRoadSourceMixCard: View {
    @EnvironmentObject private var MillionaireRoadStore: MillionaireRoadLocalStore

    private var total: Double {
        max(1, MillionaireRoadStore.MillionaireRoadSourceSlices.reduce(0) { $0 + $1.value })
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 13) {
            Text("Source Mix")
                .font(.system(size: 20, weight: .black))
            ForEach(MillionaireRoadStore.MillionaireRoadSourceSlices) { slice in
                VStack(alignment: .leading, spacing: 7) {
                    HStack {
                        Text(slice.type.rawValue)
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
                                .fill(MillionaireRoadColorForIncome(slice.type))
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

struct MillionaireRoadScenarioCard: View {
    @EnvironmentObject private var MillionaireRoadStore: MillionaireRoadLocalStore

    private var scenarios: [(String, Double, Color)] {
        [
            ("Steady", 0.75, MillionaireRoadTheme.cyan),
            ("Target", 1.0, MillionaireRoadTheme.gold),
            ("Sprint", 1.5, MillionaireRoadTheme.green)
        ]
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 13) {
            Text("Route Simulator")
                .font(.system(size: 20, weight: .black))
            ForEach(scenarios, id: \.0) { name, multiplier, color in
                let monthly = max(1, MillionaireRoadStore.MillionaireRoadState.monthlyProfitTarget * multiplier)
                let months = Int(ceil(max(0, MillionaireRoadStore.MillionaireRoadState.targetAmount - MillionaireRoadStore.MillionaireRoadState.currentNetWorth) / monthly))
                HStack {
                    Image(systemName: "arrow.triangle.turn.up.right.circle.fill")
                        .foregroundStyle(color)
                    VStack(alignment: .leading, spacing: 3) {
                        Text(name)
                            .font(.system(size: 14, weight: .black))
                        Text("\(MillionaireRoadStore.MillionaireRoadCurrency(monthly))/month")
                            .font(.system(size: 11, weight: .bold))
                            .foregroundStyle(MillionaireRoadTheme.muted)
                    }
                    Spacer()
                    Text("\(months)m")
                        .font(.system(size: 18, weight: .black))
                }
                .padding(12)
                .background(Color.white.opacity(0.055), in: RoundedRectangle(cornerRadius: 16))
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

struct MillionaireRoadProfileStatsCard: View {
    @EnvironmentObject private var MillionaireRoadStore: MillionaireRoadLocalStore

    var body: some View {
        VStack(alignment: .leading, spacing: 13) {
            Text("Road Metrics")
                .font(.system(size: 20, weight: .black))
            MillionaireRoadMetricRow(title: "Average entry", value: MillionaireRoadStore.MillionaireRoadCurrency(MillionaireRoadStore.MillionaireRoadAverageEntry), icon: "divide.circle.fill")
            MillionaireRoadMetricRow(title: "Best entry", value: MillionaireRoadStore.MillionaireRoadCurrency(MillionaireRoadStore.MillionaireRoadState.stats.bestEntry), icon: "star.circle.fill")
            MillionaireRoadMetricRow(title: "Logged records", value: "\(MillionaireRoadStore.MillionaireRoadState.stats.logCount)", icon: "list.bullet.circle.fill")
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

struct MillionaireRoadMetricRow: View {
    var title: String
    var value: String
    var icon: String

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundStyle(MillionaireRoadTheme.gold)
                .frame(width: 34, height: 34)
                .background(Color.white.opacity(0.08), in: Circle())
            Text(title)
                .font(.system(size: 14, weight: .bold))
                .foregroundStyle(MillionaireRoadTheme.muted)
            Spacer()
            Text(value)
                .font(.system(size: 15, weight: .black))
        }
        .padding(12)
        .background(Color.white.opacity(0.055), in: RoundedRectangle(cornerRadius: 16))
    }
}

private func MillionaireRoadColorForIncome(_ type: MillionaireRoadIncomeType) -> Color {
    switch type {
    case .salary: return MillionaireRoadTheme.cyan
    case .business: return MillionaireRoadTheme.gold
    case .sideProject: return MillionaireRoadTheme.purple
    case .investment: return MillionaireRoadTheme.green
    case .saving: return MillionaireRoadTheme.orange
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
