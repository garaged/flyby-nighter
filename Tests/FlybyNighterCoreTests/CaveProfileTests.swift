import XCTest
@testable import FlybyNighterCore

final class CaveProfileTests: XCTestCase {
    func testInterpolatesBothWallsAndIncludesEndpoints() throws {
        let profile = try CaveProfile(sections: [
            CaveSection(x: 0, floor: 0, ceiling: 100),
            CaveSection(x: 100, floor: 20, ceiling: 140),
            CaveSection(x: 200, floor: -20, ceiling: 100)
        ], minimumRadius: 10, maximumSlope: 1)
        XCTAssertEqual(profile.opening(at: 0)?.floor, 0)
        XCTAssertEqual(profile.opening(at: 50)?.floor, 10)
        XCTAssertEqual(profile.opening(at: 50)?.ceiling, 120)
        XCTAssertEqual(profile.opening(at: 100)?.floor, 20)
        XCTAssertEqual(profile.opening(at: 200)?.ceiling, 100)
        XCTAssertNil(profile.opening(at: -0.01))
        XCTAssertNil(profile.opening(at: 200.01))
        XCTAssertNil(profile.opening(at: .nan))
    }

    func testRejectsMalformedAndTooNarrowGeometry() {
        let a = CaveSection(x: 0, floor: 0, ceiling: 100)
        func error(_ sections: [CaveSection], radius: Double = 10, slope: Double = 2) -> CaveProfileError? {
            do { _ = try CaveProfile(sections: sections, minimumRadius: radius, maximumSlope: slope); return nil }
            catch { return error as? CaveProfileError }
        }
        XCTAssertEqual(error([a]), .tooFewSections)
        XCTAssertEqual(error([a, CaveSection(x: .nan, floor: 0, ceiling: 100)]), .nonFiniteSection(index: 1))
        XCTAssertEqual(error([a, CaveSection(x: 0, floor: 0, ceiling: 100)]), .unorderedSections(index: 1))
        XCTAssertEqual(error([a, CaveSection(x: -1, floor: 0, ceiling: 100)]), .unorderedSections(index: 1))
        XCTAssertEqual(error([a, CaveSection(x: 100, floor: 0, ceiling: 19)]), .insufficientClearance(index: 1))
        XCTAssertEqual(error([a, CaveSection(x: 1, floor: 3, ceiling: 103)]), .slopeTooSteep(index: 1))
        XCTAssertEqual(error([a, CaveSection(x: 10, floor: 0, ceiling: 100)], radius: -.infinity), .invalidConstraints)
    }

    func testClearanceRemainsValidBetweenSections() throws {
        let profile = try CaveProfile(sections: [
            CaveSection(x: 0, floor: -30, ceiling: 30),
            CaveSection(x: 100, floor: 20, ceiling: 42)
        ], minimumRadius: 10, maximumSlope: 1)
        for x in 0...100 {
            let opening = try XCTUnwrap(profile.opening(at: Double(x)))
            XCTAssertGreaterThanOrEqual(opening.ceiling - opening.floor, 20)
        }
    }
}
