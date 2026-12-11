import Foundation
import SwiftUI

/// Main portrait spelling screen:
/// - Top bar with Home icon, star progress bar, and visual tier badge
/// - Large clear emoji card + big tappable Danish speaker button
/// - Dynamically sized blank letter slots
/// - Friendly lightbulb hint button (or big green Next button while celebrating)
/// - Large, chunky, balanced rows of tappable Danish letter tiles (including Æ, Ø, Å)
struct GameView: View {
    let viewModel: GameViewModel

    var body: some View {
        GeometryReader { geometry in
            let isCompactHeight = geometry.size.height < 700
            let horizontalPadding: CGFloat = 16
            let usableWidth = max(280, geometry.size.width - horizontalPadding * 2)

            ZStack {
                AppTheme.backgroundGradient
                    .ignoresSafeArea()

                VStack(spacing: isCompactHeight ? 12 : 18) {
                    topBar
                        .padding(.horizontal, horizontalPadding)
                        .padding(.top, 8)

                    if let word = viewModel.currentWord {
                        wordPromptCard(word: word, isCompactHeight: isCompactHeight)
                            .padding(.horizontal, horizontalPadding)

                        letterSlotsRow(
                            letters: viewModel.placedLetters,
                            availableWidth: usableWidth
                        )
                        .padding(.horizontal, horizontalPadding)

                        middleActionBar(isCompactHeight: isCompactHeight)

                        Spacer(minLength: 4)

                        letterTileTray(
                            tiles: viewModel.tiles,
                            availableWidth: usableWidth,
                            isCompactHeight: isCompactHeight
                        )
                        .padding(.horizontal, horizontalPadding)
                        .padding(.bottom, isCompactHeight ? 14 : 22)
                    }
                }

                ConfettiView(trigger: viewModel.celebrationTrigger)
            }
        }
        .sensoryFeedback(.impact(weight: .light, intensity: 0.7), trigger: viewModel.correctTapTrigger)
        .sensoryFeedback(.impact(flexibility: .soft, intensity: 0.5), trigger: viewModel.gentleWiggleTrigger)
        .sensoryFeedback(.selection, trigger: viewModel.hintTapTrigger)
        .sensoryFeedback(.success, trigger: viewModel.celebrationTrigger)
    }

    // MARK: - Top Bar

    private var topBar: some View {
        HStack(spacing: 12) {
            Button {
                viewModel.returnHome()
            } label: {
                Image(systemName: "house.fill")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundStyle(AppTheme.inkSecondary)
                    .frame(width: 46, height: 46)
                    .background(
                        Circle()
                            .fill(AppTheme.cardSurface)
                            .shadow(color: AppTheme.inkPrimary.opacity(0.08), radius: 6, y: 2)
                    )
            }
            .accessibilityLabel("Tilbage til forsiden")

            ProgressBarView(
                rounds: viewModel.sessionRounds,
                currentIndex: viewModel.currentRoundIndex,
                completedCount: viewModel.completedCountInSession
            )

            tierBadge
        }
    }

    private var tierBadge: some View {
        let tier = viewModel.currentWord?.tier ?? viewModel.progressStore.progress.currentTier
        return HStack(spacing: 2) {
            ForEach(0..<tier.rawValue, id: \.self) { _ in
                Image(systemName: "star.fill")
                    .font(.system(size: 10, weight: .bold))
                    .foregroundStyle(.white)
            }
        }
        .padding(.horizontal, 10)
        .frame(height: 32)
        .background(
            Capsule()
                .fill(tier.accentColor)
                .shadow(color: tier.accentColor.opacity(0.30), radius: 5, y: 2)
        )
        .accessibilityLabel(tier.title)
    }

    // MARK: - Emoji + Speaker Prompt Card

