import XCTest
@testable import FlybyNighterCore

final class ExpansionRouteTests: XCTestCase {
    private let tick = FixedStepDriver.tick

    func testAllRoutesUseProductionGeometryAndOwnSignature() throws {
        let signatures: [FlightThreatKind] = [.railWisp, .sluiceBloom, .mirrorKite, .spindleLink]
        var tangents: [Vector2] = []
        for (index, route) in RouteID.flightExpansion.enumerated() {
            let compact = M11Routes.configuration(for: route, flightSpace: .compact)
            let path = try XCTUnwrap(compact.routePath)
            let terrain = try XCTUnwrap(compact.worldTerrain)
            let frames = try XCTUnwrap(path.frames(from: 0, through: path.length))
            XCTAssertGreaterThan(frames.count, 4)
            tangents += frames.map(\.tangent)
            XCTAssertTrue((60...120).contains(path.length / compact.routeSpeed))
            XCTAssertFalse(terrain.contains(compact.initialPlayerPosition))
            let enemies = compact.initialContent.enemies
            XCTAssertEqual(Set(enemies.map(\.id)).count, enemies.count)
            if index < signatures.count {
                XCTAssertEqual(enemies.first?.flightThreat?.kind, signatures[index])
            } else {
                XCTAssertEqual(compact.relayArenaStyle, .crown)
                XCTAssertNotNil(compact.relayWardenProgress)
            }
            for space in FlightSpace.allCases {
                let config = M11Routes.configuration(for: route, flightSpace: space)
                XCTAssertEqual(config.routePath, compact.routePath)
                XCTAssertEqual(config.worldTerrain, compact.worldTerrain)
                XCTAssertEqual(config.initialContent, compact.initialContent)
                XCTAssertEqual(config.initialPlayerPosition, compact.initialPlayerPosition)
                XCTAssertEqual(config.playableBounds.maxX, space.width - 80)
            }
        }
        for x in [-1.0, 1.0] { XCTAssertTrue(tangents.contains { abs($0.x - x) < 1e-8 }) }
        for y in [-1.0, 1.0] { XCTAssertTrue(tangents.contains { abs($0.y - y) < 1e-8 }) }
        XCTAssertTrue(tangents.contains { $0.x > 0 && $0.y > 0 })
        XCTAssertTrue(tangents.contains { $0.x < 0 && $0.y < 0 })
    }

    func testProductionRoutesCompleteAndReplayAcrossAllFlightSpaces() throws {
        for route in RouteID.flightExpansion {
            for space in FlightSpace.allCases {
                let config = M11Routes.configuration(for: route, flightSpace: space)
                let path = try XCTUnwrap(config.routePath)
                let terrain = try XCTUnwrap(config.worldTerrain)
                var game = FlybyNighterGame(config: config)
                _ = game.startRun()
                let limit = Int((config.routeLength / config.routeSpeed + 26) / tick)
                var controls: [GameInput] = []
                var damage: [String] = []
                var activeKinds = Set<String>()
                var input = GameInput()
                for step in 0..<limit where game.state.runState == .playing {
                    if step % 9 == 0 {
                        for enemy in game.state.enemies where enemy.isActive && !enemy.isRemoved {
                            if let threat = enemy.flightThreat, threat.phase == .active {
                                activeKinds.insert(String(describing: threat.kind))
                            }
                        }
                        if game.relayWarden != nil && game.relayWarden?.phase != .defeated {
                            let firing = game.relayWarden?.phase == .vulnerable
                            input = control(game, to: firing ? Vector2(x: 190, y: 382) : Vector2(x: 245, y: 300),
                                            fire: firing)
                        } else {
                            input = control(game, to: clearPoint(game, path: path, terrain: terrain))
                        }
                    }
                    controls.append(input)
                    for event in game.update(deltaTime: tick, input: input) {
                        if case .playerDamaged = event {
                            damage.append("\(Int(game.state.routeProgress)):\(game.state.player.position)")
                        }
                    }
                }
                let note = "\(route.rawValue) \(space) progress=\(game.state.routeProgress); damage=\(damage)"
                XCTAssertEqual(game.state.runState, .completed, note)
                XCTAssertGreaterThan(game.state.player.hp, 0, note)
                XCTAssertEqual(game.state.score, game.state.scoreBreakdown.total)
                if let signature = config.initialContent.enemies.first?.flightThreat?.kind,
                   route != .nightglassCrown {
                    XCTAssertTrue(activeKinds.contains(String(describing: signature)), note)
                }
                if route == .nightglassCrown { XCTAssertEqual(game.relayWarden?.phase, .defeated, note) }
                var replay = FlybyNighterGame(config: config)
                _ = replay.startRun()
                for control in controls { _ = replay.update(deltaTime: tick, input: control) }
                XCTAssertEqual(replay, game, note)
                _ = replay.restartRun()
                XCTAssertEqual(replay.state, .freshRun(config: config))
                XCTAssertNil(replay.relayWarden)
            }
        }
    }

