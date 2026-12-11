import SwiftUI

/// Simple icon-driven star progress bar at the top of the gameplay screen.
/// Shows completed golden stars, the current active round, and subtle warm-up sunrise icons.
struct ProgressBarView: View {
    let rounds: [PlannedRound]
    let currentIndex: Int
    let completedCount: Int

    var body: some View {
        HStack(spacing: 8) {
            ForEach(Array(rounds.enumerated()), id: \.element.id) { index, round in
                let isCompleted = index < completedCount
                let isCurrent = index == currentIndex && !isCompleted

                ZStack {
                    Capsule()
                        .fill(capsuleFill(isCompleted: isCompleted, isCurrent: isCurrent, kind: round.kind))
                        .frame(height: 16)
                        .overlay(
                            Capsule()
                                .strokeBorder(
                                    isCurrent ? currentStroke(for: round.kind) : .clear,
                                    lineWidth: 2
                                )
                        )

                    if isCompleted {
                        Image(systemName: "star.fill")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundStyle(.white)
                            .transition(.scale.combined(with: .opacity))
                    } else if isCurrent && round.kind == .warmUp {
                        Image(systemName: "sun.max.fill")
                            .font(.system(size: 9, weight: .bold))
                            .foregroundStyle(AppTheme.warmUpCoral)
                    }
                }
                .animation(.spring(response: 0.35, dampingFraction: 0.7), value: completedCount)
                .animation(.spring(response: 0.35, dampingFraction: 0.7), value: currentIndex)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Fremskridt: \(completedCount) af \(rounds.count) ord klaret")
    }

    private func capsuleFill(isCompleted: Bool, isCurrent: Bool, kind: RoundKind) -> Color {
        if isCompleted {
            return AppTheme.starGold
        }
        if isCurrent {
            return kind == .warmUp
                ? AppTheme.warmUpCoral.opacity(0.24)
                : AppTheme.speakerBlue.opacity(0.24)
        }
        return AppTheme.slotEmptyBorder.opacity(0.45)
    }

    private func currentStroke(for kind: RoundKind) -> Color {
        kind == .warmUp ? AppTheme.warmUpCoral : AppTheme.speakerBlue
    }
}
