import SwiftUI
import UIKit

struct CanvasView: View {
    @EnvironmentObject private var appState: AppState
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @StateObject private var viewModel = CanvasViewModel()
    @State private var isPulsing = false

    var body: some View {
        let pulsingActive = isPulsing && !reduceMotion
        let activeTexture = appState.preferences.selectedTexture
        let activeStyle = appState.preferences.activeVisualStyle(for: activeTexture)

        GeometryReader { geometry in
            ZStack {
                // Texture-reactive obsidian aurora & sacred resonance geometry
                ZStack {
                    ZenAuroraBackdrop(
                        primaryColor: activeTexture.accentPrimary,
                        secondaryColor: activeTexture.accentSecondary,
                        tertiaryColor: .zenAuroraViolet,
                        intensity: 0.9,
                        showMicroGrid: true
                    )

                    // Concentric holographic resonance rings
                    ForEach(0..<3, id: \.self) { index in
                        let baseSize: CGFloat = 210 + CGFloat(index) * 95
                        Circle()
                            .stroke(
                                LinearGradient(
                                    colors: [
                                        activeTexture.accentPrimary.opacity(0.11 - Double(index) * 0.025),
                                        activeTexture.accentSecondary.opacity(0.05),
                                        Color.clear
                                    ],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                style: index == 1
                                    ? StrokeStyle(lineWidth: 1, dash: [4, 7])
                                    : StrokeStyle(lineWidth: 1)
                            )
                            .frame(width: baseSize, height: baseSize)
                            .scaleEffect(pulsingActive ? 1.04 : 0.96)
                            .position(x: geometry.size.width * 0.5, y: geometry.size.height * 0.48)
                    }

                    // Ambient pulsing center core
                    Circle()
                        .fill(
                            RadialGradient(
                                gradient: Gradient(colors: [
                                    activeTexture.accentPrimary.opacity(pulsingActive ? 0.16 : 0.10),
                                    activeTexture.accentSecondary.opacity(pulsingActive ? 0.06 : 0.03),
                                    Color.clear
                                ]),
                                center: .center,
                                startRadius: 16,
                                endRadius: pulsingActive ? 225 : 185
                            )
                        )
                        .frame(width: pulsingActive ? 450 : 370, height: pulsingActive ? 450 : 370)
                        .position(x: geometry.size.width * 0.5, y: geometry.size.height * 0.48)
                }
                .animation(
                    reduceMotion ? nil : .easeInOut(duration: 4.5).repeatForever(autoreverses: true),
                    value: pulsingActive
                )
                .onAppear {
                    if !reduceMotion {
                        isPulsing = true
                    }
                }
                .onChange(of: reduceMotion) { isReduced in
                    isPulsing = !isReduced
                }

                // Active Finger Trail / Visual Feedback
                FingerTrailView(
                    dragState: viewModel.dragState,
                    style: activeStyle,
                    touchPoints: viewModel.touchPoints,
                    ripples: viewModel.activeRipplePoints,
                    particles: viewModel.activeParticles,
                    accentPrimary: activeTexture.accentPrimary,
                    accentSecondary: activeTexture.accentSecondary
                )

                // 3-Finger Tap Gesture Recognizer Layer
                ThreeFingerTapOverlay {
                    presentMenu()
                }
            }
            .contentShape(Rectangle())
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(Text("accessibility.canvas.label"))
            .accessibilityHint(Text("accessibility.canvas.hint"))
            .accessibilityAddTraits(.allowsDirectInteraction)
            .accessibilityAction(.magicTap) {
                presentMenu()
            }
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { value in
                        // Edge swipe check: if swipe starts near right edge and moves left, open menu
                        if value.startLocation.x > geometry.size.width - 35 && value.translation.width < -50 {
                            if !appState.isMenuPresented {
                                presentMenu()
                            }
                            return
                        }

                        viewModel.onDragChanged(
                            value: value,
                            canvasSize: geometry.size,
                            texture: activeTexture,
                            preferences: appState.preferences
                        )
                    }
                    .onEnded { _ in
                        viewModel.onDragEnded(texture: activeTexture, preferences: appState.preferences)
                    }
            )
            .overlay(alignment: .top) {
                floatingHudBar(for: activeTexture)
                    .padding(.horizontal, 18)
                    .padding(.top, 10)
            }
            .sheet(isPresented: $appState.isMenuPresented) {
                MenuOverlayView()
                    .environmentObject(appState)
            }
            .onReceive(NotificationCenter.default.publisher(for: UIApplication.willResignActiveNotification)) { _ in
                // A drag cancelled by the system never reaches onEnded; close it so inactive time isn't recorded
                viewModel.onDragEnded(texture: activeTexture, preferences: appState.preferences)
            }
            .onChange(of: appState.isMenuPresented) { isPresented in
                if isPresented {
                    viewModel.onDragEnded(texture: activeTexture, preferences: appState.preferences)
                }
            }
            .onChange(of: appState.isStorePresented) { isPresented in
                if isPresented {
                    viewModel.onDragEnded(texture: activeTexture, preferences: appState.preferences)
                }
            }
        }
        .sheet(isPresented: $appState.isStorePresented) {
            StoreView()
                .environmentObject(appState)
        }
    }

