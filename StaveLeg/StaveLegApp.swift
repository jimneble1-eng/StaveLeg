import SwiftUI
import UIKit

/// Locks the native iPhone experience cleanly to portrait orientation at runtime as well as in Info settings.
final class PortraitAppDelegate: NSObject, UIApplicationDelegate {
    func application(
        _ application: UIApplication,
        supportedInterfaceOrientationsFor window: UIWindow?
    ) -> UIInterfaceOrientationMask {
        .portrait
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
