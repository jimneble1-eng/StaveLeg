import Foundation
import SwiftUI

/// Cheerful native SwiftUI confetti and twinkling star burst (zero external assets).
struct ConfettiView: View {
    /// Incrementing this counter fires a fresh burst of confetti and stars.
    let trigger: Int

    @State private var burstStartDate: Date? = nil
    @State private var particles: [ConfettiParticle] = []

    private static let duration: TimeInterval = 2.1

    var body: some View {
        TimelineView(.animation(paused: burstStartDate == nil)) { timeline in
            Canvas { context, size in
                guard let start = burstStartDate else { return }
                let elapsed = timeline.date.timeIntervalSince(start)
                guard elapsed >= 0, elapsed <= Self.duration else { return }

                let progress = elapsed / Self.duration
                let fade = progress > 0.72 ? max(0.0, 1.0 - (progress - 0.72) / 0.28) : 1.0
                let canvasWidth = Double(size.width)
                let canvasHeight = Double(size.height)

                for particle in particles {
                    let t = elapsed
                    let originX = canvasWidth * particle.originXFraction
                    let originY = canvasHeight * particle.originYFraction

                    let x = originX + particle.vx * t + sin(t * particle.wobbleSpeed + particle.phase) * 14.0
                    let y = originY + particle.vy * t + 0.5 * particle.gravity * t * t

                    let angle = Angle.radians(particle.initialAngle + particle.spinSpeed * t)
                    let scale = CGFloat(particle.scale * (0.9 + 0.1 * sin(t * 6.0 + particle.phase)))

                    var pieceContext = context
                    pieceContext.opacity = fade
                    pieceContext.translateBy(x: CGFloat(x), y: CGFloat(y))
                    pieceContext.rotate(by: angle)
                    pieceContext.scaleBy(x: scale, y: scale)

                    switch particle.shape {
                    case .star:
                        let starPath = Self.starPath(radius: 10)
                        pieceContext.fill(starPath, with: .color(particle.color))
                    case .ribbon:
                        let rect = CGRect(x: -6, y: -3.5, width: 12, height: 7)
                        let rounded = Path(roundedRect: rect, cornerRadius: 2.5)
                        pieceContext.fill(rounded, with: .color(particle.color))
                    case .dot:
                        let circle = Path(ellipseIn: CGRect(x: -4.5, y: -4.5, width: 9, height: 9))
                        pieceContext.fill(circle, with: .color(particle.color))
                    }
                }
            }
        }
        .allowsHitTesting(false)
        .ignoresSafeArea()
        .onChange(of: trigger) { _, newValue in
            guard newValue > 0 else { return }
            fireBurst()
        }
    }

    private func fireBurst() {
        let palette: [Color] = [
            Color(red: 1.00, green: 0.76, blue: 0.14), // Sunny gold
            Color(red: 0.24, green: 0.78, blue: 0.46), // Mint green
            Color(red: 0.22, green: 0.62, blue: 0.98), // Sky blue
            Color(red: 0.99, green: 0.45, blue: 0.54), // Cheerful coral pink
            Color(red: 0.65, green: 0.44, blue: 0.96), // Playful violet
            Color(red: 1.00, green: 0.58, blue: 0.20)  // Warm orange
        ]

        particles = (0..<52).map { index in
            let angle = Double.random(in: (-Double.pi * 0.92)...(-Double.pi * 0.08))
            let speed = Double.random(in: 220...560)
            let shapes: [ConfettiParticle.Shape] = [.star, .ribbon, .ribbon, .dot]
            return ConfettiParticle(
                originXFraction: Double.random(in: 0.22...0.78),
                originYFraction: Double.random(in: 0.28...0.42),
                vx: cos(angle) * speed,
                vy: sin(angle) * speed,
                gravity: Double.random(in: 440...640),
                wobbleSpeed: Double.random(in: 3.0...6.5),
                phase: Double.random(in: 0...(Double.pi * 2)),
                initialAngle: Double.random(in: 0...(Double.pi * 2)),
                spinSpeed: Double.random(in: -7.0...7.0),
                scale: Double.random(in: 0.75...1.35),
                color: palette[index % palette.count],
                shape: shapes[index % shapes.count]
            )
        }

        let start = Date()
        burstStartDate = start

        Task { @MainActor in
            try? await Task.sleep(for: .seconds(Self.duration + 0.05))
            if burstStartDate == start {
                burstStartDate = nil
            }
        }
    }

    private static func starPath(radius: CGFloat) -> Path {
        var path = Path()
        let innerRadius = radius * 0.44
        let points = 5
        for i in 0..<(points * 2) {
            let r = i.isMultiple(of: 2) ? radius : innerRadius
            let theta = (Double(i) * .pi / Double(points)) - (.pi / 2)
            let point = CGPoint(x: CGFloat(cos(theta)) * r, y: CGFloat(sin(theta)) * r)
            if i == 0 {
                path.move(to: point)
            } else {
                path.addLine(to: point)
            }
        }
        path.closeSubpath()
        return path
    }
}

private struct ConfettiParticle {
    enum Shape {
        case star
        case ribbon
        case dot
    }

    let originXFraction: Double
    let originYFraction: Double
    let vx: Double
    let vy: Double
    let gravity: Double
    let wobbleSpeed: Double
    let phase: Double
    let initialAngle: Double
    let spinSpeed: Double
    let scale: Double
    let color: Color
    let shape: Shape
}
