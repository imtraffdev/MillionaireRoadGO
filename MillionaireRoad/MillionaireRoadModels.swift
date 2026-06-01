import Foundation

enum MillionaireRoadLaunchDestination: Equatable {
    case native
    case web(URL)
    case offline
}

enum MillionaireRoadTab: String, CaseIterable, Identifiable, Codable {
    case road = "Road"
    case cashflow = "Cashflow"
    case simulate = "Simulate"
    case learn = "Learn"
    case reports = "Reports"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .road: return "road.lanes"
        case .cashflow: return "tray.full.fill"
        case .simulate: return "slider.horizontal.3"
        case .learn: return "book.closed.fill"
        case .reports: return "doc.text.magnifyingglass"
        }
    }
}

enum MillionaireRoadCashflowKind: String, Codable, CaseIterable, Identifiable {
    case income = "Income"
    case expense = "Expense"
    case saving = "Saving"

    var id: String { rawValue }
}

enum MillionaireRoadIncomeType: String, Codable, CaseIterable, Identifiable {
    case salary = "Salary"
    case business = "Business"
    case sideProject = "Side Project"
    case investment = "Investment"
    case saving = "Saving"

    var id: String { rawValue }
}

struct MillionaireRoadProfitEntry: Identifiable, Codable {
    let id: UUID
    var type: MillionaireRoadIncomeType
    var title: String
    var amount: Double
    var date: Date
}

enum MillionaireRoadCashflowCategory: String, Codable, CaseIterable, Identifiable {
    case salary = "Salary"
    case business = "Business"
    case sideIncome = "Side Income"
    case investment = "Investment Growth"
    case housing = "Housing"
    case food = "Food"
    case transport = "Transport"
    case lifestyle = "Lifestyle"
    case debt = "Debt"
    case savings = "Savings"

    var id: String { rawValue }

    var defaultKind: MillionaireRoadCashflowKind {
        switch self {
        case .salary, .business, .sideIncome, .investment: return .income
        case .savings: return .saving
        case .housing, .food, .transport, .lifestyle, .debt: return .expense
        }
    }

    var icon: String {
        switch self {
        case .salary: return "briefcase.fill"
        case .business: return "building.2.fill"
        case .sideIncome: return "sparkles"
        case .investment: return "chart.line.uptrend.xyaxis"
        case .housing: return "house.fill"
        case .food: return "fork.knife"
        case .transport: return "car.fill"
        case .lifestyle: return "bag.fill"
        case .debt: return "creditcard.fill"
        case .savings: return "banknote.fill"
        }
    }
}

struct MillionaireRoadCashflowEntry: Identifiable, Codable {
    let id: UUID
    var kind: MillionaireRoadCashflowKind
    var category: MillionaireRoadCashflowCategory
    var title: String
    var amount: Double
    var date: Date
}

enum MillionaireRoadGoalType: String, Codable, CaseIterable, Identifiable {
    case emergencyFund = "Emergency Fund"
    case monthlyIncome = "Monthly Income"
    case investingHabit = "Investing Habit"
    case skillGrowth = "Skill Growth"
    case debtCleanup = "Debt Cleanup"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .emergencyFund: return "shield.fill"
        case .monthlyIncome: return "calendar.badge.plus"
        case .investingHabit: return "chart.pie.fill"
        case .skillGrowth: return "graduationcap.fill"
        case .debtCleanup: return "scissors"
        }
    }
}

struct MillionaireRoadGoal: Identifiable, Codable {
    let id: MillionaireRoadGoalType
    var progress: Int
    var target: Int
    var isComplete: Bool
}

struct MillionaireRoadStats: Codable {
    var totalLogged = 0.0
    var bestEntry = 0.0
    var logCount = 0
    var streak = 0
    var lastLogDate: Date?
}

