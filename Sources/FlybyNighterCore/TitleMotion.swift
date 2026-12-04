import Foundation

/// Presentation-only title clock. It never changes the game simulation.
public struct TitleMotion: Equatable, Sendable {
    private var phase: Double = 0
    public init() {}

    public mutating func advance(deltaTime: TimeInterval, reducedMotion: Bool) {
        guard !reducedMotion, deltaTime.isFinite, deltaTime >= 0 else { return }
        // A long suspension must not jump the animation.
        phase = (phase + min(deltaTime, 0.25)).truncatingRemainder(dividingBy: 12)
    }

    public var backgroundProgress: Double {
        60 * (1 - cos(phase * .pi / 6))
    }

    public func engineOpacity(reducedMotion: Bool) -> Double {
        reducedMotion ? 0.65 : 0.65 + 0.25 * sin(phase * .pi * 2)
    }

    public func shipOffset(reducedMotion: Bool) -> Double {
        reducedMotion ? 0 : 3 * sin(phase * .pi / 6)
    }
}
