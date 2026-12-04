#if canImport(AVFoundation)
import AVFoundation
import Foundation
import FlybyNighterCore

enum PlaceholderAudioCue: Hashable, CaseIterable {
    case playerShot, rapidShot, spreadShot
    case launch, routeSelected
    case enemyRemoved
    case playerDamaged
    case giftCollected
    case rapidCollected, spreadCollected, shieldCollected, rapidExpired, spreadExpired
    case shieldUsed
    case runCompleted
    case runFailed
}

final class PlaceholderAudioPlayer {
    private(set) var mix = ArcadeAudioMix(enabled: !ProcessInfo.processInfo.arguments.contains("--mute-audio"))
    var isEnabled: Bool {
        get { mix.enabled }
        set {
            mix.setEnabled(newValue)
            if !mix.canPlay { stopAll(); engine.pause() }
            #if os(iOS) || os(tvOS)
            requestSession(active: mix.canPlay)
            #endif
        }
    }

    func cycleVolume(_ channel: ArcadeAudioChannel) {
        mix.cycle(channel)
        applyMix()
    }

    func setLifecyclePaused(_ paused: Bool) {
        mix.lifecyclePaused = paused
        if paused { stopAll(); engine.pause() }
        #if os(iOS) || os(tvOS)
        requestSession(active: mix.canPlay)
        #endif
    }

    private func applyMix() {
        for player in players { player.volume = Float(mix.effectVoiceGain) }
        if mix.effects == 0 { stopEffects() }
        if mix.ambience == 0 { stopAmbience() }
        applyAmbientGains()
    }

    private func applyAmbientGains() {
        let gains = crossfade.gains
        for index in ambientPlayers.indices {
            ambientPlayers[index].volume = Float(gains[index] * mix.ambientGain)
        }
    }

    func advanceAmbience(deltaTime: Double) {
        guard mix.canPlay else { return }
        if let retired = crossfade.advance(deltaTime) { ambientPlayers[retired].stop() }
        applyAmbientGains()
    }

    #if os(iOS) || os(tvOS)
    private var interruptionObserver: NSObjectProtocol?
    private static let sessionQueue = DispatchQueue(label: "org.garaged.flyby-nighter.audio-session")
    private var sessionGate = AudioSessionGate()

    /// Session negotiation runs on a serial worker; mixer and player nodes
    /// remain on the scene owner thread. Stale completions cannot enable sound.
    private func requestSession(active: Bool) {
        guard let request = sessionGate.request(active: active) else { return }
        Self.sessionQueue.async { [weak self] in
            guard self != nil else { return }
            let session = AVAudioSession.sharedInstance()
            let success: Bool
            do {
                if active { try session.setCategory(.ambient, mode: .default, options: [.mixWithOthers]) }
                try session.setActive(active)
                success = true
            } catch { success = false }
            DispatchQueue.main.async { [weak self] in
                guard let self else { return }
                self.sessionGate.complete(request, success: success)
            }
        }
    }
    #endif

    private let engine = AVAudioEngine()
    private let players = (0..<8).map { _ in AVAudioPlayerNode() }
    private var budget = AudioVoiceBudget(capacity: 8)
    private var buffers: [PlaceholderAudioCue: AVAudioPCMBuffer] = [:]
    private let ambientPlayers = [AVAudioPlayerNode(), AVAudioPlayerNode()]
    private var crossfade = AmbientCrossfade()
    private var ambientBuffers: [AmbientBed: AVAudioPCMBuffer] = [:]
    private static let musicQueue = DispatchQueue(label: "org.garaged.flyby-nighter.music-render", qos: .userInitiated)
    private var currentBed: AmbientBed?
    private let format = AVAudioFormat(standardFormatWithSampleRate: 44_100, channels: 1)!

