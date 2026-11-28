import XCTest
@testable import FlybyNighterCore

final class M9CombatTests: XCTestCase {
    func testAimVectorsRotateSpreadAndPreserveForward() {
        XCTAssertEqual(FireDirection.forward.projectileVelocities(speed: 100, spread: true),
                       [Vector2(x: 100), Vector2(x: 100, y: 25), Vector2(x: 100, y: -25)])
        XCTAssertEqual(FireDirection.up.projectileVelocities(speed: 100, spread: true),
                       [Vector2(y: 100), Vector2(x: -25, y: 100), Vector2(x: 25, y: 100)])
        XCTAssertEqual(FireDirection.backward.projectileVelocities(speed: 100, spread: false),
                       [Vector2(x: -100)])
        XCTAssertEqual(FireDirection.down.projectileVelocities(speed: 100, spread: false),
                       [Vector2(y: -100)])
    }

    func testAimDeadZoneAndKeyFallback() {
        XCTAssertEqual(FireDirection.fromDrag(Vector2(x: 2, y: 2)), .forward)
        XCTAssertEqual(FireDirection.fromDrag(Vector2(x: -40, y: 40)), .backward)
        XCTAssertEqual(FireDirection.fromDrag(Vector2(y: 40)), .up)
        var keys = AimKeyState()
        keys.press(.up)
        keys.press(.backward)
        XCTAssertEqual(keys.direction, .backward)
        keys.release(.backward)
        XCTAssertEqual(keys.direction, .up)
        keys.reset()
        XCTAssertEqual(keys.direction, .forward)
    }

    func testIndependentFireAndNoAimOnlyShot() {
        var config = GameConfig.m1
        config.initialContent = .empty
        var game = FlybyNighterGame(config: config)
        _ = game.startRun()
        _ = game.update(deltaTime: 0, input: GameInput(aim: .up))
        XCTAssertTrue(game.state.projectiles.isEmpty)
        _ = game.update(deltaTime: 0, input: GameInput(isFiring: true, aim: .up))
        XCTAssertEqual(game.state.projectiles.first?.velocity, Vector2(y: config.bulletSpeed))
        XCTAssertEqual(game.state.projectiles.first?.position.y, config.initialPlayerPosition.y + 24)
    }

    func testFixedDriverFramePartitionAndInterruptionBound() {
        var config = GameConfig.m1
        config.initialContent = .empty
        var a = FlybyNighterGame(config: config)
        var b = FlybyNighterGame(config: config)
        _ = a.startRun()
        _ = b.startRun()
        var first = FixedStepDriver()
        var second = FixedStepDriver()
        let input = GameInput(movement: Vector2(y: 0.2), isFiring: true)
        let eventsA = (0..<60).flatMap { _ in first.advance(game: &a, frameDelta: 1.0/60, input: input) }
        let eventsB = (0..<30).flatMap { _ in second.advance(game: &b, frameDelta: 1.0/30, input: input) }
        XCTAssertEqual(a.state, b.state)
        XCTAssertEqual(eventsA, eventsB)
        let before = a.state.elapsedTime
        XCTAssertTrue(first.advance(game: &a, frameDelta: .infinity, input: input).isEmpty)
        _ = first.advance(game: &a, frameDelta: 10, input: input)
        XCTAssertEqual(a.state.elapsedTime - before, 0.25, accuracy: 1e-9)
    }
}
