import Foundation
import FlybyNighterCore

/// Gate visual state is a projection of core state, never a second timer.
enum GateVisualPhase: Equatable {
    case safe, warning, dangerous

    init(obstacle: ObstacleState, elapsedTime: TimeInterval) {
        if obstacle.isDangerous(elapsedTime: elapsedTime) {
            self = .dangerous
        } else if obstacle.isWarning(elapsedTime: elapsedTime) {
            self = .warning
        } else {
            self = .safe
        }
    }
}
