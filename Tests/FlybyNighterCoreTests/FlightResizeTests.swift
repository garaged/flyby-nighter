import XCTest
@testable import FlybyNighterCore

final class FlightResizeTests: XCTestCase {
    func testWideningPreservesRunAndActiveEntitiesAndExtendsActualMovement() {
        var game = FlybyNighterGame(config: M11Routes.configuration(for: .neonRift, flightSpace: .compact))
        _ = game.startRun()
        for _ in 0..<240 {
            _ = game.update(deltaTime: FixedStepDriver.tick, input: GameInput(isFiring: true))
        }
        let before = game.state
        XCTAssertTrue(game.resizeFlightSpace(to: .panoramic, route: .neonRift))
        XCTAssertEqual(game.state.player, before.player)
        XCTAssertEqual(game.state.routeProgress, before.routeProgress)
        XCTAssertEqual(game.state.elapsedTime, before.elapsedTime)
        XCTAssertEqual(game.state.scoreBreakdown, before.scoreBreakdown)
        XCTAssertEqual(game.state.projectiles, before.projectiles)
        XCTAssertEqual(game.state.enemies.filter(\.isActive), before.enemies.filter(\.isActive))
        XCTAssertEqual(game.state.gifts.filter(\.isActive), before.gifts.filter(\.isActive))
        XCTAssertEqual(game.state.obstacles.filter(\.isActive), before.obstacles.filter(\.isActive))
        XCTAssertGreaterThan(game.config.playableBounds.maxX, 1000)
        XCTAssertEqual(game.config.flightSpace, .panoramic)
        XCTAssertEqual(game.config.initialContent, M11Routes.configuration(for: .neonRift, flightSpace: .panoramic).initialContent)
    }

    func testNarrowingNeverTeleportsPlayerAndWaitsForSafeBounds() {
        var game = FlybyNighterGame(config: M11Routes.configuration(for: .glassTide, flightSpace: .panoramic))
        _ = game.startRun()
        let original = game.state
        XCTAssertGreaterThan(original.player.position.x, 320)
        XCTAssertFalse(game.resizeFlightSpace(to: .compact, route: .glassTide))
        XCTAssertEqual(game.state, original)
        XCTAssertEqual(game.config.flightSpace, .panoramic)
        XCTAssertFalse(game.resizeFlightSpace(to: .panoramic, route: .glassTide))
    }

    func testLiveExpansionAllowsTravelAndSafeShrinkPreservesPosition() {
        var game = FlybyNighterGame(config: M11Routes.configuration(for: .neonRift, flightSpace: .compact))
        _ = game.startRun()
        let original = game.state.player.position
        XCTAssertTrue(game.resizeFlightSpace(to: .panoramic, route: .neonRift))
        XCTAssertEqual(game.state.player.position, original)
        XCTAssertTrue(game.resizeFlightSpace(to: .compact, route: .neonRift))
        XCTAssertEqual(game.state.player.position, original)
        XCTAssertTrue(game.resizeFlightSpace(to: .panoramic, route: .neonRift))
        for _ in 0..<100 {
            _ = game.update(deltaTime: FixedStepDriver.tick, input: GameInput(movement: Vector2(x: 1)))
            if game.state.player.position.x > 330 { break }
        }
        XCTAssertGreaterThan(game.state.player.position.x, 320)
        let before = game.state
        XCTAssertFalse(game.resizeFlightSpace(to: .compact, route: .neonRift))
        XCTAssertEqual(game.state, before)
        for _ in 0..<100 {
            _ = game.update(deltaTime: FixedStepDriver.tick, input: GameInput(movement: Vector2(x: -1)))
            if game.state.player.position.x <= 320 { break }
        }
        let safe = game.state.player.position
        XCTAssertTrue(game.resizeFlightSpace(to: .compact, route: .neonRift))
        XCTAssertEqual(game.state.player.position, safe)
    }

    func testAdaptiveScoresHaveSeparateNamespace() {
        XCTAssertFalse(FlightSpace.allCases.map(\.scoringVersion).contains(FlightSpace.mixedScoringVersion))
        XCTAssertFalse(FlightSpace.allCases.map(\.scoringVersion).contains("m11-flight-400"))
    }
}
