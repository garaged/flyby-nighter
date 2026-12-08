import XCTest
@testable import FlybyNighterCore

final class WorldProjectileIntegrationTests: XCTestCase {
    private func game(withWall: Bool) throws -> FlybyNighterGame {
        var config = GameConfig.m0
        config.initialContent = GameContent(enemies: [
            EnemyState(id: 1, kind: .drifter, spawnProgress: 0,
                       position: Vector2(x: 50, y: 85), velocity: Vector2(),
                       hp: 1, collisionRadius: 3)
        ])
        config.initialPlayerPosition = Vector2(x: 50, y: 20)
        config.routePath = try RoutePath(points: [Vector2(), Vector2(x: 10), Vector2(x: 10, y: 20)])
        config.playableBounds = PlayableBounds(minX: 0, maxX: 100, minY: 0, maxY: 100)
        config.routeLength = 30
        config.routeSpeed = 10
        config.bulletSpeed = 20
        let wall = WorldSolid(vertices: [
            Vector2(x: 40, y: 64), Vector2(x: 60, y: 64),
            Vector2(x: 60, y: 66), Vector2(x: 40, y: 66)
        ])
        config.worldTerrain = try WorldTerrain(solids: withWall ? [wall] : [])
        var game = FlybyNighterGame(config: config)
        _ = game.startRun()
        _ = game.update(deltaTime: 0, input: GameInput(isFiring: true, aim: .up))
        return game
    }

    func testExistingShotKeepsItsWorldDirectionAsCameraTurns() throws {
        var game = try game(withWall: false)
        _ = game.update(deltaTime: 1.5)
        let shot = try XCTUnwrap(game.state.projectiles.first)
        XCTAssertEqual(shot.position.x, 40, accuracy: 1e-9)
        XCTAssertEqual(shot.position.y, 69, accuracy: 1e-9)
        XCTAssertEqual(shot.velocity, Vector2(y: 20))
        _ = game.update(deltaTime: 0.5)
        XCTAssertEqual(game.state.enemies[0].removalReason, .defeated)
    }

    func testWorldWallInterceptsShotDuringTurn() throws {
        var game = try game(withWall: true)
        XCTAssertEqual(game.state.projectiles.count, 1)
        _ = game.update(deltaTime: 1.5)
        XCTAssertTrue(game.state.projectiles.isEmpty)
        XCTAssertFalse(game.state.enemies[0].isRemoved)
    }
}
