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

    @Environment(\.horizontalSizeClass) private var horizontalSizeClass

    var body: some View {
        GeometryReader { geometry in
            let isTablet = horizontalSizeClass == .regular && geometry.size.width >= 680
            let isCompactHeight = !isTablet && geometry.size.height < 700
            let horizontalPadding: CGFloat = isTablet ? 32 : 16
            let maxContentWidth: CGFloat = isTablet ? min(920, geometry.size.width) : geometry.size.width
            let usableWidth = max(280, maxContentWidth - horizontalPadding * 2)

            ZStack {
                AppTheme.backgroundGradient
                    .ignoresSafeArea()

                VStack(spacing: isTablet ? 20 : (isCompactHeight ? 12 : 18)) {
                    topBar
                        .padding(.horizontal, horizontalPadding)
                        .padding(.top, isTablet ? 14 : 8)

                    if let word = viewModel.currentWord {
                        wordPromptCard(word: word, isCompactHeight: isCompactHeight, isTablet: isTablet)
                            .frame(maxWidth: isTablet ? 640 : .infinity)
                            .padding(.horizontal, horizontalPadding)

                        letterSlotsRow(
                            letters: viewModel.placedLetters,
                            availableWidth: usableWidth,
                            isTablet: isTablet
                        )
                        .padding(.horizontal, horizontalPadding)

                        middleActionBar(isCompactHeight: isCompactHeight, isTablet: isTablet)

                        Spacer(minLength: 4)

                        letterTileTray(
                            tiles: viewModel.tiles,
                            availableWidth: usableWidth,
                            isCompactHeight: isCompactHeight,
                            isTablet: isTablet
                        )
                        .padding(.horizontal, horizontalPadding)
                        .padding(.bottom, isTablet ? 24 : (isCompactHeight ? 14 : 22))
                    }
                }
                .frame(maxWidth: maxContentWidth)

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

    private func wordPromptCard(word: WordItem, isCompactHeight: Bool, isTablet: Bool) -> some View {
        ZStack(alignment: .top) {
            HStack(spacing: isTablet ? 32 : 16) {
                Spacer(minLength: 0)

                // Large visual cue — tapping the picture also repeats the Danish word!
                Button {
                    viewModel.repeatCurrentWord()
                } label: {
                    wordVisualView(word.visual, isCompactHeight: isCompactHeight, isTablet: isTablet)
                        .frame(
                            minWidth: isTablet ? 168 : (isCompactHeight ? 116 : 138),
                            minHeight: isTablet ? 136 : (isCompactHeight ? 104 : 126)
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
                        .font(.system(size: isTablet ? 40 : (isCompactHeight ? 28 : 32), weight: .bold))
                        .foregroundStyle(.white)
                        .symbolEffect(.variableColor.iterative, isActive: viewModel.speechManager.isSpeaking)
                        .frame(
                            width: isTablet ? 92 : (isCompactHeight ? 68 : 76),
                            height: isTablet ? 92 : (isCompactHeight ? 68 : 76)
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
    private func wordVisualView(_ visual: WordVisual, isCompactHeight: Bool, isTablet: Bool) -> some View {
        switch visual {
        case .emoji(let emoji):
            let isMultiEmoji = emoji.count > 1
            let baseSize: CGFloat = isTablet ? 124 : (isCompactHeight ? 78 : 96)
            let fontSize: CGFloat = isMultiEmoji ? baseSize * 0.72 : baseSize
            Text(emoji)
                .font(.system(size: fontSize))
                .minimumScaleFactor(0.7)
                .lineLimit(1)

        case .sfSymbol(let name, let tint):
            Image(systemName: name)
                .font(.system(size: isTablet ? 98 : (isCompactHeight ? 66 : 82), weight: .bold))
                .foregroundStyle(tint)
        }
    }

    // MARK: - Blank Letter Slots

    private func letterSlotsRow(letters: [Character?], availableWidth: CGFloat, isTablet: Bool) -> some View {
        let count = max(1, letters.count)
        let spacing: CGFloat = isTablet
            ? (count >= 10 ? 7 : 10)
            : (count >= 10 ? 3 : (count >= 8 ? 4 : 7))
        let totalSpacing = spacing * CGFloat(max(0, count - 1))
        let computedWidth = floor((availableWidth - totalSpacing) / CGFloat(count))
        let slotWidth = min(isTablet ? 78 : 56, max(isTablet ? 44 : 26, computedWidth))
        let slotHeight = min(isTablet ? 90 : 66, max(44, slotWidth * 1.16))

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

    private func middleActionBar(isCompactHeight: Bool, isTablet: Bool) -> some View {
        let buttonSize: CGFloat = isTablet ? 76 : (isCompactHeight ? 58 : 64)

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
                let hintUsed = viewModel.usedHintInCurrentRound
                Button {
                    viewModel.requestHint()
                } label: {
                    Image(
                        systemName: hintUsed
                            ? "lightbulb.slash.fill"
                            : (viewModel.isHintActiveForCurrentSlot ? "lightbulb.max.fill" : "lightbulb.fill")
                    )
                    .font(.system(size: 27, weight: .bold))
                    .foregroundStyle(.white)
                    .symbolEffect(.bounce, value: viewModel.hintTapTrigger)
                    .frame(width: buttonSize, height: buttonSize)
                }
                .disabled(hintUsed)
                .buttonStyle(
                    ChunkyCircleButtonStyle(
                        fill: hintUsed ? AppTheme.tileLedge : AppTheme.hintGold,
                        shadowColor: hintUsed ? AppTheme.slotEmptyBorder : AppTheme.hintGoldShadow,
                        depth: 5
                    )
                )
                .opacity(hintUsed ? 0.6 : 1.0)
                .shadow(
                    color: (!hintUsed && (viewModel.isHintActiveForCurrentSlot || viewModel.encourageHintButton))
                        ? AppTheme.hintGold.opacity(0.65)
                        : .clear,
                    radius: viewModel.encourageHintButton ? 14 : 10,
                    y: 2
                )
                .scaleEffect((!hintUsed && viewModel.encourageHintButton) ? 1.10 : 1.0)
                .animation(.easeInOut(duration: 0.45), value: viewModel.encourageHintButton)
                .transition(.scale(scale: 0.85).combined(with: .opacity))
                .accessibilityLabel(
                    hintUsed
                        ? "Hint brugt på dette ord"
                        : "Få et hint (1 pr. ord)"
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
        isCompactHeight: Bool,
        isTablet: Bool
    ) -> some View {
        let rows = Self.balancedRows(for: tiles, isTablet: isTablet)
        let maxCols = rows.map(\.count).max() ?? 4
        let horizontalSpacing: CGFloat = isTablet ? 14 : (maxCols >= 5 ? 8 : 11)
        let verticalSpacing: CGFloat = isTablet ? 14 : (isCompactHeight ? 8 : 11)

        let rawTileWidth = floor(
            (availableWidth - horizontalSpacing * CGFloat(max(0, maxCols - 1))) / CGFloat(max(1, maxCols))
        )
        let tileWidth = min(isTablet ? 98 : 74, max(isTablet ? 70 : 54, rawTileWidth))
        let maxHeightForRowCount: CGFloat = isTablet
            ? 92
            : (rows.count >= 3 ? (isCompactHeight ? 54 : 62) : (isCompactHeight ? 62 : 70))
        let tileHeight = min(maxHeightForRowCount, max(isTablet ? 68 : 52, tileWidth * 0.94))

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
    private static func balancedRows(for tiles: [LetterTile], isTablet: Bool = false) -> [[LetterTile]] {
        let count = tiles.count
        guard count > 0 else { return [] }

        let rowSizes: [Int]
        if isTablet {
            switch count {
            case 1...6: rowSizes = [count]
            case 7: rowSizes = [4, 3]
            case 8: rowSizes = [4, 4]
            case 9: rowSizes = [5, 4]
            case 10: rowSizes = [5, 5]
            case 11: rowSizes = [6, 5]
            case 12: rowSizes = [6, 6]
            case 13: rowSizes = [7, 6]
            default: rowSizes = [7, count - 7]
            }
        } else {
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
