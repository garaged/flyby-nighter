import Foundation

/// Logical gameplay viewport in fixed world coordinates. This translates
/// world positions only; screen scaling remains the responsibility of FlightCamera.
public struct WorldViewport: Equatable, Sendable {
    public let origin: Vector2
    public let size: Vector2

    public init?(origin: Vector2, size: Vector2) {
        guard origin.x.isFinite, origin.y.isFinite, size.x.isFinite, size.y.isFinite,
              size.x > 0, size.y > 0, (origin.x + size.x).isFinite,
              (origin.y + size.y).isFinite else { return nil }
        self.origin = origin
        self.size = size
    }

    public func worldPoint(for local: Vector2) -> Vector2 {
        Vector2(x: origin.x + local.x, y: origin.y + local.y)
    }

    public func localPoint(for world: Vector2) -> Vector2 {
        Vector2(x: world.x - origin.x, y: world.y - origin.y)
    }

    /// Conservative viewport culling for a circle and nonnegative padding.
    public func intersects(center: Vector2, radius: Double, padding: Double = 0) -> Bool {
        guard center.x.isFinite, center.y.isFinite, radius.isFinite, radius >= 0,
              padding.isFinite, padding >= 0, (radius + padding).isFinite else { return false }
        let inset = radius + padding
        let local = localPoint(for: center)
        return local.x >= -inset && local.x <= size.x + inset &&
               local.y >= -inset && local.y <= size.y + inset
    }
}
