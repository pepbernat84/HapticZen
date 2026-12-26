import Foundation

/// Decides when to ask for an App Store rating: after a few finished sessions, and once per version at most.
struct ReviewPrompt {
    static let requiredSessions = 3

    private enum Keys {
        static let completedSessions = "completedTimedSessions"
        static let lastPromptedVersion = "lastReviewPromptVersion"
    }

    var defaults: UserDefaults = .standard
    var version: String = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? ""

    var shouldAsk: Bool {
        defaults.integer(forKey: Keys.completedSessions) >= Self.requiredSessions
            && defaults.string(forKey: Keys.lastPromptedVersion) != version
    }

    func recordCompletedSession() {
        defaults.set(defaults.integer(forKey: Keys.completedSessions) + 1, forKey: Keys.completedSessions)
    }

    func markAsked() {
        defaults.set(version, forKey: Keys.lastPromptedVersion)
    }
}
