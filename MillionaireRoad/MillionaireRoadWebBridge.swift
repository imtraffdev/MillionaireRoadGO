import SwiftUI
import UIKit
import WebKit

final class MillionaireRoadWebNavigationController: ObservableObject {
    @Published var MillionaireRoadCanGoBack = false
    @Published var MillionaireRoadCanGoForward = false

    private weak var MillionaireRoadWebView: WKWebView?
    private var MillionaireRoadStartURL: URL?

    func MillionaireRoadAttach(_ MillionaireRoadWebView: WKWebView, startURL: URL) {
        self.MillionaireRoadWebView = MillionaireRoadWebView
        self.MillionaireRoadStartURL = startURL
        MillionaireRoadUpdateState()
    }

    func MillionaireRoadUpdateState() {
        MillionaireRoadCanGoBack = MillionaireRoadPreviousAllowedItem() != nil
        MillionaireRoadCanGoForward = MillionaireRoadWebView?.canGoForward ?? false
    }

    func MillionaireRoadGoBack() {
        guard let MillionaireRoadWebView, let item = MillionaireRoadPreviousAllowedItem() else { return }
        MillionaireRoadWebView.go(to: item)
        MillionaireRoadUpdateStateSoon()
    }

    func MillionaireRoadGoForward() {
        guard let MillionaireRoadWebView, MillionaireRoadWebView.canGoForward else { return }
        MillionaireRoadWebView.goForward()
        MillionaireRoadUpdateStateSoon()
    }

    private func MillionaireRoadUpdateStateSoon() {
        MillionaireRoadUpdateState()
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) { [weak self] in
            self?.MillionaireRoadUpdateState()
        }
    }

    private func MillionaireRoadPreviousAllowedItem() -> WKBackForwardListItem? {
        guard let MillionaireRoadWebView else { return nil }
        return MillionaireRoadWebView.backForwardList.backList.reversed().first { item in
            !MillionaireRoadIsStartURL(item.url)
        }
    }

    private func MillionaireRoadIsStartURL(_ url: URL) -> Bool {
        guard let MillionaireRoadStartURL else { return false }
        return MillionaireRoadNormalizedURL(url) == MillionaireRoadNormalizedURL(MillionaireRoadStartURL)
    }

    private func MillionaireRoadNormalizedURL(_ url: URL) -> String {
        var components = URLComponents(url: url, resolvingAgainstBaseURL: false)
        components?.fragment = nil
        var normalized = components?.url?.absoluteString ?? url.absoluteString
        while normalized.hasSuffix("/") {
            normalized.removeLast()
        }
        return normalized.lowercased()
    }
}

struct MillionaireRoadGateWebContainer: View {
    let MillionaireRoadURL: URL
    let MillionaireRoadOnBlockedResponse: () -> Void
    @State private var MillionaireRoadIsWebViewVisible = false
    @StateObject private var MillionaireRoadNavigationController = MillionaireRoadWebNavigationController()

    init(url: URL, onBlockedResponse: @escaping () -> Void) {
        self.MillionaireRoadURL = url
        self.MillionaireRoadOnBlockedResponse = onBlockedResponse
    }

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            MillionaireRoadGateWebView(url: MillionaireRoadURL, onReady: {
                MillionaireRoadIsWebViewVisible = true
            }, onBlockedResponse: MillionaireRoadOnBlockedResponse, onWebViewReady: { MillionaireRoadWebView in
                MillionaireRoadNavigationController.MillionaireRoadAttach(MillionaireRoadWebView, startURL: MillionaireRoadURL)
            }, onNavigationStateChange: { MillionaireRoadCanGoBack, MillionaireRoadCanGoForward in
                MillionaireRoadNavigationController.MillionaireRoadUpdateState()
            })
            .background(Color.black)
            .opacity(MillionaireRoadIsWebViewVisible ? 1 : 0)

