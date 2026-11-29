import Foundation

/// M8 definitions stay available for regression and legacy scoring evidence.
/// M9 adds authored combinations in the existing two routes.
enum M9Routes {
    static func config(for route: RouteID) -> GameConfig {
        var config = route == .neonRift ? GameConfig.m1 : GameConfig.m4GlassTide
        config.routeLength = route == .neonRift ? 6600 : 7350
        config.encounterStarts = route == .neonRift
            ? [0, 1200, 2500, 3900, 5300]
            : [0, 1400, 2900, 4500, 5900]
        let extras: [EnemyState]
        let hazards: [ObstacleState]
        if route == .neonRift {
            extras = [
                enemy(11, .needler, 1650, 450, -210, -65),
                enemy(12, .drifter, 2750, 165, -65, 10),
                enemy(13, .sentry, 3170, 420, -95, 0),
                enemy(14, .drifter, 4080, 300, -65, 0),
                enemy(15, .needler, 4350, 480, -220, -70),
                enemy(16, .sentry, 5500, 190, -100, 0),
                enemy(17, .drifter, 5760, 420, -70, -8),
                enemy(18, .needler, 6010, 300, -220, 65)
            ]
            hazards = [gate(11, 4580, 300), gate(12, 6200, 300)]
        } else {
            extras = [
                enemy(111, .needler, 1160, 460, -210, -65),
                enemy(112, .drifter, 2640, 180, -65, 10),
                enemy(113, .sentry, 3550, 330, -95, 0),
                enemy(114, .drifter, 4620, 440, -65, -8),
                enemy(115, .needler, 5180, 155, -220, 70),
                enemy(116, .sentry, 6050, 410, -95, 0),
                enemy(117, .drifter, 6400, 180, -65, 10),
                enemy(118, .needler, 6700, 460, -220, -70)
            ]
            hazards = [gate(111, 5500, 300), gate(112, 6900, 300)]
        }
        config.initialContent.enemies += extras
        config.initialContent.enemies.sort { $0.spawnProgress < $1.spawnProgress }
        config.initialContent.obstacles += hazards
        config.initialContent.obstacles.sort { $0.spawnProgress < $1.spawnProgress }
        return config
    }

    private static func enemy(_ id: Int, _ kind: EnemyKind, _ progress: Double,
                              _ y: Double, _ vx: Double, _ vy: Double) -> EnemyState {
        EnemyState(id: id, kind: kind, spawnProgress: progress,
                   position: Vector2(x: 376, y: y), velocity: Vector2(x: vx, y: vy),
                   hp: kind == .sentry ? 2 : 1, collisionRadius: kind == .needler ? 14 : 18,
                   fireCooldownRemaining: 1.1,
                   fireInterval: kind == .needler ? nil : 1.8)
    }

    private static func gate(_ id: Int, _ progress: Double, _ y: Double) -> ObstacleState {
        ObstacleState(id: id, kind: .pulseGate, spawnProgress: progress,
                      position: Vector2(x: 378, y: y), velocity: Vector2(x: -106),
                      collisionBox: CollisionBox(halfWidth: 12, halfHeight: 180),
                      pulsePeriod: 2.4, pulseDangerDuration: 0.7, pulsePhaseOffset: 0.8)
    }
}
