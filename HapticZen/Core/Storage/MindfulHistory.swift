import Foundation

/// Mindful time accumulated during one calendar day.
struct MindfulDay: Identifiable, Equatable {
    let date: Date
    let seconds: Double

    var id: Date { date }
    var minutes: Double { seconds / 60.0 }
}

/// Per-day record of mindful time. It never leaves the device.
struct MindfulHistory: Equatable {
    /// Seconds keyed by local calendar day (`yyyy-MM-dd`), so past days don't move when the time zone changes.
    private(set) var secondsByDay: [String: Double]

    init(secondsByDay: [String: Double] = [:]) {
        self.secondsByDay = secondsByDay
    }

    var isEmpty: Bool { !secondsByDay.values.contains { $0 > 0 } }

    static var calendar: Calendar {
        // Fixed to Gregorian: with other device calendars the same day would get a different key
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = .current
        return calendar
    }

    static func key(for date: Date) -> String {
        let parts = calendar.dateComponents([.year, .month, .day], from: date)
        return String(format: "%04d-%02d-%02d", parts.year ?? 0, parts.month ?? 0, parts.day ?? 0)
    }

    func seconds(on date: Date) -> Double {
        secondsByDay[Self.key(for: date)] ?? 0
    }

    mutating func add(_ seconds: Double, on date: Date) {
        guard seconds > 0 else { return }
        secondsByDay[Self.key(for: date), default: 0] += seconds
    }

    /// Raises a day's total to `seconds`; never lowers it.
    mutating func ensureAtLeast(_ seconds: Double, on date: Date) {
        guard seconds > self.seconds(on: date) else { return }
        secondsByDay[Self.key(for: date)] = seconds
    }

    /// Returns the last `count` days up to and including `endDate`, oldest first, with empty days as zero.
    func days(_ count: Int, endingOn endDate: Date) -> [MindfulDay] {
        let calendar = Self.calendar
        let end = calendar.startOfDay(for: endDate)
        return (0..<max(0, count)).reversed().compactMap { offset in
            calendar.date(byAdding: .day, value: -offset, to: end).map {
                MindfulDay(date: $0, seconds: seconds(on: $0))
            }
        }
    }

    /// Longest run of consecutive days with any mindful time.
    var longestStreak: Int {
        let calendar = Self.calendar
        let dates = secondsByDay.compactMap { key, seconds -> Date? in
            let parts = key.split(separator: "-").compactMap { Int($0) }
            guard seconds > 0, parts.count == 3 else { return nil }
            return calendar.date(from: DateComponents(year: parts[0], month: parts[1], day: parts[2]))
        }.sorted()

        var longest = 0
        var current = 0
        var previous: Date?
        for date in dates {
            if let previous, calendar.dateComponents([.day], from: previous, to: date).day == 1 {
                current += 1
            } else {
                current = 1
            }
            longest = max(longest, current)
            previous = date
        }
        return longest
    }
}

/// Figures shown for a set of days.
struct MindfulSummary: Equatable {
    let totalSeconds: Double
    let averageSeconds: Double
    let goalDays: Int

    init(days: [MindfulDay], goalMinutes: Int) {
        totalSeconds = days.reduce(0) { $0 + $1.seconds }
        averageSeconds = days.isEmpty ? 0 : totalSeconds / Double(days.count)
        goalDays = days.filter { $0.minutes >= Double(max(1, goalMinutes)) }.count
    }

    /// Whole minutes for display. Any time at all counts as at least one minute.
    static func displayMinutes(_ seconds: Double) -> Int {
        seconds > 0 ? max(1, Int((seconds / 60.0).rounded())) : 0
    }
}