struct MillionaireRoadState: Codable {
    var targetAmount = 1_000_000.0
    var currentNetWorth = 0.0
    var startingCapital = 0.0
    var monthlyIncome = 5_000.0
    var monthlyExpenses = 3_200.0
    var monthlySideIncome = 600.0
    var targetDate = Calendar.current.date(byAdding: .year, value: 12, to: Date()) ?? Date()
    var riskStyle = "Balanced"
    var hasCompletedGoalBuilder = false
    var monthlyProfitTarget = 6_000.0
    var selectedTab = MillionaireRoadTab.road
    var entries: [MillionaireRoadProfitEntry] = []
    var cashflowEntries: [MillionaireRoadCashflowEntry] = []
    var goals: [MillionaireRoadGoal] = MillionaireRoadGoalType.allCases.map {
        MillionaireRoadGoal(id: $0, progress: 0, target: $0 == .monthlyIncome ? 12 : 5, isComplete: false)
    }
    var stats = MillionaireRoadStats()
    var sounds = true
    var haptics = true
    var reducedMotion = false
}

struct MillionaireRoadMonthlyPoint: Identifiable {
    let id = UUID()
    let title: String
    let value: Double
}

struct MillionaireRoadSourceSlice: Identifiable {
    let id = UUID()
    let type: MillionaireRoadIncomeType
    let value: Double
}

struct MillionaireRoadCategorySlice: Identifiable {
    let id = UUID()
    let category: MillionaireRoadCashflowCategory
    let value: Double
}

struct MillionaireRoadKnowledgeArticle: Identifiable {
    let id: String
    let title: String
    let readTime: String
    let summary: String
    let body: [String]
    let icon: String
}

struct MillionaireRoadScenarioResult: Identifiable {
    let id = UUID()
    let title: String
    let monthlySurplus: Double
    let months: Int
    let note: String
    let colorHex: String
}

struct MillionaireRoadLevel: Identifiable {
    let id: Int
    let title: String
    let amount: Double
    let colorHex: String
    let note: String
}

let MillionaireRoadLevels: [MillionaireRoadLevel] = [
    MillionaireRoadLevel(id: 1, title: "First Reserve", amount: 1_000, colorHex: "#74D66A", note: "Create the first cash buffer."),
    MillionaireRoadLevel(id: 2, title: "$10K Base", amount: 10_000, colorHex: "#35BDF2", note: "Build stability and tracking discipline."),
    MillionaireRoadLevel(id: 3, title: "$50K Foundation", amount: 50_000, colorHex: "#FFD042", note: "Shape repeatable monthly surplus."),
    MillionaireRoadLevel(id: 4, title: "$100K Builder", amount: 100_000, colorHex: "#FF8A34", note: "Strengthen savings and income lanes."),
    MillionaireRoadLevel(id: 5, title: "$250K Momentum", amount: 250_000, colorHex: "#A95CFF", note: "Review systems and reduce drag."),
    MillionaireRoadLevel(id: 6, title: "$500K Defense", amount: 500_000, colorHex: "#54D8FF", note: "Protect capital and consistency."),
    MillionaireRoadLevel(id: 7, title: "$1M Gate", amount: 1_000_000, colorHex: "#F7C93D", note: "Reach the seven-figure planning target.")
]

