import Foundation

/// At most two loop slots, with a bounded, continuous crossfade. The scene
/// advances this presentation clock; gameplay simulation is independent.
struct AmbientCrossfade: Equatable {
    static let duration = 0.18
    private(set) var currentSlot: Int?
    private(set) var outgoingSlot: Int?
    private var elapsed = 0.0
    private var outgoingStartGain = 1.0

    var gains: [Double] {
        var values = [0.0, 0.0]
        guard let currentSlot else { return values }
        if let outgoingSlot {
            let fraction = min(1, elapsed / Self.duration)
            values[currentSlot] = fraction
            values[outgoingSlot] = outgoingStartGain * (1 - fraction)
        } else {
            values[currentSlot] = 1
        }
        return values
    }

    /// Reuse the quieter slot during an interrupted fade, preserving the
    /// audible portion of the previous bed rather than stacking voices.
    mutating func begin() -> Int {
        guard let currentSlot else {
            self.currentSlot = 0
            return 0
        }
        let oldGains = gains
        let keep = oldGains[0] > oldGains[1] ? 0 :
            (oldGains[1] > oldGains[0] ? 1 : currentSlot)
        outgoingSlot = keep
        outgoingStartGain = oldGains[keep]
        elapsed = 0
        self.currentSlot = 1 - keep
        return 1 - keep
    }

    /// Returns the outgoing slot when it must be stopped.
    mutating func advance(_ delta: Double) -> Int? {
        guard let outgoingSlot, delta.isFinite, delta > 0 else { return nil }
        elapsed = min(Self.duration, elapsed + delta)
        guard elapsed >= Self.duration else { return nil }
        self.outgoingSlot = nil
        return outgoingSlot
    }

    mutating func reset() { self = AmbientCrossfade() }
}

/// Continuous attack, decay and release even for very short shot samples.
enum ArcadeToneEnvelope {
    static func gain(time: Double, duration: Double) -> Double {
        guard time.isFinite, duration.isFinite, duration > 0, time >= 0, time <= duration else { return 0 }
        let attack = min(0.01, duration * 0.2)
        let release = min(0.06, duration * 0.5)
        let attackGain = min(1, time / attack)
        let decay = 1 - 0.45 * min(1, max(0, time - attack) / max(0.001, duration - attack))
        let releaseGain = min(1, (duration - time) / release)
        return attackGain * decay * releaseGain
    }
}
