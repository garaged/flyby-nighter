import XCTest
@testable import FlybyNighterCore

final class FlightCameraTests: XCTestCase {
    func testRoundTripForPortraitLandscapeAndTablet() throws {
        let worldOrigin = Vector2(x: 200, y: -20)
        let point = Vector2(x: 245, y: 310)
        for view in [Vector2(x: 390, y: 844), Vector2(x: 844, y: 390), Vector2(x: 1024, y: 768)] {
            let camera = try XCTUnwrap(FlightCamera(worldOrigin: worldOrigin,
                worldSize: Vector2(x: 400, y: 600), viewSize: view))
            let restored = camera.worldPoint(for: camera.viewPoint(for: point))
            XCTAssertEqual(restored.x, point.x, accuracy: 1e-9)
            XCTAssertEqual(restored.y, point.y, accuracy: 1e-9)
            let horizontal = camera.viewPoint(for: Vector2(x: point.x + 10, y: point.y))
            let vertical = camera.viewPoint(for: Vector2(x: point.x, y: point.y + 10))
            let origin = camera.viewPoint(for: point)
            XCTAssertEqual(horizontal.x - origin.x, vertical.y - origin.y, accuracy: 1e-9)
        }
    }

    func testVectorsRoundTripWithoutTranslation() throws {
        let camera = try XCTUnwrap(FlightCamera(worldOrigin: Vector2(x: 450, y: -70),
            worldSize: Vector2(x: 400, y: 600), viewSize: Vector2(x: 800, y: 600)))
        let movement = Vector2(x: 12, y: -7)
        let world = camera.worldVector(for: movement)
        let restored = camera.viewVector(for: world)
        XCTAssertEqual(restored.x, movement.x, accuracy: 1e-9)
        XCTAssertEqual(restored.y, movement.y, accuracy: 1e-9)
        let origin = camera.worldPoint(for: Vector2(x: 300, y: 200))
        let moved = camera.worldPoint(for: Vector2(x: 312, y: 193))
        XCTAssertEqual(moved.x - origin.x, world.x, accuracy: 1e-9)
        XCTAssertEqual(moved.y - origin.y, world.y, accuracy: 1e-9)
    }

    func testLetterboxAndInvalidDimensions() throws {
        let camera = try XCTUnwrap(FlightCamera(worldOrigin: Vector2(),
            worldSize: Vector2(x: 400, y: 600), viewSize: Vector2(x: 800, y: 600)))
        XCTAssertEqual(camera.viewPoint(for: Vector2()), Vector2(x: 200, y: 0))
        XCTAssertNil(FlightCamera(worldOrigin: Vector2(), worldSize: Vector2(x: 0, y: 1), viewSize: Vector2(x: 1, y: 1)))
        XCTAssertNil(FlightCamera(worldOrigin: Vector2(x: .nan), worldSize: Vector2(x: 1, y: 1), viewSize: Vector2(x: 1, y: 1)))
        XCTAssertNil(FlightCamera(worldOrigin: Vector2(), worldSize: Vector2(x: 1, y: 1), viewSize: Vector2(x: .infinity, y: 1)))
    }
}
