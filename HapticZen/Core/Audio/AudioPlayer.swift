import AVFoundation
import Foundation
import SwiftUI

@MainActor
class AudioPlayer {
    private var activeTextureID: String?
    private var audioBuffers: [String: AVAudioPCMBuffer] = [:]
    private var ambientBuffers: [String: AVAudioPCMBuffer] = [:]
    private var lastTransientPlayTime: TimeInterval = 0

    func update(
        velocity: CGFloat,
        position: CGPoint,
        screenSize: CGSize,
        texture: HapticTexture,
        preferences: UserPreferences,
        playerNode: AVAudioPlayerNode,
        varispeed: AVAudioUnitVarispeed,
        eq: AVAudioUnitEQ,
        mixer: AVAudioMixerNode
    ) {
        guard preferences.isAudioEnabled else {
            if playerNode.isPlaying {
                playerNode.volume = 0
            }
            return
        }

        // Map velocity to volume and varispeed rate
        let normalizedVelocity = Float(min(1.0, max(0.0, velocity / 600.0)))
        playerNode.volume = Self.textureVolume(normalizedVelocity: normalizedVelocity, masterVolume: preferences.audioVolume)

        let pitchSensitivity = Float(preferences.audioPitchSensitivity)
        let rateOffset = (normalizedVelocity - 0.5) * 0.5 * pitchSensitivity
        let targetRate = max(0.5, min(2.0, Float(1.0 + rateOffset)))
        varispeed.rate = targetRate
        
        // Spatial Audio Panning (follow the finger on the X-axis)
        // Map screen X (0...width) to pan (-1.0...1.0)
        let panValue = max(-1.0, min(1.0, Float((position.x / screenSize.width) * 2.0 - 1.0)))
        playerNode.pan = panValue
        
        // Dynamic EQ (Low-Pass Filter) based on velocity for realistic friction
        // Low velocity = muffled (e.g. 500 Hz), High velocity = bright (e.g. 20000 Hz)
        if let filter = eq.bands.first {
            let targetFreq = 500.0 + 19500.0 * pow(normalizedVelocity, 1.5)
            filter.frequency = Float(targetFreq)
        }

        if texture.isContinuous {
            if activeTextureID != texture.id || !playerNode.isPlaying {
                stop(playerNode: playerNode)
                guard let buffer = getBuffer(for: texture) else { return }
                playerNode.scheduleBuffer(buffer, at: nil, options: .loops, completionHandler: nil)
                playerNode.play()
                activeTextureID = texture.id
            }
        } else {
            // Transient pops for discrete textures
            guard velocity > 5 else { return }
            let now = Date().timeIntervalSinceReferenceDate
            let minInterval: TimeInterval = max(0.04, min(0.28, 120.0 / Double(max(10, velocity))))

            if now - lastTransientPlayTime >= minInterval {
                lastTransientPlayTime = now
                guard let buffer = getBuffer(for: texture) else { return }
                playerNode.scheduleBuffer(buffer, at: nil, options: .interrupts, completionHandler: nil)
                if !playerNode.isPlaying {
                    playerNode.play()
                }
            }
        }
    }

    /// Louder with faster strokes; silent when the user sets the volume to 0%.
    static func textureVolume(normalizedVelocity: Float, masterVolume: Double) -> Float {
        max(0.0, min(1.0, (0.35 + 0.65 * normalizedVelocity) * Float(masterVolume)))
    }

    func stop(playerNode: AVAudioPlayerNode) {
        playerNode.stop()
        activeTextureID = nil
    }

    private func getBuffer(for texture: HapticTexture) -> AVAudioPCMBuffer? {
        if let cached = audioBuffers[texture.id] {
            return cached
        }

        // Try loading from Bundle (.caf, .wav, or .m4a)
        let extensions = ["caf", "wav", "m4a"]
        for ext in extensions {
            if let url = Bundle.main.url(forResource: texture.audioFilename, withExtension: ext),
               let file = try? AVAudioFile(forReading: url),
               let format = AVAudioFormat(commonFormat: .pcmFormatFloat32, sampleRate: file.fileFormat.sampleRate, channels: file.fileFormat.channelCount, interleaved: false),
               let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: AVAudioFrameCount(file.length)) {
                do {
                    try file.read(into: buffer)
                    audioBuffers[texture.id] = buffer
                    return buffer
                } catch {
                    print("Error reading audio file \(url): \(error)")
                }
            }
        }

