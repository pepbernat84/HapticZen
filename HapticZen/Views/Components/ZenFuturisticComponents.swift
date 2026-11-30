import SwiftUI

/// Deep obsidian backdrop layered with bioluminescent aurora orbs and a subtle micro-dot grid.
struct ZenAuroraBackdrop: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var primaryColor: Color = .zenGlow
    var secondaryColor: Color = .zenAuroraViolet
    var tertiaryColor: Color = .zenAuroraTeal
    var intensity: Double = 1.0
    var showMicroGrid: Bool = true

    @State private var animateAurora = false

    var body: some View {
        GeometryReader { geometry in
            let w = geometry.size.width
            let h = geometry.size.height
            let activeDrift = animateAurora && !reduceMotion

            ZStack {
                Color.zenDarkBackground

                // Top-left cyan/primary nebula bloom
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [
                                primaryColor.opacity(0.22 * intensity),
                                primaryColor.opacity(0.06 * intensity),
                                Color.clear
                            ],
                            center: .center,
                            startRadius: 10,
                            endRadius: max(180, w * 0.65)
                        )
                    )
                    .frame(width: max(320, w * 1.15), height: max(320, w * 1.15))
                    .position(
                        x: w * (activeDrift ? 0.24 : 0.18),
                        y: h * (activeDrift ? 0.18 : 0.14)
                    )
                    .blur(radius: 26)

                // Mid-right violet/secondary nebula bloom
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [
                                secondaryColor.opacity(0.20 * intensity),
                                secondaryColor.opacity(0.05 * intensity),
                                Color.clear
                            ],
                            center: .center,
                            startRadius: 10,
                            endRadius: max(180, w * 0.62)
                        )
                    )
                    .frame(width: max(300, w * 1.05), height: max(300, w * 1.05))
                    .position(
                        x: w * (activeDrift ? 0.80 : 0.86),
                        y: h * (activeDrift ? 0.48 : 0.54)
                    )
                    .blur(radius: 30)

                // Lower teal/tertiary glow
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [
                                tertiaryColor.opacity(0.14 * intensity),
                                Color.clear
                            ],
                            center: .center,
                            startRadius: 10,
                            endRadius: max(150, w * 0.55)
                        )
                    )
                    .frame(width: max(260, w * 0.95), height: max(260, w * 0.95))
                    .position(
                        x: w * (activeDrift ? 0.34 : 0.42),
                        y: h * 0.88
                    )
                    .blur(radius: 28)

                if showMicroGrid {
                    ZenMicroGridOverlay()
                        .opacity(0.7)
                }
            }
            .animation(
                reduceMotion ? nil : .easeInOut(duration: 8.5).repeatForever(autoreverses: true),
                value: activeDrift
            )
            .onAppear {
                if !reduceMotion {
                    animateAurora = true
                }
            }
            .onChange(of: reduceMotion) { isReduced in
                animateAurora = !isReduced
            }
        }
        .ignoresSafeArea()
        .allowsHitTesting(false)
    }
}

/// Ultra-subtle precision micro-dot matrix with radial vignette fade.
struct ZenMicroGridOverlay: View {
    var spacing: CGFloat = 28
    var dotRadius: CGFloat = 0.9

    var body: some View {
        Canvas { context, size in
            let center = CGPoint(x: size.width * 0.5, y: size.height * 0.48)
            let maxDistance = max(1, hypot(size.width * 0.55, size.height * 0.55))

            var y: CGFloat = spacing * 0.5
            while y < size.height {
                var x: CGFloat = spacing * 0.5
                while x < size.width {
                    let dist = hypot(x - center.x, y - center.y)
                    let radialFade = max(0.0, 1.0 - (dist / maxDistance) * 0.72)
                    let rect = CGRect(
                        x: x - dotRadius,
                        y: y - dotRadius,
                        width: dotRadius * 2,
                        height: dotRadius * 2
                    )
                    var dot = Path()
                    dot.addEllipse(in: rect)
                    context.fill(dot, with: .color(Color.white.opacity(0.055 * radialFade)))
                    x += spacing
                }
                y += spacing
            }
        }
        .allowsHitTesting(false)
    }
}

/// Frosted obsidian glass card with specular inner highlight and crisp chromatic edge border.
struct ZenGlassCard<Content: View>: View {
    var accent: Color = .zenGlow
    var secondaryAccent: Color = .zenAuroraViolet
    var cornerRadius: CGFloat = 22
    var padding: CGFloat = 18
    var isHighlighted: Bool = false
    @ViewBuilder let content: () -> Content

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)

        content()
            .padding(padding)
            .background(
                ZStack {
                    shape.fill(.ultraThinMaterial)
                    shape.fill(Color.zenCardBackground)

                    // Corner chromatic wash
                    RadialGradient(
                        colors: [
                            accent.opacity(isHighlighted ? 0.22 : 0.10),
                            secondaryAccent.opacity(isHighlighted ? 0.08 : 0.03),
                            Color.clear
                        ],
                        center: .topTrailing,
                        startRadius: 4,
                        endRadius: 210
                    )
                    .clipShape(shape)

                    // Top specular reflection
                    LinearGradient(
                        colors: [
                            Color.white.opacity(isHighlighted ? 0.14 : 0.07),
                            Color.clear
                        ],
                        startPoint: .top,
                        endPoint: .center
                    )
                    .clipShape(shape)
                }
            )
            .overlay(
                shape.strokeBorder(
                    isHighlighted
                        ? LinearGradient(
                            colors: [accent, secondaryAccent.opacity(0.85), accent.opacity(0.5)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                        : LinearGradient.zenGlassBorder(accent: accent),
                    lineWidth: isHighlighted ? 1.5 : 1
                )
            )
            .shadow(
                color: isHighlighted ? accent.opacity(0.24) : Color.black.opacity(0.35),
                radius: isHighlighted ? 16 : 10,
                x: 0,
                y: isHighlighted ? 6 : 4
            )
    }
}