    init() {
        #if os(iOS) || os(tvOS)
        requestSession(active: mix.canPlay)
        #endif

        for player in players {
            engine.attach(player)
            engine.connect(player, to: engine.mainMixerNode, format: format)
        }
        for player in ambientPlayers {
            engine.attach(player)
            engine.connect(player, to: engine.mainMixerNode, format: format)
        }
        applyMix()
        prepareMusic()
        for cue in PlaceholderAudioCue.allCases { buffers[cue] = makeBuffer(for: cue) }
        #if !(os(iOS) || os(tvOS))
        try? engine.start()
        #endif
        #if os(iOS) || os(tvOS)
        interruptionObserver = NotificationCenter.default.addObserver(
            forName: AVAudioSession.interruptionNotification, object: AVAudioSession.sharedInstance(), queue: .main
        ) { [weak self] notification in
            guard let self,
                  let raw = notification.userInfo?[AVAudioSessionInterruptionTypeKey] as? UInt,
                  let type = AVAudioSession.InterruptionType(rawValue: raw) else { return }
            switch type {
            case .began:
                self.mix.interruptionBegan()
                self.stopAll()
                self.engine.pause()
                self.sessionGate.invalidate()
                self.requestSession(active: false)
            case .ended:
                let rawOptions = notification.userInfo?[AVAudioSessionInterruptionOptionKey] as? UInt ?? 0
                self.mix.interruptionEnded(shouldResume: AVAudioSession.InterruptionOptions(rawValue: rawOptions).contains(.shouldResume))
                self.requestSession(active: self.mix.canPlay)
            @unknown default: break
            }
        }
        #endif
    }

    deinit {
        #if os(iOS) || os(tvOS)
        if let interruptionObserver { NotificationCenter.default.removeObserver(interruptionObserver) }
        #endif
    }

    func stopEffects() {
        for player in players { player.stop() }
        budget.reset()
    }

    private func stopAmbience() {
        for player in ambientPlayers { player.stop() }
        crossfade.reset()
        currentBed = nil
    }

    func stopAll() {
        stopEffects()
        stopAmbience()
    }

    private var sessionReady: Bool {
        #if os(iOS) || os(tvOS)
        return sessionGate.ready
        #else
        return true
        #endif
    }

    func play(_ cue: PlaceholderAudioCue) {
        guard sessionReady, mix.canPlay, mix.effects > 0, let buffer = buffers[cue] else { return }
        if !engine.isRunning { try? engine.start() }
        guard engine.isRunning else { return }
        let spec = PlaceholderToneSpec(cue)
        guard let index = budget.reserve(now: ProcessInfo.processInfo.systemUptime,
                                         duration: spec.duration, priority: cue.priority) else { return }
        let player = players[index]
        player.stop()
        player.scheduleBuffer(buffer, at: nil, options: [], completionHandler: nil)
        player.play()
    }

    /// Called from the scene on its owner thread; repeated calls never stack loops.
    func setAmbientBed(_ bed: AmbientBed) {
        guard sessionReady, mix.canPlay, mix.ambience > 0, let buffer = ambientBuffers[bed] else { return }
        if !engine.isRunning {
            stopAmbience()
            try? engine.start()
        }
        guard engine.isRunning else { return }
        if currentBed == bed, let slot = crossfade.currentSlot {
            if ambientPlayers[slot].isPlaying { return }
            stopAmbience()
        }
        let slot = crossfade.begin()
        let player = ambientPlayers[slot]
        player.stop()
        applyAmbientGains()
        player.scheduleBuffer(buffer, at: nil, options: .loops, completionHandler: nil)
        player.play()
        currentBed = bed
    }

    /// Render title first, then the other original scores. No file IO or
    /// synthesis happens on the render tick or blocks title interaction.
    private func prepareMusic() {
        Self.musicQueue.async { [weak self] in
            for bed in AmbientBed.allCases {
                guard self != nil else { return }
                let pcm = ArcadeMusic.score(for: bed).render()
                DispatchQueue.main.async { [weak self] in
                    guard let self, !pcm.isEmpty,
                          let buffer = AVAudioPCMBuffer(pcmFormat: self.format, frameCapacity: AVAudioFrameCount(pcm.count)),
                          let destination = buffer.floatChannelData?[0] else { return }
                    buffer.frameLength = AVAudioFrameCount(pcm.count)
                    pcm.withUnsafeBufferPointer { source in
                        if let base = source.baseAddress { destination.update(from: base, count: pcm.count) }
                    }
                    self.ambientBuffers[bed] = buffer
                }
            }
        }
    }

    private func makeBuffer(for cue: PlaceholderAudioCue) -> AVAudioPCMBuffer? {
        let spec = PlaceholderToneSpec(cue)
        let frameCount = AVAudioFrameCount(spec.duration * spec.sampleRate)
        guard let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frameCount) else {
            return nil
        }
        buffer.frameLength = frameCount