    private func wordPromptCard(word: WordItem, isCompactHeight: Bool) -> some View {
        ZStack(alignment: .top) {
            HStack(spacing: 16) {
                Spacer(minLength: 0)

                // Large visual cue — tapping the picture also repeats the Danish word!
                Button {
                    viewModel.repeatCurrentWord()
                } label: {
                    wordVisualView(word.visual, isCompactHeight: isCompactHeight)
                        .frame(
                            minWidth: isCompactHeight ? 116 : 138,
                            minHeight: isCompactHeight ? 104 : 126
                        )
                        .scaleEffect(viewModel.isCelebratingWord ? 1.09 : 1.0)
                        .animation(.spring(response: 0.36, dampingFraction: 0.55), value: viewModel.isCelebratingWord)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Hør ordet igen")

                // Big dedicated chunky speaker button
                Button {
                    viewModel.repeatCurrentWord()
                } label: {
                    Image(systemName: "speaker.wave.3.fill")
                        .font(.system(size: isCompactHeight ? 28 : 32, weight: .bold))
                        .foregroundStyle(.white)
                        .symbolEffect(.variableColor.iterative, isActive: viewModel.speechManager.isSpeaking)
                        .frame(
                            width: isCompactHeight ? 68 : 76,
                            height: isCompactHeight ? 68 : 76
                        )
                }
                .buttonStyle(
                    ChunkyCircleButtonStyle(
                        fill: AppTheme.speakerBlue,
                        shadowColor: AppTheme.speakerBlueShadow,
                        depth: 6
                    )
                )
                .accessibilityLabel("Hør ordet igen")

                Spacer(minLength: 0)
            }
            .padding(.horizontal, 18)
            .padding(.vertical, isCompactHeight ? 14 : 20)
            .frame(maxWidth: .infinity)
            .background(
                RoundedRectangle(cornerRadius: 30, style: .continuous)
                    .fill(AppTheme.cardSurface)
                    .shadow(color: AppTheme.inkPrimary.opacity(0.08), radius: 14, y: 6)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 30, style: .continuous)
                    .strokeBorder(
                        viewModel.isCelebratingWord ? AppTheme.slotFilledBorder : .clear,
                        lineWidth: 3
                    )
            )

            // Cheerful floating Danish praise badge when completed, OR gentle "Lyt igen" cue during anti-mashing pause
            if viewModel.isCelebratingWord && !viewModel.celebrationPraise.isEmpty {
                HStack(spacing: 6) {
                    Image(systemName: viewModel.newlyPromotedTier != nil ? "sparkles" : "star.fill")
                        .foregroundStyle(AppTheme.starGold)
                    Text(viewModel.celebrationPraise)
                        .font(.system(size: 20, weight: .heavy, design: .rounded))
                        .foregroundStyle(.white)
                }
                .padding(.horizontal, 18)
                .padding(.vertical, 8)
                .background(
                    Capsule()
                        .fill(
                            viewModel.newlyPromotedTier != nil
                                ? AppTheme.hintGoldShadow
                                : AppTheme.playGreen
                        )
                        .shadow(color: AppTheme.inkPrimary.opacity(0.16), radius: 8, y: 4)
                )
                .offset(y: -14)
                .transition(.scale(scale: 0.6).combined(with: .opacity))
            } else if let guidance = viewModel.gentleGuidanceBanner {
                Text(guidance)
                    .font(.system(size: 17, weight: .heavy, design: .rounded))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 7)
                    .background(
                        Capsule()
                            .fill(AppTheme.speakerBlue)
                            .shadow(color: AppTheme.speakerBlue.opacity(0.28), radius: 8, y: 4)
                    )
                    .offset(y: -14)
                    .transition(.scale(scale: 0.75).combined(with: .opacity))
            }
        }
        .padding(.top, 8)
    }

    @ViewBuilder
    private func wordVisualView(_ visual: WordVisual, isCompactHeight: Bool) -> some View {
        switch visual {
        case .emoji(let emoji):
            let isMultiEmoji = emoji.count > 1
            let baseSize: CGFloat = isCompactHeight ? 78 : 96
            let fontSize: CGFloat = isMultiEmoji ? baseSize * 0.72 : baseSize
            Text(emoji)
                .font(.system(size: fontSize))
                .minimumScaleFactor(0.7)
                .lineLimit(1)

        case .sfSymbol(let name, let tint):
            Image(systemName: name)
                .font(.system(size: isCompactHeight ? 66 : 82, weight: .bold))
                .foregroundStyle(tint)
        }
    }

    // MARK: - Blank Letter Slots

    private func letterSlotsRow(letters: [Character?], availableWidth: CGFloat) -> some View {
        let count = max(1, letters.count)
        let spacing: CGFloat = count >= 10 ? 3 : (count >= 8 ? 4 : 7)
        let totalSpacing = spacing * CGFloat(max(0, count - 1))
        let computedWidth = floor((availableWidth - totalSpacing) / CGFloat(count))
        let slotWidth = min(56, max(26, computedWidth))
        let slotHeight = min(66, max(44, slotWidth * 1.18))

        return HStack(spacing: spacing) {
            ForEach(Array(letters.enumerated()), id: \.offset) { index, letter in
                LetterSlotView(
                    letter: letter,
                    index: index,
                    isActive: !viewModel.isCelebratingWord && viewModel.activeSlotIndex == index,
                    isHinted: viewModel.hintedSlotIndex == index && viewModel.hintedTileID != nil,
                    isCelebrating: viewModel.isCelebratingWord,
                    width: slotWidth,
                    height: slotHeight
                )
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 4)
    }

    // MARK: - Hint / Next Action Strip

    private func middleActionBar(isCompactHeight: Bool) -> some View {
        let buttonSize: CGFloat = isCompactHeight ? 58 : 64

        return ZStack {
            if viewModel.isCelebratingWord {
                Button {
                    viewModel.advanceToNextRound()
                } label: {
                    Image(systemName: "arrow.right")
                        .font(.system(size: 28, weight: .black))
                        .foregroundStyle(.white)
                        .frame(width: buttonSize + 24, height: buttonSize)
                }
                .buttonStyle(
                    ChunkyButtonStyle(
                        fill: AppTheme.playGreen,
                        shadowColor: AppTheme.playGreenShadow,
                        cornerRadius: buttonSize / 2,
                        depth: 6
                    )
                )
                .transition(.scale(scale: 0.7).combined(with: .opacity))
                .accessibilityLabel("Næste ord")
            } else {
                Button {
                    viewModel.requestHint()
                } label: {
                    Image(
                        systemName: viewModel.isHintActiveForCurrentSlot
                            ? "lightbulb.max.fill"
                            : "lightbulb.fill"
                    )
                    .font(.system(size: 27, weight: .bold))
                    .foregroundStyle(.white)
                    .symbolEffect(.bounce, value: viewModel.hintTapTrigger)
                    .frame(width: buttonSize, height: buttonSize)
                }
                .buttonStyle(
                    ChunkyCircleButtonStyle(
                        fill: AppTheme.hintGold,
                        shadowColor: AppTheme.hintGoldShadow,
                        depth: 5
                    )
                )
                .shadow(
                    color: (viewModel.isHintActiveForCurrentSlot || viewModel.encourageHintButton)
                        ? AppTheme.hintGold.opacity(0.65)
                        : .clear,
                    radius: viewModel.encourageHintButton ? 14 : 10,
                    y: 2
                )
                .scaleEffect(viewModel.encourageHintButton ? 1.10 : 1.0)
                .animation(.easeInOut(duration: 0.45), value: viewModel.encourageHintButton)
                .transition(.scale(scale: 0.85).combined(with: .opacity))
                .accessibilityLabel(
                    viewModel.isHintActiveForCurrentSlot
                        ? "Sæt bogstavet ind"
                        : "Få et hint"
                )
            }
        }
        .frame(height: buttonSize + 10)
        .animation(.spring(response: 0.35, dampingFraction: 0.75), value: viewModel.isCelebratingWord)
    }

    // MARK: - Chunky Letter Tile Tray

    private func letterTileTray(
        tiles: [LetterTile],
        availableWidth: CGFloat,
        isCompactHeight: Bool
    ) -> some View {
        let rows = Self.balancedRows(for: tiles)
        let maxCols = rows.map(\.count).max() ?? 4
        let horizontalSpacing: CGFloat = maxCols >= 5 ? 8 : 11
        let verticalSpacing: CGFloat = isCompactHeight ? 8 : 11

        let rawTileWidth = floor(
            (availableWidth - horizontalSpacing * CGFloat(max(0, maxCols - 1))) / CGFloat(max(1, maxCols))
        )
        let tileWidth = min(74, max(54, rawTileWidth))
        let maxHeightForRowCount: CGFloat = rows.count >= 3
            ? (isCompactHeight ? 54 : 62)
            : (isCompactHeight ? 62 : 70)
        let tileHeight = min(maxHeightForRowCount, max(52, tileWidth * 0.96))

        return VStack(spacing: verticalSpacing) {
            ForEach(Array(rows.enumerated()), id: \.offset) { _, row in
                HStack(spacing: horizontalSpacing) {
                    ForEach(row) { tile in
                        LetterTileView(
                            tile: tile,
                            isHinted: viewModel.hintedTileID == tile.id,
                            isSoftFlashing: viewModel.softFlashTileID == tile.id,
                            wiggleCount: viewModel.wiggleCounts[tile.id, default: 0],
                            tileWidth: tileWidth,
                            tileHeight: tileHeight
                        ) {
                            viewModel.tapTile(tile)
                        }
                    }
                }
            }
        }
        .opacity(viewModel.isListenPauseActive ? 0.58 : 1.0)
        .animation(.easeInOut(duration: 0.2), value: viewModel.isListenPauseActive)
        .frame(maxWidth: .infinity)
    }

    /// Splits letter tiles into visually symmetric centered rows so every word looks neat and chunky.
    private static func balancedRows(for tiles: [LetterTile]) -> [[LetterTile]] {
        let count = tiles.count
        guard count > 0 else { return [] }

        let rowSizes: [Int]
        switch count {
        case 1...4:
            rowSizes = [count]
        case 5:
            rowSizes = [3, 2]
        case 6:
            rowSizes = [3, 3]
        case 7:
            rowSizes = [4, 3]
        case 8:
            rowSizes = [4, 4]
        case 9:
            rowSizes = [5, 4]
        case 10:
            rowSizes = [5, 5]
        case 11:
            rowSizes = [4, 4, 3]
        case 12:
            rowSizes = [4, 4, 4]
        case 13:
            rowSizes = [5, 4, 4]
        default:
            let perRow = 5
            var sizes: [Int] = []
            var remaining = count
            while remaining > 0 {
                let take = min(perRow, remaining)
                sizes.append(take)
                remaining -= take
            }
            rowSizes = sizes
        }

        var result: [[LetterTile]] = []
        var cursor = 0
        for size in rowSizes {
            let end = min(cursor + size, count)
            result.append(Array(tiles[cursor..<end]))
            cursor = end
        }
        return result
    }
}
