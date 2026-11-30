import XCTest
@testable import FlybyNighterSpriteKit

final class M10EnvironmentStyleTests: XCTestCase {
    func testSixModuleCycleAndContinuousWrap() {
        for route in [ArcadeEnvironmentStyle(routeID: .neonRift), ArcadeEnvironmentStyle(routeID: .glassTide)] {
            XCTAssertEqual(Set((0..<6).map { route.module(at: $0) }).count, 6)
            for index in 0..<12 {
                XCTAssertEqual(route.module(at: index), route.module(at: index + 6))
            }
            XCTAssertEqual(route.offset(progress: ArcadeEnvironmentStyle.period * 2, speed: 0.5, reducedMotion: false), 0, accuracy: 0.001)
            XCTAssertEqual(route.offset(progress: 1234, speed: 0.65, reducedMotion: true), 0)
            XCTAssertEqual(route.offset(progress: .infinity, speed: 0.65, reducedMotion: false), 0)
            for width in [320.0, 844, 1024, 1920] {
                XCTAssertGreaterThanOrEqual(Double(route.tileCount(width: width)) * ArcadeEnvironmentStyle.tileWidth,
                                            width + ArcadeEnvironmentStyle.period)
            }
        }
    }
}
