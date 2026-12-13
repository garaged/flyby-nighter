import Foundation

public enum WorldTerrainSweepError: Error, Equatable { case invalidInput }

public enum WorldTerrainError: Error, Equatable {
    case invalidPolygonCount
    case invalidVertexCount(index: Int)
    case invalidVertex(polygon: Int, vertex: Int)
    case invalidEdge(polygon: Int, edge: Int)
    case selfIntersection(polygon: Int)
    case degeneratePolygon(index: Int)
}

/// An authored solid polygon in fixed world coordinates. Rendering must use
/// these same vertices, not a separate approximation of collision geometry.
public struct WorldSolid: Equatable, Sendable {
    public let vertices: [Vector2]
    public init(vertices: [Vector2]) { self.vertices = vertices }
}

public struct WorldTerrainContact: Equatable, Sendable {
    public let fraction: Double
    public let solidIndex: Int
    public let edgeIndex: Int
}

/// Validated bounded solid geometry. Empty space outside the solids is flyable;
/// callers own route-domain bounds and reachability checks.
public struct WorldTerrain: Equatable, Sendable {
    public static let maximumSolids = 256
    public static let maximumVerticesPerSolid = 128
    public let solids: [WorldSolid]

    public init(solids: [WorldSolid]) throws {
        guard solids.count <= Self.maximumSolids else { throw WorldTerrainError.invalidPolygonCount }
        for (polygon, solid) in solids.enumerated() {
            let vertices = solid.vertices
            guard (3...Self.maximumVerticesPerSolid).contains(vertices.count) else {
                throw WorldTerrainError.invalidVertexCount(index: polygon)
            }
            var area = 0.0
            for i in vertices.indices {
                let a = vertices[i]
                let b = vertices[(i + 1) % vertices.count]
                guard a.x.isFinite, a.y.isFinite else {
                    throw WorldTerrainError.invalidVertex(polygon: polygon, vertex: i)
                }
                let length = hypot(b.x - a.x, b.y - a.y)
                guard length.isFinite, length > 0 else {
                    throw WorldTerrainError.invalidEdge(polygon: polygon, edge: i)
                }
                area += a.x * b.y - b.x * a.y
            }
            guard area.isFinite, area != 0 else {
                throw WorldTerrainError.degeneratePolygon(index: polygon)
            }
            for i in vertices.indices {
                let a = vertices[i], b = vertices[(i + 1) % vertices.count]
                for j in (i + 1)..<vertices.count {
                    if j == i + 1 || (i == 0 && j == vertices.count - 1) { continue }
                    let c = vertices[j], d = vertices[(j + 1) % vertices.count]
                    if Self.segmentsIntersect(a, b, c, d) {
                        throw WorldTerrainError.selfIntersection(polygon: polygon)
                    }
                }
            }
        }
        self.solids = solids
    }

    /// Boundary counts as solid, including for zero-radius projectiles.
    public func contains(_ point: Vector2) -> Bool {
        guard point.x.isFinite, point.y.isFinite else { return false }
        return solids.contains { Self.contains(point, vertices: $0.vertices) }
    }

    /// Returns the earliest swept contact. Stable solid/edge order breaks ties.
    /// Invalid input is rejected with nil; consumers must validate inputs first.
    public func firstContact(from start: Vector2, to end: Vector2, radius: Double) -> WorldTerrainContact? {
        guard start.x.isFinite, start.y.isFinite, end.x.isFinite, end.y.isFinite,
              radius.isFinite, radius >= 0 else { return nil }
        var best: WorldTerrainContact?
        for (solidIndex, solid) in solids.enumerated() {
            let vertices = solid.vertices
            // An overlap starts at contact, but exact boundary contact needs
            // edge-level separating-motion handling shared with cave terrain.
            if Self.strictlyContains(start, vertices: vertices) {
                if best == nil || best!.fraction > 0 {
                    best = WorldTerrainContact(fraction: 0, solidIndex: solidIndex, edgeIndex: 0)
                }
                continue
            }
            for edgeIndex in vertices.indices {
                let a = vertices[edgeIndex]
                let b = vertices[(edgeIndex + 1) % vertices.count]
                guard let fraction = CaveProfile.contactFraction(from: start, to: end, radius: radius, a: a, b: b) else { continue }
                if best == nil || fraction < best!.fraction {
                    best = WorldTerrainContact(fraction: fraction, solidIndex: solidIndex, edgeIndex: edgeIndex)
                }
            }
        }
        return best
    }