        guard let samples = buffer.floatChannelData?[0] else {
            return nil
        }

        for frame in 0..<Int(frameCount) {
            let t = Double(frame) / spec.sampleRate
            let envelope = ArcadeToneEnvelope.gain(time: t, duration: spec.duration)
            let primary = sin(2.0 * Double.pi * spec.frequency * t)
            let secondary = sin(2.0 * Double.pi * spec.frequency * spec.harmonicRatio * t) * 0.35
            samples[frame] = Float((primary + secondary) * spec.amplitude * envelope)
        }

        return buffer
    }


}

private extension PlaceholderAudioCue {
    var priority: Int {
        switch self {
        case .playerShot, .rapidShot, .spreadShot: return 0
        case .enemyRemoved: return 1
        default: return 2
        }
    }
}

private struct PlaceholderToneSpec {
    let frequency: Double
    let harmonicRatio: Double
    let duration: Double
    let amplitude: Double
    let sampleRate: Double = 44_100

    init(_ cue: PlaceholderAudioCue) {
        switch cue {
        case .playerShot:
            frequency = 880
            harmonicRatio = 1.5
            duration = 0.055
            amplitude = 0.18
        case .rapidShot:
            frequency = 1120
            harmonicRatio = 1.5
            duration = 0.045
            amplitude = 0.17
        case .spreadShot:
            frequency = 460
            harmonicRatio = 2.4
            duration = 0.09
            amplitude = 0.19
        case .launch:
            frequency = 520
            harmonicRatio = 2.0
            duration = 0.24
            amplitude = 0.20
        case .routeSelected:
            frequency = 690
            harmonicRatio = 1.5
            duration = 0.10
            amplitude = 0.16
        case .enemyRemoved:
            frequency = 260
            harmonicRatio = 2.0
            duration = 0.12
            amplitude = 0.22
        case .playerDamaged:
            frequency = 120
            harmonicRatio = 1.25
            duration = 0.18
            amplitude = 0.24
        case .rapidCollected:
            frequency = 820
            harmonicRatio = 2.0
            duration = 0.14
            amplitude = 0.18
        case .spreadCollected:
            frequency = 540
            harmonicRatio = 1.5
            duration = 0.18
            amplitude = 0.18
        case .shieldCollected:
            frequency = 390
            harmonicRatio = 2.5
            duration = 0.20
            amplitude = 0.18
        case .rapidExpired:
            frequency = 510
            harmonicRatio = 0.75
            duration = 0.14
            amplitude = 0.16
        case .spreadExpired:
            frequency = 300
            harmonicRatio = 0.75
            duration = 0.19
            amplitude = 0.16
        case .giftCollected:
            frequency = 660
            harmonicRatio = 2.25
            duration = 0.14
            amplitude = 0.20
        case .shieldUsed:
            frequency = 420
            harmonicRatio = 3.0
            duration = 0.16
            amplitude = 0.19
        case .runCompleted:
            frequency = 740
            harmonicRatio = 1.333
            duration = 0.28
            amplitude = 0.22
        case .runFailed:
            frequency = 150
            harmonicRatio = 0.75
            duration = 0.30
            amplitude = 0.24
        }
    }
}
#else
import FlybyNighterCore
enum PlaceholderAudioCue: Hashable, CaseIterable {
    case playerShot, rapidShot, spreadShot
    case launch, routeSelected
    case enemyRemoved
    case playerDamaged
    case giftCollected
    case rapidCollected, spreadCollected, shieldCollected, rapidExpired, spreadExpired
    case shieldUsed
    case runCompleted
    case runFailed
}

final class PlaceholderAudioPlayer {
    private(set) var mix = ArcadeAudioMix(enabled: false)
    var isEnabled: Bool {
        get { mix.enabled }
        set { mix.setEnabled(newValue) }
    }
    func cycleVolume(_ channel: ArcadeAudioChannel) { mix.cycle(channel) }
    func setLifecyclePaused(_ paused: Bool) { mix.lifecyclePaused = paused }
    func play(_ cue: PlaceholderAudioCue) {}
    func stopEffects() {}
    func stopAll() {}
    func advanceAmbience(deltaTime: Double) {}
    func setAmbientBed(_ bed: AmbientBed) {}
}
#endif
