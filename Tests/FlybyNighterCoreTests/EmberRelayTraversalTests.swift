import XCTest
@testable import FlybyNighterCore

final class EmberRelayTraversalTests: XCTestCase {
    func testSelectableRouteReplaysChamberDefeatAndExit() {
        let config = M11Routes.configuration(for: .emberRelay, flightSpace: .compact)
        let tick = 1.0 / 60
        var game = FlybyNighterGame(config: config)
        _ = game.startRun()
        var inputs: [GameInput] = []
        for _ in 0..<6_500 where game.state.runState == .playing {
            let input = GameInput(isFiring: game.relayWarden != nil)
            inputs.append(input)
            _ = game.update(deltaTime: tick, input: input)
        }
        XCTAssertEqual(game.relayWarden?.phase, .defeated)
        XCTAssertEqual(game.state.runState, .completed)
        XCTAssertGreaterThan(game.state.player.hp, 0)
        XCTAssertEqual(game.state.score, game.state.scoreBreakdown.total)

        var replay = FlybyNighterGame(config: config)
        _ = replay.startRun()
        for input in inputs { _ = replay.update(deltaTime: tick, input: input) }
        XCTAssertEqual(replay.state, game.state)
        XCTAssertEqual(replay.relayWarden?.phase, .defeated)
        _ = replay.restartRun()
        XCTAssertEqual(replay.state, GameState.freshRun(config: config))
    }

    func testCompactAndWideRunsCanNavigateBothShaftLanes() {
        for space in [FlightSpace.compact, .panoramic] {
            for useRightLane in [false, true] {
                var game = FlybyNighterGame(config: EmberRelayTraversal.configuration(for: space))
                _ = game.startRun()
                var sawShaft = false
                for _ in 0..<5_000 where game.state.runState == .playing {
                    let progress = game.state.routeProgress
                    let target = useRightLane && (1_300...2_050).contains(progress) ? 220.0 : 110.0
                    let difference = target - game.state.player.position.x
                    let movement = min(1, max(-1, difference / (game.config.playerSpeed / 60)))
                    _ = game.update(deltaTime: 1.0 / 60, input: GameInput(movement: Vector2(x: movement)))
                    if (1_600...1_800).contains(progress) {
                        sawShaft = true
                        XCTAssertEqual(game.state.player.position.x, target, accuracy: 0.01)
                    }
                }
                XCTAssertTrue(sawShaft)
                XCTAssertEqual(game.state.runState, .completed, "\(space), right lane \(useRightLane)")
                XCTAssertEqual(game.state.player.hp, game.config.maxHP)
            }
        }
    }
}
