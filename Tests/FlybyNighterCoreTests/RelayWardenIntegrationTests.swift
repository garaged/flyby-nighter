import XCTest
@testable import FlybyNighterCore

final class RelayWardenIntegrationTests: XCTestCase {
    func testRouteWaitsForWardenAndResumesAfterPlayerDefeatsIt() throws {
        var config = GameConfig.m0
        config.initialContent = .empty
        config.initialPlayerPosition = Vector2(x: 110, y: 300)
        config.routePath = try RoutePath(points: [Vector2(), Vector2(x: 30)])
        config.worldTerrain = try WorldTerrain(solids: [])
        config.routeLength = 30
        config.routeSpeed = 10
        config.relayWardenProgress = 10
        var game = FlybyNighterGame(config: config)
        _ = game.startRun()
        _ = game.update(deltaTime: 1)
        XCTAssertEqual(game.relayWarden?.phase, .warning)
        _ = game.update(deltaTime: 0.5, input: GameInput(isFiring: true))
        XCTAssertEqual(game.relayWarden?.health, 12)
        XCTAssertEqual(game.state.routeProgress, 10)
        var sawSecondPhaseInterval = false
        for _ in 0..<900 where game.state.runState == .playing {
            _ = game.update(deltaTime: 1.0 / 60, input: GameInput(isFiring: true))
            sawSecondPhaseInterval = sawSecondPhaseInterval || game.relayWarden?.phase == .interval
        }
        XCTAssertTrue(sawSecondPhaseInterval)
        XCTAssertEqual(game.relayWarden?.phase, .defeated)
        XCTAssertEqual(game.state.runState, .completed)
        XCTAssertEqual(game.state.player.hp, config.maxHP)
        _ = game.restartRun()
        XCTAssertNil(game.relayWarden)
        XCTAssertEqual(game.state.routeProgress, 0)
    }
}
