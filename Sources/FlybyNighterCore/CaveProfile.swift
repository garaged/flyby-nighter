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

public enum CaveProfileError: Error, Equatable {
    case invalidConstraints
    case tooFewSections
    case nonFiniteSection(index: Int)
    case unorderedSections(index: Int)
    case insufficientClearance(index: Int)
    case slopeTooSteep(index: Int)
}

/// Validated piecewise-linear terrain. It describes geometry only: it does not
/// establish that a ship can traverse the route under a particular input model.
public struct CaveProfile: Equatable, Sendable {
    public let sections: [CaveSection]

    public init(sections: [CaveSection], minimumRadius: Double, maximumSlope: Double) throws {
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
