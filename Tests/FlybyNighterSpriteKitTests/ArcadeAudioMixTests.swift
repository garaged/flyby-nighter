import XCTest
import FlybyNighterCore
@testable import FlybyNighterSpriteKit

final class ArcadeAudioMixTests: XCTestCase {
    func testLevelsCycleIndependentlyWithoutOverridingMute() {
        var mix = ArcadeAudioMix(enabled: false)
        for expected in [75, 100, 0, 25, 50] {
            mix.cycle(.ambience)
            XCTAssertEqual(mix.ambience, expected)
            XCTAssertEqual(mix.effects, 100)
            XCTAssertFalse(mix.canPlay)
        }
        mix.cycle(.effects)
        XCTAssertEqual(mix.effects, 0)
        XCTAssertEqual(mix.ambience, 50)
    }

    func testLifecycleAndInterruptionGatesAreIndependent() {
        var mix = ArcadeAudioMix()
        XCTAssertTrue(mix.canPlay)
        mix.lifecyclePaused = true
        mix.interruptionBegan()
        mix.interruptionEnded(shouldResume: true)
        XCTAssertFalse(mix.canPlay)
        mix.lifecyclePaused = false
        XCTAssertTrue(mix.canPlay)
        mix.interruptionBegan()
        mix.setEnabled(true)
        XCTAssertFalse(mix.canPlay)
        mix.interruptionEnded(shouldResume: false)
        XCTAssertFalse(mix.canPlay)
        mix.setEnabled(false)
        mix.setEnabled(true)
        XCTAssertTrue(mix.canPlay)
    }

    func testMixerHasWorstCaseHeadroomAtMaximumLevels() {
        var mix = ArcadeAudioMix()
        mix.cycle(.ambience)
        mix.cycle(.ambience)
        XCTAssertEqual(mix.ambience, 100)
        XCTAssertLessThan(8 * 0.24 * 1.35 * mix.effectVoiceGain + ArcadeMusic.peakLimit * mix.ambientGain, 1)
    }

    func testInterruptionCannotOverrideMasterMute() {
        var mix = ArcadeAudioMix(enabled: false)
        mix.interruptionBegan()
        mix.interruptionEnded(shouldResume: true)
        XCTAssertFalse(mix.canPlay)
    }
}
