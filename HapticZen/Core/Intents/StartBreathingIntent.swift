import AppIntents

/// Session lengths offered to Siri and Shortcuts. Raw values are saved in users' shortcuts: never change them.
enum BreathingLengthOption: String, AppEnum {
    case oneMinute = "1min"
    case threeMinutes = "3min"
    case fiveMinutes = "5min"
    case tenMinutes = "10min"
    case unlimited = "unlimited"

    static var typeDisplayRepresentation = TypeDisplayRepresentation(name: "breathing.length.title")

    static var caseDisplayRepresentations: [BreathingLengthOption: DisplayRepresentation] = [
        .oneMinute: "intent.length.1",
        .threeMinutes: "intent.length.3",
        .fiveMinutes: "intent.length.5",
        .tenMinutes: "intent.length.10",
        .unlimited: "breathing.length.free"
    ]

    var minutes: Int {
        switch self {
        case .oneMinute: return 1
        case .threeMinutes: return 3
        case .fiveMinutes: return 5
        case .tenMinutes: return 10
        case .unlimited: return 0
        }
    }
}

/// Opens the app and starts a guided breathing session.
struct StartBreathingIntent: AppIntent {
    static var title: LocalizedStringResource = "intent.startBreathing.title"
    static var description = IntentDescription("intent.startBreathing.desc")
    static var openAppWhenRun = true

    @Parameter(title: "breathing.length.title", default: .fiveMinutes)
    var length: BreathingLengthOption

    static var parameterSummary: some ParameterSummary {
        Summary("Breathe for \(\.$length)")
    }

    @MainActor
    func perform() async throws -> some IntentResult {
        ExternalActions.shared.send(.startBreathing(minutes: length.minutes))
        return .result()
    }
}

/// Phrases available in Siri and Spotlight without any setup. Their translations are in `AppShortcuts.strings`.
struct HapticZenShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: StartBreathingIntent(),
            phrases: [
                "Start breathing with \(.applicationName)",
                "Breathe for \(\.$length) with \(.applicationName)"
            ],
            shortTitle: "intent.startBreathing.short",
            systemImageName: "wind"
        )
    }
}
