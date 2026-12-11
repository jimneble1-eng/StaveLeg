import SwiftUI

/// Cheerful celebration shown when the child finishes a 6-word mini-session.
struct SessionCompleteView: View {
    let viewModel: GameViewModel

    @State private var burstTrigger = 0
    @State private var trophyPop = false
    @State private var starsVisible = false

    var body: some View {
        ZStack {
            AppTheme.backgroundGradient
                .ignoresSafeArea()

            VStack(spacing: 24) {
                Spacer()

                // Three dancing golden stars
                HStack(spacing: 16) {
                    ForEach(0..<3, id: \.self) { index in
                        let isCenter = index == 1
                        Image(systemName: "star.fill")
                            .font(.system(size: isCenter ? 54 : 38, weight: .bold))
                            .foregroundStyle(AppTheme.starGold)
                            .shadow(color: AppTheme.starGold.opacity(0.45), radius: 10, y: 4)
                            .offset(y: isCenter ? -14 : 0)
                            .scaleEffect(starsVisible ? 1.0 : 0.2)
                            .opacity(starsVisible ? 1.0 : 0.0)
                            .animation(
                                .spring(response: 0.45, dampingFraction: 0.55)
                                    .delay(Double(index) * 0.12),
                                value: starsVisible
                            )
                    }
                }

                Text("🏆")
                    .font(.system(size: 108))
                    .scaleEffect(trophyPop ? 1.0 : 0.45)
                    .animation(.spring(response: 0.45, dampingFraction: 0.55), value: trophyPop)

                Text("Hurra!")
                    .font(.system(size: 40, weight: .black, design: .rounded))
                    .foregroundStyle(AppTheme.inkPrimary)

                // Extra visual tier badge if they unlocked a new level during this session
                if let promotedTier = viewModel.sessionHadTierUp {
                    HStack(spacing: 8) {
                        ForEach(0..<promotedTier.rawValue, id: \.self) { _ in
                            Image(systemName: "star.fill")
                                .foregroundStyle(.white)
                        }
                        Text(promotedTier.title)
                            .font(.system(size: 20, weight: .heavy, design: .rounded))
                            .foregroundStyle(.white)
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 10)
                    .background(
                        Capsule()
                            .fill(promotedTier.accentColor)
                            .shadow(color: promotedTier.accentColor.opacity(0.35), radius: 10, y: 4)
                    )
                }

                Spacer()

                // Big icon-driven Play Again + Home buttons
                HStack(spacing: 26) {
                    Button {
                        viewModel.returnHome()
                    } label: {
                        Image(systemName: "house.fill")
                            .font(.system(size: 32, weight: .bold))
                            .foregroundStyle(AppTheme.inkSecondary)
                            .frame(width: 82, height: 82)
                    }
                    .buttonStyle(
                        ChunkyCircleButtonStyle(
                            fill: AppTheme.cardSurface,
                            shadowColor: AppTheme.tileLedge,
                            depth: 6
                        )
                    )
                    .accessibilityLabel("Tilbage til forsiden")

                    Button {
                        viewModel.startSession()
                    } label: {
                        Image(systemName: "play.fill")
                            .font(.system(size: 44, weight: .black))
                            .foregroundStyle(.white)
                            .offset(x: 3)
                            .frame(width: 112, height: 112)
                    }
                    .buttonStyle(
                        ChunkyCircleButtonStyle(
                            fill: AppTheme.playGreen,
                            shadowColor: AppTheme.playGreenShadow,
                            depth: 8
                        )
                    )
                    .shadow(color: AppTheme.playGreen.opacity(0.35), radius: 14, y: 8)
                    .accessibilityLabel("Spil en runde mere")
                }

                Spacer(minLength: 36)
            }
            .padding(.horizontal, 24)

            ConfettiView(trigger: burstTrigger)
        }
        .sensoryFeedback(.success, trigger: burstTrigger)
        .onAppear {
            trophyPop = true
            starsVisible = true
            burstTrigger += 1
        }
    }
}
