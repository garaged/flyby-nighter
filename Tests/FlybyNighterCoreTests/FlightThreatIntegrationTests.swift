import XCTest
@testable import FlybyNighterCore

final class FlightThreatIntegrationTests: XCTestCase {
    private let tick = FixedStepDriver.tick

    private func scenario(_ enemies: [EnemyState], player: Vector2 = Vector2(x: 160, y: 300)) throws -> FlybyNighterGame {
        var config = GameConfig(initialPlayerPosition: player, routeSpeed: 0, initialContent: GameContent(enemies: enemies))
        config.routePath = try RoutePath(points: [Vector2(), Vector2(x: 4_000)])
        config.worldTerrain = try WorldTerrain(solids: [])
        var game = FlybyNighterGame(config: config)
        _ = game.startRun()
        return game
    }

    private func enemy(_ id: Int, _ kind: FlightThreatKind, _ position: Vector2,
                       facing: FireDirection = .forward, partner: Int? = nil) -> EnemyState {
        var enemy = EnemyState(id: id, kind: .drifter, spawnProgress: 0, position: position,
                               velocity: Vector2(), hp: 1, collisionRadius: 14)
        enemy.flightThreat = FlightThreat(kind, facing: facing, partnerID: partner)
        return enemy
    }

    func testWispCrossesOnlyAfterVisibleWarningAndARecessAvoidsIt() throws {
        let wisp = enemy(1, .railWisp, Vector2(x: 70, y: 300))
        var inLane = try scenario([wisp])
        var recess = try scenario([wisp], player: Vector2(x: 160, y: 244))
        for _ in 0..<75 {
            _ = inLane.update(deltaTime: tick)
            _ = recess.update(deltaTime: tick)
        }
        XCTAssertEqual(inLane.state.enemies[0].position, wisp.position)
        XCTAssertEqual(inLane.flightThreatCues.first?.energized, false)
        XCTAssertEqual(inLane.state.player.hp, 3)
        for _ in 0..<50 {
            _ = inLane.update(deltaTime: tick)
            _ = recess.update(deltaTime: tick)
        }
        XCTAssertEqual(inLane.state.player.hp, 2)
        XCTAssertEqual(recess.state.player.hp, 3)
    }

    func testSluiceFiresAnUpwardFanOnceAndSideStepAvoidsIt() throws {
        let sluice = enemy(1, .sluiceBloom, Vector2(x: 160, y: 160), facing: .up)
        var game = try scenario([sluice])
        let watch = 76
        for _ in 0..<watch {
            XCTAssertFalse(game.update(deltaTime: tick).contains(.enemyFired(enemyID: 1)))
        }
        XCTAssertEqual(game.flightThreatCues.first?.energized, false)
        for _ in 0..<3 { _ = game.update(deltaTime: tick) }
        let shots = game.state.projectiles.filter { $0.owner == .enemy }
        XCTAssertEqual(shots.count, 3)
        XCTAssertTrue(shots.allSatisfy { $0.velocity.y > 0 })
        let lateral = shots.map { $0.velocity.x }.sorted()
        XCTAssertLessThan(lateral[0], 0)
        XCTAssertEqual(lateral[1], 0)
        XCTAssertEqual(lateral[0], -lateral[2], accuracy: 1e-9)
        var evasion = game
        for step in 0..<85 {
            _ = game.update(deltaTime: tick)
            _ = evasion.update(deltaTime: tick, input: GameInput(movement: Vector2(x: step < 21 ? 1 : 0)))
        }
        XCTAssertEqual(game.state.player.hp, 2)
        XCTAssertEqual(evasion.state.player.hp, 3)
    }

    func testSpindleDangerUsesTheDrawnLinkAndEitherEndpointBreaksIt() throws {
        let first = enemy(11, .spindleLink, Vector2(x: 80, y: 300), partner: 12)
        let second = enemy(12, .spindleAnchor, Vector2(x: 251, y: 300))
        var exposed = try scenario([first, second])
        var breakLeft = exposed, breakRight = exposed
        for index in 0..<95 {
            _ = exposed.update(deltaTime: tick)
            _ = breakLeft.update(deltaTime: tick, input: GameInput(isFiring: index == 30, aim: .backward))
            _ = breakRight.update(deltaTime: tick, input: GameInput(isFiring: index == 30, aim: .forward))
            if index == 73 {
                XCTAssertEqual(exposed.flightThreatCues.first?.energized, false)
                XCTAssertEqual(exposed.state.player.hp, 3)
            }
        }
        XCTAssertEqual(exposed.state.player.hp, 2)
        XCTAssertEqual(breakLeft.state.enemies[0].removalReason, .defeated)
        XCTAssertEqual(breakRight.state.enemies[1].removalReason, .defeated)
        for outcome in [breakLeft, breakRight] {
            XCTAssertEqual(outcome.state.player.hp, 3)
            XCTAssertTrue(outcome.flightThreatCues.isEmpty)
        }
    }

    func testKiteBlocksOnlyTheMarkedFaceUsingRealProjectiles() throws {
        let kite = enemy(1, .mirrorKite, Vector2(x: 228, y: 300), facing: .backward)
        var front = try scenario([kite]), flank = try scenario([kite], player: Vector2(x: 228, y: 200))
        for _ in 0..<80 { _ = front.update(deltaTime: tick); _ = flank.update(deltaTime: tick) }
        var blocked = false
        for step in 0..<32 {
            blocked = front.update(deltaTime: tick,
                input: GameInput(isFiring: step == 0)).contains(.enemyGuarded) || blocked
            _ = flank.update(deltaTime: tick, input: GameInput(isFiring: step == 0, aim: .up))
        }
        XCTAssertTrue(blocked)
        XCTAssertFalse(front.state.enemies[0].isRemoved)
        XCTAssertEqual(flank.state.enemies[0].removalReason, .defeated)
    }

    func testResizeKeepsWarningAndWorldPositions() throws {
        let config = M11Routes.configuration(for: .signalQuarry, flightSpace: .compact)
        var game = FlybyNighterGame(config: config)
        _ = game.startRun()
        for _ in 0..<380 where game.flightThreatCues.isEmpty { _ = game.update(deltaTime: tick) }
        let state = game.state
        let cues = game.flightThreatCues
        XCTAssertFalse(cues.isEmpty)
        XCTAssertTrue(game.resizeFlightSpace(to: .panoramic, route: .signalQuarry))
        XCTAssertEqual(game.state, state)
        XCTAssertEqual(game.flightThreatCues, cues)
        XCTAssertTrue(game.resizeFlightSpace(to: .compact, route: .signalQuarry))
        XCTAssertEqual(game.state, state)
    }
}
