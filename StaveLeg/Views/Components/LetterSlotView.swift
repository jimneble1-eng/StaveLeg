import SwiftUI

/// Displays a single blank or filled letter slot in the target word row.
struct LetterSlotView: View {
    let letter: Character?
    let index: Int
    let isActive: Bool
    let isHinted: Bool
    let isCelebrating: Bool
    let width: CGFloat
    let height: CGFloat

    @State private var pulseActive = false
    @State private var celebrationBounce = false

    private var cornerRadius: CGFloat {
        max(10, min(16, width * 0.28))
    }

    private var fontSize: CGFloat {
        max(20, min(34, width * 0.62))
    }

    private var backgroundColor: Color {
        if letter != nil {
            return AppTheme.slotFilledFill
        }
        if isHinted {
            return AppTheme.hintGlowSurface
        }
        return AppTheme.slotEmptyFill
    }

    private var borderColor: Color {
        if letter != nil {
            return AppTheme.slotFilledBorder
        }
        if isHinted {
            return AppTheme.hintGold
        }
        if isActive {
            return AppTheme.slotActiveBorder
        }
        return AppTheme.slotEmptyBorder
    }

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                .fill(backgroundColor)
                .overlay(
                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .strokeBorder(
                            borderColor,
                            lineWidth: (isActive || isHinted || letter != nil) ? 2.8 : 2.0
                        )
                )
                .shadow(
                    color: isActive ? AppTheme.slotActiveBorder.opacity(0.22) : .clear,
                    radius: isActive ? 6 : 0,
                    y: 2
                )

            if let letter {
                Text(String(letter))
                    .font(.system(size: fontSize, weight: .heavy, design: .rounded))
                    .foregroundStyle(AppTheme.inkPrimary)
                    .minimumScaleFactor(0.75)
                    .transition(.scale(scale: 0.45).combined(with: .opacity))
            } else if isActive {
                // Soft pulsing underline indicator so the child always sees the next blank slot.
                Capsule()
                    .fill(isHinted ? AppTheme.hintGold : AppTheme.slotActiveBorder)
                    .frame(width: max(12, width * 0.46), height: 4)
                    .offset(y: height * 0.28)
                    .opacity(pulseActive ? 1.0 : 0.35)
            }
        }
        .frame(width: width, height: height)
        .scaleEffect(celebrationBounce ? 1.12 : 1.0)
        .offset(y: celebrationBounce ? -6 : 0)
        .onAppear {
            withAnimation(.easeInOut(duration: 0.85).repeatForever(autoreverses: true)) {
                pulseActive = true
            }
        }
        .onChange(of: isCelebrating) { _, celebrating in
            if celebrating {
                let delay = Double(index) * 0.055
                withAnimation(.spring(response: 0.34, dampingFraction: 0.5).delay(delay)) {
                    celebrationBounce = true
                }
                withAnimation(.spring(response: 0.36, dampingFraction: 0.72).delay(delay + 0.22)) {
                    celebrationBounce = false
                }
            } else {
                celebrationBounce = false
            }
        }
    }
}
