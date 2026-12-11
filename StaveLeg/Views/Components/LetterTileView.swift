import SwiftUI

/// A large, chunky, kid-friendly letter tile that gently wiggles on a wrong tap
/// and glows softly when highlighted by the lightbulb hint button.
struct LetterTileView: View {
    let tile: LetterTile
    let isHinted: Bool
    let isSoftFlashing: Bool
    let wiggleCount: CGFloat
    let tileWidth: CGFloat
    let tileHeight: CGFloat
    let onTap: () -> Void

    @State private var hintPulse = false

    private var fillColor: Color {
        if isHinted {
            return AppTheme.hintGlowSurface
        }
        return AppTheme.tileSurface
    }

    private var ledgeColor: Color {
        if isHinted {
            return AppTheme.hintGoldShadow
        }
        if isSoftFlashing {
            return AppTheme.tileSoftWiggleBorder
        }
        return AppTheme.tileLedge
    }

    private var borderColor: Color {
        if isHinted {
            return AppTheme.hintGold
        }
        if isSoftFlashing {
            return AppTheme.tileSoftWiggleBorder
        }
        return AppTheme.tileLedge.opacity(0.85)
    }

    var body: some View {
        ZStack {
            if tile.isUsed {
                // Keep a subtle ghost footprint so remaining tiles never jump around unexpectedly.
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(AppTheme.slotEmptyFill.opacity(0.65))
                    .overlay(
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .strokeBorder(AppTheme.slotEmptyBorder.opacity(0.55), style: StrokeStyle(lineWidth: 1.5, dash: [5, 5]))
                    )
                    .frame(width: tileWidth, height: tileHeight)
                    .padding(.bottom, 5)
            } else {
                Button(action: onTap) {
                    ZStack {
                        Text(tile.displayText)
                            .font(.system(size: min(32, tileHeight * 0.52), weight: .heavy, design: .rounded))
                            .foregroundStyle(AppTheme.inkPrimary)

                        if isHinted {
                            Image(systemName: "sparkle")
                                .font(.system(size: 13, weight: .bold))
                                .foregroundStyle(AppTheme.hintGoldShadow)
                                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
                                .padding(6)
                        }
                    }
                    .frame(width: tileWidth, height: tileHeight)
                    .overlay(
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .strokeBorder(borderColor, lineWidth: isHinted ? 3.2 : 1.6)
                    )
                }
                .buttonStyle(
                    ChunkyButtonStyle(
                        fill: fillColor,
                        shadowColor: ledgeColor,
                        cornerRadius: 18,
                        depth: 5
                    )
                )
                .shadow(
                    color: isHinted ? AppTheme.hintGold.opacity(0.45) : .clear,
                    radius: isHinted ? 10 : 0,
                    y: 2
                )
                .scaleEffect(isHinted && hintPulse ? 1.07 : 1.0)
                .modifier(GentleWiggleEffect(animatableData: wiggleCount))
                .accessibilityLabel("Bogstavet \(tile.displayText)")
            }
        }
        .onChange(of: isHinted) { _, active in
            if active {
                withAnimation(.easeInOut(duration: 0.6).repeatForever(autoreverses: true)) {
                    hintPulse = true
                }
            } else {
                withAnimation(.easeOut(duration: 0.15)) {
                    hintPulse = false
                }
            }
        }
        .onAppear {
            if isHinted {
                withAnimation(.easeInOut(duration: 0.6).repeatForever(autoreverses: true)) {
                    hintPulse = true
                }
            }
        }
    }
}
