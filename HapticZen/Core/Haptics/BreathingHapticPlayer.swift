import CoreHaptics
import Foundation
import SwiftUI

/// Manages continuous tactile breathing guidance patterns synced with the visual inhale/exhale cycle.
@MainActor
class BreathingHapticPlayer {
    private var activePlayer: CHHapticAdvancedPatternPlayer?
    private var isPlaying = false
    private let eventSharpness: Float = 0.3

    func startBreathingSession(preferences: UserPreferences) {
        guard isPlaying == false, preferences.isHapticsEnabled else { return }
        stopBreathingSession()

        HapticEngine.shared.start()
        guard let engine = HapticEngine.shared.engine else { return }

        // Looped full-intensity base that we modulate continuously (Core Haptics caps continuous events at 30 s)
        let event = CHHapticEvent(
            eventType: .hapticContinuous,
            parameters: [
                CHHapticEventParameter(parameterID: .hapticIntensity, value: 1.0),
                CHHapticEventParameter(parameterID: .hapticSharpness, value: eventSharpness)
            ],
            relativeTime: 0,
            duration: 30.0
        )

        do {
            let pattern = try CHHapticPattern(events: [event], parameters: [])
            let player = try engine.makeAdvancedPlayer(with: pattern)
            player.loopEnabled = true
            // Start at the gentlest level; the first phase update follows within 100 ms
            let initial = HapticTextureMapper.dynamicParameters(intensity: 0.1, sharpness: 0.2, eventSharpness: eventSharpness)
            try? player.sendParameters(initial, atTime: CHHapticTimeImmediate)
            try player.start(atTime: 0)
            try player.sendParameters(initial, atTime: 0)
            activePlayer = player
            isPlaying = true
        } catch {
            print("Failed to create advanced player for breathing: \(error)")
        }
    }

    func updatePhase(progress: Double, isInhaling: Bool, preferences: UserPreferences) {
        guard isPlaying, let player = activePlayer, preferences.isHapticsEnabled else {
            if activePlayer != nil && !preferences.isHapticsEnabled {
                stopBreathingSession()
            }
            return
        }

        let target = HapticTextureMapper.breathing(
            progress: progress,
            isInhaling: isInhaling,
            multiplier: preferences.hapticIntensityMultiplier,
            sharpnessMultiplier: preferences.hapticSharpnessMultiplier
        )
        let params = HapticTextureMapper.dynamicParameters(
            intensity: target.intensity,
            sharpness: target.sharpness,
            eventSharpness: eventSharpness
        )

        do {
            try player.sendParameters(params, atTime: 0)
        } catch {
            // If engine disconnected or reset, try recovering
            stopBreathingSession()
            startBreathingSession(preferences: preferences)
        }
    }

    func stopBreathingSession() {
        do {
            try activePlayer?.stop(atTime: 0)
        } catch {
            print("Error stopping breathing haptics: \(error)")
        }
        activePlayer = nil
        isPlaying = false
    }
}
