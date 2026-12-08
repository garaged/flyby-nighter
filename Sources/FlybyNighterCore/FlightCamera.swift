import Foundation

/// Uniform, invertible projection between route-world and view coordinates.
/// Coordinates use the same upward-positive convention on both sides; platform
/// adapters must convert their own view origin before applying this transform.
public struct FlightCamera: Equatable, Sendable {
    public let worldOrigin: Vector2
    public let scale: Double
    public let viewOrigin: Vector2

    /// Fits the complete world rectangle without distorting it. A caller can
    /// choose a wider world rectangle for landscape while keeping simulation
    /// configuration separate from the presentation transform.
    public init?(worldOrigin: Vector2, worldSize: Vector2, viewSize: Vector2) {
        guard worldOrigin.x.isFinite, worldOrigin.y.isFinite,
              worldSize.x.isFinite, worldSize.y.isFinite,
              viewSize.x.isFinite, viewSize.y.isFinite,
              worldSize.x > 0, worldSize.y > 0, viewSize.x > 0, viewSize.y > 0 else { return nil }
        let scale = min(viewSize.x / worldSize.x, viewSize.y / worldSize.y)
        guard scale.isFinite, scale > 0 else { return nil }
        let x = (viewSize.x - worldSize.x * scale) / 2
        let y = (viewSize.y - worldSize.y * scale) / 2
        guard x.isFinite, y.isFinite else { return nil }
        self.worldOrigin = worldOrigin
        self.scale = scale
        self.viewOrigin = Vector2(x: x, y: y)
    }

    public func viewPoint(for world: Vector2) -> Vector2 {
        Vector2(x: (world.x - worldOrigin.x) * scale + viewOrigin.x,
                y: (world.y - worldOrigin.y) * scale + viewOrigin.y)
    }

    /// Vectors are scaled but never translated; use these for movement and aim.
    public func viewVector(for world: Vector2) -> Vector2 {
        Vector2(x: world.x * scale, y: world.y * scale)
    }

    public func worldVector(for view: Vector2) -> Vector2 {
        Vector2(x: view.x / scale, y: view.y / scale)
    }

    public func worldPoint(for view: Vector2) -> Vector2 {
        Vector2(x: (view.x - viewOrigin.x) / scale + worldOrigin.x,
                y: (view.y - viewOrigin.y) / scale + worldOrigin.y)
    }
}
