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

    func testInteriorIslandCreatesTwoPathsAndSweptContact() throws {
        let cave = try CaveProfile(sections: [
            CaveSection(x: 0, floor: 0, ceiling: 100),
            CaveSection(x: 100, floor: 0, ceiling: 100)
        ], minimumRadius: 5, maximumSlope: 0,
        islands: [CaveIsland(minX: 40, maxX: 60, minY: 40, maxY: 60)])
        XCTAssertEqual(cave.openings(at: 50).count, 2)
        XCTAssertEqual(cave.openings(at: 30).count, 1)
        XCTAssertEqual(cave.openings(at: 35, horizontalClearance: 5).count, 2)
        let start = Vector2(x: 10, y: 50)
        let end = Vector2(x: 90, y: 50)
        let hit = try XCTUnwrap(cave.firstContact(from: start, to: end, radius: 5))
        XCTAssertEqual(hit.boundary, .island)
        XCTAssertEqual(hit.fraction, 0.3125, accuracy: 1e-9)
        XCTAssertFalse(cave.containsPoint(Vector2(x: 50, y: 50)))
        XCTAssertFalse(cave.containsCircle(at: Vector2(x: 35, y: 50), radius: 5))
        for y in [20.0, 80.0] {
            XCTAssertNil(cave.firstContact(from: Vector2(x: 10, y: y), to: Vector2(x: 90, y: y), radius: 5))
            XCTAssertTrue(cave.containsCircle(at: Vector2(x: 50, y: y), radius: 5))
        }
    }

    func testIslandCannotSealEitherPathOrOverlapAnotherIsland() {
        let sections = [CaveSection(x: 0, floor: 0, ceiling: 100),
                        CaveSection(x: 100, floor: 0, ceiling: 100)]
        XCTAssertThrowsError(try CaveProfile(sections: sections, minimumRadius: 5, maximumSlope: 0,
            islands: [CaveIsland(minX: 40, maxX: 60, minY: 5, maxY: 60)])) {
            XCTAssertEqual($0 as? CaveProfileError, .islandBlocksPassage(index: 0))
        }
        XCTAssertThrowsError(try CaveProfile(sections: sections, minimumRadius: 5, maximumSlope: 0,
            islands: [CaveIsland(minX: 30, maxX: 50, minY: 40, maxY: 60),
                      CaveIsland(minX: 45, maxX: 70, minY: 40, maxY: 60)])) {
            XCTAssertEqual($0 as? CaveProfileError, .overlappingIslands(index: 1))
        }
    }

}
