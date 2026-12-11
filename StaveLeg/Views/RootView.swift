import SwiftUI

/// Coordinates smooth animated transitions between Home, active gameplay, and Session Complete.
struct RootView: View {
    let viewModel: GameViewModel

    var body: some View {
        ZStack {
            switch viewModel.screen {
            case .home:
                HomeView(viewModel: viewModel)
                    .transition(.opacity.combined(with: .scale(scale: 0.98)))

            case .playing:
                GameView(viewModel: viewModel)
                    .transition(.opacity)

            case .sessionComplete:
                SessionCompleteView(viewModel: viewModel)
                    .transition(.opacity.combined(with: .scale(scale: 0.96)))
            }
        }
        .animation(.easeInOut(duration: 0.25), value: viewModel.screen)
    }
}
