import XCTest
@testable import FlybyNighterCore

final class WorldTerrainMovementIntegrationTests: XCTestCase {
    func testGameStopsBeforeSolidAcrossPathTurn() throws {
        var config = GameConfig.m0
        config.initialContent = .empty
        config.initialPlayerPosition = Vector2()
        config.playableBounds = PlayableBounds(minX: 0, maxX: 100, minY: 0, maxY: 100)
        config.playerCollisionRadius = 0
        config.routeSpeed = 10
        config.routeLength = 20
        config.routePath = try RoutePath(points: [Vector2(), Vector2(x: 10), Vector2(x: 10, y: 10)])
        config.worldTerrain = try WorldTerrain(solids: [WorldSolid(vertices: [
            Vector2(x: 9, y: 3), Vector2(x: 11, y: 3),
            Vector2(x: 11, y: 4), Vector2(x: 9, y: 4)
        ])])
        var game = FlybyNighterGame(config: config)
        _ = game.startRun()
        let events = game.update(deltaTime: 1.5)
        XCTAssertTrue(events.contains(.playerDamaged(remainingHP: 2)))
        XCTAssertGreaterThan(game.state.routeProgress, 12.9)
        XCTAssertLessThan(game.state.routeProgress, 13)
        XCTAssertEqual(game.state.player.position, Vector2())
    }

    func testEnemyCannotFireFromWorldSolidAfterAscent() throws {
        var c = GameConfig.m0
        c.routePath = try RoutePath(points: [Vector2(), Vector2(y: 20)])
        c.routeLength = 20
        c.routeSpeed = 10
        c.worldTerrain = try WorldTerrain(solids: [WorldSolid(vertices: [
            Vector2(x: 15, y: 35), Vector2(x: 25, y: 35),
            Vector2(x: 25, y: 45), Vector2(x: 15, y: 45)
        ])])
        c.initialContent = GameContent(enemies: [
            EnemyState(id: 8, kind: .sentry, spawnProgress: 0,
                position: Vector2(x: 20, y: 30), velocity: Vector2(),
                hp: 1, collisionRadius: 5, fireCooldownRemaining: 0, fireInterval: 1)
        ])
        var game = FlybyNighterGame(config: c)
        _ = game.startRun()
        let events = game.update(deltaTime: 1)
        XCTAssertFalse(events.contains(.enemyFired(enemyID: 8)))
    }

    func testActiveGiftRemainsFixedInWorldThroughTurn() throws {
        var c = GameConfig.m0
        c.initialPlayerPosition = Vector2(x: 10, y: 10)
        c.routePath = try RoutePath(points: [Vector2(), Vector2(x: 10), Vector2(x: 10, y: 20)])
        c.routeLength = 30
        c.routeSpeed = 10
        c.worldTerrain = try WorldTerrain(solids: [])
        c.initialContent = GameContent(gifts: [
            GiftState(id: 1, kind: .rapid, spawnProgress: 0, position: Vector2(x: 200, y: 200))
        ])
        var game = FlybyNighterGame(config: c)
        _ = game.startRun()
        _ = game.update(deltaTime: 0)
        _ = game.update(deltaTime: 1.5)
        XCTAssertEqual(game.state.gifts[0].position.x, 190, accuracy: 1e-9)
        XCTAssertEqual(game.state.gifts[0].position.y, 195, accuracy: 1e-9)
        XCTAssertTrue(game.state.gifts[0].isActive)
    }

    func testInvalidRouteDomainDoesNotAdvancePlayer() throws {
        var config = GameConfig.m0
        config.initialContent = .empty
        config.routePath = try RoutePath(points: [Vector2(), Vector2(x: 10)])
        config.worldTerrain = try WorldTerrain(solids: [])
        config.routeSpeed = 20
        config.routeLength = 100
        var game = FlybyNighterGame(config: config)
        _ = game.startRun()
        let before = game.state.player.position
        _ = game.update(deltaTime: 1, input: GameInput(movement: Vector2(x: 1)))
        XCTAssertEqual(game.state.routeProgress, 0)
        XCTAssertEqual(game.state.player.position, before)
    }
}
