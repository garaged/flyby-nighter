import XCTest
@testable import FlybyNighterCore

final class M11RouteGeometryTests: XCTestCase {
    func testAuthoredProfilesAreDistinctCoverEveryViewportAndKeepSpawnsClear() throws {
        XCTAssertNotEqual(M11Routes.profile(for: .neonRift), M11Routes.profile(for: .glassTide))
        for route in [RouteID.neonRift, .glassTide] {
            for space in FlightSpace.allCases {
                let config = M11Routes.configuration(for: route, flightSpace: space)
                let cave = try XCTUnwrap(config.caveProfile)
                let context = "\(route) \(space)"
                XCTAssertFalse(cave.islands.isEmpty, context)
                for island in cave.islands {
                    XCTAssertEqual(cave.openings(at: (island.minX + island.maxX) / 2).count, 2)
                }
                XCTAssertNotNil(cave.opening(at: -config.offscreenProjectilePadding), context)
                XCTAssertNotNil(cave.opening(at: config.routeLength + space.width + config.offscreenProjectilePadding), context)
                XCTAssertTrue(cave.containsCircle(at: config.initialPlayerPosition, radius: config.playerCollisionRadius), context)
                for e in config.initialContent.enemies {
                    let p = Vector2(x: e.spawnProgress + e.position.x, y: e.position.y)
                    XCTAssertTrue(cave.containsCircle(at: p, radius: e.collisionRadius), "\(context) enemy \(e.id)")
                }
                for g in config.initialContent.gifts {
                    let p = Vector2(x: g.spawnProgress + g.position.x, y: g.position.y)
                    XCTAssertTrue(cave.containsCircle(at: p, radius: max(g.collisionRadius, config.playerCollisionRadius)), "\(context) gift \(g.id)")
                }
                for o in config.initialContent.obstacles where o.kind == .pulseGate {
                    let opening = try XCTUnwrap(cave.opening(at: o.spawnProgress + o.position.x))
                    let lower = o.position.y - o.collisionBox.halfHeight - opening.floor
                    let upper = opening.ceiling - o.position.y - o.collisionBox.halfHeight
                    XCTAssertGreaterThanOrEqual(max(lower, upper) + 1e-8, config.playerCollisionRadius * 4 + 24, "\(context) gate \(o.id)")
                }
            }
        }
    }

    func testRoutesDemandRepeatedClimbsAndDescentsThroughLayeredCorridors() throws {
        for route in [RouteID.neonRift, .glassTide] {
            let cave = try XCTUnwrap(M11Routes.profile(for: route))
            let sections = cave.sections
            var climbs = 0
            var descents = 0
            var coupledSlopes = 0
            for (a, b) in zip(sections, sections.dropFirst()) {
                let rise = ((b.floor + b.ceiling) - (a.floor + a.ceiling)) / 2
                if rise > 65 { climbs += 1 }
                if rise < -65 { descents += 1 }
                if abs(b.floor - a.floor) > 25 && abs(b.ceiling - a.ceiling) > 25 {
                    coupledSlopes += 1
                }
            }
            XCTAssertGreaterThanOrEqual(climbs, 4, "\(route)")
            XCTAssertGreaterThanOrEqual(descents, 4, "\(route)")
            XCTAssertGreaterThanOrEqual(coupledSlopes, 4, "\(route)")
            XCTAssertTrue(sections.contains { $0.floor >= 300 })
            XCTAssertTrue(sections.contains { $0.ceiling <= 280 })
        }
    }

    /// Geometry-only witness: every supported width traverses the original
    /// authored slopes without damage using the public movement input.
    /// Combat witnesses are separate and do not remove production content.
    func testEveryGeometryRequiresAndAllowsRealVerticalNavigation() throws {
        let tick = FixedStepDriver.tick
        for route in [RouteID.neonRift, .glassTide] {
            for space in FlightSpace.allCases {
                var config = M11Routes.configuration(for: route, flightSpace: space)
                let cave = try XCTUnwrap(config.caveProfile)
                config.initialContent = .empty
                var game = FlybyNighterGame(config: config)
                _ = game.startRun()
                var low = game.state.player.position.y
                var high = low
                let limit = Int(ceil(config.routeLength / config.routeSpeed / tick)) + 120
                for _ in 0..<limit {
                    let position = game.state.player.position
                    let lookahead = game.state.routeProgress + position.x + config.routeSpeed * 0.4
                    let openings = cave.openings(at: lookahead, horizontalClearance: config.playerCollisionRadius + 12)
                    let target = try XCTUnwrap(openings.map { ($0.floor + $0.ceiling) / 2 }
                        .min(by: { abs($0 - position.y) < abs($1 - position.y) }))
                    _ = game.update(deltaTime: tick, input: GameInput(movement: Vector2(y: (target - position.y) / 25)))
                    low = min(low, game.state.player.position.y)
                    high = max(high, game.state.player.position.y)
                    if game.state.runState != .playing { break }
                }
                XCTAssertEqual(game.state.runState, .completed, "\(route) \(space) progress=\(game.state.routeProgress)")
                XCTAssertEqual(game.state.player.hp, config.maxHP)
                XCTAssertGreaterThan(high - low, 200)
            }
        }
    }
}
