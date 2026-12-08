import XCTest
@testable import FlybyNighterCore

final class CaveProjectileIntegrationTests: XCTestCase {
    private func config(enemyY: Double) throws -> GameConfig {
        var c = GameConfig.m0
        c.initialPlayerPosition = Vector2(x: 50, y: 20)
        c.playableBounds = PlayableBounds(minX: 0, maxX: 100, minY: 0, maxY: 100)
        c.playerCollisionRadius = 5
        c.routeSpeed = 0
        c.bulletSpeed = 100
        c.initialContent = GameContent(enemies: [
            EnemyState(id: 1, kind: .drifter, spawnProgress: 0,
                       position: Vector2(x: 50, y: enemyY), velocity: Vector2(),
                       hp: 1, collisionRadius: 3, fireInterval: nil)
        ])
        c.caveProfile = try CaveProfile(sections: [
            CaveSection(x: 0, floor: 0, ceiling: 65),
            CaveSection(x: 200, floor: 0, ceiling: 65)
        ], minimumRadius: 5, maximumSlope: 1)
        return c
    }

    func testWallBlocksProjectileBeforeEnemy() throws {
        var game = FlybyNighterGame(config: try config(enemyY: 80))
        _ = game.startRun()
        _ = game.update(deltaTime: 0.5, input: GameInput(isFiring: true, aim: .up))
        XCTAssertFalse(game.state.enemies[0].isRemoved)
        XCTAssertTrue(game.state.projectiles.isEmpty)
        XCTAssertEqual(game.state.score, 0)
    }

    func testEnemyBeforeWallReceivesHit() throws {
        var game = FlybyNighterGame(config: try config(enemyY: 54))
        _ = game.startRun()
        _ = game.update(deltaTime: 0.5, input: GameInput(isFiring: true, aim: .up))
        XCTAssertEqual(game.state.enemies[0].removalReason, .defeated)
        XCTAssertTrue(game.state.projectiles.isEmpty)
        XCTAssertGreaterThan(game.state.score, 0)
    }
    func testFastProjectileResolvesHitBeforeOffscreenCulling() throws {
        var c = try config(enemyY: 54)
        c.bulletSpeed = 5000
        c.offscreenProjectilePadding = 10
        var game = FlybyNighterGame(config: c)
        _ = game.startRun()
        _ = game.update(deltaTime: 0.5, input: GameInput(isFiring: true, aim: .up))
        XCTAssertEqual(game.state.enemies[0].removalReason, .defeated)
        XCTAssertTrue(game.state.projectiles.isEmpty)
    }

}
