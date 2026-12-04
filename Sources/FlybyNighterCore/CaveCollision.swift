import Foundation

/// Earliest contact with a floor or ceiling polyline, expressed as a fraction
/// of the proposed movement. This is geometry only; damage and recovery belong
/// to the simulation. Callers must separately reject movement beyond the
/// authored profile domain.
public struct CaveContact: Equatable, Sendable {
    public enum Boundary: Equatable, Sendable { case floor, ceiling, island }
    public let fraction: Double
    public let boundary: Boundary
    public let segmentIndex: Int
}

public extension CaveProfile {
    func containsPoint(_ point: Vector2) -> Bool {
        guard point.y.isFinite, let opening = opening(at: point.x) else { return false }
        return point.y > opening.floor && point.y < opening.ceiling &&
            !islands.contains { $0.contains(point) }
    }

    func containsCircle(at point: Vector2, radius: Double) -> Bool {
        radius.isFinite && radius >= 0 && containsPoint(point) &&
            firstContact(from: point, to: point, radius: radius) == nil
    }

    func firstContact(from start: Vector2, to end: Vector2, radius: Double) -> CaveContact? {
        guard start.x.isFinite, start.y.isFinite, end.x.isFinite, end.y.isFinite,
              radius.isFinite, radius >= 0 else { return nil }
        var best: CaveContact?
        let lower = min(start.x, end.x) - radius
        let upper = max(start.x, end.x) + radius
        for i in 0..<(sections.count - 1) {
            let a = sections[i], b = sections[i + 1]
            if b.x < lower { continue }
            if a.x > upper { break }
            for boundary in [CaveContact.Boundary.floor, .ceiling] {
                let p = Vector2(x: a.x, y: boundary == .floor ? a.floor : a.ceiling)
                let q = Vector2(x: b.x, y: boundary == .floor ? b.floor : b.ceiling)
                guard let t = Self.contactFraction(from: start, to: end, radius: radius, a: p, b: q) else { continue }
                // Stable iteration resolves equal contacts by segment, then floor.
                if best == nil || t < best!.fraction {
                    best = CaveContact(fraction: t, boundary: boundary, segmentIndex: i)
                }
            }
        }
        for (index, island) in islands.enumerated() {
            if island.maxX < lower { continue }
            if island.minX > upper { break }
            if island.contains(start) {
                if best == nil || best!.fraction > 0 {
                    best = CaveContact(fraction: 0, boundary: .island, segmentIndex: index)
                }
                continue
            }
            let corners = [
                Vector2(x: island.minX, y: island.minY),
                Vector2(x: island.maxX, y: island.minY),
                Vector2(x: island.maxX, y: island.maxY),
                Vector2(x: island.minX, y: island.maxY)
            ]
            for i in corners.indices {
                guard let t = Self.contactFraction(from: start, to: end, radius: radius,
                    a: corners[i], b: corners[(i + 1) % corners.count]) else { continue }
                if best == nil || t < best!.fraction {
                    best = CaveContact(fraction: t, boundary: .island, segmentIndex: index)
                }
            }
        }
        return best
    }

    private static func contactFraction(from s: Vector2, to e: Vector2, radius r: Double,
                                        a: Vector2, b: Vector2) -> Double? {
        let dx = b.x - a.x, dy = b.y - a.y
        let length = hypot(dx, dy)
        guard length.isFinite, length > 0 else { return nil }
        let ux = dx / length, uy = dy / length
        let sx = s.x - a.x, sy = s.y - a.y
        let vx = e.x - s.x, vy = e.y - s.y
        let along = sx * ux + sy * uy
        let across = -sx * uy + sy * ux
        let alongV = vx * ux + vy * uy
        let acrossV = -vx * uy + vy * ux
        guard along.isFinite, across.isFinite, alongV.isFinite, acrossV.isFinite else { return nil }
        var result: Double?
        func consider(_ t: Double) {
            if t.isFinite && t >= 0 && t <= 1 && (result == nil || t < result!) { result = t }
        }
        let closest = max(0, min(length, along))
        let offsetX = along - closest
        let distance = hypot(offsetX, across)
        if distance <= r {
            // A circle exactly touching a wall may move away or along it.
            // Overlap and movement into the wall still report immediate contact.
            let separatingSpeed = offsetX * alongV + across * acrossV
            let touching = r > 0 && distance >= r - 1e-9 * max(1, r)
            if touching && (alongV != 0 || acrossV != 0) && separatingSpeed >= 0 { return nil }
            return 0
        }
        if acrossV != 0 {
            for side in [-r, r] {
                let t = (side - across) / acrossV
                let projection = along + alongV * t
                if projection >= 0 && projection <= length { consider(t) }
            }
        }
        let velocitySquared = alongV * alongV + acrossV * acrossV
        if velocitySquared > 0 && velocitySquared.isFinite {
            for endpoint in [0.0, length] {
                let x = along - endpoint
                let dot = x * alongV + across * acrossV
                let c = x * x + across * across - r * r
                let discriminant = dot * dot - velocitySquared * c
                if discriminant >= 0 && discriminant.isFinite {
                    consider((-dot - sqrt(discriminant)) / velocitySquared)
                }
            }
        }
        return result
    }
}
