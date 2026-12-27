import AVFoundation
import XCTest
@testable import HapticZen

final class AudioTests: XCTestCase {
    @MainActor
    func testAmbientBufferGenerationForSoundscapes() {
        let player = AudioPlayer()

        // Off soundscape should return nil buffer
        let noneBuffer = player.getAmbientBuffer(for: .none)
        XCTAssertNil(noneBuffer)

        // All active soundscapes should return valid 6-second stereo buffers
        let activeSoundscapes: [Soundscape] = [
            .zenGarden,
            .cosmicResonance,
            .tibetanBowls,
            .forestStream,
            .nightRain
        ]

        for soundscape in activeSoundscapes {
            guard let buffer = player.getAmbientBuffer(for: soundscape) else {
                XCTFail("Buffer for soundscape \(soundscape.id) should not be nil")
                continue
            }

            // Check frame length (6 seconds at 44.1 kHz)
            let expectedFrames: AVAudioFrameCount = 44100 * 6
            XCTAssertEqual(buffer.frameLength, expectedFrames)
            XCTAssertEqual(buffer.format.channelCount, 2)
            XCTAssertEqual(buffer.format.sampleRate, 44100.0)

            // Validate audio samples
            guard let channelData = buffer.floatChannelData else {
                XCTFail("Buffer floatChannelData is nil for \(soundscape.id)")
                continue
            }

            var hasNonZeroSample = false
            for ch in 0..<Int(buffer.format.channelCount) {
                for i in 0..<Int(buffer.frameLength) {
                    let sample = channelData[ch][i]
                    XCTAssertFalse(sample.isNaN, "Sample is NaN in \(soundscape.id)")
                    XCTAssertFalse(sample.isInfinite, "Sample is infinite in \(soundscape.id)")
                    XCTAssertLessThanOrEqual(abs(sample), 2.0, "Sample exceeds reasonable amplitude in \(soundscape.id)")
                    if abs(sample) > 0.001 {
                        hasNonZeroSample = true
                    }
                }
            }
            XCTAssertTrue(hasNonZeroSample, "Soundscape \(soundscape.id) should produce audio content")
        }
    }

    func testSpatialAudioPanningCalculations() {
        let screenSize = CGSize(width: 400, height: 800)

        func calculatePan(x: CGFloat) -> Float {
            return max(-1.0, min(1.0, Float((x / screenSize.width) * 2.0 - 1.0)))
        }

        // Left boundary
        XCTAssertEqual(calculatePan(x: 0), -1.0, accuracy: 0.001)

        // Center
        XCTAssertEqual(calculatePan(x: 200), 0.0, accuracy: 0.001)

        // Right boundary
        XCTAssertEqual(calculatePan(x: 400), 1.0, accuracy: 0.001)

        // Beyond boundaries (clamping)
        XCTAssertEqual(calculatePan(x: -50), -1.0, accuracy: 0.001)
        XCTAssertEqual(calculatePan(x: 500), 1.0, accuracy: 0.001)
    }

    func testDynamicEQLowPassFilterFrequencyMapping() {
        func targetFrequency(normalizedVelocity: Double) -> Double {
            return 500.0 + 19500.0 * pow(normalizedVelocity, 1.5)
        }

        // Still (0 velocity) -> 500 Hz
        XCTAssertEqual(targetFrequency(normalizedVelocity: 0.0), 500.0, accuracy: 0.1)

        // Max velocity (1.0) -> 20000 Hz
        XCTAssertEqual(targetFrequency(normalizedVelocity: 1.0), 20000.0, accuracy: 0.1)

        // Intermediate velocity (0.5)
        let mid = targetFrequency(normalizedVelocity: 0.5)
        XCTAssertGreaterThan(mid, 500.0)
        XCTAssertLessThan(mid, 20000.0)
    }

    @MainActor
    func testSleepTimerConfigurationAndCancellation() {
        let engine = AudioEngine.shared
        engine.setSleepTimer(minutes: 0)
        XCTAssertEqual(engine.sleepTimerMinutes, 0)
        XCTAssertNil(engine.sleepTimerEndDate)

        engine.setSleepTimer(minutes: 15)
        XCTAssertEqual(engine.sleepTimerMinutes, 15)
        XCTAssertNotNil(engine.sleepTimerEndDate)

        engine.setSleepTimer(minutes: 0)
        XCTAssertEqual(engine.sleepTimerMinutes, 0)
        XCTAssertNil(engine.sleepTimerEndDate)
    }

    func testBundledTextureAudioIsCleanStereo() throws {
        for texture in HapticTexture.allTextures {
            let url = try XCTUnwrap(Bundle.main.url(forResource: texture.audioFilename, withExtension: "caf"))
            let file = try AVAudioFile(forReading: url)
            XCTAssertEqual(file.fileFormat.channelCount, 2, texture.id)
            XCTAssertEqual(file.fileFormat.streamDescription.pointee.mBitsPerChannel, 16, texture.id)

            let buffer = try XCTUnwrap(AVAudioPCMBuffer(pcmFormat: file.processingFormat, frameCapacity: AVAudioFrameCount(file.length)))
            try file.read(into: buffer)
            let channels = try XCTUnwrap(buffer.floatChannelData)
            let frames = Int(buffer.frameLength)
            XCTAssertGreaterThan(frames, 0, texture.id)
            // Dual mono: any difference means the header is being misread
            XCTAssertTrue((0..<frames).allSatisfy { channels[0][$0] == channels[1][$0] }, texture.id)
        }
    }

