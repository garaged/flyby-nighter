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
