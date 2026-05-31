import SwiftUI
import UIKit

@main
struct MillionaireRoadApp: App {
    @UIApplicationDelegateAdaptor(MillionaireRoadAppDelegate.self) private var appDelegate
    @StateObject private var MillionaireRoadStore = MillionaireRoadLocalStore()

    var body: some Scene {
        WindowGroup {
            MillionaireRoadRootView()
                .environmentObject(MillionaireRoadStore)
        }
    }
}

@MainActor
final class MillionaireRoadAppDelegate: NSObject, UIApplicationDelegate {
    func application(_ application: UIApplication, supportedInterfaceOrientationsFor window: UIWindow?) -> UIInterfaceOrientationMask {
        MillionaireRoadOrientationController.current
    }
}

@MainActor
enum MillionaireRoadOrientationController {
    static var current: UIInterfaceOrientationMask = .allButUpsideDown {
        didSet {
            MillionaireRoadRefreshSupportedInterfaceOrientations()
        }
    }

    private static func MillionaireRoadRefreshSupportedInterfaceOrientations() {
        let windowScenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }

        for scene in windowScenes {
            for window in scene.windows {
                MillionaireRoadUpdateSupportedInterfaceOrientations(from: window.rootViewController)
            }

            if #available(iOS 16.0, *) {
                scene.requestGeometryUpdate(.iOS(interfaceOrientations: current))
            }
        }
    }

    private static func MillionaireRoadUpdateSupportedInterfaceOrientations(from viewController: UIViewController?) {
        viewController?.setNeedsUpdateOfSupportedInterfaceOrientations()

        if let navigationController = viewController as? UINavigationController {
            MillionaireRoadUpdateSupportedInterfaceOrientations(from: navigationController.visibleViewController)
        }

        if let tabBarController = viewController as? UITabBarController {
            MillionaireRoadUpdateSupportedInterfaceOrientations(from: tabBarController.selectedViewController)
        }

        if let presentedViewController = viewController?.presentedViewController {
            MillionaireRoadUpdateSupportedInterfaceOrientations(from: presentedViewController)
        }
    }
}
