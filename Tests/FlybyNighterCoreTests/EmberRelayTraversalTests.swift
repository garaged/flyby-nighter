import XCTest
@testable import FlybyNighterCore

final class EmberRelayTraversalTests: XCTestCase {
    func testSelectableRouteReachesChamberDefeatsWardenAndExits() {
        let config = M11Routes.configuration(for: .emberRelay, flightSpace: .compact)
        var game = FlybyNighterGame(config: config)
        _ = game.startRun()
        for _ in 0..<6_500 where game.state.runState == .playing {
            let firing = game.relayWarden != nil
            _ = game.update(deltaTime: 1.0 / 60, input: GameInput(isFiring: firing))
        }
        XCTAssertEqual(game.relayWarden?.phase, .defeated)
        XCTAssertEqual(game.state.runState, .completed)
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
