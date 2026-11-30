import SwiftUI

struct OnboardingView: View {
    @EnvironmentObject private var appState: AppState
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @ScaledMetric(relativeTo: .largeTitle) private var heroOrbSize: CGFloat = 104

    var body: some View {
        ZStack {
            ZenAuroraBackdrop(
                primaryColor: .zenGlow,
                secondaryColor: .zenAuroraViolet,
                tertiaryColor: .zenAuroraTeal,
                intensity: 1.0,
                showMicroGrid: true
            )

            VStack(spacing: 16) {
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 28) {
                        ZenOrbitalEmblem(
                            iconName: "hand.draw.fill",
                            primaryColor: .zenGlow,
                            secondaryColor: .zenAuroraViolet,
                            size: min(heroOrbSize, 128)
                        )
                        .padding(.top, 32)

                        VStack(spacing: 10) {
                            Text("onboarding.title")
                                .font(.system(.largeTitle, design: .rounded, weight: .bold))
                                .foregroundStyle(
                                    LinearGradient(
                                        colors: [.white, .white.opacity(0.86), .zenGlow.opacity(0.9)],
                                        startPoint: .top,
                                        endPoint: .bottom
                                    )
                                )
                                .multilineTextAlignment(.center)
                                .padding(.horizontal, 20)

                            Text("onboarding.subtitle")
                                .font(.system(.callout, design: .rounded, weight: .regular))
                                .foregroundColor(.zenTextSecondary)
                                .multilineTextAlignment(.center)
                                .padding(.horizontal, 32)
                        }

                        // Frosted glass feature card
                        ZenGlassCard(
                            accent: .zenGlow,
                            secondaryAccent: .zenAuroraViolet,
                            cornerRadius: 24,
                            padding: 20
                        ) {
                            VStack(alignment: .leading, spacing: 18) {
                                instructionRow(
                                    icon: "hand.point.up.left.fill",
                                    primaryColor: .zenGlow,
                                    secondaryColor: .zenAuroraTeal,
                                    title: "onboarding.drag.title",
                                    desc: "onboarding.drag.desc"
                                )

                                Divider()
                                    .background(Color.white.opacity(0.10))

                                instructionRow(
                                    icon: "hand.tap.fill",
                                    primaryColor: .zenAuroraViolet,
                                    secondaryColor: .zenGlow,
                                    title: "onboarding.menu.title",
                                    desc: "onboarding.menu.desc"
                                )

                                Divider()
                                    .background(Color.white.opacity(0.10))

                                instructionRow(
                                    icon: "arrow.right.to.line",
                                    primaryColor: .zenAuroraTeal,
                                    secondaryColor: .zenGlow,
                                    title: "onboarding.swipe.title",
                                    desc: "onboarding.swipe.desc"
                                )
                            }
                        }
                        .padding(.horizontal, 22)
                    }
                    .padding(.bottom, 16)
                }

                Button {
                    withAnimation(reduceMotion ? nil : .spring(response: 0.4, dampingFraction: 0.8)) {
                        appState.preferences.hasSeenOnboarding = true
                    }
                } label: {
                    ZenGradientPillLabel(
                        titleKey: "onboarding.button.start",
                        primaryColor: .zenGlow,
                        secondaryColor: .zenAuroraViolet,
                        fullWidth: true,
                        verticalPadding: 16
                    )
                }
                .buttonStyle(.plain)
                .padding(.horizontal, 28)
                .padding(.bottom, 26)
            }
        }
    }

    @ViewBuilder
    private func instructionRow(
        icon: String,
        primaryColor: Color,
        secondaryColor: Color,
        title: LocalizedStringKey,
        desc: LocalizedStringKey
    ) -> some View {
        HStack(alignment: .top, spacing: 16) {
            ZenIconOrb(
                systemName: icon,
                primaryColor: primaryColor,
                secondaryColor: secondaryColor,
                size: 42,
                iconFont: .system(size: 18, weight: .semibold),
                isCircular: true
            )

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(.callout, design: .rounded, weight: .bold))
                    .foregroundColor(.white)

                Text(desc)
                    .font(.system(.footnote, design: .rounded, weight: .regular))
                    .foregroundColor(.zenTextSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}
