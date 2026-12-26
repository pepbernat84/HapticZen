import StoreKit
import SwiftUI

/// Shown when a timed breathing session ends.
struct BreathingSummaryView: View {
    @EnvironmentObject private var appState: AppState
    @Environment(\.requestReview) private var requestReview
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    let sessionSeconds: TimeInterval
    /// Menu at half screen: drops the emblem and puts the buttons side by side so everything fits.
    let isCompact: Bool
    let onRepeat: () -> Void
    let onDone: () -> Void

    private var buttonLayout: AnyLayout {
        isCompact && !dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(HStackLayout(spacing: 12))
            : AnyLayout(VStackLayout(spacing: 12))
    }

    var body: some View {
        let todayMinutes = MindfulSummary.displayMinutes(appState.preferences.dailyMindfulSeconds)
        let goal = appState.preferences.dailyGoalMinutes
        let isGoalMet = appState.preferences.dailyMindfulSeconds >= Double(goal * 60)

        ScrollView(showsIndicators: false) {
            VStack(spacing: 18) {
                if !isCompact {
                    ZenOrbitalEmblem(iconName: "checkmark", secondaryColor: .zenAuroraTeal, size: 84)
                }

                VStack(spacing: 6) {
                    Text("breathing.summary.title")
                        .font(.system(.title2, design: .rounded, weight: .bold))
                        .foregroundColor(.white)
                        .accessibilityAddTraits(.isHeader)
                    Text("breathing.summary.duration \(MindfulSummary.displayMinutes(sessionSeconds))")
                        .font(.system(.body, design: .rounded))
                        .foregroundColor(.zenTextSecondary)
                }

                ZenGlassCard(accent: isGoalMet ? .zenAuroraTeal : .zenGlow, padding: 16) {
                    VStack(spacing: 12) {
                        row(
                            icon: "target",
                            accent: .zenAuroraTeal,
                            title: isGoalMet ? "breathing.summary.goalMet" : "breathing.summary.today",
                            value: "breathing.summary.today.value \(todayMinutes) \(goal)"
                        )
                        Divider().background(Color.white.opacity(0.08))
                        row(
                            icon: "flame.fill",
                            accent: .zenGoldAccent,
                            title: "settings.wellness.streak",
                            value: "settings.wellness.streak.days \(SharedDataManager.getCurrentStreakDays())"
                        )
                    }
                }

                buttonLayout {
                    Button(action: onDone) {
                        ZenGradientPillLabel(titleKey: "breathing.summary.done")
                    }
                    Button(action: onRepeat) {
                        Text("breathing.summary.repeat")
                            .font(.system(.headline, design: .rounded, weight: .semibold))
                            .foregroundColor(.zenGlow)
                            .frame(maxWidth: .infinity, minHeight: 44)
                    }
                }
                .buttonStyle(.plain)
            }
            .multilineTextAlignment(.center)
            .padding(.horizontal, 24)
            .padding(.vertical, isCompact ? 10 : 20)
        }
        .task {
            let prompt = ReviewPrompt()
            guard prompt.shouldAsk else { return }
            // Let the user read the summary first; leaving it cancels the request
            try? await Task.sleep(for: .seconds(2))
            guard !Task.isCancelled else { return }
            prompt.markAsked()
            requestReview()
        }
    }

    private func row(icon: String, accent: Color, title: LocalizedStringKey, value: LocalizedStringKey) -> some View {
        HStack(spacing: 10) {
            Image(systemName: icon)
                .foregroundColor(accent)
                .accessibilityHidden(true)
            Text(title)
                .font(.system(.subheadline, design: .rounded, weight: .medium))
                .foregroundColor(.white)
                .multilineTextAlignment(.leading)
            Spacer()
            Text(value)
                .font(.system(.subheadline, design: .rounded, weight: .bold))
                .foregroundColor(accent)
        }
        .accessibilityElement(children: .combine)
    }
}
