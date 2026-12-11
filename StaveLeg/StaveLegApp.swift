import SwiftUI
import UIKit

/// Locks iPhone to portrait while allowing iPad to rotate smoothly between portrait and landscape.
final class PortraitAppDelegate: NSObject, UIApplicationDelegate {
    func application(
        _ application: UIApplication,
        supportedInterfaceOrientationsFor window: UIWindow?
    ) -> UIInterfaceOrientationMask {
        if UIDevice.current.userInterfaceIdiom == .pad {
            return .all
        }
        return .portrait
    }
}

@main
struct StaveLegApp: App {
    @UIApplicationDelegateAdaptor(PortraitAppDelegate.self) private var appDelegate
    @Environment(\.scenePhase) private var scenePhase

    @State private var viewModel = GameViewModel()

    var body: some Scene {
        WindowGroup {
            RootView(viewModel: viewModel)
                .preferredColorScheme(.light)
                .onChange(of: scenePhase) { _, newPhase in
                    if newPhase == .active {
                        viewModel.handleAppDidBecomeActive()
                    }
                }
        }
    }
}