/// Glowing circular or rounded-square icon orb badge.
struct ZenIconOrb: View {
    let systemName: String
    var primaryColor: Color = .zenGlow
    var secondaryColor: Color = .zenAuroraViolet
    var size: CGFloat = 42
    var iconFont: Font = .system(size: 18, weight: .semibold)
    var isCircular: Bool = true

    var body: some View {
        let gradient = LinearGradient(
            colors: [primaryColor, secondaryColor],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )

        ZStack {
            if isCircular {
                Circle()
                    .fill(primaryColor.opacity(0.16))
                    .frame(width: size, height: size)
                    .overlay(
                        Circle()
                            .strokeBorder(
                                LinearGradient(
                                    colors: [primaryColor.opacity(0.65), secondaryColor.opacity(0.35)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: 1
                            )
                    )
            } else {
                RoundedRectangle(cornerRadius: size * 0.30, style: .continuous)
                    .fill(primaryColor.opacity(0.16))
                    .frame(width: size, height: size)
                    .overlay(
                        RoundedRectangle(cornerRadius: size * 0.30, style: .continuous)
                            .strokeBorder(
                                LinearGradient(
                                    colors: [primaryColor.opacity(0.65), secondaryColor.opacity(0.35)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: 1
                            )
                    )
            }

            Image(systemName: systemName)
                .font(iconFont)
                .foregroundStyle(gradient)
        }
        .shadow(color: primaryColor.opacity(0.35), radius: 8, x: 0, y: 0)
    }
}

/// Futuristic orbital hero emblem with concentric precision rings and soft aurora bloom.
struct ZenOrbitalEmblem: View {
    let iconName: String
    var primaryColor: Color = .zenGlow
    var secondaryColor: Color = .zenAuroraViolet
    var size: CGFloat = 104

    var body: some View {
        let gradient = LinearGradient(
            colors: [primaryColor, secondaryColor],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )

        ZStack {
            Circle()
                .fill(
                    RadialGradient(
                        colors: [
                            primaryColor.opacity(0.35),
                            secondaryColor.opacity(0.12),
                            Color.clear
                        ],
                        center: .center,
                        startRadius: 8,
                        endRadius: size * 0.72
                    )
                )
                .frame(width: size * 1.35, height: size * 1.35)

            Circle()
                .stroke(
                    gradient.opacity(0.38),
                    style: StrokeStyle(lineWidth: 1.2, dash: [4, 6])
                )
                .frame(width: size, height: size)

            Circle()
                .stroke(
                    LinearGradient.zenGlassBorder(accent: primaryColor),
                    lineWidth: 1
                )
                .frame(width: size * 0.78, height: size * 0.78)
                .background(
                    Circle()
                        .fill(Color.zenSurfaceElevated)
                )

            Image(systemName: iconName)
                .font(.system(size: size * 0.34, weight: .semibold))
                .foregroundStyle(gradient)
                .shadow(color: primaryColor.opacity(0.6), radius: 10, x: 0, y: 0)
        }
    }
}

/// Luminous cyan-to-violet CTA pill container with top highlight border.
struct ZenGradientPillLabel: View {
    let titleKey: LocalizedStringKey
    var primaryColor: Color = .zenGlow
    var secondaryColor: Color = .zenAuroraViolet
    var fullWidth: Bool = true
    var verticalPadding: CGFloat = 15
    var horizontalPadding: CGFloat = 24
    var showSpinner: Bool = false

    var body: some View {
        HStack(spacing: 8) {
            if showSpinner {
                ProgressView()
                    .tint(Color(red: 0.02, green: 0.04, blue: 0.08))
            }
            Text(titleKey)
                .font(.system(.headline, design: .rounded, weight: .bold))
        }
        .foregroundColor(Color(red: 0.02, green: 0.04, blue: 0.09))
        .frame(maxWidth: fullWidth ? .infinity : nil)
        .padding(.vertical, verticalPadding)
        .padding(.horizontal, horizontalPadding)
        .background(
            Capsule()
                .fill(
                    LinearGradient(
                        colors: [primaryColor, primaryColor.opacity(0.90), secondaryColor],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
        )
        .overlay(
            Capsule()
                .strokeBorder(
                    LinearGradient(
                        colors: [Color.white.opacity(0.55), Color.white.opacity(0.08)],
                        startPoint: .top,
                        endPoint: .bottom
                    ),
                    lineWidth: 1
                )
        )
        .shadow(color: primaryColor.opacity(0.42), radius: 14, x: 0, y: 4)
    }
}
