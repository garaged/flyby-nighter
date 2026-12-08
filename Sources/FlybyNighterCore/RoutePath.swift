import Foundation

/// An immutable local frame sampled from a route. It is for placement and
/// orientation only: world-space terrain remains authoritative for collision.
public struct RouteFrame: Equatable, Sendable {
    public let origin: Vector2
    public let tangent: Vector2
    public let normal: Vector2

    public func worldPoint(along: Double, across: Double) -> Vector2 {
        Vector2(x: origin.x + tangent.x * along + normal.x * across,
                y: origin.y + tangent.y * along + normal.y * across)
    }

    public func localPoint(for world: Vector2) -> Vector2 {
        let dx = world.x - origin.x
        let dy = world.y - origin.y
        return Vector2(x: dx * tangent.x + dy * tangent.y,
                       y: dx * normal.x + dy * normal.y)
    }

    public func worldVector(along: Double, across: Double) -> Vector2 {
        Vector2(x: tangent.x * along + normal.x * across,
                y: tangent.y * along + normal.y * across)
    }
}

public enum RoutePathError: Error, Equatable {
    case invalidPointCount
    case invalidTurnLimit
    case nonFinitePoint(index: Int)
    case invalidSegment(index: Int)
    case turnTooSharp(index: Int)
}

/// Bounded piecewise-linear centerline parameterized by cumulative world
/// distance. Position is continuous at joins; direction is right-continuous.
/// Authors must use intermediate points to bound changes in travel direction.
public struct RoutePath: Equatable, Sendable {
    public static let maximumPoints = 1024
    private let points: [Vector2]
    private let distances: [Double]
    private let tangents: [Vector2]
    public let length: Double

    public init(points: [Vector2], maximumTurnRadians: Double = .pi / 2) throws {
        guard (2...Self.maximumPoints).contains(points.count) else {
            throw RoutePathError.invalidPointCount
        }
        guard maximumTurnRadians.isFinite, maximumTurnRadians >= 0,
              maximumTurnRadians <= .pi else {
            throw RoutePathError.invalidTurnLimit
        }
        for (index, point) in points.enumerated() {
            guard point.x.isFinite, point.y.isFinite else {
                throw RoutePathError.nonFinitePoint(index: index)
            }
        }
        var distances = [0.0]
        var tangents: [Vector2] = []
        var distance = 0.0
        for index in 0..<(points.count - 1) {
            let dx = points[index + 1].x - points[index].x
            let dy = points[index + 1].y - points[index].y
            let segmentLength = hypot(dx, dy)
            guard segmentLength.isFinite, segmentLength > 0,
                  (distance + segmentLength).isFinite,
                  distance + segmentLength > distance else {
                throw RoutePathError.invalidSegment(index: index)
            }
            let tangent = Vector2(x: dx / segmentLength, y: dy / segmentLength)
            if let previous = tangents.last {
                let dot = max(-1.0, min(1.0, previous.x * tangent.x + previous.y * tangent.y))
                guard acos(dot) <= maximumTurnRadians + 1e-12 else {
                    throw RoutePathError.turnTooSharp(index: index)
                }
            }
            distance += segmentLength
            distances.append(distance)
            tangents.append(tangent)
        }
        self.points = points
        self.distances = distances
        self.tangents = tangents
        self.length = distance
    }

    /// Progress values at every crossed seam, including both endpoints.
    public func breakpoints(from start: Double, through end: Double) -> [Double]? {
        guard start.isFinite, end.isFinite, start >= 0, start <= end, end <= length else { return nil }
        if start == end { return [start] }
        return [start] + distances.dropFirst().dropLast().filter { $0 > start && $0 < end } + [end]
    }

    /// Samples each crossed seam in travel order. Swept collision must use
    /// these subsegments: a straight chord across a turn can cut through walls.
    public func frames(from start: Double, through end: Double) -> [RouteFrame]? {
        guard let positions = breakpoints(from: start, through: end) else { return nil }
        return positions.compactMap { frame(at: $0) }
    }

    /// Returns nil outside the route; callers must explicitly choose how to
    /// handle completion rather than silently extrapolating a path.
    public func frame(at progress: Double) -> RouteFrame? {
        guard progress.isFinite, progress >= 0, progress <= length else { return nil }
        var low = 0
        var high = tangents.count
        while low + 1 < high {
            let middle = (low + high) / 2
            if distances[middle] <= progress { low = middle } else { high = middle }
        }
        let index = low
        let t = (progress - distances[index]) / (distances[index + 1] - distances[index])
        let a = points[index]
        let b = points[index + 1]
        // Return authored endpoints exactly at seams, avoiding cumulative drift.
        let origin: Vector2
        if t == 0 { origin = a }
        else if t == 1 { origin = b }
        else { origin = Vector2(x: a.x + (b.x - a.x) * t, y: a.y + (b.y - a.y) * t) }
        let tangent = tangents[index]
        return RouteFrame(origin: origin, tangent: tangent,
                          normal: Vector2(x: -tangent.y, y: tangent.x))
    }
}
