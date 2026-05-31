import Foundation

enum MillionaireRoadLaunchDestination: Equatable {
    case native
    case web(URL)
    case offline
}

enum MillionaireRoadTab: String, CaseIterable, Identifiable, Codable {
    case road = "Road"
    case log = "Log"
    case plan = "Plan"
    case insights = "Insights"
    case profile = "Profile"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .road: return "road.lanes"
        case .log: return "plus.circle.fill"
        case .plan: return "target"
        case .insights: return "chart.line.uptrend.xyaxis"
        case .profile: return "person.crop.circle.fill"
        }
    }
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
    var monthlyProfitTarget = 6_000.0
    var selectedTab = MillionaireRoadTab.road
    var entries: [MillionaireRoadProfitEntry] = []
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

struct MillionaireRoadLevel: Identifiable {
    let id: Int
    let title: String
    let amount: Double
    let colorHex: String
    let note: String
}

let MillionaireRoadLevels: [MillionaireRoadLevel] = [
    MillionaireRoadLevel(id: 1, title: "Starter Lane", amount: 10_000, colorHex: "#74D66A", note: "Track every inflow and build awareness."),
    MillionaireRoadLevel(id: 2, title: "Safety Turn", amount: 50_000, colorHex: "#35BDF2", note: "Create stability and reduce leaks."),
    MillionaireRoadLevel(id: 3, title: "Builder Mile", amount: 100_000, colorHex: "#FFD042", note: "Grow repeatable income systems."),
    MillionaireRoadLevel(id: 4, title: "Momentum Road", amount: 250_000, colorHex: "#FF8A34", note: "Scale skills, offers, and investments."),
    MillionaireRoadLevel(id: 5, title: "Capital City", amount: 500_000, colorHex: "#A95CFF", note: "Protect capital and compound decisions."),
    MillionaireRoadLevel(id: 6, title: "Millionaire Gate", amount: 1_000_000, colorHex: "#F7C93D", note: "Reach the seven-figure checkpoint.")
]
