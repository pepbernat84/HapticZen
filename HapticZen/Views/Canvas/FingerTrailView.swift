import SwiftUI

/// Renders the dynamic bioluminescent visual feedback following the user's finger across the canvas.
struct FingerTrailView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    let dragState: DragState
    let style: VisualStyle
    let touchPoints: [CGPoint]
    let ripples: [CanvasViewModel.RippleEffect]
    let particles: [CanvasViewModel.ParticleEffect]
    var accentPrimary: Color = .zenGlow
    var accentSecondary: Color = .zenAuroraViolet

    var body: some View {
        ZStack {
            switch style {
            case .shadow:
                shadowEffect
            case .ripple:
                rippleEffect
            case .particles:
                particleEffect
            }
        }
        .allowsHitTesting(false)
    }

    // MARK: - Chromatic Plasma Shadow Mode
    private var shadowEffect: some View {
        Group {
            if dragState.isDragging {
                let intensity = min(1.0, max(0.25, dragState.velocity / 800.0))
                let auraRadius = 115 + CGFloat(intensity * 75)

                ZStack {
                    RadialGradient(
                        gradient: Gradient(colors: [
                            Color.white.opacity(0.45 * intensity),
                            accentPrimary.opacity(0.65 * intensity),
                            accentSecondary.opacity(0.32 * intensity),
                            Color.clear
                        ]),
                        center: .center,
                        startRadius: 4,
                        endRadius: auraRadius
                    )
                    .frame(width: 390, height: 390)

                    Circle()
                        .stroke(
                            LinearGradient(
                                colors: [
                                    accentPrimary.opacity(0.45 * intensity),
                                    accentSecondary.opacity(0.28 * intensity)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 1.5
                        )
                        .frame(width: 74 + CGFloat(intensity * 36), height: 74 + CGFloat(intensity * 36))
                }
                .position(dragState.currentPosition)
                .animation(reduceMotion ? nil : .interactiveSpring(), value: dragState.currentPosition)
            }
        }
    }

    // MARK: - Harmonic Shockwave Ripple Mode
    private var rippleEffect: some View {
        Group {
            if ripples.isEmpty {
                EmptyView()
            } else {
                TimelineView(.animation) { timeline in
                    Canvas { context, _ in
                        let now = timeline.date.timeIntervalSinceReferenceDate
                        for ripple in ripples {
                            let elapsed = now - ripple.startTime
                            let duration: TimeInterval = 0.85
                            guard elapsed >= 0, elapsed < duration else { continue }

                            let progress = elapsed / duration
                            let currentRadius = reduceMotion ? ripple.maxRadius * 0.6 : ripple.maxRadius * CGFloat(progress)
                            let fade = 1.0 - progress
                            let baseLineWidth = max(1.0, 3.2 * CGFloat(fade))

                            let outerRect = CGRect(
                                x: ripple.position.x - currentRadius,
                                y: ripple.position.y - currentRadius,
                                width: currentRadius * 2,
                                height: currentRadius * 2
                            )
                            var outerPath = Path()
                            outerPath.addEllipse(in: outerRect)

                            // Soft bioluminescent bloom stroke
                            context.stroke(
                                outerPath,
                                with: .color(accentSecondary.opacity(fade * 0.30)),
                                lineWidth: baseLineWidth * 3.0
                            )

                            // Crisp primary harmonic ring
                            context.stroke(
                                outerPath,
                                with: .color(accentPrimary.opacity(fade * 0.90)),
                                lineWidth: baseLineWidth
                            )

                            // Inner resonance echo ring
                            let innerRadius = currentRadius * 0.72
                            let innerRect = CGRect(
                                x: ripple.position.x - innerRadius,
                                y: ripple.position.y - innerRadius,
                                width: innerRadius * 2,
                                height: innerRadius * 2
                            )
                            var innerPath = Path()
                            innerPath.addEllipse(in: innerRect)
                            context.stroke(
                                innerPath,
                                with: .color(Color.white.opacity(fade * 0.45)),
                                lineWidth: max(0.8, baseLineWidth * 0.45)
                            )
                        }
                    }
                }
            }
        }
    }

    // MARK: - Luminous Ribbon & Dual-Layer Particle Mode
    private var particleEffect: some View {
        Group {
            if !dragState.isDragging && touchPoints.isEmpty && particles.isEmpty {
                EmptyView()
            } else {
                TimelineView(.animation) { timeline in
                    Canvas { context, _ in
                        let now = timeline.date.timeIntervalSinceReferenceDate

                        // 1. Connected luminous energy ribbon along active touch points
                        if dragState.isDragging && touchPoints.count > 1 {
                            for i in 1..<touchPoints.count {
                                let progress = CGFloat(i) / CGFloat(touchPoints.count)
                                var segment = Path()
                                segment.move(to: touchPoints[i - 1])
                                segment.addLine(to: touchPoints[i])

                                context.stroke(
                                    segment,
                                    with: .color(accentPrimary.opacity(Double(progress) * 0.32)),
                                    style: StrokeStyle(lineWidth: 2.0 + progress * 10.0, lineCap: .round, lineJoin: .round)
                                )
                                context.stroke(
                                    segment,
                                    with: .color(Color.white.opacity(Double(progress) * 0.65)),
                                    style: StrokeStyle(lineWidth: 1.0 + progress * 3.0, lineCap: .round, lineJoin: .round)
                                )
                            }

                            if let head = touchPoints.last {
                                let haloRadius: CGFloat = 14
                                let haloRect = CGRect(
                                    x: head.x - haloRadius,
                                    y: head.y - haloRadius,
                                    width: haloRadius * 2,
                                    height: haloRadius * 2
                                )
                                var haloPath = Path()
                                haloPath.addEllipse(in: haloRect)
                                context.fill(haloPath, with: .color(accentPrimary.opacity(0.35)))

                                let coreRadius: CGFloat = 5
                                let coreRect = CGRect(
                                    x: head.x - coreRadius,
                                    y: head.y - coreRadius,
                                    width: coreRadius * 2,
                                    height: coreRadius * 2
                                )
                                var corePath = Path()
                                corePath.addEllipse(in: coreRect)
                                context.fill(corePath, with: .color(Color.white.opacity(0.9)))
                            }
                        }

                        // 2. Dual-layer radiating sparks
                        for particle in particles {
                            let elapsed = now - particle.startTime
                            let duration: TimeInterval = 1.2
                            guard elapsed >= 0, elapsed < duration else { continue }

                            let progress = elapsed / duration
                            let fade = 1.0 - progress
                            let currentX = reduceMotion ? particle.position.x : particle.position.x + particle.velocity.dx * CGFloat(elapsed)
                            let currentY = reduceMotion ? particle.position.y : particle.position.y + particle.velocity.dy * CGFloat(elapsed)
                            let currentSize = max(1.0, particle.size * CGFloat(1.0 - progress * 0.55))

                            let haloSize = currentSize * 2.1
                            let haloRect = CGRect(
                                x: currentX - haloSize,
                                y: currentY - haloSize,
                                width: haloSize * 2,
                                height: haloSize * 2
                            )
                            var haloPath = Path()
                            haloPath.addEllipse(in: haloRect)
                            context.fill(haloPath, with: .color(particle.color.opacity(fade * 0.28)))

                            let coreRect = CGRect(
                                x: currentX - currentSize,
                                y: currentY - currentSize,
                                width: currentSize * 2,
                                height: currentSize * 2
                            )
                            var corePath = Path()
                            corePath.addEllipse(in: coreRect)
                            context.fill(corePath, with: .color(particle.color.opacity(fade * 0.92)))

                            let glintSize = max(0.8, currentSize * 0.45)
                            let glintRect = CGRect(
                                x: currentX - glintSize,
                                y: currentY - glintSize,
                                width: glintSize * 2,
                                height: glintSize * 2
                            )
                            var glintPath = Path()
                            glintPath.addEllipse(in: glintRect)
                            context.fill(glintPath, with: .color(Color.white.opacity(fade * 0.85)))
                        }
                    }
                }
            }
        }
    }
}
