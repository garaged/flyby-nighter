import Foundation

public enum RelayWardenPhase: Equatable, Sendable {
    case warning
    case pulse
    case interval
    case vulnerable
    case defeated
}

public enum RelayWardenEvent: Equatable, Sendable {
    case warning(lane: Int)
    case pulse(lane: Int)
    case opening
    case blocked
    case damaged(remaining: Int)
    case defeated
}

/// Core-owned, fixed-duration encounter state. Timing must be driven by the
/// gameplay clock, so a paused game simply does not advance this value.
public struct RelayWarden: Equatable, Sendable {
    public static let warningDuration = 1.2
    public static let pulseDuration = 0.5
    public static let intervalDuration = 0.8
    public static let openingDuration = 2.5
    public static let maximumDelta = 60.0

    public private(set) var phase: RelayWardenPhase = .warning
    public private(set) var timeRemaining = RelayWarden.warningDuration
    public private(set) var health: Int
    public let maximumHealth: Int
    public private(set) var lane: Int = 0
    private var attacksRemaining = 1
    private var nextLane = 1
    private let opensWithTwoPulses: Bool

    public init(health: Int = 6, opensWithTwoPulses: Bool = false) {
        self.opensWithTwoPulses = opensWithTwoPulses
        self.attacksRemaining = opensWithTwoPulses ? 2 : 1
        let safeHealth = max(2, min(100, health))
        self.health = safeHealth
        self.maximumHealth = safeHealth
    }

    /// First visible warning is emitted at encounter start exactly once by
    /// the caller, before the first call to advance.
    public var initialEvent: RelayWardenEvent { .warning(lane: 0) }

    /// Excessive, negative or nonfinite elapsed time is rejected, preventing
    /// unbounded work and silent clock jumps after a lifecycle interruption.
    @discardableResult
    public mutating func advance(_ delta: TimeInterval) -> [RelayWardenEvent] {
        guard delta.isFinite, delta >= 0, delta <= Self.maximumDelta,
              phase != .defeated else { return [] }
        var remaining = delta
        var events: [RelayWardenEvent] = []
        while remaining >= timeRemaining {
            remaining -= timeRemaining
            switch phase {
            case .warning:
                phase = .pulse
                timeRemaining = Self.pulseDuration
                events.append(.pulse(lane: lane))
            case .pulse:
                attacksRemaining -= 1
                if attacksRemaining > 0 {
                    phase = .interval
                    timeRemaining = Self.intervalDuration
                } else {
                    phase = .vulnerable
                    timeRemaining = Self.openingDuration
                    events.append(.opening)
                }
            case .interval:
                lane = nextLane
                nextLane = 1 - nextLane
                phase = .warning
                timeRemaining = Self.warningDuration
                events.append(.warning(lane: lane))
            case .vulnerable:
                lane = nextLane
                nextLane = 1 - nextLane
                attacksRemaining = opensWithTwoPulses || health * 2 <= maximumHealth ? 2 : 1
                phase = .warning
                timeRemaining = Self.warningDuration
                events.append(.warning(lane: lane))
            case .defeated:
                return events
            }
        }
        timeRemaining -= remaining
        return events
    }

    /// One hit represents an already validated projectile contact. Damage is
    /// accepted only during an opening and the terminal event occurs once.
    @discardableResult
    public mutating func hit() -> [RelayWardenEvent] {
        guard phase != .defeated else { return [] }
        guard phase == .vulnerable else { return [.blocked] }
        health -= 1
        if health == 0 {
            phase = .defeated
            timeRemaining = 0
            return [.damaged(remaining: 0), .defeated]
        }
        return [.damaged(remaining: health)]
    }
}
