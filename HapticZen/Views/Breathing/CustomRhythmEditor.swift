import SwiftUI

/// Steppers to choose the seconds of each phase of the user's own breathing rhythm.
struct CustomRhythmEditor: View {
    @Binding var rhythm: BreathingRhythm

    var body: some View {
        VStack(spacing: 12) {
            ForEach(BreathingPhase.allCases, id: \.self) { phase in
                Stepper(value: $rhythm[phase], in: BreathingRhythm.range(for: phase)) {
                    HStack {
                        Text(title(for: phase))
                            .foregroundColor(.white)
                        Spacer()
                        Text("breathing.custom.seconds \(rhythm[phase])")
                            .monospacedDigit()
                            .foregroundColor(.zenGlow)
                    }
                    .font(.system(.subheadline, design: .rounded, weight: .medium))
                }
                .accessibilityValue(Text("breathing.custom.seconds \(rhythm[phase])"))
            }

            Text("breathing.custom.cycle \(Int(rhythm.totalCycleDuration))")
                .font(.system(.footnote, design: .rounded, weight: .semibold))
                .foregroundColor(.white.opacity(0.88))
                .frame(maxWidth: .infinity, alignment: .leading)

            Text("breathing.custom.safety")
                .font(.system(.caption, design: .rounded))
                .foregroundColor(.zenTextSecondary)
                .frame(maxWidth: .infinity, alignment: .leading)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func title(for phase: BreathingPhase) -> LocalizedStringKey {
        switch phase {
        case .inhale: return "breathing.custom.inhale"
        case .holdIn: return "breathing.custom.hold"
        case .exhale: return "breathing.custom.exhale"
        case .holdOut: return "breathing.custom.rest"
        }
    }
}

/// The rhythm editor as its own sheet, opened from guided breathing.
struct CustomRhythmSheet: View {
    @Binding var rhythm: BreathingRhythm
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                CustomRhythmEditor(rhythm: $rhythm)
                    .padding(20)
            }
            .background(Color.zenBackground.ignoresSafeArea())
            .navigationTitle("breathing.custom.title")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("breathing.summary.done") { dismiss() }
                }
            }
        }
        .tint(.zenGlow)
        .preferredColorScheme(.dark)
        .presentationDetents([.medium, .large])
    }
}
