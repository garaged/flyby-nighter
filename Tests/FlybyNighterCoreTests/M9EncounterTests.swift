import XCTest
@testable import FlybyNighterCore

final class M9EncounterTests: XCTestCase {
    private func emptyConfig() -> GameConfig {
        var config = GameConfig.m1
        config.initialContent = .empty
        config.encounterStarts = [0, 1000]
        return config
    }

    func testStreakAwardsCapAndResetAtEncounterBoundary() {
        var game = FlybyNighterGame(config: emptyConfig())
        _ = game.startRun()
        _ = game.update(deltaTime: 0)
        for _ in 0..<5 { _ = game.recordEnemyRemoved() }
        XCTAssertEqual(game.state.scoreBreakdown.enemyPoints, 500)
        XCTAssertEqual(game.state.scoreBreakdown.streakBonus, 275)
        XCTAssertEqual(game.state.streakCount, 4)
        _ = game.update(deltaTime: 10)
        XCTAssertEqual(game.state.streakCount, 0)
        _ = game.recordEnemyRemoved()
        XCTAssertEqual(game.state.score, 875)
        XCTAssertEqual(game.state.score, game.state.scoreBreakdown.total)
    }

    func testShieldPreservesStreakButHealthLossResetsIt() {
        var game = FlybyNighterGame(config: emptyConfig())
        _ = game.startRun()
        _ = game.update(deltaTime: 0)
        _ = game.recordEnemyRemoved()
        _ = game.collectGift(.shield)
        _ = game.collectGift(.shield)
        XCTAssertEqual(game.state.player.shieldCharges, 1)
        XCTAssertEqual(game.applyDamage(from: .enemyBullet), [.shieldUsed])
        XCTAssertEqual(game.state.streakCount, 1)
        XCTAssertEqual(game.applyDamage(from: .enemyBullet), [.damageIgnored])
        _ = game.recordEnemyRemoved()
        XCTAssertEqual(game.state.scoreBreakdown.streakBonus, 25)
        _ = game.update(deltaTime: game.config.postHitInvulnerability)
        _ = game.applyDamage(from: .staticObstacle)
        XCTAssertEqual(game.state.player.hp, 2)
        XCTAssertEqual(game.state.streakCount, 0)
        _ = game.recordEnemyRemoved()
        XCTAssertEqual(game.state.scoreBreakdown.streakBonus, 25)
    }

    func testScoreArithmeticSaturatesInsteadOfOverflowing() {
        var config = emptyConfig()
        config.enemyScore = Int.max
        var game = FlybyNighterGame(config: config)
        _ = game.startRun()
        _ = game.update(deltaTime: 0)
        _ = game.recordEnemyRemoved()
        _ = game.recordEnemyRemoved()
        XCTAssertEqual(game.state.score, Int.max)
        XCTAssertEqual(game.state.scoreBreakdown.total, Int.max)
        XCTAssertGreaterThan(game.state.scoreBreakdown.streakBonus, 0)
    }

    func testSweptCircleDetectsCrossingAndRejectsNearMiss() {
        let a = Vector2(x: -40)
        let b = Vector2(x: 40)
        XCTAssertTrue(Vector2.sweptCircleHit(from: a, to: b,
            targetFrom: Vector2(y: -20), targetTo: Vector2(y: 20), radius: 4))
        XCTAssertFalse(Vector2.sweptCircleHit(from: a, to: b,
            targetFrom: Vector2(y: 5), targetTo: Vector2(y: 5), radius: 4))
    }