    @MainActor
    private func startSoundscape() throws -> (AudioEngine, UserPreferences) {
        let engine = AudioEngine.shared
        let defaults = try XCTUnwrap(UserDefaults(suiteName: "AudioTests.\(UUID().uuidString)"))
        let preferences = UserPreferences(defaults: defaults)
        preferences.selectedSoundscape = .tibetanBowls
        preferences.soundscapeVolume = 0.1
        engine.stop()
        engine.updateSoundscapes(preferences: preferences)
        try XCTSkipUnless(engine.audioEngine.isRunning, "No audio output available")
        return (engine, preferences)
    }

    @MainActor
    func testTwoSoundscapesPlayTogetherWithTheirOwnVolume() throws {
        let (engine, preferences) = try startSoundscape()
        XCTAssertEqual(engine.ambientLayers.map(\.soundscapeID), [Soundscape.tibetanBowls.id, nil])

        preferences.secondSoundscapeID = Soundscape.nightRain.id
        preferences.secondSoundscapeVolume = 0.2
        engine.updateSoundscapes(preferences: preferences)
        XCTAssertEqual(engine.ambientLayers.map(\.soundscapeID), [Soundscape.tibetanBowls.id, Soundscape.nightRain.id])
        XCTAssertTrue(engine.ambientLayers.allSatisfy { $0.node.isPlaying })
        XCTAssertEqual(engine.ambientLayers[0].node.volume, 0.1, accuracy: 0.001)
        XCTAssertEqual(engine.ambientLayers[1].node.volume, 0.2, accuracy: 0.001)

        preferences.secondSoundscapeID = Soundscape.none.id
        engine.updateSoundscapes(preferences: preferences)
        XCTAssertTrue(engine.ambientLayers[0].node.isPlaying)
        XCTAssertFalse(engine.ambientLayers[1].node.isPlaying)

        engine.stop()
        XCTAssertFalse(engine.ambientLayers[0].node.isPlaying)
    }

    @MainActor
    func testSleepTimerSurvivesBackgroundWhileSoundscapePlays() throws {
        let (engine, preferences) = try startSoundscape()
        preferences.sleepTimerMinutes = 15
        engine.setSleepTimer(minutes: 15, preferences: preferences)

        engine.suspendForBackground()
        XCTAssertTrue(engine.audioEngine.isRunning)
        XCTAssertEqual(engine.sleepTimerMinutes, 15)
        XCTAssertNotNil(engine.sleepTimerEndDate)

        engine.stop()
        XCTAssertFalse(engine.audioEngine.isRunning)
        XCTAssertEqual(preferences.sleepTimerMinutes, 0)
    }

    @MainActor
    func testSleepTimerSurvivesInterruptionBeforeBackground() async throws {
        let (engine, preferences) = try startSoundscape()
        engine.setSleepTimer(minutes: 15, preferences: preferences)
        func post(_ info: [AnyHashable: Any]) async throws {
            NotificationCenter.default.post(name: AVAudioSession.interruptionNotification, object: nil, userInfo: info)
            try await Task.sleep(nanoseconds: 200_000_000)
        }

        try await post([AVAudioSessionInterruptionTypeKey: AVAudioSession.InterruptionType.began.rawValue])
        XCTAssertFalse(engine.audioEngine.isRunning)
        engine.suspendForBackground()
        XCTAssertNotNil(engine.sleepTimerEndDate)

        try await post([
            AVAudioSessionInterruptionTypeKey: AVAudioSession.InterruptionType.ended.rawValue,
            AVAudioSessionInterruptionOptionKey: AVAudioSession.InterruptionOptions.shouldResume.rawValue
        ])
        XCTAssertTrue(engine.audioEngine.isRunning)
        engine.stop()
        withExtendedLifetime(preferences) {}
    }

    @MainActor
    func testBackgroundStopsAudioWithoutSleepTimer() throws {
        let (engine, preferences) = try startSoundscape()
        engine.suspendForBackground()
        XCTAssertFalse(engine.audioEngine.isRunning)
        withExtendedLifetime(preferences) {}
    }

    @MainActor
    func testEngineRestartsAfterSystemStopsIt() throws {
        let (engine, preferences) = try startSoundscape()
        engine.audioEngine.stop() // What iOS does on calls and route changes
        engine.start()
        XCTAssertTrue(engine.audioEngine.isRunning)
        engine.stop()
        withExtendedLifetime(preferences) {}
    }

    @MainActor
    func testZeroVolumeIsSilent() {
        for velocity in [Float(0), 0.5, 1] {
            XCTAssertEqual(AudioPlayer.textureVolume(normalizedVelocity: velocity, masterVolume: 0), 0)
        }
        XCTAssertEqual(AudioPlayer.textureVolume(normalizedVelocity: 1, masterVolume: 1), 1, accuracy: 0.001)
    }

    @MainActor
    func testSoundscapesLoopWithoutClick() throws {
        let player = AudioPlayer()
        for soundscape in Soundscape.allSoundscapes where soundscape != .none {
            let buffer = try XCTUnwrap(player.getAmbientBuffer(for: soundscape))
            let samples = try XCTUnwrap(buffer.floatChannelData)[0]
            let count = Int(buffer.frameLength)
            var largestStep: Float = 0
            for i in 1..<count {
                largestStep = max(largestStep, abs(samples[i] - samples[i - 1]))
            }
            // Jumping from the last sample back to the first must look like any other step
            XCTAssertLessThanOrEqual(abs(samples[0] - samples[count - 1]), largestStep * 1.1, soundscape.id)
        }
    }
}
