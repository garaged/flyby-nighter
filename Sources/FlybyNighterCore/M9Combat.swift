import Foundation

/// A discrete aim independent of movement. Forward remains the neutral input.
public enum FireDirection: String, CaseIterable, Equatable, Sendable {
    case forward, up, backward, down

    public var vector: Vector2 {
        switch self {
        case .forward: return Vector2(x: 1)
        case .up: return Vector2(y: 1)
        case .backward: return Vector2(x: -1)
        case .down: return Vector2(y: -1)
        }
    }

    public static func fromDrag(_ delta: Vector2, deadZone: Double = 18) -> Self {
        guard delta.x.isFinite, delta.y.isFinite,
              max(abs(delta.x), abs(delta.y)) >= max(1, deadZone) else { return .forward }
        if abs(delta.x) >= abs(delta.y) { return delta.x >= 0 ? .forward : .backward }
        return delta.y >= 0 ? .up : .down
    }

    public func projectileVelocities(speed: Double, spread: Bool) -> [Vector2] {
        let axis = vector
        let forward = Vector2(x: axis.x * speed, y: axis.y * speed)
        guard spread else { return [forward] }
        let side = speed * 0.25
        return [forward,
                Vector2(x: forward.x - axis.y * side, y: forward.y + axis.x * side),
                Vector2(x: forward.x + axis.y * side, y: forward.y - axis.x * side)]
    }
}

/// Last pressed active direction wins; releasing it restores the previous direction.
public struct AimKeyState: Equatable, Sendable {
    private var directions: [FireDirection] = []
    public init() {}
    public var direction: FireDirection { directions.last ?? .forward }
    public mutating func press(_ direction: FireDirection) {
        directions.removeAll { $0 == direction }
        directions.append(direction)
    }
    public mutating func release(_ direction: FireDirection) {
        directions.removeAll { $0 == direction }
    }
    public mutating func reset() { directions.removeAll() }
}

/// Frame-to-tick adapter. Input is sample-and-held for all ticks in this frame.
/// Excess elapsed wall time is intentionally discarded after an interruption.
public struct FixedStepDriver: Equatable, Sendable {
    public static let tick = 1.0 / 60.0
    public static let maximumFrame = 0.25
    private var accumulator = 0.0

    public init() {}
    public mutating func reset() { accumulator = 0 }

    public mutating func advance(game: inout FlybyNighterGame, frameDelta: TimeInterval,
                                 input: GameInput) -> [GameEvent] {
        guard frameDelta.isFinite, frameDelta >= 0 else { return [] }
        accumulator += min(frameDelta, Self.maximumFrame)
        var events: [GameEvent] = []
        while accumulator + 1e-12 >= Self.tick {
            accumulator = max(0, accumulator - Self.tick)
            events += game.update(deltaTime: Self.tick, input: input)
            if game.state.runState != .playing {
                reset()
                break
            }
        }
        return events
    }
}

public extension Vector2 {
    /// Swept circle test in relative coordinates, including a stationary target.
    static func sweptCircleHit(from start: Vector2, to end: Vector2,
                               targetFrom targetStart: Vector2, targetTo targetEnd: Vector2,
                               radius: Double) -> Bool {
        let a = Vector2(x: start.x - targetStart.x, y: start.y - targetStart.y)
        let b = Vector2(x: end.x - targetEnd.x, y: end.y - targetEnd.y)
        let dx = b.x - a.x
        let dy = b.y - a.y
        let lengthSquared = dx * dx + dy * dy
        let t = lengthSquared > 0 ? min(1, max(0, -(a.x * dx + a.y * dy) / lengthSquared)) : 0
        let closest = Vector2(x: a.x + dx * t, y: a.y + dy * t)
        return closest.distanceSquared(to: Vector2()) <= radius * radius
    }
}

public extension EnemyState {
    /// Attack cues are derived from the same timers that drive simulation.
    var isTelegraphing: Bool {
        guard isActive, !isRemoved else { return false }
        if kind == .needler { return approachWarningRemaining > 0 }
        return fireInterval != nil && fireCooldownRemaining > 0 && fireCooldownRemaining <= 0.55
    }
}

public extension ObstacleState {
    func isWarning(elapsedTime: TimeInterval) -> Bool {
        guard kind == .pulseGate, pulsePeriod > 0, !isDangerous(elapsedTime: elapsedTime) else { return false }
        let phase = (elapsedTime + pulsePhaseOffset).truncatingRemainder(dividingBy: pulsePeriod)
        return pulsePeriod - phase <= 0.35
    }
}
