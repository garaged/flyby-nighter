import Foundation

/// Shared arena geometry for the simulation and SpriteKit. The route camera
/// holds at the encounter, so these coordinates also fit the compact viewport.
public enum RelayWardenArena {
    public static let core = Vector2(x: 290, y: 300)
    public static let coreRadius = 26.0
    public static let laneHalfWidth = 118.0
    public static let laneHalfHeight = 24.0

    public static func laneCenter(_ lane: Int) -> Vector2 {
        Vector2(x: 166, y: lane == 0 ? 175 : 425)
    }

    static func contains(player: Vector2, radius: Double, lane: Int) -> Bool {
        CollisionBox(halfWidth: laneHalfWidth, halfHeight: laneHalfHeight)
            .contains(circleCenter: player, circleRadius: radius, boxCenter: laneCenter(lane))
    }
}

/// A distinct two-axis arena layout on the same encounter lifecycle.
public enum RelayArenaStyle: Equatable, Sendable {
    case ember, crown

    public var core: Vector2 { self == .crown ? Vector2(x: 270, y: 382) : RelayWardenArena.core }
    public var opensWithTwoPulses: Bool { self == .crown }

    public func lane(_ index: Int) -> (center: Vector2, box: CollisionBox) {
        if self == .crown && index == 1 {
            return (Vector2(x: 190, y: 300), CollisionBox(halfWidth: 25, halfHeight: 156))
        }
        if self == .crown {
            return (Vector2(x: 164, y: 382), CollisionBox(halfWidth: 134, halfHeight: 24))
        }
        return (RelayWardenArena.laneCenter(index),
                CollisionBox(halfWidth: RelayWardenArena.laneHalfWidth,
                             halfHeight: RelayWardenArena.laneHalfHeight))
    }
}
