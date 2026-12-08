import XCTest
@testable import FlybyNighterCore

/// Full-content deterministic completion witnesses. The pilot chooses legal
/// controls using the same game simulation as the player; it cannot change
/// health, content, terrain, timing, score or power rules.
final class M11RouteCompletionTests: XCTestCase {
    func testBothProductionRoutesHaveRepeatableWitnessesAtEveryFlightWidth() throws {
        for route in [RouteID.neonRift, .glassTide] {
            for space in FlightSpace.allCases {
                let config = M11Routes.configuration(for: route, flightSpace: space)
                let context = "\(route.rawValue)/\(space.rawValue)"
                let tick = FixedStepDriver.tick
                let limit = Int(ceil((config.routeLength / config.routeSpeed + 12) / tick))
                var witness: [GameInput]?
                var terminal: GameState?
                var bestProgress = 0.0
                var bestDamage: [String] = []

                for preference in 0..<4 {
                    var game = FlybyNighterGame(config: config)
                    _ = game.startRun()
                    var inputs: [GameInput] = []
                    var damage: [String] = []
                    var control = GameInput(isFiring: true)
                    for step in 0..<limit {
                        if step % 12 == 0 {
                            control = chooseInput(game: game, preference: preference, tick: tick)
                        }
                        inputs.append(control)
                        let events = game.update(deltaTime: tick, input: control)
                        for event in events {
                            if case .playerDamaged(let hp) = event {
                                damage.append("tick=\(step) progress=\(Int(game.state.routeProgress)) hp=\(hp) p=\(game.state.player.position)")
                            }
                        }
                        if game.state.runState != .playing { break }
                    }
                    if game.state.routeProgress > bestProgress {
                        bestProgress = game.state.routeProgress
                        bestDamage = damage
                    }
                    if game.state.runState == .completed {
                        witness = inputs
                        terminal = game.state
                        print("M11 witness \(context): strategy=\(preference), ticks=\(inputs.count), HP=\(game.state.player.hp), score=\(game.state.score)")
                        break
                    }
                }
                let inputs = try XCTUnwrap(witness,
                    "\(context) has no completion witness. Best progress \(bestProgress); damage \(bestDamage)")
                let expected = try XCTUnwrap(terminal)
                var replay = FlybyNighterGame(config: config)
                _ = replay.startRun()
                let cave = try XCTUnwrap(config.caveProfile)
                for (step, input) in inputs.enumerated() {
                    _ = replay.update(deltaTime: tick, input: input)
                    let p = replay.state.player.position
                    let world = Vector2(x: replay.state.routeProgress + p.x, y: p.y)
                    XCTAssertTrue(cave.containsCircle(at: world, radius: config.playerCollisionRadius), "\(context) tick \(step)")
                    XCTAssertEqual(p, config.playableBounds.clamp(p), "\(context) tick \(step)")
                    XCTAssertEqual(replay.state.score, replay.state.scoreBreakdown.total)
                }
                XCTAssertEqual(replay.state, expected)
                XCTAssertEqual(replay.state.runState, .completed)
                XCTAssertGreaterThan(replay.state.player.hp, 0)
                _ = replay.restartRun()
                XCTAssertEqual(replay.state, GameState.freshRun(config: config))
            }
        }
    }

