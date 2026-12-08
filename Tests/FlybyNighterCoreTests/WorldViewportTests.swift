import XCTest
@testable import FlybyNighterCore

final class WorldViewportTests: XCTestCase {
    func testWorldPositionsRemainStableAsCameraMovesInBothAxes() throws {
        let before = try XCTUnwrap(WorldViewport(origin: Vector2(x: 100, y: 200), size: Vector2(x: 400, y: 600)))
        let after = try XCTUnwrap(WorldViewport(origin: Vector2(x: 120, y: 250), size: Vector2(x: 400, y: 600)))
        let world = Vector2(x: 250, y: 350)
        XCTAssertEqual(before.worldPoint(for: before.localPoint(for: world)), world)
        XCTAssertEqual(after.worldPoint(for: after.localPoint(for: world)), world)
        XCTAssertEqual(after.localPoint(for: world), Vector2(x: 130, y: 100))
    }

    func testCullingAccountsForAllEdgesRadiusAndMargin() throws {
        let viewport = try XCTUnwrap(WorldViewport(origin: Vector2(x: 100, y: 200), size: Vector2(x: 400, y: 600)))
        for p in [Vector2(x: 94, y: 300), Vector2(x: 506, y: 300),
                  Vector2(x: 200, y: 194), Vector2(x: 200, y: 806)] {
            XCTAssertTrue(viewport.intersects(center: p, radius: 4, padding: 2))
            XCTAssertFalse(viewport.intersects(center: p, radius: 4, padding: 1))
        }
        XCTAssertFalse(viewport.intersects(center: Vector2(x: .nan), radius: 1))
        XCTAssertFalse(viewport.intersects(center: Vector2(), radius: -1))
        XCTAssertNil(WorldViewport(origin: Vector2(), size: Vector2(x: 0, y: 1)))
        XCTAssertNil(WorldViewport(origin: Vector2(x: .infinity), size: Vector2(x: 1, y: 1)))
    }
}
