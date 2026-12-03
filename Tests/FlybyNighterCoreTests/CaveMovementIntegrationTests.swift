import XCTest
@testable import FlybyNighterCore

final class CaveMovementIntegrationTests: XCTestCase {
    private func config() throws -> GameConfig {
        var config = GameConfig.m0
        config.initialContent = .empty
        config.initialPlayerPosition = Vector2(x: 50, y: 50)
        config.playableBounds = PlayableBounds(minX: 0, maxX: 100, minY: 0, maxY: 100)
        config.playerCollisionRadius = 5
        config.playerSpeed = 100
        config.routeSpeed = 0
        config.caveProfile = try CaveProfile(sections: [
            CaveSection(x: 0, floor: 0, ceiling: 100),
            CaveSection(x: 200, floor: 0, ceiling: 100)
        ], minimumRadius: 5, maximumSlope: 1)
        return config
    }

    func testWallContactDamagesOnceAndPlayerCanSteerAway() throws {
        var game = FlybyNighterGame(config: try config())
        _ = game.startRun()
        let hit = game.update(deltaTime: 0.5, input: GameInput(movement: Vector2(y: -1)))
        XCTAssertTrue(hit.contains(.playerDamaged(remainingHP: 2)))
        XCTAssertGreaterThan(game.state.player.position.y, 5)
        XCTAssertLessThan(game.state.player.position.y, 5.1)
        let afterHit = game.state.player.position.y
        _ = game.update(deltaTime: 0.1, input: GameInput(movement: Vector2(y: 1)))
        XCTAssertGreaterThan(game.state.player.position.y, afterHit)
        XCTAssertEqual(game.state.player.hp, 2)
    }

    func testShieldAbsorbsTerrainDamageAndLegacyConfigHasNoWalls() throws {
        var game = FlybyNighterGame(config: try config())
        _ = game.startRun()
        _ = game.collectGift(.shield)
        let events = game.update(deltaTime: 0.5, input: GameInput(movement: Vector2(y: -1)))
        XCTAssertTrue(events.contains(.shieldUsed))
        XCTAssertEqual(game.state.player.hp, 3)
        var legacy = try config()
        legacy.caveProfile = nil
        var oldGame = FlybyNighterGame(config: legacy)
        _ = oldGame.startRun()
        _ = oldGame.update(deltaTime: 0.5, input: GameInput(movement: Vector2(y: -1)))
        XCTAssertEqual(oldGame.state.player.position.y, 0)
        XCTAssertEqual(oldGame.state.player.hp, 3)
    }

    func testWallDamageTakesPrecedenceOverCompletion() throws {
        var c = try config()
        c.maxHP = 1
        c.routeLength = 1
        c.routeSpeed = 2
        var game = FlybyNighterGame(config: c)
        _ = game.startRun()
        let events = game.update(deltaTime: 0.5, input: GameInput(movement: Vector2(y: -1)))
        XCTAssertEqual(game.state.runState, .failed)
        XCTAssertTrue(events.contains(.runFailed(score: 0)))
        XCTAssertFalse(events.contains(.routeCompleted(score: 0)))
    }
    func testAdvancingWallDoesNotPushPlayerOutsideBoundsAndCanRecover() throws {
        var c = try config()
        c.initialPlayerPosition = Vector2(x: 50, y: 55)
        c.routeSpeed = 200
        c.caveProfile = try CaveProfile(sections: [
            CaveSection(x: 0, floor: 0, ceiling: 100),
            CaveSection(x: 200, floor: 0, ceiling: 40)
        ], minimumRadius: 5, maximumSlope: 1)
        var game = FlybyNighterGame(config: c)
        _ = game.startRun()
        let events = game.update(deltaTime: 0.5)
        XCTAssertTrue(events.contains(.playerDamaged(remainingHP: 2)))
        XCTAssertGreaterThan(game.state.routeProgress, 0)
        XCTAssertLessThan(game.state.routeProgress, 100)
        XCTAssertEqual(game.state.player.position.x, 50, accuracy: 1e-9)
        XCTAssertEqual(game.state.player.position.y, 55, accuracy: 1e-9)
        let blockedProgress = game.state.routeProgress
        _ = game.update(deltaTime: 0.1, input: GameInput(movement: Vector2(y: -1)))
        XCTAssertGreaterThan(game.state.routeProgress, blockedProgress)
        XCTAssertLessThan(game.state.player.position.y, 55)
        XCTAssertEqual(game.state.player.hp, 2)
    }

    func testGiftMovementMatchesActualScrollWhenWallStopsCamera() throws {
        var c = try config()
        c.initialPlayerPosition = Vector2(x: 50, y: 55)
        c.routeSpeed = 200
        c.initialContent = GameContent(gifts: [
            GiftState(id: 1, kind: .rapid, spawnProgress: 0, position: Vector2(x: 90, y: 20))
        ])
        c.caveProfile = try CaveProfile(sections: [
            CaveSection(x: 0, floor: 0, ceiling: 100),
            CaveSection(x: 200, floor: 0, ceiling: 40)
        ], minimumRadius: 5, maximumSlope: 1)
        var game = FlybyNighterGame(config: c)
        _ = game.startRun()
        _ = game.update(deltaTime: 0.5)
        XCTAssertLessThan(game.state.routeProgress, 100)
        XCTAssertEqual(game.state.gifts[0].position.x, 90 - game.state.routeProgress, accuracy: 1e-9)
    }

    func testEnemyInsideTerrainCannotFire() throws {
        var c = try config()
        c.initialContent = GameContent(enemies: [
            EnemyState(id: 8, kind: .sentry, spawnProgress: 0,
                position: Vector2(x: 90, y: 105), velocity: Vector2(),
                hp: 1, collisionRadius: 5, fireCooldownRemaining: 0, fireInterval: 1)
        ])
        var game = FlybyNighterGame(config: c)
        _ = game.startRun()
        let events = game.update(deltaTime: 0.1)
        XCTAssertFalse(events.contains(.enemyFired(enemyID: 8)))
        XCTAssertTrue(game.state.projectiles.isEmpty)
    }

    func testEnemyInClearAirCanStillFire() throws {
        var c = try config()
        c.initialContent = GameContent(enemies: [
            EnemyState(id: 8, kind: .sentry, spawnProgress: 0,
                position: Vector2(x: 90, y: 80), velocity: Vector2(),
                hp: 1, collisionRadius: 5, fireCooldownRemaining: 0, fireInterval: 1)
        ])
        var game = FlybyNighterGame(config: c)
        _ = game.startRun()
        let events = game.update(deltaTime: 0.1)
        XCTAssertTrue(events.contains(.enemyFired(enemyID: 8)))
    }

}
