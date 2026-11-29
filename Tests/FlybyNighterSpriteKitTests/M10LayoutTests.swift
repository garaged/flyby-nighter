import XCTest
@testable import FlybyNighterSpriteKit

final class M10LayoutTests: XCTestCase {
    func testFieldFitsAndPreservesGeometryAcrossOrientations() {
        for (w,h) in [(320.0,568.0),(390,844),(844,390),(768,1024),(1024,768),(640,600)] {
            let layout = ArcadeLayout(width: w, height: h)
            XCTAssertGreaterThan(layout.fieldScale, 0)
            XCTAssertGreaterThanOrEqual(layout.fieldX, -0.0001)
            XCTAssertGreaterThanOrEqual(layout.fieldY, -0.0001)
            XCTAssertLessThanOrEqual(layout.fieldX + 400 * layout.fieldScale, w + 0.0001)
            XCTAssertLessThanOrEqual(layout.fieldY + 600 * layout.fieldScale, h - layout.hudHeight + 0.0001)
            XCTAssertLessThanOrEqual(layout.progressWidth + layout.margin * 2, w)
            XCTAssertLessThanOrEqual(layout.overlayWidth, w)
        }
    }
}

#if canImport(SpriteKit)
import SpriteKit
final class M10BackdropTests: XCTestCase {
    func testBackdropRetainsNodesAcrossProgressAndRebuildsForRoute() throws {
        let node = RouteBackdropNode()
        let size = CGSize(width: 390, height: 844)
        node.render(routeID: .neonRift, routeProgress: 0, routeLength: 6600, sceneSize: size, visible: true)
        let first = try XCTUnwrap(node.children.first)
        let count = node.children.count
        for i in 1...100 {
            node.render(routeID: .neonRift, routeProgress: Double(i * 31), routeLength: 6600,
                        sceneSize: size, visible: true)
            XCTAssertTrue(node.children.first === first)
            XCTAssertEqual(node.children.count, count)
        }
        node.render(routeID: .glassTide, routeProgress: 0, routeLength: 7350, sceneSize: size, visible: true)
        XCTAssertFalse(node.children.first === first)
        XCTAssertEqual(node.children.count, count)
    }
}
#endif
