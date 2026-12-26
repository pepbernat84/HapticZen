import CoreHaptics
import Foundation

/// Maps finger drag velocity and breathing progress to the haptic levels the user should feel.
struct HapticTextureMapper {
    /// Target intensity and sharpness for a texture. The user multipliers scale the whole level,
    /// so raising them always feels stronger, whatever the finger speed.
    static func map(velocity: CGFloat, texture: HapticTexture, multiplier: Double, sharpnessMultiplier: Double = 1.0) -> (intensity: Float, sharpness: Float) {
        // Linear clamping from 0 to 800 pts/sec -> [0, 1]
        let normalizedVelocity = Float(min(1.0, max(0.0, velocity / 800.0)))
        let intensity = (texture.baseIntensity + (normalizedVelocity - 0.5) * 0.6) * Float(multiplier)
        let sharpness = (texture.baseSharpness + (normalizedVelocity - 0.5) * 0.5) * Float(sharpnessMultiplier)
        return (clamp(intensity), clamp(sharpness))
    }

    /// Target intensity and sharpness for a breathing phase: rises while inhaling, falls while exhaling.
    static func breathing(progress: Double, isInhaling: Bool, multiplier: Double, sharpnessMultiplier: Double) -> (intensity: Float, sharpness: Float) {
        let level = isInhaling ? progress : 1.0 - progress
        return (
            clamp(Float((0.15 + 0.7 * level) * multiplier)),
            clamp(Float((0.2 + 0.4 * level) * sharpnessMultiplier))
        )
    }

    /// Converts target levels into Core Haptics dynamic parameters.
    ///
    /// Intensity control MULTIPLIES the event's intensity and sharpness control is ADDED to the event's
    /// sharpness. Patterns therefore play their main event at intensity 1.0, and `eventSharpness` must be
    /// that event's sharpness; otherwise the levels are applied twice.
    static func dynamicParameters(intensity: Float, sharpness: Float, eventSharpness: Float) -> [CHHapticDynamicParameter] {
        [
            CHHapticDynamicParameter(parameterID: .hapticIntensityControl, value: intensity, relativeTime: 0),
            CHHapticDynamicParameter(
                parameterID: .hapticSharpnessControl,
                value: max(-1.0, min(1.0, sharpness - eventSharpness)),
                relativeTime: 0
            )
        ]
    }

    private static func clamp(_ value: Float) -> Float {
        max(0.1, min(1.0, value))
    }
}
