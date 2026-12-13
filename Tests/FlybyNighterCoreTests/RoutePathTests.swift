import XCTest
@testable import FlybyNighterCore

final class RoutePathTests: XCTestCase {
    func testDirectionsAndLocalRoundTrips() throws {
        let directions = [
            Vector2(x: 10, y: 0), Vector2(x: -10, y: 0),
            Vector2(x: 0, y: 10), Vector2(x: 0, y: -10),
            Vector2(x: 10, y: 10)
        ]
        for end in directions {
            let path = try RoutePath(points: [Vector2(), end])
            let frame = try XCTUnwrap(path.frame(at: path.length / 2))
            let point = frame.worldPoint(along: 17, across: -8)
            let local = frame.localPoint(for: point)
            XCTAssertEqual(local.x, 17, accuracy: 1e-10)
            XCTAssertEqual(local.y, -8, accuracy: 1e-10)
            XCTAssertEqual(frame.tangent.x * frame.normal.x + frame.tangent.y * frame.normal.y, 0, accuracy: 1e-10)
            XCTAssertEqual(hypot(frame.tangent.x, frame.tangent.y), 1, accuracy: 1e-10)
        }
    }

    func testTransitionPositionContinuityAndExplicitTangent() throws {
        let path = try RoutePath(points: [Vector2(), Vector2(x: 10), Vector2(x: 10, y: 10)])
        let join = try XCTUnwrap(path.frame(at: 10))
        let before = try XCTUnwrap(path.frame(at: 10 - 1e-7))
        let after = try XCTUnwrap(path.frame(at: 10 + 1e-7))
        XCTAssertEqual(join.origin, Vector2(x: 10))
        XCTAssertEqual(join.tangent, Vector2(x: 0, y: 1))
        XCTAssertLessThan(before.origin.distanceSquared(to: after.origin), 1e-12)
        XCTAssertEqual(try XCTUnwrap(path.frame(at: path.length)).origin, Vector2(x: 10, y: 10))
        XCTAssertNil(path.frame(at: -1))
        XCTAssertNil(path.frame(at: path.length + 1))
        XCTAssertNil(path.frame(at: .nan))
    }

    func testSweepIsSplitAtEveryCrossedTurn() throws {
        let path = try RoutePath(points: [Vector2(), Vector2(x: 10), Vector2(x: 10, y: 10)])
        let frames = try XCTUnwrap(path.frames(from: 5, through: 15))
        XCTAssertEqual(frames.map(\.origin), [Vector2(x: 5), Vector2(x: 10), Vector2(x: 10, y: 5)])
        XCTAssertEqual(path.frames(from: 10, through: 10)?.count, 1)
        XCTAssertNil(path.frames(from: 15, through: 5))
        XCTAssertNil(path.frames(from: 0, through: .infinity))
    }

    func testRejectsMalformedAndUnboundedInput() throws {
        XCTAssertThrowsError(try RoutePath(points: [Vector2()]))
        XCTAssertThrowsError(try RoutePath(points: Array(repeating: Vector2(), count: RoutePath.maximumPoints + 1)))
        XCTAssertThrowsError(try RoutePath(points: [Vector2(), Vector2()]))
        XCTAssertThrowsError(try RoutePath(points: [Vector2(), Vector2(x: .infinity)]))
        XCTAssertThrowsError(try RoutePath(points: [Vector2(x: -Double.greatestFiniteMagnitude), Vector2(x: .greatestFiniteMagnitude)]))
        XCTAssertThrowsError(try RoutePath(points: [Vector2(), Vector2(x: 1), Vector2()], maximumTurnRadians: .pi / 2))
        XCTAssertThrowsError(try RoutePath(points: [Vector2(), Vector2(x: 1)], maximumTurnRadians: .nan))
    }

    func testWorldVectorIsIndependentOfFrameOrigin() throws {
        let path = try RoutePath(points: [Vector2(x: 100, y: 200), Vector2(x: 100, y: 300)])
        let a = try XCTUnwrap(path.frame(at: 0))
        let b = try XCTUnwrap(path.frame(at: 50))
        XCTAssertEqual(a.worldVector(along: 4, across: 2), b.worldVector(along: 4, across: 2))
        XCTAssertEqual(a.worldVector(along: 4, across: 2), Vector2(x: -2, y: 4))
    }
}
