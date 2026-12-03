import XCTest
@testable import FlybyNighterCore

final class CaveCollisionTests: XCTestCase {
    func testFastSweepAndStartingContact() throws {
        let cave = try CaveProfile(sections: [
            CaveSection(x: 0, floor: 0, ceiling: 100),
            CaveSection(x: 100, floor: 0, ceiling: 100)
        ], minimumRadius: 5, maximumSlope: 1)
        let hit = try XCTUnwrap(cave.firstContact(from: Vector2(x: 50, y: 50), to: Vector2(x: 50, y: -50), radius: 5))
        XCTAssertEqual(hit.fraction, 0.45, accuracy: 1e-9)
        XCTAssertEqual(hit.boundary, .floor)
        XCTAssertEqual(cave.firstContact(from: Vector2(x: 50, y: 5), to: Vector2(x: 50, y: 5), radius: 5)?.fraction, 0)
        XCTAssertNil(cave.firstContact(from: Vector2(x: 25, y: 50), to: Vector2(x: 75, y: 50), radius: 5))
    }

    func testSlopeCornerAndInvalidInput() throws {
        let cave = try CaveProfile(sections: [
            CaveSection(x: 0, floor: 0, ceiling: 100),
            CaveSection(x: 50, floor: 25, ceiling: 125),
            CaveSection(x: 100, floor: 0, ceiling: 100)
        ], minimumRadius: 5, maximumSlope: 1)
        let hit = try XCTUnwrap(cave.firstContact(from: Vector2(x: 50, y: 70), to: Vector2(x: 50, y: 0), radius: 5))
        XCTAssertEqual(hit.boundary, .floor)
        XCTAssertLessThan(hit.fraction, 45.0 / 70.0)
        XCTAssertNil(cave.firstContact(from: Vector2(x: .nan, y: 0), to: Vector2(), radius: 1))
        XCTAssertNil(cave.firstContact(from: Vector2(), to: Vector2(), radius: -1))
    }
    func testTouchingWallCanMoveAwayOrSlideButNotIntoWall() throws {
        let cave = try CaveProfile(sections: [
            CaveSection(x: 0, floor: 0, ceiling: 100),
            CaveSection(x: 100, floor: 0, ceiling: 100)
        ], minimumRadius: 5, maximumSlope: 1)
        let start = Vector2(x: 50, y: 5)
        XCTAssertNil(cave.firstContact(from: start, to: Vector2(x: 50, y: 10), radius: 5))
        XCTAssertNil(cave.firstContact(from: start, to: Vector2(x: 60, y: 5), radius: 5))
        XCTAssertEqual(cave.firstContact(from: start, to: Vector2(x: 50, y: 0), radius: 5)?.fraction, 0)
        XCTAssertEqual(cave.firstContact(from: Vector2(x: 50, y: 4), to: Vector2(x: 50, y: 10), radius: 5)?.fraction, 0)
    }

}
