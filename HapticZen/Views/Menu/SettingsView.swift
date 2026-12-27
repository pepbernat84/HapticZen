import SwiftUI

struct SettingsView: View {
    @EnvironmentObject private var appState: AppState
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @State private var isHealthDeniedAlertPresented = false

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 18) {
                // Module 1: Sensory Feedback
                moduleSection(
                    icon: "waveform.path.ecg",
                    accent: .zenGlow,
                    title: "settings.header.feedback"
                ) {
                    VStack(spacing: 16) {
                        glassToggle(
                            icon: "hand.tap.fill",
                            accent: .zenGlow,
                            title: "settings.haptics.enable",
                            isOn: $appState.preferences.isHapticsEnabled
                        )

                        if appState.preferences.isHapticsEnabled {
                            Divider().background(Color.white.opacity(0.08))

                            sliderRow(
                                icon: "waveform",
                                accent: .zenGlow,
                                title: "settings.haptics.intensity",
                                value: $appState.preferences.hapticIntensityMultiplier,
                                range: 0.2...1.5,
                                step: 0.1
                            )

                            Divider().background(Color.white.opacity(0.08))

                            sliderRow(
                                icon: "bolt.fill",
                                accent: .zenAuroraViolet,
                                title: "settings.haptics.sharpness",
                                value: $appState.preferences.hapticSharpnessMultiplier,
                                range: 0.2...2.0,
                                step: 0.1
                            )
                        }

                        Divider().background(Color.white.opacity(0.08))

                        glassToggle(
                            icon: "speaker.wave.2.fill",
                            accent: .zenAuroraTeal,
                            title: "settings.audio.enable",
                            isOn: $appState.preferences.isAudioEnabled
                        )

                        if appState.preferences.isAudioEnabled {
                            Divider().background(Color.white.opacity(0.08))

                            sliderRow(
                                icon: "slider.horizontal.3",
                                accent: .zenGlow,
                                title: "settings.audio.volume",
                                value: $appState.preferences.audioVolume,
                                range: 0.0...1.0,
                                step: 0.05
                            )

                            Divider().background(Color.white.opacity(0.08))

                            sliderRow(
                                icon: "tuningfork",
                                accent: .zenAuroraViolet,
                                title: "settings.audio.pitch",
                                value: $appState.preferences.audioPitchSensitivity,
                                range: 0.5...2.0,
                                step: 0.1
                            )

                            Divider().background(Color.white.opacity(0.08))

                            glassPicker(
                                icon: "cloud.rain.fill",
                                accent: .zenAuroraTeal,
                                title: "settings.audio.soundscape",
                                selection: $appState.preferences.selectedSoundscapeID,
                                selectionTitle: appState.preferences.selectedSoundscape.titleKey
                            ) {
                                ForEach(Soundscape.allCases) { soundscape in
                                    Text(soundscape.titleKey).tag(soundscape.id)
                                }
                            }

                            if appState.preferences.selectedSoundscapeID != Soundscape.none.id {
                                Divider().background(Color.white.opacity(0.08))

                                sliderRow(
                                    icon: "speaker.wave.1.fill",
                                    accent: .zenAuroraTeal,
                                    title: "settings.soundscape.volume",
                                    value: $appState.preferences.soundscapeVolume,
                                    range: 0.0...1.0,
                                    step: 0.05
                                )

                                Divider().background(Color.white.opacity(0.08))

                                glassPicker(
                                    icon: "square.2.layers.3d.fill",
                                    accent: .zenGlow,
                                    title: "settings.soundscape.second",
                                    selection: $appState.preferences.secondSoundscapeID,
                                    selectionTitle: appState.preferences.secondSoundscape.titleKey
                                ) {
                                    ForEach(Soundscape.allCases.filter { $0 == .none || $0.id != appState.preferences.selectedSoundscapeID }) { soundscape in
                                        Text(soundscape.titleKey).tag(soundscape.id)
                                    }
                                }

                                if appState.preferences.secondSoundscape != .none {
                                    sliderRow(
                                        icon: "speaker.wave.1.fill",
                                        accent: .zenGlow,
                                        title: "settings.soundscape.second.volume",
                                        value: $appState.preferences.secondSoundscapeVolume,
                                        range: 0.0...1.0,
                                        step: 0.05
                                    )
                                }

                                Divider().background(Color.white.opacity(0.08))

                                glassPicker(
                                    icon: "moon.zzz.fill",
                                    accent: .zenAuroraViolet,
                                    title: "settings.soundscape.sleepTimer",
                                    selection: $appState.preferences.sleepTimerMinutes,
                                    selectionTitle: appState.preferences.sleepTimerMinutes == 0
                                        ? "settings.soundscape.sleepTimer.off"
                                        : "settings.wellness.dailyGoal.minutes \(appState.preferences.sleepTimerMinutes)"
                                ) {
                                    Text("settings.soundscape.sleepTimer.off").tag(0)
                                    ForEach(UserPreferences.sleepTimerOptions.filter { $0 > 0 }, id: \.self) { minutes in
                                        Text("settings.wellness.dailyGoal.minutes \(minutes)").tag(minutes)
                                    }
                                }
                            }
                        }
                    }
                }

                // Module 2: Wellness & Streak
                moduleSection(
                    icon: "heart.circle.fill",
                    accent: .zenAuroraTeal,
                    title: "settings.header.wellness"
                ) {
                    VStack(spacing: 16) {
                        glassPicker(
                            icon: "wind",
                            accent: .zenGlow,
                            title: "settings.wellness.breathingPattern",
                            selection: $appState.preferences.selectedBreathingPatternString,
                            selectionTitle: appState.preferences.selectedBreathingPattern.shortName(custom: appState.preferences.customBreathingRhythm)
                        ) {
                            ForEach(BreathingPattern.allCases) { pattern in
                                Text(pattern.displayNameKey).tag(pattern.rawValue)
                            }
                        }

                        if appState.preferences.selectedBreathingPattern == .custom {
                            CustomRhythmEditor(rhythm: $appState.preferences.customBreathingRhythm)
                        }

                        Divider().background(Color.white.opacity(0.08))

                        glassPicker(
                            icon: "target",
                            accent: .zenAuroraTeal,
                            title: "settings.wellness.dailyGoal",
                            selection: $appState.preferences.dailyGoalMinutes,
                            selectionTitle: "settings.wellness.dailyGoal.minutes \(appState.preferences.dailyGoalMinutes)"
                        ) {
                            ForEach(UserPreferences.dailyGoalOptions, id: \.self) { minutes in
                                Text("settings.wellness.dailyGoal.minutes \(minutes)").tag(minutes)
                            }
                        }

                        Divider().background(Color.white.opacity(0.08))

                        // Highlighted Daily Streak Readout
                        HStack {
                            HStack(spacing: 10) {
                                ZenIconOrb(
                                    systemName: "flame.fill",
                                    primaryColor: .zenGoldAccent,
                                    secondaryColor: Color(red: 1.0, green: 0.48, blue: 0.30),
                                    size: 32,
                                    iconFont: .system(size: 14, weight: .semibold),
                                    isCircular: true
                                )
                                Text("settings.wellness.streak")
                                    .font(.system(.subheadline, design: .rounded, weight: .medium))
                                    .foregroundColor(.white)
                            }

                            Spacer()

                            Text("settings.wellness.streak.days \(SharedDataManager.getCurrentStreakDays())")
                                .font(.system(.footnote, design: .monospaced, weight: .bold))
                                .foregroundColor(.zenGoldAccent)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(
                                    Capsule()
                                        .fill(Color.zenGoldAccent.opacity(0.14))
                                )
                                .overlay(
                                    Capsule()
                                        .strokeBorder(Color.zenGoldAccent.opacity(0.35), lineWidth: 1)
                                )
                        }

                        Divider().background(Color.white.opacity(0.08))

                        NavigationLink {
                            StatsView()
                        } label: {
                            HStack(spacing: 10) {
                                ZenIconOrb(
                                    systemName: "chart.bar.fill",
                                    primaryColor: .zenGlow,
                                    secondaryColor: .zenAuroraTeal,
                                    size: 32,
                                    iconFont: .system(size: 14, weight: .semibold),
                                    isCircular: true
                                )
                                Text("stats.title")
                                    .font(.system(.subheadline, design: .rounded, weight: .medium))
                                    .foregroundColor(.white)
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .font(.caption.weight(.bold))
                                    .foregroundColor(.zenTextSecondary)
                            }
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)

                        Divider().background(Color.white.opacity(0.08))

                        ReminderSettingsView()

                        Divider().background(Color.white.opacity(0.08))

                        Toggle(isOn: $appState.preferences.isHealthKitTrackingEnabled) {
                            HStack(spacing: 10) {
                                ZenIconOrb(
                                    systemName: "heart.text.square.fill",
                                    primaryColor: .zenAuroraTeal,
                                    secondaryColor: .zenGlow,
                                    size: 32,
                                    iconFont: .system(size: 14, weight: .semibold),
                                    isCircular: true
                                )
                                VStack(alignment: .leading, spacing: 2) {
                                    Text("settings.wellness.healthkit")
                                        .font(.system(.subheadline, design: .rounded, weight: .medium))
                                        .foregroundColor(.white)
                                    Text("settings.wellness.healthkit.desc")
                                        .font(.system(.caption, design: .rounded, weight: .regular))
                                        .foregroundColor(.zenTextSecondary)
                                }
                            }
                        }
                        .tint(.zenGlow)
                    }
                }

                // Module 3: Visuals
                moduleSection(
                    icon: "eye.circle.fill",
                    accent: .zenAuroraViolet,
                    title: "settings.header.visuals"
                ) {
                    glassPicker(
                        icon: "eye.fill",
                        accent: .zenAuroraViolet,
                        title: "settings.visual.style",
                        selection: $appState.preferences.preferredVisualStyleString,
                        selectionTitle: VisualStyle(rawValue: appState.preferences.preferredVisualStyleString).map(styleTitle) ?? "settings.visual.default"
                    ) {
                        Text("settings.visual.default").tag("")
                        ForEach(VisualStyle.allCases, id: \.self) { style in
                            Text(styleTitle(style)).tag(style.rawValue)
                        }
                    }
                }

                // Module 4: Help
                moduleSection(
                    icon: "questionmark.circle.fill",
                    accent: .zenGlow,
                    title: "settings.header.help"
                ) {
                    Button {
                        appState.preferences.hasSeenOnboarding = false
                    } label: {
                        HStack(spacing: 10) {
                            ZenIconOrb(
                                systemName: "questionmark.circle.fill",
                                primaryColor: .zenGlow,
                                secondaryColor: .zenAuroraViolet,
                                size: 32,
                                iconFont: .system(size: 14, weight: .semibold),
                                isCircular: true
                            )
                            Text("settings.tutorial.show")
                                .font(.system(.subheadline, design: .rounded, weight: .medium))
                                .foregroundColor(.white)
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.caption.weight(.bold))
                                .foregroundColor(.zenTextSecondary)
                        }
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(16)
            .padding(.bottom, 20)
        }
        .background(Color.clear)
        .onChange(of: appState.preferences.isAudioEnabled) { _ in
            updateAudioEngineSoundscape()
        }
        .onChange(of: appState.preferences.selectedSoundscapeID) { id in
            // The same sound can't be mixed with itself
            if appState.preferences.secondSoundscapeID == id {
                appState.preferences.secondSoundscapeID = Soundscape.none.id
            }
            updateAudioEngineSoundscape()
        }
        .onChange(of: appState.preferences.audioVolume) { _ in
            updateAudioEngineSoundscape()
        }
        .onChange(of: appState.preferences.soundscapeVolume) { _ in
            updateAudioEngineSoundscape()
        }
        .onChange(of: appState.preferences.secondSoundscapeID) { _ in
            updateAudioEngineSoundscape()
        }
        .onChange(of: appState.preferences.secondSoundscapeVolume) { _ in
            updateAudioEngineSoundscape()
        }
        .onChange(of: appState.preferences.sleepTimerMinutes) { minutes in
            AudioEngine.shared.setSleepTimer(minutes: minutes, preferences: appState.preferences)
        }
        .onChange(of: appState.preferences.dailyGoalMinutes) { newGoal in
            SharedDataManager.dailyGoalMinutes = newGoal
        }
        .onChange(of: appState.preferences.selectedBreathingPatternString) { _ in
            SharedDataManager.sync(from: appState.preferences)
        }
        .onChange(of: appState.preferences.customBreathingRhythm) { _ in
            SharedDataManager.sync(from: appState.preferences)
        }
        .onChange(of: appState.preferences.isHealthKitTrackingEnabled) { enabled in
            if enabled && !HealthKitManager.shared.isAuthorized {
                HealthKitManager.shared.requestAuthorization { success in
                    if !success {
                        appState.preferences.isHealthKitTrackingEnabled = false
                        isHealthDeniedAlertPresented = true
                    }
                }
            }
        }
        .alert("settings.wellness.healthkit.denied.title", isPresented: $isHealthDeniedAlertPresented) {
            Button("store.alert.ok", role: .cancel) {}
        } message: {
            Text("settings.wellness.healthkit.denied.message")
        }
    }

    @ViewBuilder
    private func moduleSection<Content: View>(
        icon: String,
        accent: Color,
        title: LocalizedStringKey,
        @ViewBuilder content: @escaping () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 7) {
                Image(systemName: icon)
                    .font(.caption.weight(.bold))
                    .foregroundColor(accent)
                Text(title)
                    .font(.system(.caption, design: .rounded, weight: .bold))
                    .foregroundColor(.zenTextSecondary)
                    .textCase(.uppercase)
                    .tracking(0.8)
            }
            .padding(.horizontal, 4)

            ZenGlassCard(
                accent: accent,
                secondaryAccent: .zenAuroraViolet,
                cornerRadius: 22,
                padding: 16
            ) {
                content()
            }
        }
    }

    @ViewBuilder
    private func glassToggle(
        icon: String,
        accent: Color,
        title: LocalizedStringKey,
        isOn: Binding<Bool>
    ) -> some View {
        Toggle(isOn: isOn) {
            HStack(spacing: 10) {
                ZenIconOrb(
                    systemName: icon,
                    primaryColor: accent,
                    secondaryColor: .zenAuroraViolet,
                    size: 32,
                    iconFont: .system(size: 14, weight: .semibold),
                    isCircular: true
                )
                Text(title)
                    .font(.system(.subheadline, design: .rounded, weight: .medium))
                    .foregroundColor(.white)
            }
        }
        .tint(.zenGlow)
    }

    @ViewBuilder
    private func sliderRow(
        icon: String,
        accent: Color,
        title: LocalizedStringKey,
        value: Binding<Double>,
        range: ClosedRange<Double>,
        step: Double
    ) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: icon)
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(accent)
                    .frame(width: 22)

                Text(title)
                    .font(.system(.subheadline, design: .rounded, weight: .medium))
                    .foregroundColor(.white)

                Spacer()

                Text(String(format: "%.0f%%", value.wrappedValue * 100))
                    .font(.system(.caption, design: .monospaced, weight: .bold))
                    .foregroundColor(accent)
                    .padding(.horizontal, 9)
                    .padding(.vertical, 4)
                    .background(
                        Capsule()
                            .fill(accent.opacity(0.14))
                    )
                    .overlay(
                        Capsule()
                            .strokeBorder(accent.opacity(0.32), lineWidth: 1)
                    )
            }

            Slider(value: value, in: range, step: step)
                .tint(accent)
        }
    }

    @ViewBuilder
    private func glassPicker<SelectionValue: Hashable, Options: View>(
        icon: String,
        accent: Color,
        title: LocalizedStringKey,
        selection: Binding<SelectionValue>,
        selectionTitle: LocalizedStringKey,
        @ViewBuilder options: () -> Options
    ) -> some View {
        let layout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 10))
            : AnyLayout(HStackLayout(spacing: 10))

        layout {
            HStack(spacing: 10) {
                ZenIconOrb(
                    systemName: icon,
                    primaryColor: accent,
                    secondaryColor: .zenAuroraViolet,
                    size: 32,
                    iconFont: .system(size: 14, weight: .semibold),
                    isCircular: true
                )
                Text(title)
                    .font(.system(.subheadline, design: .rounded, weight: .medium))
                    .foregroundColor(.white)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityHidden(true)

            // A menu-style Picker wraps its own label, even mid-word, so the label is drawn here on one line
            Menu {
                Picker(selection: selection) {
                    options()
                } label: {
                    Text(title)
                }
                .pickerStyle(.inline)
            } label: {
                HStack(spacing: 6) {
                    Text(selectionTitle)
                        .font(.system(.footnote, design: .rounded, weight: .semibold))
                        .lineLimit(1)
                        .minimumScaleFactor(0.75)
                    Image(systemName: "chevron.up.chevron.down")
                        .font(.system(.caption2, weight: .bold))
                }
                .foregroundColor(accent)
                .padding(.horizontal, 13)
                .padding(.vertical, 9)
                .background(
                    Capsule()
                        .fill(accent.opacity(0.12))
                )
                .overlay(
                    Capsule()
                        .strokeBorder(accent.opacity(0.30), lineWidth: 1)
                )
                .contentShape(Capsule())
            }
            .layoutPriority(1)
            .accessibilityLabel(Text(title))
            .accessibilityValue(Text(selectionTitle))
        }
    }

    private func updateAudioEngineSoundscape() {
        AudioEngine.shared.updateSoundscapes(preferences: appState.preferences)
    }

    private func styleTitle(_ style: VisualStyle) -> LocalizedStringKey {
        switch style {
        case .shadow: return "style.shadow"
        case .ripple: return "style.ripple"
        case .particles: return "style.particles"
        }
    }
}
