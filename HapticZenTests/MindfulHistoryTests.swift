import XCTest
@testable import HapticZen

final class MindfulHistoryTests: XCTestCase {
    private let keys = ["dailyMindfulSeconds", "lastSavedDate", "currentStreakDays", "lastStreakDate", "mindfulHistory"]
    private let base = Date(timeIntervalSince1970: 1_763_800_000)

    override func setUp() {
        super.setUp()
        clear()
    }

    override func tearDown() {
        clear()
        super.tearDown()
    }

    private func clear() {
        keys.forEach { SharedDataManager.sharedDefaults.removeObject(forKey: $0) }
    }

    private func day(_ offset: Int) throws -> Date {
        try XCTUnwrap(MindfulHistory.calendar.date(byAdding: .day, value: offset, to: base))
    }

    func testRecordingKeepsEachDaySeparately() throws {
        SharedDataManager.recordMindfulDuration(120, now: base)
        SharedDataManager.recordMindfulDuration(60, now: base)
        SharedDataManager.recordMindfulDuration(300, now: try day(1))

        let history = SharedDataManager.getHistory(for: try day(2))
        XCTAssertEqual(history.seconds(on: base), 180, accuracy: 0.01)
        XCTAssertEqual(history.seconds(on: try day(1)), 300, accuracy: 0.01)
        XCTAssertEqual(history.seconds(on: try day(2)), 0)
    }

    func testUpdatingFromVersionWithoutHistoryKeepsLastDay() throws {
        let shared = SharedDataManager.sharedDefaults
        shared.set(240.0, forKey: "dailyMindfulSeconds")
        shared.set(base.timeIntervalSince1970, forKey: "lastSavedDate")

        // Same day: the earlier minutes and the new ones add up
        SharedDataManager.recordMindfulDuration(60, now: base)
        XCTAssertEqual(SharedDataManager.getHistory(for: base).seconds(on: base), 300, accuracy: 0.01)

        // A later day: the counter resets but the history stays
        XCTAssertEqual(SharedDataManager.getDailyMindfulSeconds(for: try day(1)), 0)
        XCTAssertEqual(SharedDataManager.getHistory(for: try day(1)).seconds(on: base), 300, accuracy: 0.01)
    }

    func testReadingTwiceDoesNotDuplicateMinutes() {
        SharedDataManager.recordMindfulDuration(90, now: base)
        _ = SharedDataManager.getHistory(for: base)
        XCTAssertEqual(SharedDataManager.getHistory(for: base).seconds(on: base), 90, accuracy: 0.01)
    }

    func testDaysFillsGapsAndIsOldestFirst() throws {
        var history = MindfulHistory()
        history.add(60, on: base)
        history.add(120, on: try day(-6))
        history.add(999, on: try day(-7))

        let week = history.days(7, endingOn: base)
        XCTAssertEqual(week.map(\.seconds), [120, 0, 0, 0, 0, 0, 60])
        XCTAssertEqual(week.last?.date, MindfulHistory.calendar.startOfDay(for: base))
        XCTAssertEqual(history.days(30, endingOn: base).count, 30)
    }

    func testLongestStreakIgnoresGaps() throws {
        var history = MindfulHistory()
        XCTAssertEqual(history.longestStreak, 0)
        for offset in [-10, -9, -8, -7, -3, -2, 0] {
            history.add(30, on: try day(offset))
        }
        XCTAssertEqual(history.longestStreak, 4)
    }

    func testSummaryFigures() throws {
        var history = MindfulHistory()
        history.add(600, on: base)
        history.add(599, on: try day(-1))
        let summary = MindfulSummary(days: history.days(7, endingOn: base), goalMinutes: 10)

        XCTAssertEqual(summary.totalSeconds, 1199, accuracy: 0.01)
        XCTAssertEqual(summary.averageSeconds, 1199.0 / 7.0, accuracy: 0.01)
        XCTAssertEqual(summary.goalDays, 1)
    }

    func testDisplayMinutesNeverHidesAShortSession() {
        XCTAssertEqual(MindfulSummary.displayMinutes(0), 0)
        XCTAssertEqual(MindfulSummary.displayMinutes(10), 1)
        XCTAssertEqual(MindfulSummary.displayMinutes(150), 3)
    }
}
