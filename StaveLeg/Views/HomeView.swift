import SwiftUI

/// Icon-driven home screen designed so a 6–7-year-old pre-reader can jump straight into playing.
struct HomeView: View {
    let viewModel: GameViewModel

    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @State private var showParentOverview = false
    @State private var playButtonPulse = false
    @State private var floatPhase = false

    private var isRegularWidth: Bool {
        horizontalSizeClass == .regular
    }

    private let showcaseBlocks: [(String, Color)] = [
        ("A", Color(red: 0.99, green: 0.45, blue: 0.46)),
        ("Æ", Color(red: 0.24, green: 0.74, blue: 0.46)),
        ("Ø", Color(red: 0.22, green: 0.60, blue: 0.96)),
        ("Å", Color(red: 0.98, green: 0.68, blue: 0.16))
    ]

    var body: some View {
        ZStack {
            AppTheme.backgroundGradient
                .ignoresSafeArea()

            VStack(spacing: 0) {
                topBar
                    .padding(.horizontal, isRegularWidth ? 32 : 20)
                    .padding(.top, isRegularWidth ? 18 : 12)

                Spacer(minLength: 16)

                heroIllustration

                Spacer(minLength: 20)

                tierStarsRow
                    .padding(.bottom, isRegularWidth ? 34 : 28)

                bigPlayButton

                Spacer(minLength: 32)
            }
            .frame(maxWidth: isRegularWidth ? 820 : .infinity)
        }
        .sheet(isPresented: $showParentOverview) {
            ParentOverviewSheet(viewModel: viewModel)
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true)) {
                playButtonPulse = true
            }
            withAnimation(.easeInOut(duration: 2.2).repeatForever(autoreverses: true)) {
                floatPhase = true
            }
        }
    }

    // MARK: - Subviews

    private var topBar: some View {
        HStack {
            // Total earned stars badge (purely visual icon + number)
            if viewModel.progressStore.progress.totalWordsCompleted > 0 {
                HStack(spacing: 6) {
                    Image(systemName: "star.fill")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundStyle(AppTheme.starGold)

                    Text("\(viewModel.progressStore.progress.totalWordsCompleted)")
                        .font(.system(size: 18, weight: .heavy, design: .rounded))
                        .foregroundStyle(AppTheme.inkPrimary)
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(
                    Capsule()
                        .fill(AppTheme.cardSurface)
                        .shadow(color: AppTheme.inkPrimary.opacity(0.08), radius: 8, y: 3)
                )
                .accessibilityLabel("\(viewModel.progressStore.progress.totalWordsCompleted) stjerner")
            }

            Spacer()

            // Discreet parent overview icon (low visual contrast so the child focuses on Play)
            Button {
                showParentOverview = true
            } label: {
                Image(systemName: "slider.horizontal.3")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(AppTheme.inkSecondary.opacity(0.75))
                    .frame(width: 44, height: 44)
                    .background(
                        Circle()
                            .fill(AppTheme.cardSurface.opacity(0.75))
                    )
            }
            .accessibilityLabel("Forældreoversigt")
        }
    }

    private var heroIllustration: some View {
        VStack(spacing: 22) {
            // Playful floating interest emojis
            HStack(spacing: 22) {
                Text("🧱")
                    .font(.system(size: 48))
                    .offset(y: floatPhase ? -6 : 4)
                    .rotationEffect(.degrees(-8))

                Text("⚽️")
                    .font(.system(size: 56))
                    .offset(y: floatPhase ? 5 : -7)

                Text("🎄")
                    .font(.system(size: 48))
                    .offset(y: floatPhase ? -5 : 5)
                    .rotationEffect(.degrees(8))
            }

            // Colorful chunky Danish letter blocks (A, Æ, Ø, Å)
            HStack(spacing: isRegularWidth ? 18 : 12) {
                ForEach(Array(showcaseBlocks.enumerated()), id: \.offset) { index, item in
                    let tilt: Double = index.isMultiple(of: 2) ? -4.5 : 4.5
                    Text(item.0)
                        .font(.system(size: isRegularWidth ? 48 : 36, weight: .black, design: .rounded))
                        .foregroundStyle(.white)
                        .frame(width: isRegularWidth ? 90 : 66, height: isRegularWidth ? 96 : 70)
                        .background(
                            RoundedRectangle(cornerRadius: isRegularWidth ? 26 : 20, style: .continuous)
                                .fill(item.1)
                                .shadow(color: item.1.opacity(0.35), radius: 8, y: 5)
                        )
                        .rotationEffect(.degrees(tilt))
                        .offset(y: floatPhase ? (index.isMultiple(of: 2) ? -3 : 3) : (index.isMultiple(of: 2) ? 3 : -3))
                }
            }
        }
        .accessibilityHidden(true)
    }

    /// Visual 4-tier star ladder showing the child's current tier without needing text.
    private var tierStarsRow: some View {
        let currentTier = viewModel.progressStore.progress.currentTier

        return HStack(spacing: 12) {
            ForEach(DifficultyTier.allCases) { tier in
                let isReached = tier <= currentTier
                let isCurrent = tier == currentTier

                ZStack {
                    Circle()
                        .fill(isReached ? tier.accentColor : AppTheme.slotEmptyBorder.opacity(0.45))
                        .frame(width: isCurrent ? 42 : 32, height: isCurrent ? 42 : 32)
                        .shadow(
                            color: isCurrent ? tier.accentColor.opacity(0.35) : .clear,
                            radius: 8,
                            y: 3
                        )

                    Image(systemName: isReached ? "star.fill" : "star")
                        .font(.system(size: isCurrent ? 20 : 14, weight: .bold))
                        .foregroundStyle(isReached ? .white : AppTheme.inkSecondary.opacity(0.45))
                }
            }
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 10)
        .background(
            Capsule()
                .fill(AppTheme.cardSurface.opacity(0.85))
                .shadow(color: AppTheme.inkPrimary.opacity(0.06), radius: 10, y: 4)
        )
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(currentTier.title)
    }

    private var bigPlayButton: some View {
        let size: CGFloat = isRegularWidth ? 168 : 136
        return Button {
            viewModel.startSession()
        } label: {
            Image(systemName: "play.fill")
                .font(.system(size: isRegularWidth ? 68 : 56, weight: .black))
                .foregroundStyle(.white)
                .offset(x: 4) // Optical centering for the play triangle
                .frame(width: size, height: size)
        }
        .buttonStyle(
            ChunkyCircleButtonStyle(
                fill: AppTheme.playGreen,
                shadowColor: AppTheme.playGreenShadow,
                depth: 9
            )
        )
        .scaleEffect(playButtonPulse ? 1.04 : 1.0)
        .shadow(color: AppTheme.playGreen.opacity(0.35), radius: 18, y: 10)
        .accessibilityLabel("Spil")
    }
}
