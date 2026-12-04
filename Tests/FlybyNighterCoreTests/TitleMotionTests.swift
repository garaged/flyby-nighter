import XCTest
@testable import FlybyNighterCore

final class TitleMotionTests: XCTestCase {
    func testTitleMotionAndReducedMotion() {
        var clock = TitleMotion()
        XCTAssertEqual(clock.shipOffset(reducedMotion: false), 0)
        for _ in 0..<4 { clock.advance(deltaTime: 0.25, reducedMotion: false) }
        XCTAssertGreaterThan(clock.shipOffset(reducedMotion: false), 0)
        XCTAssertGreaterThan(clock.backgroundProgress, 0)
        let paused = clock
        clock.advance(deltaTime: 100, reducedMotion: true)
        XCTAssertEqual(clock, paused)
        XCTAssertEqual(clock.shipOffset(reducedMotion: true), 0)
    }

    func testInvalidAndInterruptedDeltasAreBounded() {
        var a = TitleMotion()
        var b = TitleMotion()
        a.advance(deltaTime: .nan, reducedMotion: false)
        a.advance(deltaTime: -1, reducedMotion: false)
        XCTAssertEqual(a, b)
        a.advance(deltaTime: 1000, reducedMotion: false)
        b.advance(deltaTime: 0.25, reducedMotion: false)
        XCTAssertEqual(a, b)
    }
    func testEnginePulseIsBoundedAndReducedMotionIsStatic() {
        var motion = TitleMotion()
        for _ in 0..<100 {
            motion.advance(deltaTime: 0.1, reducedMotion: false)
            XCTAssertGreaterThanOrEqual(motion.engineOpacity(reducedMotion: false), 0.39)
            XCTAssertLessThanOrEqual(motion.engineOpacity(reducedMotion: false), 0.91)
            XCTAssertEqual(motion.engineOpacity(reducedMotion: true), 0.65)
        }
    }

}
