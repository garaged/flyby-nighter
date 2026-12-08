import Foundation

/// SPEC-0048: stable logical flight-space classes selected at the start of a
/// run or safely resized during play. Geometry, input and spawn coordinates
/// use the same rectangle; active world positions are never teleported.
public enum FlightSpace: Int, CaseIterable, Sendable {
    case compact = 400
    case medium = 800
    case wide = 1200
    case panoramic = 1600

    public var width: Double { Double(rawValue) }
    public var height: Double { 600 }
    public var size: Vector2 { Vector2(x: width, y: height) }

    public static func select(viewSize: Vector2) -> FlightSpace {
        guard viewSize.x.isFinite, viewSize.y.isFinite,
              viewSize.x > 0, viewSize.y > 0 else { return .compact }
        let ideal = viewSize.x / viewSize.y * 600
        guard ideal.isFinite else { return .panoramic }
        return allCases.min { abs($0.width - ideal) < abs($1.width - ideal) } ?? .compact
    }

    /// Keep the M9 content and speed contracts, extending real horizontal
    /// movement and introducing content at the same inset from the new edge.
    /// The base configuration is always the canonical 400-point definition.
    public func configuration(from base: GameConfig) -> GameConfig {
        var result = base
        result.flightSpace = self
        let extra = width - FlightSpace.compact.width
        result.playableBounds.maxX += extra
        result.initialPlayerPosition.x += extra * 0.35
        for i in result.initialContent.enemies.indices {
            result.initialContent.enemies[i].position.x += extra
        }
        for i in result.initialContent.gifts.indices {
            result.initialContent.gifts[i].position.x += extra
        }
        for i in result.initialContent.obstacles.indices {
            result.initialContent.obstacles[i].position.x += extra
        }
        return result
    }

    /// A wider field changes reaction time and combat opportunities. Do not
    /// compare its scores to the original M9 records or other flight widths.
    public var scoringVersion: String { "m11-flight-v2-\(rawValue)" }
    public static let mixedScoringVersion = "m11-flight-v2-adaptive"
}
