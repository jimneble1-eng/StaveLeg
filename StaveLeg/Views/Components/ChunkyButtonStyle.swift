import Foundation
import SwiftUI

/// Warm, bright Scandinavian storybook color palette designed for high readability and calm focus.
enum AppTheme {
    static let backgroundTop = Color(red: 1.00, green: 0.99, blue: 0.96)
    static let backgroundBottom = Color(red: 0.91, green: 0.96, blue: 1.00)

    static let cardSurface = Color.white
    static let inkPrimary = Color(red: 0.12, green: 0.20, blue: 0.32)
    static let inkSecondary = Color(red: 0.40, green: 0.48, blue: 0.60)

    static let playGreen = Color(red: 0.22, green: 0.77, blue: 0.44)
    static let playGreenShadow = Color(red: 0.14, green: 0.58, blue: 0.32)

    static let speakerBlue = Color(red: 0.20, green: 0.60, blue: 0.96)
    static let speakerBlueShadow = Color(red: 0.12, green: 0.44, blue: 0.78)

    static let hintGold = Color(red: 0.99, green: 0.76, blue: 0.18)
    static let hintGoldShadow = Color(red: 0.82, green: 0.56, blue: 0.08)
    static let hintGlowSurface = Color(red: 1.00, green: 0.96, blue: 0.78)

    static let tileSurface = Color.white
    static let tileLedge = Color(red: 0.80, green: 0.87, blue: 0.94)
    static let tileSoftWiggleBorder = Color(red: 0.95, green: 0.74, blue: 0.38)

    static let slotEmptyFill = Color(red: 0.94, green: 0.97, blue: 1.00)
    static let slotEmptyBorder = Color(red: 0.77, green: 0.85, blue: 0.94)
    static let slotActiveBorder = Color(red: 0.22, green: 0.62, blue: 0.96)
    static let slotFilledFill = Color(red: 0.89, green: 0.98, blue: 0.93)
    static let slotFilledBorder = Color(red: 0.24, green: 0.76, blue: 0.46)

    static let starGold = Color(red: 0.99, green: 0.75, blue: 0.15)
    static let warmUpCoral = Color(red: 0.99, green: 0.56, blue: 0.36)

    static var backgroundGradient: LinearGradient {
        LinearGradient(
            colors: [backgroundTop, backgroundBottom],
            startPoint: .top,
            endPoint: .bottom
        )
    }
}

/// Tactile 3D-style squishy button with a chunky bottom ledge that depresses cleanly when tapped.
struct ChunkyButtonStyle: ButtonStyle {
    var fill: Color
    var shadowColor: Color
    var cornerRadius: CGFloat = 24
    var depth: CGFloat = 6

    func makeBody(configuration: Configuration) -> some View {
        let isPressed = configuration.isPressed
        configuration.label
            .background(
                ZStack {
                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .fill(shadowColor)
                        .offset(y: depth)

                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .fill(fill)
                        .offset(y: isPressed ? depth - 1 : 0)
                }
            )
            .offset(y: isPressed ? depth - 1 : 0)
            .scaleEffect(isPressed ? 0.98 : 1.0)
            .animation(.spring(response: 0.20, dampingFraction: 0.70), value: isPressed)
            .padding(.bottom, depth)
    }
}

/// Tactile circular 3D button for primary icons (Play, Speaker, Hint, Next).
struct ChunkyCircleButtonStyle: ButtonStyle {
    var fill: Color
    var shadowColor: Color
    var depth: CGFloat = 6

    func makeBody(configuration: Configuration) -> some View {
        let isPressed = configuration.isPressed
        configuration.label
            .background(
                ZStack {
                    Circle()
                        .fill(shadowColor)
                        .offset(y: depth)

                    Circle()
                        .fill(fill)
                        .offset(y: isPressed ? depth - 1 : 0)
                }
            )
            .offset(y: isPressed ? depth - 1 : 0)
            .scaleEffect(isPressed ? 0.96 : 1.0)
            .animation(.spring(response: 0.20, dampingFraction: 0.70), value: isPressed)
            .padding(.bottom, depth)
    }
}

/// Gentle horizontal spring-like wiggle used when a wrong letter is tapped (no harsh feedback).
struct GentleWiggleEffect: GeometryEffect {
    var amplitude: CGFloat = 7
    var shakesPerUnit: CGFloat = 3
    var animatableData: CGFloat

    func effectValue(size: CGSize) -> ProjectionTransform {
        let translation = amplitude * sin(animatableData * .pi * shakesPerUnit)
        return ProjectionTransform(CGAffineTransform(translationX: translation, y: 0))
    }
}
