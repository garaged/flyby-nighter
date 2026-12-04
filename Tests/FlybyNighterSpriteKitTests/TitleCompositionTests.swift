import XCTest
@testable import FlybyNighterSpriteKit
import FlybyNighterCore

final class TitleCompositionTests: XCTestCase {
    func testArtworkFitsBetweenWordmarkAndRouteCard() {
        for (w, h) in [(320.0, 568.0), (390, 844), (844, 390), (1024, 768), (568, 320)] {
            let l = ArcadeLayout(width: w, height: h)
            let half = l.titleArtworkScale * 40
            XCTAssertLessThanOrEqual(l.titleHeroY + half, l.titleWordmarkY - l.overlayHeight * 0.055)
            XCTAssertGreaterThanOrEqual(l.titleHeroY - half, l.titleCardTop)
            XCTAssertLessThanOrEqual(l.titleArtworkScale * 240, l.overlayWidth)
            XCTAssertGreaterThan(l.titleDisplayFont, 0)
        }
    }
}

#if canImport(SpriteKit)
import SpriteKit

final class TitleHeroRetentionTests: XCTestCase {
    func testTitleArtRetainsNodesAcrossRouteAndMotionChanges() {
        let hero = TitleHeroNode()
        let nodes = hero.children
        for route in RouteID.allCases {
            for i in 0..<60 {
                hero.render(route: route, phase: Double(i) / 60, reducedMotion: i.isMultiple(of: 2))
                XCTAssertEqual(hero.children.count, nodes.count)
                for (a, b) in zip(hero.children, nodes) { XCTAssertTrue(a === b) }
            }
        }
    }
}
#endif
