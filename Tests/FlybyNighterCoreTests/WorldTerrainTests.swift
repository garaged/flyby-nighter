import XCTest
@testable import FlybyNighterCore

final class WorldTerrainTests: XCTestCase {
    private func rectangle() throws -> WorldTerrain {
        try WorldTerrain(solids: [WorldSolid(vertices: [
            Vector2(x: 40, y: 40), Vector2(x: 60, y: 40),
            Vector2(x: 60, y: 60), Vector2(x: 40, y: 60)
        ])])
    }

    func testSweptShipAndProjectileContactInBothDirections() throws {
        let terrain = try rectangle()
        for (start, end) in [(Vector2(x: 10, y: 50), Vector2(x: 90, y: 50)),
                             (Vector2(x: 50, y: 90), Vector2(x: 50, y: 10))] {
            XCTAssertEqual(try XCTUnwrap(terrain.firstContact(from: start, to: end, radius: 5)).fraction, 0.3125, accuracy: 1e-9)
            XCTAssertEqual(try XCTUnwrap(terrain.firstContact(from: start, to: end, radius: 0)).fraction, 0.375, accuracy: 1e-9)
        }
        XCTAssertNil(terrain.firstContact(from: Vector2(x: 10, y: 20), to: Vector2(x: 90, y: 20), radius: 5))
        XCTAssertTrue(terrain.contains(Vector2(x: 50, y: 50)))
        XCTAssertTrue(terrain.contains(Vector2(x: 40, y: 50)))
        XCTAssertFalse(terrain.contains(Vector2(x: 30, y: 50)))
        XCTAssertEqual(terrain.firstContact(from: Vector2(x: 50, y: 50), to: Vector2(x: 70, y: 50), radius: 1)?.fraction, 0)
    }

    func testBoundaryRecoveryAndInvalidInputs() throws {
        let terrain = try rectangle()
        XCTAssertNil(terrain.firstContact(from: Vector2(x: 35, y: 50), to: Vector2(x: 30, y: 50), radius: 5))
        XCTAssertEqual(terrain.firstContact(from: Vector2(x: 35, y: 50), to: Vector2(x: 40, y: 50), radius: 5)?.fraction, 0)
        XCTAssertNil(terrain.firstContact(from: Vector2(x: .nan), to: Vector2(), radius: 1))
        XCTAssertNil(terrain.firstContact(from: Vector2(), to: Vector2(), radius: -1))
    }

    func testSweepFollowsTurnsRatherThanCuttingTheCorner() throws {
        let terrain = try WorldTerrain(solids: [WorldSolid(vertices: [
            Vector2(x: 7, y: -1), Vector2(x: 8, y: -1),
            Vector2(x: 8, y: 1), Vector2(x: 7, y: 1)
        ])])
        let path = try RoutePath(points: [Vector2(), Vector2(x: 10), Vector2(x: 10, y: 10)])
        let hit = try XCTUnwrap(terrain.firstContact(along: path, from: 5, through: 15,
            localStart: Vector2(), localEnd: Vector2(), radius: 0))
        XCTAssertEqual(hit, 0.2, accuracy: 1e-9)
        XCTAssertNil(terrain.firstContact(from: Vector2(x: 5), to: Vector2(x: 10, y: 5), radius: 0))
        XCTAssertThrowsError(try terrain.firstContact(along: path, from: 15, through: 5,
            localStart: Vector2(), localEnd: Vector2(), radius: 0))
    }

    func testSweepRejectsOverflowingWorldPositions() throws {
        let terrain = try rectangle()
        let path = try RoutePath(points: [Vector2(x: 1e308), Vector2(x: 1e308, y: 10)])
        XCTAssertThrowsError(try terrain.firstContact(along: path, from: 0, through: 10,
            localStart: Vector2(x: 1e308), localEnd: Vector2(x: 1e308), radius: 1))
    }

    func testRejectsDegenerateAndCrossingPolygons() {
        XCTAssertThrowsError(try WorldTerrain(solids: [WorldSolid(vertices: [Vector2(), Vector2(x: 1)])]))
        XCTAssertThrowsError(try WorldTerrain(solids: [WorldSolid(vertices: [Vector2(), Vector2(x: 1), Vector2(x: 2)])]))
        XCTAssertThrowsError(try WorldTerrain(solids: [WorldSolid(vertices: [Vector2(), Vector2(x: .nan), Vector2(y: 1)])]))
        // Nonzero signed area still intersects; rejection cannot rely on area alone.
        XCTAssertThrowsError(try WorldTerrain(solids: [WorldSolid(vertices: [
            Vector2(), Vector2(x: 4, y: 4), Vector2(x: 0, y: 3), Vector2(x: 3, y: 0)
        ])]))
    }
}
