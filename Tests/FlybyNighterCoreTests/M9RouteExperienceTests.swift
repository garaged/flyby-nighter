import XCTest
@testable import FlybyNighterCore

final class M9RouteExperienceTests: XCTestCase {
    func testAuthoredRouteContentAndEncounterBoundaries() {
        for route in RouteCatalog.all {
            let c = route.config
            let duration = c.routeLength / c.routeSpeed
            XCTAssertGreaterThanOrEqual(duration, 60)
            XCTAssertLessThanOrEqual(duration, 120)
            XCTAssertGreaterThanOrEqual(c.initialContent.enemies.count, 12)
            XCTAssertEqual(c.encounterStarts, c.encounterStarts.sorted())
            XCTAssertEqual(Set(c.encounterStarts).count, c.encounterStarts.count)
            XCTAssertEqual(c.encounterStarts.first, 0)
            XCTAssertTrue(c.encounterStarts.allSatisfy { $0 < c.routeLength })
            XCTAssertEqual(Set(c.initialContent.enemies.map(\.id)).count, c.initialContent.enemies.count)
            XCTAssertEqual(Set(c.initialContent.gifts.map(\.id)).count, c.initialContent.gifts.count)
            XCTAssertEqual(Set(c.initialContent.obstacles.map(\.id)).count, c.initialContent.obstacles.count)
        }
    }

    /// Searches a small deterministic set of movement strategies, then replays
    /// a successful input sequence exactly. No content, health or rules are altered.
    func testEachAuthoredRouteHasARepeatableCompletionWitness() throws {
        for route in RouteCatalog.all {
            let c = route.config
            let tick = FixedStepDriver.tick
            let limit = Int(ceil(c.routeLength / c.routeSpeed / tick)) + 120
            var witness: [GameInput]?
            var expected: GameState?
            for strategy in 0..<40 {
                var game = FlybyNighterGame(config: c)
                _ = game.startRun()
                var inputs: [GameInput] = []
                for step in 0..<limit {
                    let elapsed = Double(step) * tick
                    let period = 2.5 + Double(strategy % 8) * 0.45
                    let phase = (elapsed / period + Double(strategy / 8) * 0.25)
                        .truncatingRemainder(dividingBy: 1)
                    let targetY: Double
                    if strategy >= 32 {
                        // Edge lanes avoid most pulse gates; swap away from each static wall.
                        let upcomingWall = game.state.obstacles.first { obstacle in
                            obstacle.kind == .staticObstacle && !obstacle.isExpired &&
                            obstacle.spawnProgress >= game.state.routeProgress - 400 &&
                            obstacle.spawnProgress <= game.state.routeProgress + 350
                        }
                        if let wall = upcomingWall {
                            targetY = wall.position.y < 300 ? c.playableBounds.maxY : c.playableBounds.minY
                        } else {
                            let edge = (Int(elapsed / (4 + Double(strategy - 32))) + strategy) % 2
                            targetY = edge == 0 ? c.playableBounds.minY : c.playableBounds.maxY
                        }
                    } else {
                        targetY = phase < 0.5 ? c.playableBounds.minY : c.playableBounds.maxY
                    }
                    let targetX = c.playableBounds.minX + Double(strategy % 4) * 24
                    let movement = Vector2(x: (targetX - game.state.player.position.x) / 25,
                                           y: (targetY - game.state.player.position.y) / 25)
                    let input = GameInput(movement: movement, isFiring: true)
                    inputs.append(input)
                    _ = game.update(deltaTime: tick, input: input)
                    XCTAssertEqual(game.state.score, game.state.scoreBreakdown.total)
                    if game.state.runState != .playing { break }
                }
                if game.state.runState == .completed {
                    witness = inputs
                    expected = game.state
                    break
                }
            }
            let inputs = try XCTUnwrap(witness, "No completion witness for \(route.id); inspect and tune encounters")
            var replay = FlybyNighterGame(config: c)
            _ = replay.startRun()
            for input in inputs { _ = replay.update(deltaTime: tick, input: input) }
            XCTAssertEqual(replay.state, try XCTUnwrap(expected))
            XCTAssertEqual(replay.state.runState, .completed)
            XCTAssertGreaterThan(replay.state.player.hp, 0)
            XCTAssertEqual(replay.state.score, replay.state.scoreBreakdown.total)
            _ = replay.restartRun()
            XCTAssertEqual(replay.state, GameState.freshRun(config: c))
        }
    }
}
