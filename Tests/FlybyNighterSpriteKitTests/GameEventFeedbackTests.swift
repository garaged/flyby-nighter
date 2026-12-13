#if canImport(SpriteKit)
import XCTest
import FlybyNighterCore
@testable import FlybyNighterSpriteKit

final class GameEventFeedbackTests: XCTestCase {
    func testGuardedHitHasAudibleAndVisualFeedback() {
        let feedback = GameEventFeedbackMapper.feedback(for: .enemyGuarded)
        XCTAssertEqual(feedback?.audioCue, .shieldUsed)
        XCTAssertEqual(feedback?.visualCue, .enemyGuarded)
    }

    func testMajorGameplayEventsMapToExpectedAudioAndVisualCues() {
        XCTAssertEqual(
            GameEventFeedbackMapper.feedback(for: .playerFired(projectileCount: 1)),
            GameEventFeedback(audioCue: .playerShot, visualCue: .playerShot)
        )
        XCTAssertEqual(
            GameEventFeedbackMapper.feedback(for: .enemyRemoved(score: 100)),
            GameEventFeedback(audioCue: .enemyRemoved, visualCue: .enemyRemoved)
        )
        XCTAssertEqual(
            GameEventFeedbackMapper.feedback(for: .playerDamaged(remainingHP: 2)),
            GameEventFeedback(audioCue: .playerDamaged, visualCue: .playerDamaged)
        )
        XCTAssertEqual(
            GameEventFeedbackMapper.feedback(for: .giftCollected(.rapid)),
            GameEventFeedback(audioCue: .rapidCollected, visualCue: .giftCollected(.rapid))
        )
        XCTAssertEqual(
            GameEventFeedbackMapper.feedback(for: .shieldUsed),
            GameEventFeedback(audioCue: .shieldUsed, visualCue: .shieldUsed)
        )
        XCTAssertEqual(
            GameEventFeedbackMapper.feedback(for: .routeCompleted(score: 500)),
            GameEventFeedback(audioCue: .runCompleted, visualCue: .runCompleted)
        )
        XCTAssertEqual(
            GameEventFeedbackMapper.feedback(for: .runFailed(score: 100)),
            GameEventFeedback(audioCue: .runFailed, visualCue: .runFailed)
        )
    }

    func testPowerExpirationHasAudioAndVisualCue() {
        XCTAssertEqual(
            GameEventFeedbackMapper.feedback(for: .powerExpired(.spread)),
            GameEventFeedback(audioCue: .spreadExpired, visualCue: .powerExpired(.spread))
        )
    }

    func testGiftCuesAreDistinct() {
        XCTAssertEqual(GameEventFeedbackMapper.feedback(for: .giftCollected(.rapid))?.audioCue, .rapidCollected)
        XCTAssertEqual(GameEventFeedbackMapper.feedback(for: .giftCollected(.spread))?.audioCue, .spreadCollected)
        XCTAssertEqual(GameEventFeedbackMapper.feedback(for: .giftCollected(.shield))?.audioCue, .shieldCollected)
    }

    func testWeaponFeedbackTracksOrderedAcquisitionRefreshReplacementAndExpiry() {
        var weapon = WeaponFeedbackState(power: nil)
        XCTAssertEqual(weapon.feedback(for: .runStarted), GameEventFeedback(audioCue: .launch, visualCue: .runStarted))
        XCTAssertEqual(weapon.feedback(for: .playerFired(projectileCount: 1))?.audioCue, .playerShot)
        _ = weapon.feedback(for: .giftCollected(.rapid))
        XCTAssertEqual(weapon.feedback(for: .playerFired(projectileCount: 1))?.audioCue, .rapidShot)
        _ = weapon.feedback(for: .giftCollected(.shield))
        _ = weapon.feedback(for: .giftCollected(.rapid))
        XCTAssertEqual(weapon.feedback(for: .playerFired(projectileCount: 1))?.visualCue, .poweredShot(.rapid))
        _ = weapon.feedback(for: .giftCollected(.spread))
        XCTAssertEqual(weapon.feedback(for: .playerFired(projectileCount: 3))?.audioCue, .spreadShot)
        XCTAssertEqual(weapon.feedback(for: .powerExpired(.spread))?.audioCue, .spreadExpired)
        XCTAssertEqual(weapon.feedback(for: .playerFired(projectileCount: 1))?.audioCue, .playerShot)
    }

    func testRoutineEventsDoNotCreateFeedback() {
        XCTAssertNil(GameEventFeedbackMapper.feedback(for: .enemyFired(enemyID: 1)))
        XCTAssertNil(GameEventFeedbackMapper.feedback(for: .damageIgnored))
    }
}

#endif
