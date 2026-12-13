import XCTest
@testable import FlybyNighterCore

final class FlightSpaceTests: XCTestCase {
    func testViewportChoosesStableWidthClass() {
        XCTAssertEqual(FlightSpace.select(viewSize: Vector2(x: 390, y: 780)), .compact)
        XCTAssertEqual(FlightSpace.select(viewSize: Vector2(x: 1024, y: 700)), .medium)
        XCTAssertEqual(FlightSpace.select(viewSize: Vector2(x: 568, y: 256)), .wide)
        XCTAssertEqual(FlightSpace.select(viewSize: Vector2(x: 844, y: 326)), .panoramic)
        XCTAssertEqual(FlightSpace.select(viewSize: Vector2(x: .nan, y: 1)), .compact)
        XCTAssertEqual(FlightSpace.select(viewSize: Vector2(x: 1, y: 0)), .compact)
    }

    func testExpandedFieldMovesActualBoundsAndSpawnCoordinates() {
        for route in [RouteID.neonRift.definition, RouteID.glassTide.definition] {
            let base = route.config
            XCTAssertEqual(FlightSpace.compact.configuration(from: base), base)
            for space in FlightSpace.allCases {
                let config = space.configuration(from: base)
                let extra = space.width - 400
                XCTAssertEqual(config.playableBounds.maxX, base.playableBounds.maxX + extra)
                XCTAssertEqual(config.routeLength, base.routeLength)
                XCTAssertEqual(config.playerSpeed, base.playerSpeed)
                XCTAssertEqual(config.initialPlayerPosition, config.playableBounds.clamp(config.initialPlayerPosition))
                for (a,b) in zip(base.initialContent.enemies, config.initialContent.enemies) {
                    XCTAssertEqual(b.position.x, a.position.x + extra)
                    XCTAssertEqual(b.spawnProgress, a.spawnProgress)
                    XCTAssertEqual(b.velocity, a.velocity)
                }
                for (a,b) in zip(base.initialContent.gifts, config.initialContent.gifts) {
                    XCTAssertEqual(b.position.x, a.position.x + extra)
                    XCTAssertEqual(b.spawnProgress, a.spawnProgress)
                }
                for (a,b) in zip(base.initialContent.obstacles, config.initialContent.obstacles) {
                    XCTAssertEqual(b.position.x, a.position.x + extra)
                    XCTAssertEqual(b.collisionBox, a.collisionBox)
                }
            }
        }
    }

    func testProductionWorldPathsUseFixedSpawnCoordinatesAtEveryWidth() {
        for id in [RouteID.emberRelay] + RouteID.flightExpansion {
            let compact = M11Routes.configuration(for: id, flightSpace: .compact)
            for space in FlightSpace.allCases {
                let config = M11Routes.configuration(for: id, flightSpace: space)
                XCTAssertEqual(config.routePath, compact.routePath)
                XCTAssertEqual(config.worldTerrain, compact.worldTerrain)
                XCTAssertEqual(config.initialContent, compact.initialContent)
                XCTAssertEqual(config.initialPlayerPosition, compact.initialPlayerPosition)
                XCTAssertEqual(config.playableBounds.maxX - compact.playableBounds.maxX, space.width - 400)
            }
        }
    }

    func testShipCanActuallyFlyBeyondLegacyBounds() {
        var config = FlightSpace.wide.configuration(from: .m1)
        config.initialContent = .empty
        var game = FlybyNighterGame(config: config)
        _ = game.startRun()
        for _ in 0..<240 {
            _ = game.update(deltaTime: FixedStepDriver.tick, input: GameInput(movement: Vector2(x: 1)))
        }
        XCTAssertGreaterThan(game.state.player.position.x, GameConfig.m1.playableBounds.maxX)
        XCTAssertEqual(game.state.player.position.x, config.playableBounds.maxX, accuracy: 1e-8)
    }

    func testEnemyInExpandedViewportCanFireBeforeReachingLegacyField() {
        var config = FlightSpace.wide.configuration(from: .m1)
        config.encounterStarts = [0]
        config.routeSpeed = 0
        config.initialContent = GameContent(enemies: [
            EnemyState(id: 42, kind: .sentry, spawnProgress: 0,
                       position: Vector2(x: 900, y: 300), velocity: Vector2(),
                       hp: 2, collisionRadius: 20, fireCooldownRemaining: 0, fireInterval: 1)
        ])
        var game = FlybyNighterGame(config: config)
        _ = game.startRun()
        let events = game.update(deltaTime: FixedStepDriver.tick)
        XCTAssertTrue(events.contains(.enemyFired(enemyID: 42)))
    }

    func testWidthClassesIsolateScoresFromEachOtherAndM9() {
        let namespaces = FlightSpace.allCases.map(\.scoringVersion)
        XCTAssertEqual(Set(namespaces).count, FlightSpace.allCases.count)
        XCTAssertFalse(namespaces.contains("m9"))
    }
}