let MillionaireRoadKnowledgeBase: [MillionaireRoadKnowledgeArticle] = [
    MillionaireRoadKnowledgeArticle(id: "savings-rate", title: "Savings Rate", readTime: "7 min", summary: "The core number behind a realistic capital plan.", body: ["Savings rate is the percentage of income that remains after recurring expenses. The simple formula is: monthly surplus divided by monthly income. If income is $5,000 and expenses are $3,500, the surplus is $1,500 and the savings rate is 30%.", "This number is useful because it compares lifestyle and progress on the same scale. A larger salary does not automatically create a faster road if expenses rise at the same speed. A smaller income with controlled spending can sometimes produce a stronger path.", "In Millionaire Road GO, the Dashboard shows your savings rate from the values you enter in Cashflow. Use it as a trend signal, not a judgment. The goal is to notice whether the road is getting easier or heavier month by month.", "A practical review question: which one repeatable change would improve the rate this month without making the plan impossible to maintain?"], icon: "percent"),
    MillionaireRoadKnowledgeArticle(id: "cashflow", title: "Cashflow System", readTime: "8 min", summary: "Separate income, expenses, savings and capital changes.", body: ["Cashflow is the movement of money through the month. Income brings resources in, expenses move resources out, and savings are the part intentionally kept for future progress.", "A useful system separates planned monthly flow from current capital. Rent, food and transport affect monthly surplus. A capital withdrawal is different: it reduces the amount already accumulated on the road. That is why the app includes both normal expense tracking and a separate subtract-from-capital action.", "Start with broad categories instead of trying to classify every tiny purchase. Salary, business, side income, housing, food, transport, lifestyle, debt and savings are enough to reveal the main pattern.", "When a category keeps growing, ask whether it is temporary, seasonal or structural. Temporary costs can be noted and watched. Structural costs need a plan, because they repeat and change the projected date."], icon: "arrow.left.arrow.right"),
    MillionaireRoadKnowledgeArticle(id: "emergency", title: "Reserve First", readTime: "6 min", summary: "Why early milestones should protect the plan.", body: ["A reserve is money kept for unexpected events. It is not exciting, but it prevents one problem from breaking the whole roadmap.", "The first milestones in the app are intentionally smaller than $1M. Reaching $1,000, then $10,000 and $50,000 creates visible progress and helps the user build a habit before the final target feels realistic.", "A reserve can also reduce emotional decisions. If an unexpected cost appears, the plan has a buffer. If the buffer is used, log the capital withdrawal and rebuild the reserve before pushing aggressively toward the next stage.", "A practical rule: when progress feels slow, check whether the current milestone is too large. Smaller milestones make behavior easier to repeat."], icon: "shield.fill"),
    MillionaireRoadKnowledgeArticle(id: "scenarios", title: "Scenario Planning", readTime: "9 min", summary: "Test big income jumps and expense changes before acting.", body: ["A scenario is a safe estimate. It lets you ask: what happens if monthly income grows, if expenses drop, or if a new side income appears?", "Large changes matter. A $30,000 monthly income increase completely changes the timeline, so the simulator supports bigger ranges and manual values. This is useful for users planning a promotion, business month, commission cycle or major contract.", "The important comparison is not only the best case. Compare the current pace, an income-growth route, an expense-control route and a combined route. A good plan usually survives more than one version of the future.", "Remember that scenario results are local calculations based on user-entered data. They are planning estimates, not financial advice or investment projections."], icon: "slider.horizontal.3"),
    MillionaireRoadKnowledgeArticle(id: "review", title: "Monthly Review", readTime: "7 min", summary: "Turn records into a concrete next action.", body: ["A monthly review should answer three questions: what increased capital, what reduced momentum, and what should be changed next month?", "Use the Reports tab to compare current capital, target gap, best entry, record count and category mix. These are simple signals, but together they show whether the roadmap is supported by real behavior.", "If the month was strong, identify the repeatable cause. Was it salary, side income, lower expenses or savings discipline? If the month was weak, identify whether the issue was income, spending, debt, or a one-time capital withdrawal.", "End every review with one next action. Examples: add one more income lane, reduce a recurring subscription, rebuild reserve, or update planning inputs because salary changed."], icon: "doc.text.fill"),
    MillionaireRoadKnowledgeArticle(id: "inputs", title: "Updating The Plan", readTime: "5 min", summary: "When salary, expenses or goals change, the roadmap should change too.", body: ["A roadmap is only useful if the assumptions stay current. If salary changes, expenses rise, a side project starts, or the target date becomes unrealistic, update the planning inputs instead of resetting the whole app.", "The app keeps accumulated capital and records, while allowing monthly income, monthly expenses, side income, target date and planning style to be adjusted in Reports.", "Use updates sparingly but honestly. Changing inputs every day creates noise. Updating them after a real life change keeps projections meaningful.", "A good habit is to review assumptions once per month after entering the month’s cashflow records."], icon: "pencil.and.list.clipboard")
]
