import SwiftUI
import UserNotifications

@main
struct HapticZenApp: App {
    @StateObject private var appState = AppState()
    @Environment(\.scenePhase) private var scenePhase

    init() {
        // Set before launch ends, or a tap on the reminder that opens the app would be lost
        UNUserNotificationCenter.current().delegate = NotificationTapHandler.shared
    }

    var body: some Scene {
        WindowGroup {
            ZStack {
                CanvasView()
                    .environmentObject(appState)

                if appState.preferences.hasSeenOnboarding == false {
                    OnboardingView()
                        .environmentObject(appState)
                        .transition(.opacity)
                }
            }
            .preferredColorScheme(.dark)
            .onAppear {
                ExternalActions.shared.handler = { [appState] request in
                    switch request {
                    case .startBreathing(let minutes):
                        appState.startBreathing(minutes: minutes)
                    }
                }
            }
            .onOpenURL { url in
                appState.handleDeepLink(url)
            }
            .onChange(of: scenePhase) { newPhase in
                handleScenePhaseChange(newPhase)
            }
        }
    }

    private func handleScenePhaseChange(_ phase: ScenePhase) {
        switch phase {
        case .active:
            HapticEngine.shared.start()
            AudioEngine.shared.start()
            AudioEngine.shared.updateSoundscape(
                soundscape: appState.preferences.selectedSoundscape,
                volume: appState.preferences.soundscapeVolume,
                preferences: appState.preferences
            )
            SharedDataManager.sync(from: appState.preferences)
            Task { await DailyReminder.sync(with: appState.preferences) }
        case .background, .inactive:
            HapticEngine.shared.stop()
            AudioEngine.shared.suspendForBackground()
        @unknown default:
            break
        }
    }
}
