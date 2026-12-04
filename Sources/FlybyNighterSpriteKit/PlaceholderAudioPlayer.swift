#if canImport(AVFoundation)
import AVFoundation
import Foundation
import FlybyNighterCore

enum PlaceholderAudioCue: Hashable, CaseIterable {
    case playerShot
    case enemyRemoved
    case playerDamaged
    case giftCollected
    case rapidCollected, spreadCollected, shieldCollected, powerExpired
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
            if !mix.canPlay { stopAll() }
            #if os(iOS) || os(tvOS)
            if mix.canPlay { try? AVAudioSession.sharedInstance().setActive(true) }
            #endif
        }
    }

    func cycleVolume(_ channel: ArcadeAudioChannel) {
        mix.cycle(channel)
        applyMix()
    }

    func setLifecyclePaused(_ paused: Bool) {
        mix.lifecyclePaused = paused
        if paused { stopAll() }
    }

    private func applyMix() {
        ambience.volume = Float(mix.ambience) / 100
        for player in players { player.volume = Float(mix.effects) / 100 }
        if mix.ambience == 0 {
            ambience.stop()
            currentBed = nil
        }
        if mix.effects == 0 {
            for player in players { player.stop() }
            budget.reset()
        }
    }

    #if os(iOS) || os(tvOS)
    private var interruptionObserver: NSObjectProtocol?
    #endif

    private let engine = AVAudioEngine()
    private let players = (0..<8).map { _ in AVAudioPlayerNode() }
    private var budget = AudioVoiceBudget(capacity: 8)
    private var buffers: [PlaceholderAudioCue: AVAudioPCMBuffer] = [:]
    private let ambience = AVAudioPlayerNode()
    private var ambientBuffers: [AmbientBed: AVAudioPCMBuffer] = [:]
    private var currentBed: AmbientBed?
    private let format = AVAudioFormat(standardFormatWithSampleRate: 44_100, channels: 1)!

    init() {
        #if os(iOS) || os(tvOS)
        let session = AVAudioSession.sharedInstance()
        try? session.setCategory(.ambient, mode: .default, options: [.mixWithOthers])
        try? session.setActive(true)
        #endif

        for player in players {
            engine.attach(player)
            engine.connect(player, to: engine.mainMixerNode, format: format)
        }
        engine.attach(ambience)
        engine.connect(ambience, to: engine.mainMixerNode, format: format)
        applyMix()
        for bed in AmbientBed.allCases { ambientBuffers[bed] = makeAmbientBuffer(for: bed) }
        for cue in PlaceholderAudioCue.allCases { buffers[cue] = makeBuffer(for: cue) }
        try? engine.start()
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
            case .ended:
                let rawOptions = notification.userInfo?[AVAudioSessionInterruptionOptionKey] as? UInt ?? 0
                self.mix.interruptionEnded(shouldResume: AVAudioSession.InterruptionOptions(rawValue: rawOptions).contains(.shouldResume))
                if self.mix.canPlay { try? AVAudioSession.sharedInstance().setActive(true) }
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

    func stopAll() {
        for player in players { player.stop() }
        ambience.stop()
        currentBed = nil
        budget.reset()
    }

    func play(_ cue: PlaceholderAudioCue) {
        guard mix.canPlay, mix.effects > 0, let buffer = buffers[cue] else { return }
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
        guard mix.canPlay, mix.ambience > 0, let buffer = ambientBuffers[bed] else { return }
        if currentBed == bed && ambience.isPlaying && engine.isRunning { return }
        ambience.stop()
        currentBed = nil
        if !engine.isRunning { try? engine.start() }
        guard engine.isRunning else { return }
        ambience.scheduleBuffer(buffer, at: nil, options: .loops, completionHandler: nil)
        ambience.play()
        currentBed = bed
    }

    private func makeAmbientBuffer(for bed: AmbientBed) -> AVAudioPCMBuffer? {
        let count = AVAudioFrameCount(format.sampleRate * 4)
        guard let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: count),
              let samples = buffer.floatChannelData?[0] else { return nil }
        buffer.frameLength = count
        for frame in 0..<Int(count) {
            samples[frame] = Float(bed.sample(at: Double(frame) / format.sampleRate))
        }
        return buffer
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
            let envelope = Self.envelope(time: t, duration: spec.duration)
            let primary = sin(2.0 * Double.pi * spec.frequency * t)
            let secondary = sin(2.0 * Double.pi * spec.frequency * spec.harmonicRatio * t) * 0.35
            samples[frame] = Float((primary + secondary) * spec.amplitude * envelope)
        }

        return buffer
    }

    private static func envelope(time: Double, duration: Double) -> Double {
        let attack = 0.01
        let release = 0.06

        if time < attack {
            return time / attack
        }

        let remaining = max(0, duration - time)
        if remaining < release {
            return remaining / release
        }

        let decayProgress = min(1, (time - attack) / max(0.001, duration - attack - release))
        return 1.0 - 0.45 * decayProgress
    }
}

private extension PlaceholderAudioCue {
    var priority: Int {
        switch self {
        case .playerShot: return 0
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
        case .powerExpired:
            frequency = 300
            harmonicRatio = 0.75
            duration = 0.14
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
    case playerShot
    case enemyRemoved
    case playerDamaged
    case giftCollected
    case rapidCollected, spreadCollected, shieldCollected, powerExpired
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
    func stopAll() {}
    func setAmbientBed(_ bed: AmbientBed) {}
}
#endif