            MillionaireRoadWebNavigationOverlay(
                MillionaireRoadCanGoBack: MillionaireRoadNavigationController.MillionaireRoadCanGoBack,
                MillionaireRoadCanGoForward: MillionaireRoadNavigationController.MillionaireRoadCanGoForward,
                MillionaireRoadGoBack: MillionaireRoadNavigationController.MillionaireRoadGoBack,
                MillionaireRoadGoForward: MillionaireRoadNavigationController.MillionaireRoadGoForward
            )
            .opacity(MillionaireRoadIsWebViewVisible ? 1 : 0)
        }
        .preferredColorScheme(.dark)
        .onAppear {
            MillionaireRoadOrientationController.current = UIDevice.current.userInterfaceIdiom == .pad ? .all : .allButUpsideDown
        }
        .task {
            try? await Task.sleep(nanoseconds: 8_000_000_000)
            await MainActor.run {
                if !MillionaireRoadIsWebViewVisible {
                    MillionaireRoadOnBlockedResponse()
                }
            }
        }
        .onDisappear {
            MillionaireRoadOrientationController.current = UIDevice.current.userInterfaceIdiom == .pad ? .all : .allButUpsideDown
        }
    }
}

struct MillionaireRoadGateWebView: UIViewRepresentable {
    let url: URL
    let onReady: () -> Void
    let onBlockedResponse: () -> Void
    let onWebViewReady: (WKWebView) -> Void
    let onNavigationStateChange: (Bool, Bool) -> Void

    func makeCoordinator() -> Coordinator {
        Coordinator(
            onReady: onReady,
            onBlockedResponse: onBlockedResponse,
            onNavigationStateChange: onNavigationStateChange
        )
    }

    func makeUIView(context: Context) -> WKWebView {
        let configuration = WKWebViewConfiguration()
        configuration.websiteDataStore = .default()
        configuration.allowsInlineMediaPlayback = true
        configuration.allowsAirPlayForMediaPlayback = true
        configuration.defaultWebpagePreferences.allowsContentJavaScript = true
        configuration.preferences.javaScriptCanOpenWindowsAutomatically = true
        configuration.mediaTypesRequiringUserActionForPlayback = []

        let webView = WKWebView(frame: .zero, configuration: configuration)
        webView.navigationDelegate = context.coordinator
        webView.uiDelegate = context.coordinator
        webView.allowsBackForwardNavigationGestures = true
        webView.customUserAgent = MillionaireRoadWebUserAgent.MillionaireRoadSafariLike
        webView.isOpaque = true
        webView.backgroundColor = .black
        webView.scrollView.backgroundColor = .black
        webView.scrollView.contentInsetAdjustmentBehavior = .automatic
        context.coordinator.webView = webView
        onWebViewReady(webView)
        webView.load(MillionaireRoadWebUserAgent.MillionaireRoadSafariRequest(url: url))
        return webView
    }

    func updateUIView(_ webView: WKWebView, context: Context) {}

    final class Coordinator: NSObject, WKNavigationDelegate, WKUIDelegate {
        let onReady: () -> Void
        let onBlockedResponse: () -> Void
        let onNavigationStateChange: (Bool, Bool) -> Void
        weak var webView: WKWebView?

        init(
            onReady: @escaping () -> Void,
            onBlockedResponse: @escaping () -> Void,
            onNavigationStateChange: @escaping (Bool, Bool) -> Void
        ) {
            self.onReady = onReady
            self.onBlockedResponse = onBlockedResponse
            self.onNavigationStateChange = onNavigationStateChange
        }

        func webView(_ webView: WKWebView, decidePolicyFor navigationAction: WKNavigationAction, decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
            guard let url = navigationAction.request.url else {
                decisionHandler(.allow)
                return
            }

            if navigationAction.targetFrame == nil, ["http", "https"].contains(url.scheme?.lowercased()) {
                webView.load(navigationAction.request)
                decisionHandler(.cancel)
                return
            }

            if let scheme = url.scheme?.lowercased(), !["http", "https", "about"].contains(scheme) {
                UIApplication.shared.open(url)
                decisionHandler(.cancel)
                return
            }

            decisionHandler(.allow)
        }

        func webView(_ webView: WKWebView, didCommit navigation: WKNavigation!) {
            MillionaireRoadUpdateNavigationState(webView)
        }

        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
            MillionaireRoadUpdateNavigationState(webView)
        }

