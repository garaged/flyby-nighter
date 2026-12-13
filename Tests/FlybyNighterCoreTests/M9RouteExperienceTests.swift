import XCTest
@testable import FlybyNighterCore

final class M9RouteExperienceTests: XCTestCase {
    // The M9 encounter grammar belongs to the original authored routes.
    // World-path routes have separate production-path completion witnesses.
    private let legacyRoutes = [RouteID.neonRift.definition, RouteID.glassTide.definition]

    func testLegacyRouteContentAndEncounterBoundaries() {
        for route in legacyRoutes {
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
    func testEachLegacyRouteHasARepeatableCompletionWitness() throws {
        for route in legacyRoutes {
            let c = route.config
            let tick = FixedStepDriver.tick
            let limit = Int(ceil(c.routeLength / c.routeSpeed / tick)) + 120
            var witness: [GameInput]?
            var expected: GameState?
            var bestProgress = 0.0
            var bestTrace: [String] = []
            for strategy in 0..<46 {
                var game = FlybyNighterGame(config: c)
                _ = game.startRun()
                var inputs: [GameInput] = []
                var damageTrace: [String] = []
                var heldInput = GameInput(isFiring: true)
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
                    // A reactive pilot can avoid imminent hazards instead of crossing
                    // the corridor on a timer. Still uses only legal movement and fire.
                    if strategy >= 40 && step % 12 == 0 {
                        heldInput = reactiveInput(game: game, preference: strategy - 40, tick: tick)
                    }
                    let input = strategy >= 40 ? heldInput : GameInput(movement: movement, isFiring: true)
                    inputs.append(input)
                    let events = game.update(deltaTime: tick, input: input)
                    for event in events {
                        if case .playerDamaged(let hp) = event {
                            damageTrace.append("progress=\(Int(game.state.routeProgress)), hp=\(hp), position=\(game.state.player.position)")
                        }
                    }
                    XCTAssertEqual(game.state.score, game.state.scoreBreakdown.total)
                    if game.state.runState != .playing { break }
                }
                if game.state.routeProgress > bestProgress {
                    bestProgress = game.state.routeProgress
                    bestTrace = damageTrace
                }
                if game.state.runState == .completed {
                    witness = inputs
                    expected = game.state
                    break
                }
            }
            let inputs = try XCTUnwrap(witness, "No completion witness for \(route.id); best progress \(bestProgress); damage trace \(bestTrace)")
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
    /// Receding-horizon simulation uses the real core, not duplicate collision rules.
    /// Choose a legal control for the next 0.2 seconds, look ahead 0.6 seconds,
    /// and prefer no damage, then clearance and useful firing positions.
    private func reactiveInput(game: FlybyNighterGame, preference: Int, tick: Double) -> GameInput {
        let state = game.state
        let bounds = game.config.playableBounds
        let preferredY = preference % 2 == 0 ? bounds.minY + 30 : bounds.maxY - 30
        let preferredX = bounds.minX + Double(preference / 2) * 70
        let candidates: [Vector2] = [
            Vector2(), Vector2(x: 1), Vector2(x: -1), Vector2(y: 1), Vector2(y: -1),
            Vector2(x: 1, y: 1), Vector2(x: 1, y: -1),
            Vector2(x: -1, y: 1), Vector2(x: -1, y: -1)
        ]
        var best = GameInput(isFiring: true)
        var bestValue = -Double.infinity
        for movement in candidates {
            let input = GameInput(movement: movement, isFiring: true)
            var probe = game
            var minimumClearance = 140.0
            for _ in 0..<36 {
                _ = probe.update(deltaTime: tick, input: input)
                let p = probe.state.player.position
                for bullet in probe.state.projectiles where bullet.owner == .enemy {
                    minimumClearance = min(minimumClearance,
                        sqrt(p.distanceSquared(to: bullet.position)) - bullet.collisionRadius)
                }
                for enemy in probe.state.enemies where enemy.isActive && !enemy.isRemoved {
                    minimumClearance = min(minimumClearance,
                        sqrt(p.distanceSquared(to: enemy.position)) - enemy.collisionRadius)
                }
                for obstacle in probe.state.obstacles where obstacle.isActive {
                    // Clearance to the rectangle, not just its center.
                    let dx = max(0, abs(p.x - obstacle.position.x) - obstacle.collisionBox.halfWidth)
                    let dy = max(0, abs(p.y - obstacle.position.y) - obstacle.collisionBox.halfHeight)
                    if obstacle.isDangerous(elapsedTime: probe.state.elapsedTime) {
                        minimumClearance = min(minimumClearance, sqrt(dx * dx + dy * dy))
                    }
                }
                if probe.state.runState != .playing { break }
            }
            let p = probe.state.player.position
            let health = Double(probe.state.player.hp) * 10000
            let shield = Double(probe.state.player.shieldCharges) * 1500
            let survival = probe.state.runState == .failed ? -100000.0 : 0
            let scoreGain = Double(probe.state.score - state.score) * 0.08
            let positionCost = abs(p.x - preferredX) * 0.035 + abs(p.y - preferredY) * 0.025
            let value = health + shield + survival + minimumClearance + scoreGain - positionCost
            if value > bestValue {
                bestValue = value
                best = input
            }
        }
        return best
    }
}
