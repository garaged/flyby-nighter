import Foundation
import FlybyNighterCore

/// A bounded, deterministic sequence of decorative architectural modules.
struct ArcadeEnvironmentStyle: Equatable {
    let routeID: RouteID
    static let tileWidth = 240.0
    static let moduleCount = 6
    static var period: Double { tileWidth * Double(moduleCount) }

    var accent: ArcadeColor { routeID == .neonRift ? .player : .warning }
    var material: ArcadeColor { routeID == .neonRift ? .structure : .glass }

    func module(at index: Int) -> Int {
        let offset = routeID == .neonRift ? 0 : 2
        return ((index % Self.moduleCount + Self.moduleCount + offset) % Self.moduleCount)
    }

    func offset(progress: Double, speed: Double, reducedMotion: Bool) -> Double {
        guard !reducedMotion, progress.isFinite, speed.isFinite else { return 0 }
        let signedProgress = RouteID.flightExpansion.contains(routeID) ? progress : max(0, progress)
        let phase = (signedProgress * max(0, speed)).truncatingRemainder(dividingBy: Self.period)
        return -(phase < 0 ? phase + Self.period : phase)
    }

    func tileCount(width: Double) -> Int {
        guard width.isFinite, width > 0 else { return 0 }
        return Int(ceil(min(width, 8192) / Self.tileWidth)) + Self.moduleCount + 1
    }
}
