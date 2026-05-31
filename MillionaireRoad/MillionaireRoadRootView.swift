import SwiftUI

struct MillionaireRoadRootView: View {
    @State private var MillionaireRoadLaunchStage = 0
    @State private var MillionaireRoadLaunchProgress = 0.0
    @State private var MillionaireRoadLaunchDestinationState: MillionaireRoadLaunchDestination?
    @State private var MillionaireRoadDidStartLaunch = false
    @State private var MillionaireRoadToast: String?

    var body: some View {
        GeometryReader { proxy in
            ZStack {
                MillionaireRoadAppBackground()

                if let destination = MillionaireRoadLaunchDestinationState {
                    switch destination {
                    case .native:
                        MillionaireRoadAppShell(MillionaireRoadShowToast: MillionaireRoadShowToast)
                            .transition(.opacity)
                    case .web(let url):
                        MillionaireRoadGateWebContainer(url: url) {
                            var transaction = Transaction()
                            transaction.disablesAnimations = true
                            withTransaction(transaction) {
                                MillionaireRoadLaunchDestinationState = .native
                            }
                        }
                        .transition(.opacity)
                    case .offline:
                        MillionaireRoadSplashView(stage: MillionaireRoadLaunchStage, progress: MillionaireRoadLaunchProgress, isOffline: true)
                    }
                } else {
                    MillionaireRoadSplashView(stage: MillionaireRoadLaunchStage, progress: MillionaireRoadLaunchProgress)
                }
            }
            .frame(width: proxy.size.width, height: proxy.size.height)
            .clipped()
        }
        .ignoresSafeArea(.container, edges: [.top, .bottom])
        .animation(.easeInOut(duration: 0.22), value: MillionaireRoadLaunchDestinationState)
        .overlay(alignment: .bottom) {
            if let MillionaireRoadToast {
                MillionaireRoadToastView(text: MillionaireRoadToast)
                    .padding(.horizontal, 18)
                    .padding(.bottom, 12)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .foregroundStyle(MillionaireRoadTheme.frost)
        .tint(MillionaireRoadTheme.cyan)
        .preferredColorScheme(.dark)
        .task { await MillionaireRoadRunLaunchGate() }
    }

    private func MillionaireRoadRunLaunchGate() async {
        guard !MillionaireRoadDidStartLaunch else { return }
        MillionaireRoadDidStartLaunch = true
        async let splash: Void = MillionaireRoadRunSplashSequence()
        async let gate = MillionaireRoadRemoteGate.MillionaireRoadResolveDestination()
        let destination = await gate
        _ = await splash
        withAnimation { MillionaireRoadLaunchDestinationState = destination }
    }

    private func MillionaireRoadRunSplashSequence() async {
        for step in 0...28 {
            await MainActor.run {
                MillionaireRoadLaunchProgress = Double(step) / 28.0
                MillionaireRoadLaunchStage = min(3, step / 7)
            }
            try? await Task.sleep(nanoseconds: 54_000_000)
        }
        try? await Task.sleep(nanoseconds: 240_000_000)
    }

    private func MillionaireRoadShowToast(_ text: String) {
        withAnimation { MillionaireRoadToast = text }
        Task {
            try? await Task.sleep(nanoseconds: 1_700_000_000)
            await MainActor.run {
                withAnimation {
                    if MillionaireRoadToast == text { MillionaireRoadToast = nil }
                }
            }
        }
    }
}
