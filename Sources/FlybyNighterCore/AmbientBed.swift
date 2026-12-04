import Foundation

/// Original periodic ambience; exact integer-frequency cycles make the buffer
/// loop without a discontinuity. It is presentation data, never game state.
public enum AmbientBed: Equatable, Sendable, CaseIterable {
    case title, neonRift, glassTide, result

    public static func select(runState: RunState, route: RouteID) -> AmbientBed {
        switch runState {
        case .title: return .title
        case .playing: return route == .neonRift ? .neonRift : .glassTide
        case .completed, .failed: return .result
        }
    }

    public func sample(at time: Double) -> Double {
        guard time.isFinite else { return 0 }
        let frequency: Double
        switch self {
        case .title: frequency = 55
        case .neonRift: frequency = 65
        case .glassTide: frequency = 73
        case .result: frequency = 49
        }
        return 0.045 * (sin(2 * .pi * frequency * time) +
                        0.35 * sin(2 * .pi * frequency * 2 * time))
    }
}
