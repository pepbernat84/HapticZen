import SwiftUI

struct MenuOverlayView: View {
    @EnvironmentObject private var appState: AppState
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        NavigationStack {
            ZStack {
                ZenAuroraBackdrop(
                    primaryColor: .zenGlow,
                    secondaryColor: .zenAuroraViolet,
                    tertiaryColor: .zenAuroraTeal,
                    intensity: 0.85,
                    showMicroGrid: true
                )

                VStack(spacing: 0) {
                    // Futuristic translucent top header
                    HStack(spacing: 12) {
                        HStack(spacing: 8) {
                            Circle()
                                .fill(Color.zenGlow)
                                .frame(width: 8, height: 8)
                                .shadow(color: .zenGlow, radius: 6)

                            Text("menu.title")
                                .font(.system(.headline, design: .rounded, weight: .bold))
                                .foregroundColor(.white)
                        }

                        Spacer()

                        Button {
                            dismiss()
                        } label: {
                            Image(systemName: "xmark")
                                .font(.system(size: 13, weight: .bold))
                                .foregroundColor(.white.opacity(0.88))
                                .frame(width: 34, height: 34)
                                .background(
                                    Circle()
                                        .fill(.ultraThinMaterial)
                                        .overlay(Circle().fill(Color.zenCardBackground))
                                )
                                .overlay(
                                    Circle()
                                        .strokeBorder(LinearGradient.zenGlassBorder(accent: .zenGlow), lineWidth: 1)
                                )
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(Text("accessibility.menu.close"))
                    }
                    .padding(.horizontal, 18)
                    .padding(.top, 16)
                    .padding(.bottom, 10)

                    // Floating Frosted Glass Dock (equal 4-column layout)
                    HStack(spacing: 4) {
                        ForEach(MenuTab.allCases, id: \.self) { tab in
                            let isSelected = appState.selectedMenuTab == tab

                            Button {
                                withAnimation(reduceMotion ? nil : .spring(response: 0.3, dampingFraction: 0.82)) {
                                    appState.selectedMenuTab = tab
                                }
                            } label: {
                                VStack(spacing: 4) {
                                    Image(systemName: iconName(for: tab))
                                        .font(.system(size: 14, weight: .semibold))
                                    Text(tab.rawValue)
                                        .font(.system(size: 11, weight: isSelected ? .bold : .medium, design: .rounded))
                                        .lineLimit(1)
                                        .minimumScaleFactor(0.8)
                                }
                                .foregroundColor(isSelected ? .white : .zenTextSecondary)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 8)
                                .padding(.horizontal, 4)
                                .background(
                                    RoundedRectangle(cornerRadius: 15, style: .continuous)
                                        .fill(
                                            isSelected
                                                ? AnyShapeStyle(LinearGradient(
                                                    colors: [Color.zenGlow.opacity(0.32), Color.zenAuroraViolet.opacity(0.28)],
                                                    startPoint: .topLeading,
                                                    endPoint: .bottomTrailing
                                                ))
                                                : AnyShapeStyle(Color.clear)
                                        )
                                )
                                .overlay(
                                    RoundedRectangle(cornerRadius: 15, style: .continuous)
                                        .strokeBorder(
                                            isSelected
                                                ? LinearGradient.zenPrimary
                                                : LinearGradient(colors: [Color.clear], startPoint: .top, endPoint: .bottom),
                                            lineWidth: 1
                                        )
                                )
                                .shadow(
                                    color: isSelected ? Color.zenGlow.opacity(0.28) : Color.clear,
                                    radius: 8,
                                    x: 0,
                                    y: 2
                                )
                                .accessibilityAddTraits(isSelected ? [.isSelected] : [])
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(5)
                    .background(
                        RoundedRectangle(cornerRadius: 20, style: .continuous)
                            .fill(.ultraThinMaterial)
                            .overlay(
                                RoundedRectangle(cornerRadius: 20, style: .continuous)
                                    .fill(Color.zenCardBackground.opacity(0.82))
                            )
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 20, style: .continuous)
                            .strokeBorder(LinearGradient.zenGlassBorder(accent: .zenGlow), lineWidth: 1)
                    )
                    .padding(.horizontal, 16)
                    .padding(.bottom, 10)

                    // Tab Content
                    Group {
                        switch appState.selectedMenuTab {
                        case .textures:
                            TexturePickerView()
                        case .breathing:
                            GuidedBreathingView(showCloseButton: false)
                        case .store:
                            StoreViewContent()
                        case .settings:
                            SettingsView()
                        }
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
            }
            .toolbar(.hidden, for: .navigationBar)
        }
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
    }

    private func iconName(for tab: MenuTab) -> String {
        switch tab {
        case .textures: return "square.grid.2x2.fill"
        case .breathing: return "wind"
        case .store: return "sparkles"
        case .settings: return "slider.horizontal.3"
        }
    }
}