    /// Sweeps a screen-relative position along the piecewise camera path.
    /// The returned fraction is relative to the entire tick, not a subsegment.
    /// Progress must be monotonic; invalid input throws instead of being
    /// mistaken for an unobstructed path.
    public func firstContact(along path: RoutePath, from startProgress: Double,
            through endProgress: Double, localStart: Vector2, localEnd: Vector2,
            radius: Double) throws -> Double? {
        guard localStart.x.isFinite, localStart.y.isFinite,
              localEnd.x.isFinite, localEnd.y.isFinite,
              radius.isFinite, radius >= 0,
              let positions = path.breakpoints(from: startProgress, through: endProgress) else {
            throw WorldTerrainSweepError.invalidInput
        }
        let span = endProgress - startProgress
        func sample(_ progress: Double, _ t: Double) -> Vector2? {
            guard let frame = path.frame(at: progress) else { return nil }
            let x = frame.origin.x + localStart.x * (1 - t) + localEnd.x * t
            let y = frame.origin.y + localStart.y * (1 - t) + localEnd.y * t
            guard x.isFinite, y.isFinite else { return nil }
            return Vector2(x: x, y: y)
        }
        if span == 0 {
            guard let start = sample(startProgress, 0), let end = sample(endProgress, 1) else {
                throw WorldTerrainSweepError.invalidInput
            }
            return firstContact(from: start, to: end, radius: radius)?.fraction
        }
        for i in 0..<(positions.count - 1) {
            let a = (positions[i] - startProgress) / span
            let b = (positions[i + 1] - startProgress) / span
            guard let start = sample(positions[i], a), let end = sample(positions[i + 1], b) else {
                throw WorldTerrainSweepError.invalidInput
            }
            if let contact = firstContact(from: start, to: end, radius: radius) {
                return a + (b - a) * contact.fraction
            }
        }
        return nil
    }

    private static func cross(_ a: Vector2, _ b: Vector2, _ c: Vector2) -> Double {
        (b.x - a.x) * (c.y - a.y) - (b.y - a.y) * (c.x - a.x)
    }

    private static func onSegment(_ p: Vector2, _ a: Vector2, _ b: Vector2) -> Bool {
        cross(a, b, p) == 0 && p.x >= min(a.x, b.x) && p.x <= max(a.x, b.x)
            && p.y >= min(a.y, b.y) && p.y <= max(a.y, b.y)
    }

    private static func segmentsIntersect(_ a: Vector2, _ b: Vector2, _ c: Vector2, _ d: Vector2) -> Bool {
        let abC = cross(a, b, c), abD = cross(a, b, d)
        let cdA = cross(c, d, a), cdB = cross(c, d, b)
        if !abC.isFinite || !abD.isFinite || !cdA.isFinite || !cdB.isFinite { return true }
        if abC == 0 && onSegment(c, a, b) { return true }
        if abD == 0 && onSegment(d, a, b) { return true }
        if cdA == 0 && onSegment(a, c, d) { return true }
        if cdB == 0 && onSegment(b, c, d) { return true }
        return (abC > 0) != (abD > 0) && (cdA > 0) != (cdB > 0)
    }

    private static func contains(_ point: Vector2, vertices: [Vector2]) -> Bool {
        for i in vertices.indices {
            if onSegment(point, vertices[i], vertices[(i + 1) % vertices.count]) { return true }
        }
        return strictlyContains(point, vertices: vertices)
    }

    private static func strictlyContains(_ point: Vector2, vertices: [Vector2]) -> Bool {
        var inside = false
        for i in vertices.indices {
            let a = vertices[i], b = vertices[(i + 1) % vertices.count]
            if onSegment(point, a, b) { return false }
            if (a.y > point.y) != (b.y > point.y) {
                let x = a.x + (point.y - a.y) * (b.x - a.x) / (b.y - a.y)
                if point.x < x { inside.toggle() }
            }
        }
        return inside
    }
}
