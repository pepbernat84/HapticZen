import AVFoundation
import Foundation
import UIKit

/// One background soundscape. Two layers can play at the same time.
@MainActor
final class AmbientLayer {
    let node = AVAudioPlayerNode()
    fileprivate(set) var soundscapeID: String?

    fileprivate func stop() {
        node.stop()
        soundscapeID = nil
    }
}

@MainActor
class AudioEngine {
    static let shared = AudioEngine()

    private(set) var audioEngine = AVAudioEngine()
    private var playerNode = AVAudioPlayerNode()
    private(set) var ambientLayers = [AmbientLayer(), AmbientLayer()]
    /// Goes from 1 to 0 at the end of the sleep timer.
    private var ambientFade: Float = 1
    private var varispeed = AVAudioUnitVarispeed()
    private var eq = AVAudioUnitEQ(numberOfBands: 1)
    private var reverb = AVAudioUnitReverb()
    
    /// Always read from the engine: the system can stop it on its own (calls, route changes).
    private var isRunning: Bool { audioEngine.isRunning }
    private let player = AudioPlayer()
    private weak var cachedPreferences: UserPreferences?
    private var observers: [AnyObject] = []

    private(set) var sleepTimerMinutes: Int = 0
    private(set) var sleepTimerEndDate: Date? = nil
    private var sleepTimerTask: Task<Void, Never>? = nil

    private init() {
        setupSessionAndGraph()
        setupNotificationObservers()
    }

    deinit {
        for obs in observers {
            NotificationCenter.default.removeObserver(obs)
        }
        observers.removeAll()
    }

    private func setupSessionAndGraph() {
        Task.detached {
            do {
                let session = AVAudioSession.sharedInstance()
                try session.setCategory(.playback, mode: .default, options: [.mixWithOthers])
                try session.setActive(true)
            } catch {
                print("Failed to set up AVAudioSession: \(error)")
            }
        }

        // Configure EQ as a Low-Pass Filter
        if let filter = eq.bands.first {
            filter.filterType = .lowPass
            filter.frequency = 20000.0 // Start fully open
            filter.bypass = false
        }

        // Configure Ethereal Reverb
        reverb.loadFactoryPreset(.largeHall)
        reverb.wetDryMix = 25.0 // 25% wet for a subtle, ethereal tail

        audioEngine.attach(playerNode)
        audioEngine.attach(eq)
        audioEngine.attach(varispeed)
        audioEngine.attach(reverb)
        ambientLayers.forEach { audioEngine.attach($0.node) }

        // Graph: playerNode -> eq -> varispeed -> reverb -> mainMixerNode
        // Passing format: nil allows nodes to dynamically negotiate buffer formats without mismatch crashes
        audioEngine.connect(playerNode, to: eq, format: nil)
        audioEngine.connect(eq, to: varispeed, format: nil)
        audioEngine.connect(varispeed, to: reverb, format: nil)
        audioEngine.connect(reverb, to: audioEngine.mainMixerNode, format: nil)
        
        for layer in ambientLayers {
            audioEngine.connect(layer.node, to: audioEngine.mainMixerNode, format: nil)
        }
    }

    private func setupNotificationObservers() {
        let obs1 = NotificationCenter.default.addObserver(
            forName: UIApplication.willResignActiveNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor in
                self?.suspendForBackground()
            }
        }
        observers.append(obs1)

