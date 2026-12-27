import UserNotifications
import XCTest
@testable import HapticZen

@MainActor
final class SessionFeaturesTests: XCTestCase {
    private let suiteName = "com.hapticzen.tests.sessionfeatures"
    private var defaults: UserDefaults!

    override func setUp() async throws {
        defaults = try XCTUnwrap(UserDefaults(suiteName: suiteName))
        defaults.removePersistentDomain(forName: suiteName)
    }

    override func tearDown() async throws {
        defaults.removePersistentDomain(forName: suiteName)
        UserDefaults.standard.removeObject(forKey: "breathingSessionMinutes")
    }

    // MARK: Timed sessions

    func testTimedSessionReachesItsLength() {
        let length = BreathingSessionLength(minutes: 3)
        XCTAssertFalse(length.isReached(elapsed: 179.9))
        XCTAssertTrue(length.isReached(elapsed: 180))
        XCTAssertEqual(length.remaining(elapsed: 60), 120)
        XCTAssertEqual(length.remaining(elapsed: 200), 0)
    }

    func testUnlimitedSessionNeverEnds() {
        let length = BreathingSessionLength(minutes: 0)
        XCTAssertFalse(length.isTimed)
        XCTAssertFalse(length.isReached(elapsed: 100_000))
    }

    func testPhasesFollowTheCycleAndSkipUnusedOnes() {
        XCTAssertEqual(BreathingPattern.box.rhythm(custom: .standard).nextPhase(after: .exhale), .holdOut)
        XCTAssertEqual(BreathingPattern.box.rhythm(custom: .standard).nextPhase(after: .holdOut), .inhale)
        XCTAssertEqual(BreathingPattern.relax478.rhythm(custom: .standard).nextPhase(after: .exhale), .inhale)
        XCTAssertEqual(BreathingPattern.resonant.rhythm(custom: .standard).nextPhase(after: .inhale), .exhale)
        for pattern in BreathingPattern.allCases {
            XCTAssertEqual(pattern.rhythm(custom: .standard).nextPhase(after: .holdOut), .inhale)
        }
    }

    func testNewPreferencesDefaultsAndPersistence() {
        let prefs = UserPreferences(defaults: defaults)
        XCTAssertEqual(prefs.breathingSessionMinutes, 0)
        XCTAssertFalse(prefs.isReminderEnabled)
        XCTAssertEqual(prefs.reminderMinuteOfDay, 1200)

        prefs.breathingSessionMinutes = 5
        prefs.isReminderEnabled = true
        prefs.reminderMinuteOfDay = 0

        let reloaded = UserPreferences(defaults: defaults)
        XCTAssertEqual(reloaded.breathingSessionMinutes, 5)
        XCTAssertTrue(reloaded.isReminderEnabled)
        XCTAssertEqual(reloaded.reminderMinuteOfDay, 0)
    }

    // MARK: Reminder

    func testReminderRepeatsDailyAtTheChosenTime() throws {
        let request = DailyReminder.makeRequest(minuteOfDay: 21 * 60 + 35)
        let trigger = try XCTUnwrap(request.trigger as? UNCalendarNotificationTrigger)
        XCTAssertTrue(trigger.repeats)
        XCTAssertEqual(trigger.dateComponents.hour, 21)
        XCTAssertEqual(trigger.dateComponents.minute, 35)
        XCTAssertEqual(request.identifier, DailyReminder.identifier)
    }

    // MARK: Siri and Shortcuts

    func testRequestSentBeforeTheUIIsReadyIsDeliveredOnce() {
        let actions = ExternalActions()
        var received: [ExternalActions.Request] = []
        actions.send(.startBreathing(minutes: 3))
        actions.handler = { received.append($0) }
        XCTAssertEqual(received, [.startBreathing(minutes: 3)])

        actions.handler = { received.append($0) }
        XCTAssertEqual(received.count, 1)

        actions.send(.startBreathing(minutes: nil))
        XCTAssertEqual(received.last, .startBreathing(minutes: nil))
    }

    func testEverySiriLengthIsAnOptionInTheAppAndHasAName() {
        XCTAssertEqual(Set(BreathingLengthOption.allCases.map(\.minutes)), Set(BreathingSessionLength.options))
        for option in BreathingLengthOption.allCases {
            XCTAssertNotNil(BreathingLengthOption.caseDisplayRepresentations[option])
        }
    }

    func testStartBreathingOpensTheBreathingTab() {
        let appState = AppState()
        appState.isStorePresented = true
        let previousRequest = appState.breathingRequestID

        appState.startBreathing(minutes: 10)
        XCTAssertTrue(appState.isMenuPresented)
        XCTAssertFalse(appState.isStorePresented)
        XCTAssertEqual(appState.selectedMenuTab, .breathing)
        XCTAssertEqual(appState.preferences.breathingSessionMinutes, 10)
        XCTAssertNotEqual(appState.breathingRequestID, previousRequest)

        appState.startBreathing(minutes: nil)
        XCTAssertEqual(appState.preferences.breathingSessionMinutes, 10)
    }

    // MARK: Rating

    func testRatingIsAskedAfterThreeSessionsAndOncePerVersion() {
        let prompt = ReviewPrompt(defaults: defaults, version: "1.1")
        prompt.recordCompletedSession()
        prompt.recordCompletedSession()
        XCTAssertFalse(prompt.shouldAsk)
        prompt.recordCompletedSession()
        XCTAssertTrue(prompt.shouldAsk)

        prompt.markAsked()
        XCTAssertFalse(prompt.shouldAsk)
        XCTAssertTrue(ReviewPrompt(defaults: defaults, version: "1.2").shouldAsk)
    }
}
