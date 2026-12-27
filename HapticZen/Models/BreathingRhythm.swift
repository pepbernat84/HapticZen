import Foundation

/// Seconds of each phase in a breathing cycle.
struct BreathingRhythm: Equatable {
    /// Breathing in and out can't be skipped; the two pauses can.
    static let breathRange = 2...12
    static let pauseRange = 0...10

    static let standard = BreathingRhythm(inhale: 4, holdIn: 2, exhale: 6, holdOut: 2)

    private var seconds: [BreathingPhase: Int]

    init(inhale: Int, holdIn: Int, exhale: Int, holdOut: Int) {
        seconds = [:]
        self[.inhale] = inhale
        self[.holdIn] = holdIn
        self[.exhale] = exhale
        self[.holdOut] = holdOut
    }

    /// Reads a rhythm saved as `4-2-6-2`. Returns nil if it isn't valid.
    init?(storage: String) {
        let parts = storage.split(separator: "-").map { Int($0) }
        guard parts.count == 4, let inhale = parts[0], let holdIn = parts[1],
              let exhale = parts[2], let holdOut = parts[3] else { return nil }
        self.init(inhale: inhale, holdIn: holdIn, exhale: exhale, holdOut: holdOut)
    }

    static func range(for phase: BreathingPhase) -> ClosedRange<Int> {
        phase == .inhale || phase == .exhale ? breathRange : pauseRange
    }

    subscript(phase: BreathingPhase) -> Int {
        get { seconds[phase] ?? 0 }
        set {
            let range = Self.range(for: phase)
            seconds[phase] = max(range.lowerBound, min(range.upperBound, newValue))
        }
    }

    var storage: String {
        BreathingPhase.allCases.map { String(self[$0]) }.joined(separator: "-")
    }

    /// Short form as breathing techniques are usually written: `4-2-6-2`, `4-7-8` or `5-5`.
    var label: String {
        guard self[.holdOut] == 0 else { return storage }
        let phases: [BreathingPhase] = self[.holdIn] == 0 ? [.inhale, .exhale] : [.inhale, .holdIn, .exhale]
        return phases.map { String(self[$0]) }.joined(separator: "-")
    }

    /// Returns the duration in seconds for each phase of the breathing cycle.
    func duration(for phase: BreathingPhase) -> TimeInterval {
        TimeInterval(self[phase])
    }

    /// First phase of every cycle.
    var firstPhase: BreathingPhase { .inhale }

    /// Phase that follows `phase`, skipping those this rhythm doesn't use.
    func nextPhase(after phase: BreathingPhase) -> BreathingPhase {
        let phases = BreathingPhase.allCases
        let start = phases.firstIndex(of: phase) ?? 0
        return (1...phases.count)
            .map { phases[(start + $0) % phases.count] }
            .first { self[$0] > 0 } ?? firstPhase
    }

    /// Total cycle duration in seconds.
    var totalCycleDuration: TimeInterval {
        BreathingPhase.allCases.reduce(0) { $0 + duration(for: $1) }
    }
}
