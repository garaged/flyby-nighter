import XCTest
@testable import FlybyNighterSpriteKit

final class AmbientCrossfadeTests: XCTestCase {
    func testTwoBedsCrossfadeAndOldSlotRetiresExactlyOnce() {
        var fade = AmbientCrossfade()
        XCTAssertEqual(fade.gains, [0, 0])
        XCTAssertEqual(fade.begin(), 0)
        XCTAssertEqual(fade.gains, [1, 0])
        XCTAssertEqual(fade.begin(), 1)
        XCTAssertEqual(fade.gains, [1, 0])
        XCTAssertNil(fade.advance(AmbientCrossfade.duration / 2))
        XCTAssertEqual(fade.gains[0], 0.5, accuracy: 1e-9)
        XCTAssertEqual(fade.gains[1], 0.5, accuracy: 1e-9)
        XCTAssertEqual(fade.advance(AmbientCrossfade.duration), 0)
        XCTAssertEqual(fade.gains, [0, 1])
        XCTAssertNil(fade.advance(1))
        fade.reset()
        XCTAssertEqual(fade.gains, [0, 0])
    }

    func testInterruptedCrossfadesKeepLouderBedAndBoundTotalGain() {
        var fade = AmbientCrossfade()
        _ = fade.begin()
        _ = fade.begin()
        _ = fade.advance(0.02)
        let louder = fade.gains[0]
        XCTAssertEqual(fade.begin(), 1)
        XCTAssertEqual(fade.gains[0], louder, accuracy: 1e-9)
        for _ in 0..<50 {
            _ = fade.advance(0.01)
            _ = fade.begin()
            XCTAssertLessThanOrEqual(fade.gains.reduce(0, +), 1)
            XCTAssertTrue(fade.gains.allSatisfy { $0 >= 0 })
        }
    }

    func testEnvelopeIsContinuousForShortAndLongCues() {
        for duration in [0.045, 0.055, 0.09, 0.3] {
            XCTAssertEqual(ArcadeToneEnvelope.gain(time: 0, duration: duration), 0)
            XCTAssertEqual(ArcadeToneEnvelope.gain(time: duration, duration: duration), 0)
            var previous = 0.0
            for frame in 1...1000 {
                let gain = ArcadeToneEnvelope.gain(time: duration * Double(frame) / 1000, duration: duration)
                XCTAssertGreaterThanOrEqual(gain, 0)
                XCTAssertLessThanOrEqual(gain, 1)
                XCTAssertLessThan(abs(gain - previous), 0.04)
                previous = gain
            }
        }
    }
}