    func testNeedlerWarnsBeforeMovingAndGateWarningIsSafe() {
        var config = emptyConfig()
        config.initialContent = GameContent(enemies: [
            EnemyState(id: 1, kind: .needler, spawnProgress: 0,
                position: Vector2(x: 370, y: 300), velocity: Vector2(x: -200),
                hp: 1, collisionRadius: 14)
        ])
        var game = FlybyNighterGame(config: config)
        _ = game.startRun()
        _ = game.update(deltaTime: 0.25)
        XCTAssertTrue(game.state.enemies[0].isTelegraphing)
        XCTAssertEqual(game.state.enemies[0].position.x, 370)
        _ = game.update(deltaTime: 0.31)
        XCTAssertFalse(game.state.enemies[0].isTelegraphing)
        _ = game.update(deltaTime: 0.1)
        XCTAssertLessThan(game.state.enemies[0].position.x, 370)

        let gate = ObstacleState(id: 1, kind: .pulseGate, spawnProgress: 0,
            position: Vector2(), velocity: Vector2(),
            collisionBox: CollisionBox(halfWidth: 10, halfHeight: 20),
            pulsePeriod: 2, pulseDangerDuration: 0.7)
        XCTAssertTrue(gate.isWarning(elapsedTime: 1.8))
        XCTAssertFalse(gate.isDangerous(elapsedTime: 1.8))
        XCTAssertFalse(gate.isWarning(elapsedTime: 2.1))
        XCTAssertTrue(gate.isDangerous(elapsedTime: 2.1))
    }

    func testExpiredGiftAndObstacleDoNotRespawnOrAwardPoints() {
        var config = emptyConfig()
        config.initialContent = GameContent(
            gifts: [GiftState(id: 1, kind: .rapid, spawnProgress: 0,
                              position: Vector2(x: -500, y: 0))],
            obstacles: [ObstacleState(id: 1, kind: .staticObstacle, spawnProgress: 0,
                position: Vector2(x: -100, y: 0), velocity: Vector2(x: -100),
                collisionBox: CollisionBox(halfWidth: 10, halfHeight: 20))])
        var game = FlybyNighterGame(config: config)
        _ = game.startRun()
        _ = game.update(deltaTime: 0.1)
        XCTAssertTrue(game.state.gifts[0].isExpired)
        XCTAssertFalse(game.state.gifts[0].isCollected)
        XCTAssertTrue(game.state.obstacles[0].isExpired)
        XCTAssertFalse(game.state.obstacles[0].isActive)
        XCTAssertEqual(game.state.score, 0)
        XCTAssertTrue(game.update(deltaTime: 0.1).isEmpty)
    }
    func testMultipleProjectilesCannotAwardOneEnemyTwice() {
        var config = emptyConfig()
        config.initialContent = GameContent(enemies: [
            EnemyState(id: 1, kind: .sentry, spawnProgress: 0,
                position: Vector2(x: config.initialPlayerPosition.x + 24,
                                  y: config.initialPlayerPosition.y),
                velocity: Vector2(), hp: 1, collisionRadius: 12)
        ])
        var game = FlybyNighterGame(config: config)
        _ = game.startRun()
        _ = game.collectGift(.spread)
        let events = game.update(deltaTime: 0, input: GameInput(isFiring: true))
        XCTAssertEqual(events.filter { if case .enemyRemoved = $0 { return true }; return false }.count, 1)
        XCTAssertEqual(game.state.scoreBreakdown.enemyPoints, config.enemyScore)
        XCTAssertEqual(game.state.scoreBreakdown.streakBonus, 0)
    }

    func testFatalDamageOnExitWinsOverCompletionAndFreezesAwards() {
        var config = emptyConfig()
        config.maxHP = 1
        config.routeLength = 1
        config.initialContent = GameContent(obstacles: [
            ObstacleState(id: 1, kind: .staticObstacle, spawnProgress: 0,
                position: config.initialPlayerPosition, velocity: Vector2(),
                collisionBox: CollisionBox(halfWidth: 20, halfHeight: 20))
        ])
        var game = FlybyNighterGame(config: config)
        _ = game.startRun()
        let events = game.update(deltaTime: 1)
        XCTAssertEqual(game.state.runState, .failed)
        XCTAssertTrue(events.contains(.runFailed(score: 0)))
        XCTAssertEqual(game.state.scoreBreakdown.completionBonus, 0)
        XCTAssertTrue(game.collectGift(.shield).isEmpty)
        XCTAssertTrue(game.recordEnemyRemoved().isEmpty)
        XCTAssertEqual(game.state.score, 0)
    }
}
