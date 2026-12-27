import Foundation
import SwiftUI

/// Represents the individual stages of a guided breathing cycle.
enum BreathingPhase: String, CaseIterable {
    case inhale = "breathing.phase.inhale"
    case holdIn = "breathing.phase.hold"
    case exhale = "breathing.phase.exhale"
    case holdOut = "breathing.phase.rest"

    /// Default baseline duration (paced 4-2-6-2) for backwards compatibility.
    var duration: TimeInterval {
        switch self {
        case .inhale: return 4.0
        case .holdIn: return 2.0
        case .exhale: return 6.0
        case .holdOut: return 2.0
        }
    }
}

/// Defines guided breathing techniques with scientifically calibrated inhalation, hold, exhalation, and resting intervals.
enum BreathingPattern: String, CaseIterable, Identifiable, Codable {
    /// 4-2-6-2: Lengthened exhalation to activate parasympathetic calming and reduce anxiety.
    case paced = "paced"
    /// 4-4-4-4: Equal-duration four-stage Box Breathing popularized for focus and emotional regulation.
    case box = "box"
    /// 4-7-8-0: Dr. Andrew Weil's relaxing pranayama technique for deep sleep and stress relief.
    case relax478 = "relax478"
    /// 5-0-5-0: Resonant frequency / Heart Rate Variability (HRV) coherence (6 breaths per minute).
    case resonant = "resonant"
    /// Rhythm chosen by the user.
    case custom = "custom"

    var id: String { rawValue }

    var displayNameKey: LocalizedStringKey {
        switch self {
        case .paced: return "breathing.pattern.paced.title"
        case .box: return "breathing.pattern.box.title"
        case .relax478: return "breathing.pattern.relax478.title"
        case .resonant: return "breathing.pattern.resonant.title"
        case .custom: return "breathing.pattern.custom.title"
        }
    }

    /// Name with its seconds, such as "Calm 4-2-6-2".
    func shortName(custom: BreathingRhythm) -> LocalizedStringKey {
        switch self {
        case .paced: return "breathing.pattern.paced.short"
        case .box: return "breathing.pattern.box.short"
        case .relax478: return "breathing.pattern.relax478.short"
        case .resonant: return "breathing.pattern.resonant.short"
        case .custom: return "breathing.pattern.custom.short \(custom.label)"
        }
    }

    var descriptionKey: LocalizedStringKey {
        switch self {
        case .paced: return "breathing.pattern.paced.desc"
        case .box: return "breathing.pattern.box.desc"
        case .relax478: return "breathing.pattern.relax478.desc"
        case .resonant: return "breathing.pattern.resonant.desc"
        case .custom: return "breathing.pattern.custom.desc"
        }
    }

    var iconName: String {
        switch self {
        case .paced: return "wind"
        case .box: return "square"
        case .relax478: return "moon.stars.fill"
        case .resonant: return "waveform.path"
        case .custom: return "slider.horizontal.3"
        }
    }

    /// Seconds of each phase. `custom` is the user's own rhythm, saved in `UserPreferences`.
    func rhythm(custom: BreathingRhythm) -> BreathingRhythm {
        switch self {
        case .paced: return .standard
        case .box: return BreathingRhythm(inhale: 4, holdIn: 4, exhale: 4, holdOut: 4)
        case .relax478: return BreathingRhythm(inhale: 4, holdIn: 7, exhale: 8, holdOut: 0)
        case .resonant: return BreathingRhythm(inhale: 5, holdIn: 0, exhale: 5, holdOut: 0)
        case .custom: return custom
        }
    }
}