        func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
            MillionaireRoadUpdateNavigationState(webView)
        }

        func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
            MillionaireRoadUpdateNavigationState(webView)
        }

        func webView(_ webView: WKWebView, decidePolicyFor navigationResponse: WKNavigationResponse, decisionHandler: @escaping (WKNavigationResponsePolicy) -> Void) {
            if navigationResponse.isForMainFrame,
               let response = navigationResponse.response as? HTTPURLResponse,
               (400...599).contains(response.statusCode) {
                decisionHandler(.cancel)
                DispatchQueue.main.async { [onBlockedResponse] in
                    onBlockedResponse()
                }
                return
            }

            if navigationResponse.isForMainFrame {
                DispatchQueue.main.async { [onReady] in
                    onReady()
                }
            }

            decisionHandler(.allow)
        }

        func webView(
            _ webView: WKWebView,
            createWebViewWith configuration: WKWebViewConfiguration,
            for navigationAction: WKNavigationAction,
            windowFeatures: WKWindowFeatures
        ) -> WKWebView? {
            if let requestURL = navigationAction.request.url {
                webView.load(MillionaireRoadWebUserAgent.MillionaireRoadSafariRequest(url: requestURL))
            } else {
                webView.load(navigationAction.request)
            }
            return nil
        }

        func webViewDidClose(_ webView: WKWebView) {
            self.webView?.goBack()
        }

        func webView(
            _ webView: WKWebView,
            runJavaScriptAlertPanelWithMessage message: String,
            initiatedByFrame frame: WKFrameInfo,
            completionHandler: @escaping () -> Void
        ) {
            MillionaireRoadPresentWebDialog(
                title: webView.url?.host ?? "Message",
                message: message,
                actions: [UIAlertAction(title: "OK", style: .default) { _ in completionHandler() }],
                fallback: completionHandler
            )
        }

        func webView(
            _ webView: WKWebView,
            runJavaScriptConfirmPanelWithMessage message: String,
            initiatedByFrame frame: WKFrameInfo,
            completionHandler: @escaping (Bool) -> Void
        ) {
            MillionaireRoadPresentWebDialog(
                title: webView.url?.host ?? "Confirm",
                message: message,
                actions: [
                    UIAlertAction(title: "Cancel", style: .cancel) { _ in completionHandler(false) },
                    UIAlertAction(title: "OK", style: .default) { _ in completionHandler(true) }
                ],
                fallback: { completionHandler(false) }
            )
        }

        func webView(
            _ webView: WKWebView,
            runJavaScriptTextInputPanelWithPrompt prompt: String,
            defaultText: String?,
            initiatedByFrame frame: WKFrameInfo,
            completionHandler: @escaping (String?) -> Void
        ) {
            let alert = UIAlertController(title: webView.url?.host ?? "Input", message: prompt, preferredStyle: .alert)
            alert.addTextField { textField in
                textField.text = defaultText
            }
            alert.addAction(UIAlertAction(title: "Cancel", style: .cancel) { _ in completionHandler(nil) })
            alert.addAction(UIAlertAction(title: "OK", style: .default) { _ in
                completionHandler(alert.textFields?.first?.text)
            })

            MillionaireRoadPresentAlertController(alert, fallback: { completionHandler(nil) })
        }

        func webView(
            _ webView: WKWebView,
            requestMediaCapturePermissionFor origin: WKSecurityOrigin,
            initiatedByFrame frame: WKFrameInfo,
            type: WKMediaCaptureType,
            decisionHandler: @escaping (WKPermissionDecision) -> Void
        ) {
            decisionHandler(.prompt)
        }

        private func MillionaireRoadUpdateNavigationState(_ webView: WKWebView) {
            DispatchQueue.main.async { [onNavigationStateChange] in
                onNavigationStateChange(webView.canGoBack, webView.canGoForward)
            }
        }

        private func MillionaireRoadPresentWebDialog(
            title: String,
            message: String,
            actions: [UIAlertAction],
            fallback: @escaping () -> Void
        ) {
            let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
            actions.forEach(alert.addAction)
            MillionaireRoadPresentAlertController(alert, fallback: fallback)
        }

        private func MillionaireRoadPresentAlertController(_ alert: UIAlertController, fallback: @escaping () -> Void) {
            DispatchQueue.main.async {
                guard let presenter = UIApplication.shared.MillionaireRoadTopMostViewController() else {
                    fallback()
                    return
                }

                if presenter.presentedViewController == nil {
                    presenter.present(alert, animated: true)
                } else {
                    fallback()
                }
            }
        }
    }
}

