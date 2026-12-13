import Foundation

/// SPEC-0054/R6. Ember Relay's original traversal geometry. The route catalog
/// can expose this configuration once the encounter and presentation are wired.
enum EmberRelayTraversal {
    static func configuration(for space: FlightSpace, withWarden: Bool = false) -> GameConfig {
        var config = GameConfig.m0
        config.flightSpace = space
        config.initialPlayerPosition = Vector2(x: 110, y: 300)
        config.playableBounds = PlayableBounds(minX: 48, maxX: space.width - 80, minY: 48, maxY: 552)
        config.initialContent = GameContent(gifts: [
            GiftState(id: 301, kind: .rapid, spawnProgress: 500, position: Vector2(x: 245, y: 385)),
            GiftState(id: 302, kind: .shield, spawnProgress: 1_720, position: Vector2(x: 225, y: 425))
        ])
        config.routeSpeed = 70
        config.routeLength = path.length
        config.routePath = path
        config.worldTerrain = terrain
        if withWarden {
            config.relayWardenProgress = path.length - 500
            config.initialContent.enemies = enemies
        }
        return config
    }

    // Right through the gallery, up the shaft, then across the broken service
    // passage to a broad chamber and its exit.
    private static let path = try! RoutePath(points: [
        Vector2(), Vector2(x: 950), Vector2(x: 1_150, y: 200),
        Vector2(x: 1_150, y: 1_550), Vector2(x: 1_850, y: 2_250),
        Vector2(x: 3_500, y: 2_250)
    ])

    private static let terrain = try! WorldTerrain(solids: [
        slab(-200, 1_220, 20, 120),
        slab(-200, 970, 470, 620),
        slab(965, 1_195, 560, 1_835),
        slab(1_405, 1_630, 560, 1_755),
        slab(1_295, 1_335, 800, 1_100),
        WorldSolid(vertices: [
            Vector2(x: 1_190, y: 1_975), Vector2(x: 1_415, y: 2_120),
            Vector2(x: 1_825, y: 2_560), Vector2(x: 1_825, y: 2_785),
            Vector2(x: 1_190, y: 2_150)
        ]),
        WorldSolid(vertices: [
            Vector2(x: 1_570, y: 1_635), Vector2(x: 2_035, y: 2_100),
            Vector2(x: 2_035, y: 2_395), Vector2(x: 1_570, y: 1_930)
        ]),
        slab(2_050, 3_950, 2_150, 2_375),
        slab(2_050, 3_950, 2_760, 2_945)
    ])

    private static let enemies: [EnemyState] = {
        var sentry = EnemyState(id: 310, kind: .drifter, spawnProgress: 440,
            position: Vector2(x: 330, y: 420), velocity: Vector2(), hp: 1,
            collisionRadius: 16, fireCooldownRemaining: 1.5, fireInterval: 2.8)
        sentry.relayRole = .wallSentry
        var ambusher = EnemyState(id: 311, kind: .sentry, spawnProgress: 1_650,
            position: Vector2(x: 230, y: 500), velocity: Vector2(), hp: 1,
            collisionRadius: 16, fireCooldownRemaining: 1.25, fireInterval: 2.2)
        ambusher.relayRole = .shaftAmbusher
        var carrier = EnemyState(id: 312, kind: .needler, spawnProgress: 3_300,
            position: Vector2(x: 255, y: 335), velocity: Vector2(y: 7), hp: 2,
            collisionRadius: 18)
        carrier.relayRole = .screenCarrier
        return [sentry, ambusher, carrier]
    }()

    private static func slab(_ left: Double, _ right: Double, _ bottom: Double, _ top: Double) -> WorldSolid {
        WorldSolid(vertices: [
            Vector2(x: left, y: bottom), Vector2(x: right, y: bottom),
            Vector2(x: right, y: top), Vector2(x: left, y: top)
        ])
    }
}
