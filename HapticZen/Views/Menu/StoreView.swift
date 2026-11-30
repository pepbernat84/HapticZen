import StoreKit
import SwiftUI

struct StoreView: View {
    @EnvironmentObject private var appState: AppState
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ZStack {
                ZenAuroraBackdrop(
                    primaryColor: .zenAuroraViolet,
                    secondaryColor: .zenGlow,
                    tertiaryColor: .zenAuroraTeal,
                    intensity: 0.9,
                    showMicroGrid: true
                )

                StoreViewContent()
            }
            .navigationTitle("store.title")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("store.close") {
                        dismiss()
                    }
                    .font(.system(.callout, design: .rounded, weight: .semibold))
                    .foregroundColor(.zenGlow)
                }
            }
            .toolbarBackground(Color.zenDarkBackground.opacity(0.85), for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
        }
        .presentationDetents([.medium, .large])
    }
}

struct StoreViewContent: View {
    @EnvironmentObject private var appState: AppState
    @ObservedObject private var storeManager = StoreManager.shared
    @State private var purchasingProductID: String? = nil

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 24) {
                // Hero Orbital Emblem Header
                VStack(spacing: 10) {
                    ZenOrbitalEmblem(
                        iconName: "sparkles.rectangle.stack.fill",
                        primaryColor: .zenGlow,
                        secondaryColor: .zenAuroraViolet,
                        size: 86
                    )
                    .padding(.bottom, 2)

                    Text("store.banner.title")
                        .font(.system(.title2, design: .rounded, weight: .bold))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [.white, .zenGlow.opacity(0.9)],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .multilineTextAlignment(.center)

                    Text("store.banner.subtitle")
                        .font(.system(.subheadline, design: .rounded, weight: .regular))
                        .foregroundColor(.zenTextSecondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 24)
                }
                .padding(.top, 10)

                // Collector Packs List
                VStack(spacing: 16) {
                    ForEach(TexturePack.allPacks.filter { !$0.isFree }) { pack in
                        packCard(for: pack)
                    }
                }
                .padding(.horizontal, 16)

                // Restore Purchases Pill Button
                Button {
                    Task {
                        await storeManager.restorePurchases()
                        await storeManager.updateUnlockedPacks(in: appState)
                    }
                } label: {
                    HStack(spacing: 8) {
                        if storeManager.isRestoring {
                            ProgressView()
                                .tint(.zenGlow)
                        } else {
                            Image(systemName: "arrow.clockwise.circle")
                                .font(.subheadline)
                                .foregroundColor(.zenGlow)
                        }
                        Text("store.restore")
                            .font(.system(.subheadline, design: .rounded, weight: .semibold))
                            .foregroundColor(.white.opacity(0.85))
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 11)
                    .background(
                        Capsule()
                            .fill(.ultraThinMaterial)
                            .overlay(Capsule().fill(Color.zenCardBackground.opacity(0.75)))
                    )
                    .overlay(
                        Capsule()
                            .strokeBorder(LinearGradient.zenGlassBorder(accent: .zenGlow), lineWidth: 1)
                    )
                }
                .buttonStyle(.plain)
                .disabled(storeManager.isRestoring || purchasingProductID != nil)
                .padding(.top, 8)
                .padding(.bottom, 32)
            }
        }
        .background(Color.clear)
        .task {
            if storeManager.products.isEmpty {
                await storeManager.loadProducts()
            }
        }
        .alert(
            LocalizedStringKey(storeManager.activeAlert?.titleKey ?? "store.error.title"),
            isPresented: Binding(
                get: { storeManager.activeAlert != nil },
                set: { if !$0 { storeManager.activeAlert = nil } }
            ),
            presenting: storeManager.activeAlert
        ) { _ in
            Button("store.alert.ok", role: .cancel) {
                storeManager.activeAlert = nil
            }
        } message: { alert in
            Text(alert.localizedMessage)
        }
    }

    @ViewBuilder
    private func packCard(for pack: TexturePack) -> some View {
        let isUnlocked = appState.unlockedPackIDs.contains(pack.id)
        let product = storeManager.products.first(where: { $0.id == pack.productID })

        ZenGlassCard(
            accent: pack.accentPrimary,
            secondaryAccent: pack.accentSecondary,
            cornerRadius: 22,
            padding: 18,
            isHighlighted: isUnlocked
        ) {
            VStack(alignment: .leading, spacing: 14) {
                HStack(spacing: 12) {
                    Circle()
                        .fill(pack.accentPrimary)
                        .frame(width: 9, height: 9)
                        .shadow(color: pack.accentPrimary, radius: 6)

                    VStack(alignment: .leading, spacing: 4) {
                        Text(pack.displayNameKey)
                            .font(.system(.headline, design: .rounded, weight: .bold))
                            .foregroundColor(.white)

                        Text(pack.descriptionKey)
                            .font(.system(.footnote, design: .rounded, weight: .regular))
                            .foregroundColor(.zenTextSecondary)
                    }

                    Spacer()
                }

                // Textures preview glass chips
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(pack.textures) { texture in
                            HStack(spacing: 6) {
                                Image(systemName: texture.iconName)
                                    .font(.caption.weight(.semibold))
                                    .foregroundStyle(texture.accentGradient)
                                Text(texture.displayNameKey)
                                    .font(.system(.caption, design: .rounded, weight: .semibold))
                                    .foregroundColor(.white.opacity(0.95))
                            }
                            .padding(.vertical, 7)
                            .padding(.horizontal, 12)
                            .background(
                                Capsule()
                                    .fill(texture.accentPrimary.opacity(0.12))
                            )
                            .overlay(
                                Capsule()
                                    .strokeBorder(texture.accentPrimary.opacity(0.32), lineWidth: 1)
                            )
                        }
                    }
                }

                Divider()
                    .background(Color.white.opacity(0.10))

                HStack {
                    if isUnlocked {
                        HStack(spacing: 6) {
                            Image(systemName: "checkmark.seal.fill")
                                .foregroundStyle(pack.accentGradient)
                            Text("store.unlocked")
                                .font(.system(.subheadline, design: .rounded, weight: .bold))
                                .foregroundStyle(pack.accentGradient)
                        }
                    } else {
                        if let product = product {
                            Text(product.displayPrice)
                                .font(.system(.title3, design: .rounded, weight: .bold))
                                .foregroundColor(.white)
                        } else if storeManager.isLoadingProducts {
                            ProgressView()
                                .tint(pack.accentPrimary)
                        } else {
                            Text("—")
                                .font(.system(.headline, design: .rounded, weight: .bold))
                                .foregroundColor(.zenTextSecondary)
                        }

                        Spacer()

                        Button {
                            Task {
                                if let productID = pack.productID {
                                    purchasingProductID = productID
                                    await storeManager.purchase(productID: productID, appState: appState)
                                    purchasingProductID = nil
                                }
                            }
                        } label: {
                            ZenGradientPillLabel(
                                titleKey: "store.buy",
                                primaryColor: pack.accentPrimary,
                                secondaryColor: pack.accentSecondary,
                                fullWidth: false,
                                verticalPadding: 10,
                                horizontalPadding: 24,
                                showSpinner: purchasingProductID == pack.productID
                            )
                        }
                        .buttonStyle(.plain)
                        .disabled(purchasingProductID != nil || storeManager.isRestoring)
                    }
                }
            }
        }
    }
}