        // Fallback stereo procedural buffer if file missing
        let format = AVAudioFormat(standardFormatWithSampleRate: 44100, channels: 2)!
        let frameCount: AVAudioFrameCount = texture.isContinuous ? 44100 * 2 : 44100 / 10
        guard let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frameCount) else { return nil }
        buffer.frameLength = frameCount

        guard let channels = buffer.floatChannelData else { return nil }
        for i in 0..<Int(frameCount) {
            let t = Float(i) / 44100.0
            let sample: Float
            if texture.isContinuous {
                sample = Float.random(in: -0.3...0.3) * 0.5
            } else {
                sample = sin(2.0 * .pi * 1000.0 * t) * exp(-t * 60.0) * 0.6
            }
            channels[0][i] = sample
            channels[1][i] = sample
        }

        audioBuffers[texture.id] = buffer
        return buffer
    }

    /// Generates high-quality stereo procedural looped audio buffers for background meditative soundscapes.
    func getAmbientBuffer(for soundscape: Soundscape) -> AVAudioPCMBuffer? {
        guard soundscape != .none else { return nil }
        if let cached = ambientBuffers[soundscape.id] {
            return cached
        }

        let sampleRate: Float = 44100.0
        let format = AVAudioFormat(standardFormatWithSampleRate: Double(sampleRate), channels: 2)!
        let frameCount: AVAudioFrameCount = AVAudioFrameCount(sampleRate * 6.0) // 6 second seamless loop
        guard let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frameCount) else { return nil }
        buffer.frameLength = frameCount

        guard let channels = buffer.floatChannelData else { return nil }
        var yPrevious: Float = 0.0
        var dropAge: Float = 0.0
        var dropFrequency: Float = 0.0
        var dropAmplitude: Float = 0.0

        // Render slightly past the end: the extra tail is blended into the start to hide the loop seam
        let loopFrames = Int(frameCount)
        let fadeFrames = Int(sampleRate * 0.08)
        var samples = [Float](repeating: 0, count: loopFrames + fadeFrames)

        for i in 0..<samples.count {
            let t = Float(i) / sampleRate
            let loopProgress = Float(i) / Float(frameCount)
            let sample: Float

            switch soundscape.id {
            case "tibetan_bowl":
                let f1: Float = 216.0
                let f2: Float = 432.0
                let f3: Float = 648.0
                let modulation = 0.6 + 0.4 * sin(2.0 * .pi * Float(loopProgress) * 2.0)
                sample = (0.5 * sin(2.0 * .pi * f1 * t) +
                          0.3 * sin(2.0 * .pi * f2 * t) +
                          0.15 * sin(2.0 * .pi * f3 * t)) * modulation * 0.6

            case "cosmicResonance", "pink_noise":
                let white = Float.random(in: -1.0...1.0)
                let alpha: Float = 0.06
                let pink = yPrevious + alpha * (white - yPrevious)
                yPrevious = pink
                let drone = sin(2.0 * .pi * 108.0 * t) * 0.2
                sample = (pink * 0.6 + drone) * 0.7

            case "rain_forest":
                let white = Float.random(in: -1.0...1.0)
                let alpha: Float = 0.12
                let pink = yPrevious + alpha * (white - yPrevious)
                yPrevious = pink
                let dropletCycle = sin(2.0 * .pi * Float(loopProgress) * 8.0)
                let droplet = dropletCycle > 0.98 ? sin(2.0 * .pi * 1200.0 * t) * 0.25 : 0.0
                sample = (pink * 0.6 + droplet) * 0.75

            case "ocean_drift": // "Night Rain"; the ID is kept because it is saved in user preferences
                let white = Float.random(in: -1.0...1.0)
                let alpha: Float = 0.25
                let rain = yPrevious + alpha * (white - yPrevious)
                yPrevious = rain
                // Individual raindrops: short decaying pings at random moments, over a constant bed
                if Float.random(in: 0.0..<1.0) < 30.0 / sampleRate {
                    dropAge = 0.0
                    dropFrequency = Float.random(in: 900.0...2600.0)
                    dropAmplitude = Float.random(in: 0.04...0.16)
                }
                let drop = sin(2.0 * .pi * dropFrequency * dropAge) * exp(-dropAge * 140.0) * dropAmplitude
                dropAge += 1.0 / sampleRate
                sample = rain * 0.45 + drop

            case "zenGarden":
                let white = Float.random(in: -1.0...1.0)
                let alpha: Float = 0.08
                let filtered = yPrevious + alpha * (white - yPrevious)
                yPrevious = filtered
                let breezeEnvelope = 0.4 + 0.6 * sin(2.0 * .pi * Float(loopProgress))
                sample = filtered * breezeEnvelope * 0.65

            default:
                sample = 0.0
            }

            samples[i] = sample
        }

        // The last frame is followed naturally by the extra tail, which fades into the original start
        for i in 0..<fadeFrames {
            let fadeGain = Float(i) / Float(fadeFrames)
            samples[i] = samples[i] * fadeGain + samples[loopFrames + i] * (1.0 - fadeGain)
        }
        for i in 0..<loopFrames {
            channels[0][i] = samples[i]
            channels[1][i] = samples[i]
        }

        ambientBuffers[soundscape.id] = buffer
        return buffer
    }
}
