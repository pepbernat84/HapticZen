import Foundation

/// Length of a guided breathing session. Zero minutes means it goes on until the user stops.
struct BreathingSessionLength: Equatable {
    static let options: [Int] = [0, 1, 3, 5, 10]

    let minutes: Int

    var isTimed: Bool { minutes > 0 }

    func remaining(elapsed: TimeInterval) -> TimeInterval {
        max(0, TimeInterval(minutes * 60) - elapsed)
    }

    /// Whether the chosen time has passed. The session then ends with the current breath, not in the middle of it.
    func isReached(elapsed: TimeInterval) -> Bool {
        isTimed && elapsed >= TimeInterval(minutes * 60)
    }
}
