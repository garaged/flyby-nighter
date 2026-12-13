import Foundation

public enum FlightThreatKind: Equatable, Sendable {
    case railWisp, sluiceBloom, mirrorKite, spindleLink, spindleAnchor
}

public enum FlightThreatPhase: Equatable, Sendable { case warning, active, recovery }

/// A world-aligned attack cycle. Offscreen warnings are restarted rather than
/// spent, so re-entering the viewport cannot cause an unannounced attack.
public struct FlightThreat: Equatable, Sendable {
    public let kind: FlightThreatKind
    public let direction: FireDirection
    public let partnerID: Int?
    public private(set) var phase: FlightThreatPhase = .warning
    public private(set) var phaseTime: Double = 0

    public init(_ kind: FlightThreatKind, facing: FireDirection, partnerID: Int? = nil) {
        self.kind = kind
        self.direction = facing
        self.partnerID = partnerID
    }

    public static let warningDuration = 1.3
    public var activeDuration: Double {
        switch kind {
        case .railWisp: return 0.9
        case .mirrorKite: return 1.5
        default: return 0.5
        }
    }

    public var isGuarding: Bool { kind == .mirrorKite && phase == .active }

    public var vector: Vector2 { direction.vector }

    public func blocks(_ velocity: Vector2) -> Bool {
        isGuarding && velocity.x * vector.x + velocity.y * vector.y < -0.001
    }

    public static let wispDistance = 126.0
    public var displacement: Vector2 {
        guard kind == .railWisp else { return Vector2() }
        let amount: Double
        switch phase {
        case .warning: amount = 0
        case .active: amount = min(1, phaseTime / activeDuration)
        case .recovery: amount = max(0, 1 - phaseTime / 1.8)
        }
        return Vector2(x: vector.x * amount * Self.wispDistance,
                       y: vector.y * amount * Self.wispDistance)
    }

    /// True exactly when the warned action commits. Excess time after a
    /// phase boundary is not charged to another phase in the same tick.
    @discardableResult
    mutating func advance(_ dt: Double, visible: Bool) -> Bool {
        guard kind != .spindleAnchor, dt.isFinite, dt >= 0 else { return false }
        if !visible && phase == .warning {
            phaseTime = 0
            return false
        }
        phaseTime += dt
        switch phase {
        case .warning where phaseTime + 1e-9 >= Self.warningDuration:
            phase = .active
            phaseTime = 0
            return true
        case .active where phaseTime + 1e-9 >= activeDuration:
            phase = .recovery
            phaseTime = 0
        case .recovery where phaseTime + 1e-9 >= 2.5:
            phase = .warning
            phaseTime = 0
        default: break
        }
        return false
    }
}

public struct FlightThreatCue: Equatable, Sendable, Identifiable {
    public let id: Int
    public let kind: FlightThreatKind
    public let from: Vector2
    public let to: Vector2
    public let energized: Bool

    func reaches(_ point: Vector2, radius: Double) -> Bool {
        let dx = to.x - from.x, dy = to.y - from.y
        let extent = dx * dx + dy * dy
        let fraction = extent > 0 ? max(0, min(1, ((point.x - from.x) * dx + (point.y - from.y) * dy) / extent)) : 0
        let nearest = Vector2(x: from.x + dx * fraction, y: from.y + dy * fraction)
        return nearest.distanceSquared(to: point) <= (radius + 6) * (radius + 6)
    }
}
