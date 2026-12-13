import Foundation

/// SPEC-0049/0050: original world-space cave routes. M9 definitions remain
/// canonical regression fixtures; the scene explicitly selects this catalog.
public enum M11Routes {
    private static let maximumSlope = 0.65

    public static func configuration(for route: RouteID, flightSpace: FlightSpace) -> GameConfig {
        if let expansion = ExpansionRoutes.configuration(for: route, flightSpace: flightSpace) { return expansion }
        guard let cave = profile(for: route) else {
            return EmberRelayTraversal.configuration(for: flightSpace, withWarden: true)
        }
        var config = flightSpace.configuration(from: route.definition.config)
        config.caveProfile = cave

        // Placement uses world-space terrain, not the viewport or renderer.
        // The extra radius margin accommodates sloping walls and a tick of scroll.
        config.initialPlayerPosition.y = clearY(config.initialPlayerPosition.y,
            x: config.initialPlayerPosition.x, extent: config.playerCollisionRadius * 2 + 8, cave: cave)
        for i in config.initialContent.enemies.indices {
            let e = config.initialContent.enemies[i]
            config.initialContent.enemies[i].position.y = clearY(e.position.y,
                x: e.spawnProgress + e.position.x, extent: e.collisionRadius * 2 + 8, cave: cave)
        }
        for i in config.initialContent.gifts.indices {
            let g = config.initialContent.gifts[i]
            config.initialContent.gifts[i].position.y = clearY(g.position.y,
                x: g.spawnProgress + g.position.x,
                extent: max(g.collisionRadius, config.playerCollisionRadius) * 2 + 8, cave: cave)
        }
        for i in config.initialContent.obstacles.indices {
            let o = config.initialContent.obstacles[i]
            let x = o.spawnProgress + o.position.x
            guard let opening = cave.opening(at: x) else { continue }
            if o.kind == .staticObstacle {
                config.initialContent.obstacles[i].position.y = clearY(o.position.y, x: x,
                    extent: o.collisionBox.halfHeight + o.collisionBox.halfWidth * maximumSlope + 8, cave: cave)
            } else {
                // A gate may be anchored in a wall. Preserve at least one
                // bypass at its authored entry; moving gates retain their timing.
                let half = o.collisionBox.halfHeight
                let lower = o.position.y - half - opening.floor
                let upper = opening.ceiling - o.position.y - half
                let lane = config.playerCollisionRadius * 4 + 24
                if max(lower, upper) < lane {
                    config.initialContent.obstacles[i].position.y = lower >= upper
                        ? opening.floor + lane + half
                        : opening.ceiling - lane - half
                }
            }
        }
        return config
    }

    public static func profile(for route: RouteID) -> CaveProfile? {
        // Source-controlled, validated authored data. Broad entry and exit
        // chambers surround distinct alternating ramps and narrow passages.
        // Padding covers the largest supported viewport and projectile cull area.
        let points: [(Double, Double, Double)]
        let islands: [CaveIsland]
        switch route {
        case .emberRelay, .signalQuarry, .floodlockBasin, .copperSwitchback, .prismFoundry, .nightglassCrown:
            return nil
        case .neonRift:
            points = [
                (-1000, 0, 600), (650, 0, 600),
                (950, 0, 470), (1300, 35, 280), (1800, 55, 320),
                (2150, 120, 490), (2400, 210, 600),
                (2700, 330, 600), (3000, 340, 600),
                (3450, 270, 580), (3800, 70, 600), (4100, 40, 580),
                (4400, 30, 430), (4750, 0, 250), (5200, 40, 320),
                (5500, 135, 500), (5800, 250, 600),
                (6100, 350, 600), (6400, 330, 600),
                (6900, 200, 530), (7200, 90, 500), (7500, 0, 600),
                (9500, 0, 600)
            ]
            islands = [CaveIsland(minX: 3910, maxX: 4140, minY: 240, maxY: 360)]
        case .glassTide:
            points = [
                (-1000, 0, 600), (700, 0, 600),
                (1050, 175, 600), (1350, 340, 600), (1750, 310, 570),
                (2100, 180, 475), (2400, 70, 390),
                (2750, 0, 290), (3000, 25, 280), (3500, 0, 270),
                (3850, 125, 450), (4100, 245, 600),
                (4450, 340, 600), (4700, 310, 580), (5200, 335, 600),
                (5550, 130, 560), (5850, 35, 565), (6100, 15, 460),
                (6500, 0, 265), (7000, 40, 320),
                (7350, 160, 500), (7700, 260, 600),
                (8050, 80, 590), (8350, 0, 600), (10300, 0, 600)
            ]
            islands = [CaveIsland(minX: 5700, maxX: 5940, minY: 210, maxY: 330)]
        }
        // These constants are developer-authored, not untrusted external data;
        // failure is an authoring defect and is exercised by the route tests.
        return try! CaveProfile(sections: points.map { CaveSection(x: $0.0, floor: $0.1, ceiling: $0.2) },
                                minimumRadius: 14, maximumSlope: maximumSlope, islands: islands)
    }

    private static func clearY(_ preferred: Double, x: Double, extent: Double, cave: CaveProfile) -> Double {
        let openings = cave.openings(at: x, horizontalClearance: extent)
        let candidates = openings.compactMap { opening -> Double? in
            let lower = opening.floor + extent
            let upper = opening.ceiling - extent
            guard lower <= upper else { return nil }
            return min(upper, max(lower, preferred))
        }
        if let closest = candidates.min(by: { abs($0 - preferred) < abs($1 - preferred) }) {
            return closest
        }
        guard let widest = openings.max(by: { $0.ceiling - $0.floor < $1.ceiling - $1.floor }) else { return preferred }
        return (widest.floor + widest.ceiling) / 2
    }
}
