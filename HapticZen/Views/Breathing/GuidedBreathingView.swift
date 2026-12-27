import SwiftUI
import UIKit

struct GuidedBreathingView: View {
    @EnvironmentObject private var appState: AppState
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// Full size of the orb and its rings; they shrink together when there is less room.
    private static let orbSize: CGFloat = 320
    /// Below this height (menu at half screen) the footer is hidden to leave room for the orb.
    private static let compactHeight: CGFloat = 420

    var showCloseButton: Bool = true

    @State private var currentPhase: BreathingPhase = .inhale
    @State private var circleScale: CGFloat = 0.4
    @State private var isTouchingCanvas: Bool = false
    @State private var sessionClock = MindfulSessionClock()
    @State private var phaseStartTime: Date = Date()
    @State private var displayedMindfulSeconds: Int = 0
    @State private var isSessionFinished: Bool = false
    /// Identifies the running session; a new value restarts the phase loop.
    @State private var sessionID = UUID()
    /// Length of the timed session that has just ended, while its summary is on screen.
    @State private var completedSeconds: TimeInterval?
    @State private var isEditingRhythm = false

    // @State keeps one player across re-renders: the gesture and the phase loop must drive the same instance
    @State private var hapticPlayer = BreathingHapticPlayer()

    private var activePattern: BreathingPattern {
        appState.preferences.selectedBreathingPattern
    }

    private var activeRhythm: BreathingRhythm {
        appState.preferences.activeBreathingRhythm
    }

    private var sessionLength: BreathingSessionLength {
        BreathingSessionLength(minutes: appState.preferences.breathingSessionMinutes)
    }

    /// Time left in a timed session, or time breathed so far in one without limit.
    private var displayedTime: String {
        let elapsed = TimeInterval(displayedMindfulSeconds)
        return formatMindfulTime(sessionLength.isTimed ? sessionLength.remaining(elapsed: elapsed) : elapsed)
    }

    private var phasePrimaryColor: Color {
        switch currentPhase {
        case .inhale:
            return .zenGlow
        case .holdIn:
            return .zenAuroraViolet
        case .exhale:
            return Color(red: 0.22, green: 0.50, blue: 1.00)
        case .holdOut:
            return Color(red: 0.14, green: 0.78, blue: 0.76)
        }
    }

    private var phaseSecondaryColor: Color {
        switch currentPhase {
        case .inhale:
            return .zenAuroraTeal
        case .holdIn:
            return .zenGlow
        case .exhale:
            return Color(red: 0.36, green: 0.26, blue: 0.95)
        case .holdOut:
            return Color(red: 0.20, green: 0.42, blue: 0.85)
        }
    }

