import Foundation

/// SPEC-0052: independent, bounded mixer levels and orthogonal playback gates.
/// Volume changes do not reset the other channel or override master mute.
enum ArcadeAudioChannel: CaseIterable {
    case ambience, effects
}

struct ArcadeAudioMix: Equatable {
    private(set) var ambience = 50
    private(set) var effects = 100
    var enabled = true
    var lifecyclePaused = false
    var interrupted = false
    var resumeRequiresConsent = false

    var canPlay: Bool { enabled && !lifecyclePaused && !interrupted && !resumeRequiresConsent }

    mutating func interruptionBegan() { interrupted = true }

    mutating func interruptionEnded(shouldResume: Bool) {
        interrupted = false
        resumeRequiresConsent = !shouldResume
    }

    mutating func setEnabled(_ value: Bool) {
        enabled = value
        if value && !interrupted { resumeRequiresConsent = false }
    }

    func level(for channel: ArcadeAudioChannel) -> Int {
        switch channel {
        case .ambience: return ambience
        case .effects: return effects
        }
    }

    mutating func cycle(_ channel: ArcadeAudioChannel) {
        let next = (level(for: channel) + 25) % 125
        switch channel {
        case .ambience: ambience = next
        case .effects: effects = next
        }
    }
}
