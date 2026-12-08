import Foundation

/// A cross section in route-world coordinates. Both boundaries are solid.
public struct CaveSection: Equatable, Sendable {
    public let x: Double
    public let floor: Double
    public let ceiling: Double

    public init(x: Double, floor: Double, ceiling: Double) {
        self.x = x
        self.floor = floor
        self.ceiling = ceiling
    }
}

public struct CaveOpening: Equatable, Sendable {
    public let floor: Double
    public let ceiling: Double
}

/// A solid interior world-space island with navigable air above and below.
public struct CaveIsland: Equatable, Sendable {
    public let minX: Double
    public let maxX: Double
    public let minY: Double
    public let maxY: Double

    public init(minX: Double, maxX: Double, minY: Double, maxY: Double) {
        self.minX = minX
        self.maxX = maxX
        self.minY = minY
        self.maxY = maxY
    }

    public func contains(_ p: Vector2) -> Bool {
        p.x >= minX && p.x <= maxX && p.y >= minY && p.y <= maxY
    }
}

public enum CaveProfileError: Error, Equatable {
    case invalidConstraints
    case tooFewSections
    case nonFiniteSection(index: Int)
    case unorderedSections(index: Int)
    case insufficientClearance(index: Int)
    case slopeTooSteep(index: Int)
    case invalidIsland(index: Int)
    case islandBlocksPassage(index: Int)
    case overlappingIslands(index: Int)
}

/// Validated piecewise-linear terrain. It describes geometry only: it does not
/// establish that a ship can traverse the route under a particular input model.
public struct CaveProfile: Equatable, Sendable {
    public let sections: [CaveSection]
    public let islands: [CaveIsland]

    public init(sections: [CaveSection], minimumRadius: Double, maximumSlope: Double,
                islands: [CaveIsland] = []) throws {
        guard minimumRadius.isFinite, minimumRadius >= 0,
              maximumSlope.isFinite, maximumSlope >= 0,
              (minimumRadius * 2).isFinite else {
            throw CaveProfileError.invalidConstraints
        }
        guard sections.count >= 2 else { throw CaveProfileError.tooFewSections }
        for (index, section) in sections.enumerated() {
            guard section.x.isFinite, section.floor.isFinite, section.ceiling.isFinite else {
                throw CaveProfileError.nonFiniteSection(index: index)
            }
            let clearance = section.ceiling - section.floor
            guard clearance.isFinite, clearance > 0, clearance >= minimumRadius * 2 else {
                throw CaveProfileError.insufficientClearance(index: index)
            }
            guard index > 0 else { continue }
            let previous = sections[index - 1]
            let dx = section.x - previous.x
            guard dx.isFinite, dx > 0 else { throw CaveProfileError.unorderedSections(index: index) }
            let floorSlope = (section.floor - previous.floor) / dx
            let ceilingSlope = (section.ceiling - previous.ceiling) / dx
            guard floorSlope.isFinite, ceilingSlope.isFinite,
                  abs(floorSlope) <= maximumSlope, abs(ceilingSlope) <= maximumSlope else {
                throw CaveProfileError.slopeTooSteep(index: index)
            }
        }
        self.sections = sections
        self.islands = islands
        let gap = 2 * minimumRadius * hypot(1, maximumSlope)
        for (index, island) in islands.enumerated() {
            guard island.minX.isFinite, island.maxX.isFinite,
                  island.minY.isFinite, island.maxY.isFinite,
                  island.minX < island.maxX, island.minY < island.maxY,
                  island.minX > sections[0].x, island.maxX < sections[sections.count - 1].x else {
                throw CaveProfileError.invalidIsland(index: index)
            }
            if index > 0 && island.minX - islands[index - 1].maxX <= gap {
                throw CaveProfileError.overlappingIslands(index: index)
            }
            // Linear envelope extrema occur at island ends or authored knots.
            let samples = [island.minX, island.maxX] + sections
                .filter { $0.x > island.minX && $0.x < island.maxX }.map(\.x)
            for x in samples {
                guard let opening = opening(at: x),
                      island.minY - opening.floor > gap,
                      opening.ceiling - island.maxY > gap else {
                    throw CaveProfileError.islandBlocksPassage(index: index)
                }
            }
        }
    }

    /// Returns nil outside the authored domain, so missing terrain cannot be
    /// mistaken for an infinitely extended safe corridor.
    public func opening(at x: Double) -> CaveOpening? {
        guard x.isFinite, let first = sections.first, let last = sections.last,
              x >= first.x, x <= last.x else { return nil }
        if x == last.x { return CaveOpening(floor: last.floor, ceiling: last.ceiling) }
        // Sections are validated as strictly ordered; the left endpoint is inclusive.
        guard let right = sections.firstIndex(where: { $0.x > x }) else { return nil }
        let a = sections[right - 1]
        let b = sections[right]
        let t = (x - a.x) / (b.x - a.x)
        return CaveOpening(floor: a.floor * (1 - t) + b.floor * t,
                           ceiling: a.ceiling * (1 - t) + b.ceiling * t)
    }
    /// Vertical air intervals, optionally anticipating the horizontal extent
    /// of a ship or spawn. The original opening describes the outer envelope.
    public func openings(at x: Double, horizontalClearance: Double = 0) -> [CaveOpening] {
        guard horizontalClearance.isFinite, horizontalClearance >= 0,
              let envelope = opening(at: x) else { return [] }
        var result = [envelope]
        for island in islands where x + horizontalClearance >= island.minX &&
                                        x - horizontalClearance <= island.maxX {
            result = result.flatMap { interval -> [CaveOpening] in
                if island.maxY <= interval.floor || island.minY >= interval.ceiling { return [interval] }
                var pieces: [CaveOpening] = []
                if island.minY > interval.floor {
                    pieces.append(CaveOpening(floor: interval.floor, ceiling: min(interval.ceiling, island.minY)))
                }
                if island.maxY < interval.ceiling {
                    pieces.append(CaveOpening(floor: max(interval.floor, island.maxY), ceiling: interval.ceiling))
                }
                return pieces
            }
        }
        return result
    }

    /// Clips the same authoritative profile used for collision to a world-X
    /// window, interpolating edges so a renderer cannot invent wall geometry.
    public func sections(from lower: Double, through upper: Double) -> [CaveSection] {
        guard lower.isFinite, upper.isFinite, lower < upper,
              let first = sections.first, let last = sections.last else { return [] }
        let left = max(lower, first.x)
        let right = min(upper, last.x)
        guard left < right, let start = opening(at: left), let end = opening(at: right) else { return [] }
        var result = [CaveSection(x: left, floor: start.floor, ceiling: start.ceiling)]
        result.append(contentsOf: sections.filter { $0.x > left && $0.x < right })
        result.append(CaveSection(x: right, floor: end.floor, ceiling: end.ceiling))
        return result
    }

}
