import SwiftUI

enum MillionaireRoadTheme {
    static let asphalt = Color(red: 0.10, green: 0.12, blue: 0.15)
    static let deep = Color(red: 0.04, green: 0.06, blue: 0.08)
    static let panel = Color(red: 0.12, green: 0.15, blue: 0.19)
    static let raised = Color(red: 0.18, green: 0.22, blue: 0.27)
    static let gold = Color(red: 1.00, green: 0.78, blue: 0.14)
    static let orange = Color(red: 1.00, green: 0.44, blue: 0.15)
    static let green = Color(red: 0.39, green: 0.86, blue: 0.26)
    static let cyan = Color(red: 0.20, green: 0.78, blue: 0.95)
    static let purple = Color(red: 0.66, green: 0.34, blue: 1.00)
    static let frost = Color(red: 0.96, green: 0.98, blue: 1.00)
    static let muted = Color(red: 0.68, green: 0.72, blue: 0.78)
    static let line = Color.white.opacity(0.13)
    static let abyss = Color(red: 0.04, green: 0.04, blue: 0.04)
    static let warning = Color(red: 1.00, green: 0.27, blue: 0.18)
}

struct MillionaireRoadAppBackground: View {
    var body: some View {
        GeometryReader { proxy in
            ZStack {
                LinearGradient(
                    colors: [
                        MillionaireRoadTheme.deep,
                        Color(red: 0.08, green: 0.10, blue: 0.13),
                        MillionaireRoadTheme.asphalt
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .frame(width: proxy.size.width, height: proxy.size.height)

                Image("MillionaireRoadBackground")
                    .resizable()
                    .scaledToFill()
                    .frame(width: proxy.size.width, height: proxy.size.height)
                    .clipped()
                    .opacity(0.08)
            }
            .frame(width: proxy.size.width, height: proxy.size.height)
        }
        .ignoresSafeArea()
    }
}

struct MillionaireRoadSplashView: View {
    var stage: Int
    var progress: Double
    var isOffline = false

    private var message: String {
        if isOffline { return "Opening offline plan" }
        return ["Starting the engine", "Counting first capital", "Mapping milestones", "Opening the road"][min(stage, 3)]
    }

    var body: some View {
        ZStack {
            MillionaireRoadAppBackground()
            VStack(spacing: 20) {
                Image("MillionaireRoadLogo")
                    .resizable()
                    .scaledToFit()
                    .frame(maxWidth: 300)
                    .shadow(color: MillionaireRoadTheme.gold.opacity(0.5), radius: 22, y: 8)
                ZStack(alignment: .bottom) {
                    GeometryReader { proxy in
                        ZStack(alignment: .bottom) {
                            Image("MillionaireRoadBackground")
                                .resizable()
                                .scaledToFill()
                                .frame(width: proxy.size.width, height: 210)
                                .clipped()
                                .clipShape(RoundedRectangle(cornerRadius: 28))
                            HStack(alignment: .bottom) {
                                Image("MillionaireRoadWalker")
                                    .resizable()
                                    .scaledToFit()
                                    .frame(height: 190)
                                    .offset(x: CGFloat(progress) * 80 - 35)
                                Spacer()
                                Image("MillionaireRoadCoin")
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: 72, height: 72)
                            }
                            .padding(.horizontal, 18)
                        }
                    }
                }
                .frame(height: 210)
                .padding(.horizontal, 22)
                Text(message)
                    .font(.system(size: 18, weight: .black))
                ProgressView(value: progress)
                    .tint(MillionaireRoadTheme.gold)
                    .padding(.horizontal, 42)
            }
            .foregroundStyle(MillionaireRoadTheme.frost)
        }
    }
}