    private func control(_ game: FlybyNighterGame, to preferred: Vector2, fire: Bool = false) -> GameInput {
        let position = game.state.player.position
        let step = game.config.playerSpeed * tick * 9
        let movement = Vector2(x: (preferred.x - position.x) / step,
                               y: (preferred.y - position.y) / step)
        return GameInput(movement: movement, isFiring: fire, aim: .forward)
    }

    // A legal-input pilot seeks an opening visible within the next 100 points,
    // and never edits the map, game state, health, or timing.
    private func clearPoint(_ game: FlybyNighterGame, path: RoutePath, terrain: WorldTerrain) -> Vector2 {
        let p = game.state.player.position
        let candidates = [160.0, 102, 222, 73, 257].flatMap { x in
            [300.0, 253, 347, 215, 391].map { Vector2(x: x, y: $0) }
        }.sorted { a, b in
            let center = game.config.initialPlayerPosition
            return a.distanceSquared(to: center) + a.distanceSquared(to: p) * 0.5
                 < b.distanceSquared(to: center) + b.distanceSquared(to: p) * 0.5
        }
        guard let here = path.frame(at: game.state.routeProgress)?.origin else { return p }
        let ahead = path.frame(at: min(path.length, game.state.routeProgress + 100))?.origin ?? here
        let start = Vector2(x: here.x + p.x, y: here.y + p.y)
        let r = game.config.playerCollisionRadius + 5
        return candidates.first { point in
            let now = Vector2(x: here.x + point.x, y: here.y + point.y)
            let then = Vector2(x: ahead.x + point.x, y: ahead.y + point.y)
            return terrain.firstContact(from: start, to: now, radius: r) == nil &&
                   terrain.firstContact(from: now, to: then, radius: r) == nil
        } ?? p
    }

    func testThreatPhaseAndCounterContracts() {
        var wisp = FlightThreat(.railWisp, facing: .forward)
        XCTAssertFalse(wisp.advance(1.28, visible: true))
        XCTAssertFalse(wisp.advance(0.10, visible: false))
        XCTAssertFalse(wisp.advance(1.29, visible: true))
        XCTAssertTrue(wisp.advance(0.01, visible: true))
        _ = wisp.advance(0.45, visible: true)
        XCTAssertEqual(wisp.displacement.x, FlightThreat.wispDistance * 0.5, accuracy: 1e-9)
        var kite = FlightThreat(.mirrorKite, facing: .up)
        XCTAssertFalse(kite.blocks(Vector2(y: -2)))
        _ = kite.advance(FlightThreat.warningDuration, visible: true)
        XCTAssertTrue(kite.blocks(Vector2(y: -2)))
        XCTAssertFalse(kite.blocks(Vector2(x: 2)))
        XCTAssertFalse(kite.blocks(Vector2(y: 2)))
        _ = kite.advance(kite.activeDuration, visible: true)
        XCTAssertFalse(kite.blocks(Vector2(y: -2)))
        let arena = RelayArenaStyle.crown
        XCTAssertNotEqual(arena.lane(0).box, arena.lane(1).box)
        let firingLane = Vector2(x: 190, y: arena.core.y)
        let shelter = Vector2(x: 245, y: 300)
        for index in 0...1 {
            let pulse = arena.lane(index)
            XCTAssertTrue(pulse.box.contains(circleCenter: firingLane, circleRadius: 14, boxCenter: pulse.center))
            XCTAssertFalse(pulse.box.contains(circleCenter: shelter, circleRadius: 14, boxCenter: pulse.center))
        }
        var loom = RelayWarden(health: 8, opensWithTwoPulses: true)
        XCTAssertEqual(loom.hit(), [.blocked])
        _ = loom.advance(RelayWarden.warningDuration + RelayWarden.pulseDuration + 0.001)
        XCTAssertEqual(loom.phase, .interval)
        _ = loom.advance(RelayWarden.intervalDuration + 0.001)
        XCTAssertEqual(loom.lane, 1)
        _ = loom.advance(RelayWarden.warningDuration + RelayWarden.pulseDuration + 0.001)
        XCTAssertEqual(loom.hit(), [.damaged(remaining: 7)])
    }
}