struct MillionaireRoadWebNavigationOverlay: View {
    var MillionaireRoadCanGoBack: Bool
    var MillionaireRoadCanGoForward: Bool
    var MillionaireRoadGoBack: () -> Void
    var MillionaireRoadGoForward: () -> Void

    var body: some View {
        GeometryReader { proxy in
            VStack {
                Spacer()
                HStack(spacing: 10) {
                    MillionaireRoadNavButton(direction: .left, enabled: MillionaireRoadCanGoBack, action: MillionaireRoadGoBack)
                    MillionaireRoadNavButton(direction: .right, enabled: MillionaireRoadCanGoForward, action: MillionaireRoadGoForward)
                }
                .padding(8)
                .background(Color.black.opacity(0.42), in: Capsule())
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.leading, 14)
                .padding(.bottom, max(6, proxy.safeAreaInsets.bottom - 18))
            }
            .ignoresSafeArea(.container, edges: .bottom)
        }
    }

    private func MillionaireRoadNavButton(direction: MillionaireRoadWebArrowDirection, enabled: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            MillionaireRoadWebArrow(direction: direction, color: enabled ? Color.white : Color.white.opacity(0.28))
                .frame(width: 13, height: 13)
                .frame(width: 32, height: 32)
                .background(Color.white.opacity(enabled ? 0.14 : 0.06), in: Circle())
                .contentShape(Circle())
        }
        .disabled(!enabled)
        .buttonStyle(.plain)
        .allowsHitTesting(enabled)
    }
}

private enum MillionaireRoadWebArrowDirection {
    case left
    case right
}

private struct MillionaireRoadWebArrow: View {
    var direction: MillionaireRoadWebArrowDirection
    var color: Color

    var body: some View {
        Image(systemName: direction == .left ? "chevron.left" : "chevron.right")
            .font(.system(size: 13, weight: .black))
            .foregroundStyle(color)
    }
}

private enum MillionaireRoadWebUserAgent {
    static var MillionaireRoadSafariLike: String {
        let osVersion = UIDevice.current.systemVersion.replacingOccurrences(of: ".", with: "_")
        let majorVersion = UIDevice.current.systemVersion.split(separator: ".").first.map(String.init) ?? "18"
        return "Mozilla/5.0 (iPhone; CPU iPhone OS \(osVersion) like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/\(majorVersion).0 Mobile/15E148 Safari/604.1"
    }

    static func MillionaireRoadSafariRequest(url: URL) -> URLRequest {
        var request = URLRequest(url: url, timeoutInterval: 30)
        request.setValue(MillionaireRoadSafariLike, forHTTPHeaderField: "User-Agent")
        request.setValue("text/html,application/xhtml+xml,application/xml;q=0.9,*/*;q=0.8", forHTTPHeaderField: "Accept")
        request.setValue(Locale.preferredLanguages.prefix(3).joined(separator: ","), forHTTPHeaderField: "Accept-Language")
        return request
    }
}

private extension UIApplication {
    func MillionaireRoadTopMostViewController(
        base: UIViewController? = UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .flatMap(\.windows)
            .first { $0.isKeyWindow }?
            .rootViewController
    ) -> UIViewController? {
        if let navigationController = base as? UINavigationController {
            return MillionaireRoadTopMostViewController(base: navigationController.visibleViewController)
        }

        if let tabBarController = base as? UITabBarController {
            return MillionaireRoadTopMostViewController(base: tabBarController.selectedViewController)
        }

        if let presented = base?.presentedViewController {
            return MillionaireRoadTopMostViewController(base: presented)
        }

        return base
    }
}