    @ViewBuilder
    private func floatingHudBar(for texture: HapticTexture) -> some View {
        HStack {
            Button {
                appState.selectedMenuTab = .textures
                presentMenu()
            } label: {
                HStack(spacing: 8) {
                    Circle()
                        .fill(texture.accentPrimary)
                        .frame(width: 7, height: 7)
                        .shadow(color: texture.accentPrimary, radius: 5)

                    Image(systemName: texture.iconName)
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(texture.accentGradient)

                    Text(texture.displayNameKey)
                        .font(.system(.caption, design: .rounded, weight: .semibold))
                        .foregroundColor(.white.opacity(0.94))
                        .lineLimit(1)

                    Image(systemName: "chevron.down")
                        .font(.system(size: 9, weight: .bold))
                        .foregroundColor(.zenTextSecondary)
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 9)
                .background(
                    Capsule()
                        .fill(.ultraThinMaterial)
                        .overlay(Capsule().fill(Color.zenCardBackground.opacity(0.75)))
                )
                .overlay(
                    Capsule()
                        .strokeBorder(LinearGradient.zenGlassBorder(accent: texture.accentPrimary), lineWidth: 1)
                )
                .shadow(color: Color.black.opacity(0.35), radius: 10, x: 0, y: 4)
            }
            .buttonStyle(.plain)

            Spacer()

            Button {
                presentMenu()
            } label: {
                Image(systemName: "slider.horizontal.3")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(LinearGradient.zenPrimary)
                    .frame(width: 36, height: 36)
                    .background(
                        Circle()
                            .fill(.ultraThinMaterial)
                            .overlay(Circle().fill(Color.zenCardBackground.opacity(0.75)))
                    )
                    .overlay(
                        Circle()
                            .strokeBorder(LinearGradient.zenGlassBorder(accent: .zenGlow), lineWidth: 1)
                    )
                    .shadow(color: Color.black.opacity(0.35), radius: 10, x: 0, y: 4)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(Text("menu.title"))
        }
    }

    private func presentMenu() {
        viewModel.onDragEnded(texture: appState.preferences.selectedTexture, preferences: appState.preferences)
        withAnimation(reduceMotion ? nil : .spring(response: 0.4, dampingFraction: 0.8)) {
            appState.isMenuPresented = true
        }
    }
}

/// A transparent overlay capturing 3-finger taps via UIKit without blocking single-finger drags.
struct ThreeFingerTapOverlay: UIViewRepresentable {
    let action: () -> Void

    func makeUIView(context: Context) -> UIView {
        let view = UIView()
        view.backgroundColor = .clear
        let recognizer = UITapGestureRecognizer(target: context.coordinator, action: #selector(Coordinator.handleTap))
        recognizer.numberOfTouchesRequired = 3
        recognizer.delaysTouchesBegan = false
        recognizer.delaysTouchesEnded = false
        recognizer.delegate = context.coordinator
        view.addGestureRecognizer(recognizer)
        return view
    }

    func updateUIView(_ uiView: UIView, context: Context) {
        context.coordinator.action = action
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(action: action)
    }

    class Coordinator: NSObject, UIGestureRecognizerDelegate {
        var action: () -> Void

        init(action: @escaping () -> Void) {
            self.action = action
        }

        @objc func handleTap() {
            action()
        }

        func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldRecognizeSimultaneouslyWith otherGestureRecognizer: UIGestureRecognizer) -> Bool {
            return true
        }
    }
}