    private var phaseGradient: LinearGradient {
        LinearGradient(
            colors: [phasePrimaryColor, phaseSecondaryColor],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    private var reduceMotionOpacity: Double {
        guard reduceMotion else { return 1.0 }
        return (currentPhase == .inhale || currentPhase == .holdIn) ? 0.95 : 0.45
    }

    /// Soft phase-adaptive glow, centered on the orb.
    private var phaseNebula: some View {
        Circle()
            .fill(
                RadialGradient(
                    gradient: Gradient(colors: [
                        phasePrimaryColor.opacity(0.36 * Double(circleScale)),
                        phaseSecondaryColor.opacity(0.14 * Double(circleScale)),
                        Color.clear
                    ]),
                    center: .center,
                    startRadius: 16,
                    endRadius: 270
                )
            )
            .frame(width: 400, height: 400)
            .scaleEffect(circleScale * 1.45)
    }

    var body: some View {
        // Reading the height also keeps this view inside its space, so it can't push the menu tabs off screen
        GeometryReader { proxy in
            if let completedSeconds {
                BreathingSummaryView(
                    sessionSeconds: completedSeconds,
                    isCompact: proxy.size.height < Self.compactHeight,
                    onRepeat: startSession,
                    onDone: { dismiss() }
                )
                .transition(.opacity)
            } else {
                content(isCompact: proxy.size.height < Self.compactHeight)
            }
        }
        .task(id: sessionID) {
            while !Task.isCancelled && !isSessionFinished {
                try? await Task.sleep(for: .milliseconds(100), tolerance: .milliseconds(20))
                guard !Task.isCancelled && !isSessionFinished else { break }
                updateTimerAndPhase()
            }
        }
        .onAppear {
            startSession()
            if appState.preferences.isHealthKitTrackingEnabled && !HealthKitManager.shared.isAuthorized {
                HealthKitManager.shared.requestAuthorization { success in
                    if !success {
                        appState.preferences.isHealthKitTrackingEnabled = false
                    }
                }
            }
        }
        .onChange(of: reduceMotion) { isReduced in
            if isReduced {
                circleScale = 0.75
            }
        }
        .onChange(of: appState.breathingRequestID) { _ in
            isEditingRhythm = false
            restartSession()
        }
        .sheet(isPresented: $isEditingRhythm, onDismiss: finishEditingRhythm) {
            CustomRhythmSheet(rhythm: $appState.preferences.customBreathingRhythm)
        }
        .onDisappear {
            stopSession()
        }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.willResignActiveNotification)) { _ in
            pauseSession()
        }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.didBecomeActiveNotification)) { _ in
            resumeSession()
        }
    }

    private func content(isCompact: Bool) -> some View {
        ZStack {
            if showCloseButton {
                ZenAuroraBackdrop(
                    primaryColor: phasePrimaryColor,
                    secondaryColor: phaseSecondaryColor,
                    tertiaryColor: .zenAuroraTeal,
                    intensity: 0.95,
                    showMicroGrid: true
                )
            } else {
                Color.clear
            }

            VStack(spacing: 16) {
                // Top header with optional close button, pattern switcher & timer summary
                HStack(spacing: 10) {
                    if showCloseButton {
                        Button {
                            finishSessionAndDismiss()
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
                                        .strokeBorder(LinearGradient.zenGlassBorder(accent: phasePrimaryColor), lineWidth: 1)
                                )
                        }
                        .accessibilityLabel(Text("accessibility.menu.close"))

                        Spacer()
                    }

                    // Quick Pattern Switcher
                    Menu {
                        ForEach(BreathingPattern.allCases) { pattern in
                            Button {
                                selectPattern(pattern)
                            } label: {
                                HStack {
                                    Text(pattern.displayNameKey)
                                    if activePattern == pattern {
                                        Image(systemName: "checkmark")
                                    }
                                }
                            }
                        }
                        Divider()
                        Button(action: editRhythm) {
                            Label("breathing.custom.edit", systemImage: "slider.horizontal.3")
                        }
                    } label: {
                        HStack(spacing: 7) {
                            Image(systemName: activePattern.iconName)
                                .font(.system(.footnote, weight: .semibold))
                                .foregroundStyle(phaseGradient)
                            Text(activePattern.shortName(custom: appState.preferences.customBreathingRhythm))
                                .font(.system(.footnote, design: .rounded, weight: .semibold))
                                .foregroundColor(.white)
                                .lineLimit(1)
                                .minimumScaleFactor(0.8)
                            Image(systemName: "chevron.up.chevron.down")
                                .font(.system(.caption2, weight: .bold))
                                .foregroundColor(.zenTextSecondary)
                        }
                        .padding(.horizontal, 13)
                        .padding(.vertical, 8)
                        .background(
                            Capsule()
                                .fill(.ultraThinMaterial)
                                .overlay(Capsule().fill(Color.zenCardBackground.opacity(0.85)))
                        )
                        .overlay(
                            Capsule()
                                .strokeBorder(LinearGradient.zenGlassBorder(accent: phasePrimaryColor), lineWidth: 1)
                        )
                    }

                    Spacer()

                    // Session length, with the time left or breathed so far
                    Menu {
                        ForEach(BreathingSessionLength.options, id: \.self) { minutes in
                            Button {
                                selectLength(minutes)
                            } label: {
                                HStack {
                                    if minutes == 0 {
                                        Text("breathing.length.free")
                                    } else {
                                        Text("stats.minutes \(minutes)")
                                    }
                                    if sessionLength.minutes == minutes {
                                        Image(systemName: "checkmark")
                                    }
                                }
                            }
                        }
                    } label: {
                        HStack(spacing: 6) {
                            Circle()
                                .fill(phasePrimaryColor)
                                .frame(width: 6, height: 6)
                                .shadow(color: phasePrimaryColor, radius: 5)
                            Image(systemName: sessionLength.isTimed ? "timer" : "infinity")
                                .foregroundStyle(phaseGradient)
                            Text(displayedTime)
                                .font(.system(.callout, design: .monospaced, weight: .bold))
                                .foregroundColor(.white)
                                .lineLimit(1)
                                .minimumScaleFactor(0.8)
                            Image(systemName: "chevron.up.chevron.down")
                                .font(.system(.caption2, weight: .bold))
                                .foregroundColor(.zenTextSecondary)
                        }
                        .padding(.horizontal, 13)
                        .padding(.vertical, 8)
                        .background(
                            Capsule()
                                .fill(.ultraThinMaterial)
                                .overlay(Capsule().fill(Color.zenCardBackground.opacity(0.85)))
                        )
                        .overlay(
                            Capsule()
                                .strokeBorder(LinearGradient.zenGlassBorder(accent: phasePrimaryColor), lineWidth: 1)
                        )
                    }
                    .accessibilityLabel(Text("breathing.length.title"))
                    .accessibilityValue(Text(displayedTime))
                }
                .padding(.horizontal, 20)
                .padding(.top, 14)

                Spacer()

                // Holographic Resonance Orb & touch target
                VStack(spacing: 4) {
                    GeometryReader { area in
                        ZStack {
                            ZStack {
                                // Outer precision orbital telemetry ring
                                Circle()
                                    .stroke(
                                        phaseGradient.opacity(isTouchingCanvas ? 0.55 : 0.25),
                                        style: StrokeStyle(lineWidth: 1.2, dash: [4, 7])
                                    )
                                    .frame(width: 286, height: 286)
                                    .scaleEffect(0.72 + circleScale * 0.36)

                                // Harmonic ripple rings
                                ForEach(0..<3, id: \.self) { i in
                                    Circle()
                                        .stroke(
                                            LinearGradient(
                                                colors: [
                                                    phasePrimaryColor.opacity(isTouchingCanvas ? 0.34 - Double(i) * 0.08 : 0.14 - Double(i) * 0.03),
                                                    phaseSecondaryColor.opacity(0.06)
                                                ],
                                                startPoint: .topLeading,
                                                endPoint: .bottomTrailing
                                            ),
                                            lineWidth: 1.5
                                        )
                                        .frame(width: 196 + CGFloat(i * 42), height: 196 + CGFloat(i * 42))
                                        .scaleEffect(circleScale * (1.0 + CGFloat(i) * 0.09))
                                }

                                // Translucent glass outer shell + plasma core
                                ZStack {
                                    Circle()
                                        .fill(
                                            RadialGradient(
                                                colors: [
                                                    phasePrimaryColor.opacity(0.92),
                                                    phaseSecondaryColor.opacity(0.60),
                                                    phasePrimaryColor.opacity(0.24)
                                                ],
                                                center: .center,
                                                startRadius: 8,
                                                endRadius: 112
                                            )
                                        )

                                    // Specular crescent reflection
                                    Circle()
                                        .fill(
                                            LinearGradient(
                                                colors: [
                                                    Color.white.opacity(0.32),
                                                    Color.clear
                                                ],
                                                startPoint: .topLeading,
                                                endPoint: .center
                                            )
                                        )

                                    Circle()
                                        .strokeBorder(
                                            LinearGradient(
                                                colors: [
                                                    Color.white.opacity(0.65),
                                                    phasePrimaryColor.opacity(0.6),
                                                    phaseSecondaryColor.opacity(0.25)
                                                ],
                                                startPoint: .topLeading,
                                                endPoint: .bottomTrailing
                                            ),
                                            lineWidth: 1.8
                                        )
                                }
                                .frame(width: 186, height: 186)
                                .scaleEffect(circleScale)
                                .opacity(reduceMotion ? reduceMotionOpacity : 1.0)
                                .animation(reduceMotion ? .easeInOut(duration: 0.35) : nil, value: currentPhase)
                                .shadow(color: phasePrimaryColor.opacity(isTouchingCanvas ? 0.80 : 0.50), radius: isTouchingCanvas ? 36 : 18)
                            }
                            .frame(width: Self.orbSize, height: Self.orbSize)
                            .background(phaseNebula)
                            .scaleEffect(min(1, min(area.size.width, area.size.height) / Self.orbSize))

                            Text(LocalizedStringKey(currentPhase.rawValue))
                                .font(.system(.title2, design: .rounded, weight: .bold))
                                .foregroundColor(.white)
                                .multilineTextAlignment(.center)
                                .minimumScaleFactor(0.75)
                                .shadow(color: Color.black.opacity(0.45), radius: 6, x: 0, y: 2)
                        }
                        .frame(width: area.size.width, height: area.size.height)
                    }
                    .frame(minHeight: 120, maxHeight: Self.orbSize)

                    // Below the orb: it shrinks to 40% while exhaling, so a full sentence never fits inside
                    Text(isTouchingCanvas ? "breathing.touching" : "breathing.instruction")
                        .font(.system(.subheadline, design: .rounded, weight: .medium))
                        .foregroundColor(.white.opacity(0.88))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 18)
                        .minimumScaleFactor(0.8)
                        .shadow(color: Color.black.opacity(0.35), radius: 4, x: 0, y: 1)
                }
                .layoutPriority(1) // Takes its room before the spacers do
                .zIndex(-1) // Keeps the nebula behind the header and footer
                .contentShape(Rectangle())
                .gesture(
                    DragGesture(minimumDistance: 0)
                        .onChanged { _ in
                            if !isTouchingCanvas && !isSessionFinished {
                                isTouchingCanvas = true
                                hapticPlayer.startBreathingSession(preferences: appState.preferences)
                            }
                        }
                        .onEnded { _ in
                            isTouchingCanvas = false
                            hapticPlayer.stopBreathingSession()
                        }
                )

                Spacer()

                // Bottom frosted telemetry & instruction pill
                if !isCompact {
                    VStack(spacing: 6) {
                        Text(activePattern.descriptionKey)
                            .font(.system(.footnote, design: .rounded, weight: .semibold))
                            .foregroundStyle(phaseGradient)
                            .multilineTextAlignment(.center)

                        Text("breathing.footer")
                            .font(.system(.caption, design: .rounded, weight: .regular))
                            .foregroundColor(.zenTextSecondary)
                            .multilineTextAlignment(.center)
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 14)
                    .background(
                        RoundedRectangle(cornerRadius: 20, style: .continuous)
                            .fill(.ultraThinMaterial)
                            .overlay(
                                RoundedRectangle(cornerRadius: 20, style: .continuous)
                                    .fill(Color.zenCardBackground.opacity(0.78))
                            )
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 20, style: .continuous)
                            .strokeBorder(LinearGradient.zenGlassBorder(accent: phasePrimaryColor), lineWidth: 1)
                    )
                    .padding(.horizontal, 24)
                    .padding(.bottom, 22)
                }
            }
        }
    }

    private func startSession() {
        completedSeconds = nil
        isSessionFinished = false
        sessionClock = MindfulSessionClock()
        sessionClock.resume()
        displayedMindfulSeconds = 0
        circleScale = reduceMotion ? 0.75 : 0.4
        sessionID = UUID()
        keepScreenAwake(sessionLength.isTimed)
        startPhase(activeRhythm.firstPhase)
    }

    /// Saves what has been breathed so far and starts again.
    private func restartSession() {
        stopSession()
        startSession()
    }

    /// Ends a timed session with a soft tap and shows its summary.
    private func completeSession() {
        let seconds = sessionClock.elapsed()
        stopSession()
        ReviewPrompt().recordCompletedSession()
        if appState.preferences.isHapticsEnabled {
            UINotificationFeedbackGenerator().notificationOccurred(.success)
        }
        withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.8)) {
            completedSeconds = seconds
        }
        UIAccessibility.post(notification: .screenChanged, argument: nil)
    }

    /// Without this the iPhone would lock halfway through a timed session, since nobody touches the screen.
    private func keepScreenAwake(_ isAwake: Bool) {
        UIApplication.shared.isIdleTimerDisabled = isAwake
    }

    private func startPhase(_ phase: BreathingPhase) {
        currentPhase = phase
        phaseStartTime = Date()
        announcePhase(phase)

        if reduceMotion {
            withAnimation(.easeInOut(duration: 0.35)) {
                circleScale = 0.75
            }
        } else {
            let phaseDuration = activeRhythm.duration(for: phase)
            let targetScale: CGFloat = (phase == .inhale || phase == .holdIn) ? 1.0 : 0.4
            withAnimation(.easeInOut(duration: max(0.05, phaseDuration))) {
                circleScale = targetScale
            }
        }
    }

    private func updateTimerAndPhase() {
        guard sessionClock.isRunning else { return }
        let now = Date()
        let elapsedWholeSeconds = Int(sessionClock.elapsed(at: now))
        if elapsedWholeSeconds != displayedMindfulSeconds {
            displayedMindfulSeconds = elapsedWholeSeconds
        }

        let duration = max(0.1, activeRhythm.duration(for: currentPhase))
        let phaseElapsed = now.timeIntervalSince(phaseStartTime)
        if phaseElapsed >= duration {
            let next = activeRhythm.nextPhase(after: currentPhase)
            if next == activeRhythm.firstPhase, sessionLength.isReached(elapsed: sessionClock.elapsed(at: now)) {
                completeSession()
                return
            }
            startPhase(next)
        }

        // Send continuous haptic parameter updates if finger is holding the screen
        if isTouchingCanvas {
            let activeDuration = max(0.1, activeRhythm.duration(for: currentPhase))
            let progress = min(1.0, max(0.0, now.timeIntervalSince(phaseStartTime) / activeDuration))
            switch currentPhase {
            case .inhale:
                hapticPlayer.updatePhase(progress: progress, isInhaling: true, preferences: appState.preferences)
            case .holdIn:
                hapticPlayer.updatePhase(progress: 1.0, isInhaling: true, preferences: appState.preferences)
            case .exhale:
                hapticPlayer.updatePhase(progress: progress, isInhaling: false, preferences: appState.preferences)
            case .holdOut:
                hapticPlayer.updatePhase(progress: 1.0, isInhaling: false, preferences: appState.preferences)
            }
        }
    }

    private func selectPattern(_ pattern: BreathingPattern) {
        appState.preferences.selectedBreathingPattern = pattern
        SharedDataManager.sync(from: appState.preferences)
        var transaction = Transaction()
        transaction.disablesAnimations = true
        withTransaction(transaction) {
            circleScale = reduceMotion ? 0.75 : 0.4
        }
        Task { @MainActor in
            guard !isSessionFinished else { return }
            startPhase(activeRhythm.firstPhase)
        }
    }

    /// Pauses the session while the user adjusts their own rhythm.
    private func editRhythm() {
        appState.preferences.selectedBreathingPattern = .custom
        pauseSession()
        isEditingRhythm = true
    }

    private func finishEditingRhythm() {
        SharedDataManager.sync(from: appState.preferences)
        resumeSession()
    }

    private func selectLength(_ minutes: Int) {
        guard minutes != appState.preferences.breathingSessionMinutes else { return }
        appState.preferences.breathingSessionMinutes = minutes
        restartSession()
    }

    private func announcePhase(_ phase: BreathingPhase) {
        let announcement = NSLocalizedString(phase.rawValue, bundle: .main, comment: "Breathing phase")
        UIAccessibility.post(notification: .announcement, argument: announcement)
    }

    private func stopSession() {
        guard !isSessionFinished else { return }
        pauseSession()
        isSessionFinished = true
    }

    /// Saves the time breathed so far, so time spent with the app inactive is never recorded.
    private func pauseSession() {
        isTouchingCanvas = false
        hapticPlayer.stopBreathingSession()
        keepScreenAwake(false)
        let segmentDuration = sessionClock.pause()
        if segmentDuration > 5 {
            HealthKitManager.shared.saveMindfulSession(duration: segmentDuration, preferences: appState.preferences)
        }
    }

    private func resumeSession() {
        guard !isSessionFinished, !isEditingRhythm, !sessionClock.isRunning else { return }
        sessionClock.resume()
        keepScreenAwake(sessionLength.isTimed)
        startPhase(activeRhythm.firstPhase)
    }

    private func finishSessionAndDismiss() {
        stopSession()
        dismiss()
    }

    private func formatMindfulTime(_ seconds: TimeInterval) -> String {
        let mins = Int(seconds) / 60
        let secs = Int(seconds) % 60
        return String(format: "%02d:%02d", mins, secs)
    }
}
