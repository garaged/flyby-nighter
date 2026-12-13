import XCTest
@testable import FlybyNighterCore

/// Characterization of M8's authored routes, not a balance or completion witness.
final class M9BaselineReplayTests: XCTestCase {
    func testAuthoredRoutesReplayIdenticallyAndRestartCleanly() {
        for route in [RouteID.neonRift.definition, RouteID.glassTide.definition] {
            let config = route.id == .neonRift ? GameConfig.m1 : GameConfig.m4GlassTide
            var first = FlybyNighterGame(config: config)
            var second = FlybyNighterGame(config: config)
            XCTAssertEqual(first.startRun(), second.startRun(), "\(route.id)")
            var ledger = ScoreLedger()
            let tick = 1.0 / 60.0
            let limit = Int(ceil(config.routeLength / config.routeSpeed / tick)) + 120
            for step in 0..<limit {
                let vertical = Double((step / 90) % 3 - 1)
                let input = GameInput(movement: Vector2(x: 0, y: vertical), isFiring: true)
                let events = first.update(deltaTime: tick, input: input)
                XCTAssertEqual(events, second.update(deltaTime: tick, input: input),
                               "\(route.id) tick \(step)")
                XCTAssertEqual(first.state, second.state, "\(route.id) tick \(step)")
                for event in events { ledger.record(event) }
                let state = first.state
                XCTAssertTrue((0...config.maxHP).contains(state.player.hp))
                XCTAssertEqual(state.player.position, config.playableBounds.clamp(state.player.position))
                XCTAssertEqual(Set(state.projectiles.map(\.id)).count, state.projectiles.count)
                XCTAssertEqual(state.score, ledger.breakdown(completed: state.runState == .completed,
                    remainingHP: state.player.hp, config: config).total)
                if state.runState != .playing { break }
            }
            XCTAssertTrue(first.state.runState == .completed || first.state.runState == .failed,
                          "\(route.id) did not terminate within route budget")
            let terminal = first.state
            XCTAssertTrue(first.update(deltaTime: 1, input: GameInput(isFiring: true)).isEmpty)
            XCTAssertEqual(first.state, terminal)
            _ = first.restartRun()
            XCTAssertEqual(first.state, GameState.freshRun(config: config))
        }
    }
}
