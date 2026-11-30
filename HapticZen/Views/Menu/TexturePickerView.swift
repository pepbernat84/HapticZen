import SwiftUI

struct TexturePickerView: View {
    @EnvironmentObject private var appState: AppState
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    let columns = [
        GridItem(.flexible(), spacing: 14),
        GridItem(.flexible(), spacing: 14)
    ]

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 26) {
                ForEach(TexturePack.allPacks) { pack in
                    let isPackLocked = !pack.isFree && !appState.unlockedPackIDs.contains(pack.id)

                    VStack(alignment: .leading, spacing: 12) {
                        HStack(spacing: 10) {
                            Circle()
                                .fill(pack.accentPrimary)
                                .frame(width: 8, height: 8)
                                .shadow(color: pack.accentPrimary, radius: 6)

                            Text(pack.displayNameKey)
                                .font(.system(.headline, design: .rounded, weight: .bold))
                                .foregroundColor(.white)

                            Spacer()

                            if isPackLocked {
                                Image(systemName: "lock.fill")
                                    .font(.caption.weight(.semibold))
                                    .foregroundStyle(pack.accentGradient)
                                    .padding(7)
                                    .background(
                                        Circle()
                                            .fill(pack.accentPrimary.opacity(0.14))
                                            .overlay(
                                                Circle()
                                                    .strokeBorder(pack.accentPrimary.opacity(0.35), lineWidth: 1)
                                            )
                                    )
                            }
                        }

                        Text(pack.descriptionKey)
                            .font(.system(.footnote, design: .rounded, weight: .regular))
                            .foregroundColor(.zenTextSecondary)

                        LazyVGrid(columns: columns, spacing: 14) {
                            ForEach(pack.textures) { texture in
                                textureCard(for: texture)
                            }
                        }
                    }
                }
            }
            .padding(16)
            .padding(.bottom, 16)
        }
        .background(Color.clear)
    }

    @ViewBuilder
    private func textureCard(for texture: HapticTexture) -> some View {
        let isSelected = appState.preferences.selectedTextureID == texture.id
        let isUnlocked = appState.isUnlocked(texture: texture)

        Button {
            if isUnlocked {
                appState.selectTexture(texture)
                dismiss()
            } else {
                withAnimation(reduceMotion ? nil : .spring(response: 0.3, dampingFraction: 0.8)) {
                    appState.openStore()
                }
            }
        } label: {
            ZenGlassCard(
                accent: texture.accentPrimary,
                secondaryAccent: texture.accentSecondary,
                cornerRadius: 20,
                padding: 14,
                isHighlighted: isSelected
            ) {
                VStack(alignment: .leading, spacing: 10) {
                    HStack(alignment: .top) {
                        ZenIconOrb(
                            systemName: texture.iconName,
                            primaryColor: texture.accentPrimary,
                            secondaryColor: texture.accentSecondary,
                            size: 38,
                            iconFont: .system(size: 16, weight: .semibold),
                            isCircular: false
                        )

                        Spacer()

                        if isSelected {
                            Image(systemName: "checkmark.circle.fill")
                                .font(.title3)
                                .foregroundStyle(texture.accentGradient)
                                .shadow(color: texture.accentPrimary.opacity(0.6), radius: 6)
                        } else if !isUnlocked {
                            Image(systemName: "lock.fill")
                                .font(.caption.weight(.semibold))
                                .foregroundColor(.zenTextSecondary)
                                .padding(6)
                                .background(
                                    Circle()
                                        .fill(Color.white.opacity(0.08))
                                )
                        }
                    }

                    Text(texture.displayNameKey)
                        .font(.system(.callout, design: .rounded, weight: .bold))
                        .foregroundColor(.white)
                        .lineLimit(2)
                        .minimumScaleFactor(0.85)
                        .multilineTextAlignment(.leading)

                    Text(texture.descriptionKey)
                        .font(.system(.caption, design: .rounded, weight: .regular))
                        .foregroundColor(.zenTextSecondary)
                        .lineLimit(3)
                        .multilineTextAlignment(.leading)

                    Spacer(minLength: 0)
                }
                .frame(maxWidth: .infinity, minHeight: 132, alignment: .topLeading)
            }
        }
        .buttonStyle(.plain)
    }
}
