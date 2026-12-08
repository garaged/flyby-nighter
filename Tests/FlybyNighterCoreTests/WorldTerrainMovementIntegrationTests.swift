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