        let obs2 = NotificationCenter.default.addObserver(
            forName: UIApplication.didBecomeActiveNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor in
                self?.start()
            }
        }
        observers.append(obs2)

        let obs3 = NotificationCenter.default.addObserver(
            forName: AVAudioSession.interruptionNotification,
            object: nil,
            queue: .main
        ) { [weak self] notification in
            Task { @MainActor in
                self?.handleInterruption(notification)
            }
        }
        observers.append(obs3)

        let obs4 = NotificationCenter.default.addObserver(
            forName: AVAudioSession.mediaServicesWereResetNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor in
                self?.handleMediaServicesReset()
            }
        }
        observers.append(obs4)

        let obs5 = NotificationCenter.default.addObserver(
            forName: .AVAudioEngineConfigurationChange,
            object: nil,
            queue: .main
        ) { [weak self] notification in
            let changedEngine = notification.object as? AVAudioEngine
            Task { @MainActor in
                guard let self = self, changedEngine === self.audioEngine else { return }
                self.handleConfigurationChange()
            }
        }
        observers.append(obs5)
    }

    private func handleInterruption(_ notification: Notification) {
        guard let userInfo = notification.userInfo,
              let typeValue = userInfo[AVAudioSessionInterruptionTypeKey] as? UInt,
              let type = AVAudioSession.InterruptionType(rawValue: typeValue) else {
            return
        }
        if type == .began {
            // Keep the sleep timer: playback resumes when the interruption ends
            pausePlayback()
        } else if type == .ended {
            if let optionsValue = userInfo[AVAudioSessionInterruptionOptionKey] as? UInt {
                let options = AVAudioSession.InterruptionOptions(rawValue: optionsValue)
                if options.contains(.shouldResume) {
                    start()
                }
            }
        }
    }

    /// The system stops the engine when the output route changes (e.g. plugging in headphones).
    private func handleConfigurationChange() {
        pausePlayback()
        if UIApplication.shared.applicationState == .active || isSleepTimerActive {
            start()
        }
    }

    private func handleMediaServicesReset() {
        pausePlayback()
        // Media services reset invalidates all existing AVAudioEngine and AVAudioNode instances
        audioEngine = AVAudioEngine()
        playerNode = AVAudioPlayerNode()
        ambientLayers = [AmbientLayer(), AmbientLayer()]
        varispeed = AVAudioUnitVarispeed()
        eq = AVAudioUnitEQ(numberOfBands: 1)
        reverb = AVAudioUnitReverb()
        setupSessionAndGraph()
        start()
    }

    func start() {
        guard !isRunning else { return }
        do {
            Task.detached {
                try? AVAudioSession.sharedInstance().setActive(true)
            }
            try audioEngine.start()
            if let prefs = cachedPreferences {
                updateSoundscapes(preferences: prefs)
            }
        } catch {
            print("Failed to start AVAudioEngine: \(error)")
        }
    }

    private var isSleepTimerActive: Bool { sleepTimerEndDate != nil }

    /// Stops playback and cancels any pending sleep timer.
    func stop() {
        sleepTimerTask?.cancel()
        sleepTimerTask = nil
        sleepTimerMinutes = 0
        sleepTimerEndDate = nil
        ambientFade = 1
        if let prefs = cachedPreferences, prefs.sleepTimerMinutes != 0 {
            prefs.sleepTimerMinutes = 0
        }
        pausePlayback()
    }

    /// Called when the app leaves the foreground. A soundscape with a running sleep timer keeps
    /// playing (including with the screen locked) until the timer ends; everything else stops.
    func suspendForBackground() {
        // Checks the selection, not the node: a call may have already paused playback at this point
        let hasSoundscape = cachedPreferences.map { !$0.activeSoundscapes.isEmpty } ?? false
        if isSleepTimerActive && hasSoundscape {
            stopContinuousClip()
        } else {
            stop()
        }
    }

    /// Stops the engine and its nodes without touching the sleep timer.
    private func pausePlayback() {
        player.stop(playerNode: playerNode)
        ambientLayers.forEach { $0.stop() }
        audioEngine.stop()
    }

    func updateParameters(velocity: CGFloat, position: CGPoint, screenSize: CGSize, texture: HapticTexture, preferences: UserPreferences) {
        guard preferences.isAudioEnabled else {
            if playerNode.isPlaying {
                stopContinuousClip()
            }
            return
        }
        if !audioEngine.isRunning {
            start()
        }
        guard isRunning else { return }
        player.update(
            velocity: velocity,
            position: position,
            screenSize: screenSize,
            texture: texture,
            preferences: preferences,
            playerNode: playerNode,
            varispeed: varispeed,
            eq: eq,
            mixer: audioEngine.mainMixerNode
        )
    }

    func stopContinuousClip() {
        player.stop(playerNode: playerNode)
    }

    /// Plays the soundscapes chosen in the preferences, one per ambient layer.
    func updateSoundscapes(preferences: UserPreferences) {
        cachedPreferences = preferences
        let active = preferences.activeSoundscapes
        guard !active.isEmpty else {
            ambientLayers.forEach { $0.stop() }
            return
        }

        if !audioEngine.isRunning {
            start()
        }
        guard isRunning else { return }

        for (index, layer) in ambientLayers.enumerated() {
            guard index < active.count else {
                layer.stop()
                continue
            }
            let (soundscape, volume) = active[index]
            layer.node.volume = Float(volume) * ambientFade
            guard layer.soundscapeID != soundscape.id || !layer.node.isPlaying else { continue }
            layer.stop()
            if let buffer = player.getAmbientBuffer(for: soundscape) {
                layer.node.scheduleBuffer(buffer, at: nil, options: .loops, completionHandler: nil)
                layer.node.play()
                layer.soundscapeID = soundscape.id
            }
        }
    }

    /// Applies the sleep timer's fade to every layer, on top of the volume of each one.
    private func setAmbientFade(_ fade: Float) {
        ambientFade = fade
        guard let active = cachedPreferences?.activeSoundscapes else { return }
        for (layer, item) in zip(ambientLayers, active) {
            layer.node.volume = Float(item.volume) * fade
        }
    }

    /// Configures a smooth fade-out sleep timer for the background soundscape. Pass `0` to cancel.
    func setSleepTimer(minutes: Int, preferences: UserPreferences? = nil) {
        sleepTimerTask?.cancel()
        sleepTimerTask = nil

        if let prefs = preferences {
            cachedPreferences = prefs
        }
        setAmbientFade(1)

        guard minutes > 0 else {
            sleepTimerMinutes = 0
            sleepTimerEndDate = nil
            return
        }

        let clamped = max(1, min(180, minutes))
        sleepTimerMinutes = clamped
        let totalSeconds = TimeInterval(clamped * 60)
        sleepTimerEndDate = Date().addingTimeInterval(totalSeconds)

        sleepTimerTask = Task { @MainActor [weak self, weak preferences] in
            guard let self = self else { return }
            let fadeDuration = min(10.0, totalSeconds * 0.25)
            let waitDuration = max(0, totalSeconds - fadeDuration)

            if waitDuration > 0 {
                try? await Task.sleep(nanoseconds: UInt64(waitDuration * 1_000_000_000))
            }
            guard !Task.isCancelled else { return }

            let steps = 20
            let stepDuration = fadeDuration / Double(steps)

            for step in 1...steps {
                guard !Task.isCancelled else { return }
                self.setAmbientFade(Float(steps - step) / Float(steps))
                if stepDuration > 0 {
                    try? await Task.sleep(nanoseconds: UInt64(stepDuration * 1_000_000_000))
                }
            }
            guard !Task.isCancelled else { return }

            self.ambientLayers.forEach { $0.stop() }
            self.ambientFade = 1
            self.sleepTimerMinutes = 0
            self.sleepTimerEndDate = nil
            (preferences ?? self.cachedPreferences)?.sleepTimerMinutes = 0
            if UIApplication.shared.applicationState != .active {
                self.pausePlayback()
            }
        }
    }
}