    private func chooseInput(game: FlybyNighterGame, preference: Int, tick: Double) -> GameInput {
        let state = game.state
        let config = game.config
        let bounds = config.playableBounds
        let cave = config.caveProfile!
        let preferredX = bounds.minX + (bounds.maxX - bounds.minX) * (preference == 3 ? 0.45 : 0.18)
        let lane = [0.25, 0.75, 0.5, 0.5][preference]
        let position = state.player.position
        let targetY = preferredY(cave: cave, worldX: state.routeProgress + position.x + config.routeSpeed * 0.6,
                                 lane: lane, bounds: bounds, radius: config.playerCollisionRadius)
        let candidates: [Vector2] = [
            Vector2(), Vector2(x: 1), Vector2(x: -1), Vector2(y: 1), Vector2(y: -1),
            Vector2(x: 1, y: 1), Vector2(x: 1, y: -1),
            Vector2(x: -1, y: 1), Vector2(x: -1, y: -1),
            Vector2(x: (preferredX - position.x) / 35, y: (targetY - position.y) / 35)
                .clampedComponents(min: -1, max: 1)
        ]
        var best = GameInput(isFiring: true)
        var bestValue = -Double.infinity
        for movement in candidates {
            let input = GameInput(movement: movement, isFiring: true)
            var probe = game
            var minimumClearance = 100.0
            for _ in 0..<36 {
                _ = probe.update(deltaTime: tick, input: input)
                minimumClearance = min(minimumClearance, clearance(game: probe, cave: cave))
                if probe.state.runState != .playing { break }
            }
            let p = probe.state.player.position
            let y = preferredY(cave: cave, worldX: probe.state.routeProgress + p.x + config.routeSpeed * 0.3,
                               lane: lane, bounds: bounds, radius: config.playerCollisionRadius)
            let health = Double(probe.state.player.hp) * 100_000
            let shield = Double(probe.state.player.shieldCharges) * 10_000
            let failure = probe.state.runState == .failed ? -1_000_000.0 : 0
            let completion = probe.state.runState == .completed ? 1_000_000.0 : 0
            let travel = (probe.state.routeProgress - state.routeProgress) * 2
            let score = Double(probe.state.score - state.score) * 0.04
            let positionCost = abs(p.x - preferredX) * 0.05 + abs(p.y - y) * 0.08
            let value = health + shield + failure + completion + travel + score + minimumClearance * 1.5 - positionCost
            if value > bestValue {
                best = input
                bestValue = value
            }
        }
        return best
    }

    private func preferredY(cave: CaveProfile, worldX: Double, lane: Double,
                            bounds: PlayableBounds, radius: Double) -> Double {
        guard let opening = cave.opening(at: worldX) else { return 300 }
        let low = max(bounds.minY, opening.floor + radius * 2 + 8)
        let high = min(bounds.maxY, opening.ceiling - radius * 2 - 8)
        let desired = low + (high - low) * lane
        let safe = cave.openings(at: worldX, horizontalClearance: radius + 16).compactMap { interval -> Double? in
            let bottom = max(bounds.minY, interval.floor + radius * 2 + 8)
            let top = min(bounds.maxY, interval.ceiling - radius * 2 - 8)
            guard bottom <= top else { return nil }
            return min(top, max(bottom, desired))
        }
        return safe.min(by: { abs($0 - desired) < abs($1 - desired) }) ?? desired
    }

    private func clearance(game: FlybyNighterGame, cave: CaveProfile) -> Double {
        let state = game.state
        let p = state.player.position
        let radius = game.config.playerCollisionRadius
        var result = 100.0
        if let opening = cave.openings(at: state.routeProgress + p.x, horizontalClearance: radius)
            .first(where: { p.y >= $0.floor && p.y <= $0.ceiling }) {
            result = min(result, p.y - opening.floor - radius, opening.ceiling - p.y - radius)
        } else {
            result = -100
        }
        for projectile in state.projectiles where projectile.owner == .enemy {
            result = min(result, sqrt(p.distanceSquared(to: projectile.position)) - projectile.collisionRadius - radius)
        }
        for enemy in state.enemies where enemy.isActive && !enemy.isRemoved {
            result = min(result, sqrt(p.distanceSquared(to: enemy.position)) - enemy.collisionRadius - radius)
        }
        for obstacle in state.obstacles where obstacle.isActive && obstacle.isDangerous(elapsedTime: state.elapsedTime) {
            let dx = max(0, abs(p.x - obstacle.position.x) - obstacle.collisionBox.halfWidth)
            let dy = max(0, abs(p.y - obstacle.position.y) - obstacle.collisionBox.halfHeight)
            result = min(result, hypot(dx, dy) - radius)
        }
        return result
    }
}
