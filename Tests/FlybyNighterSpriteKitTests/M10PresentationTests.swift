import XCTest
import FlybyNighterCore
@testable import FlybyNighterSpriteKit

final class M10PresentationTests: XCTestCase {
    func testOverlayAndHUDSlotsStaySeparatedAcrossSizes() {
        for (width, height) in [(320.0, 568.0), (375, 667), (390, 844),
                                (568, 320), (844, 390), (768, 1024), (1024, 768), (640, 600)] {
            let l = ArcadeLayout(width: width, height: height)
            XCTAssertLessThanOrEqual(l.hudLeftWidth + l.hudRightWidth + 12, l.progressWidth + 0.001)
            XCTAssertLessThanOrEqual(l.hudRow * 3 + 12, l.hudHeight + 0.001)
            XCTAssertGreaterThan(l.detailsTop, l.actionY + l.actionHeight / 2)
            XCTAssertGreaterThan(l.actionY - l.actionHeight / 2, l.instructionTop)
            XCTAssertGreaterThan(l.detailsHeight, 20)
            XCTAssertGreaterThan(l.instructionHeight, 20)
            XCTAssertGreaterThanOrEqual(l.instructionTop - l.instructionHeight, -l.overlayHeight / 2)
            XCTAssertGreaterThan(l.titleEyebrowY, l.titleWordmarkY)
            XCTAssertGreaterThan(l.titleWordmarkY - l.overlayHeight * 0.045, l.titleHeroY + 36 * l.titleHeroScale)
            XCTAssertGreaterThan(l.titleHeroY - 36 * l.titleHeroScale, l.titleCardTop)
            XCTAssertGreaterThan(l.titleCardTop, l.titleRouteY)
            XCTAssertGreaterThan(l.titleRouteY - l.overlayHeight * 0.025, l.titleDetailsTop)
            XCTAssertGreaterThan(l.titleDetailsTop - l.titleDetailsHeight, l.titleCardBottom)
            XCTAssertGreaterThan(l.titleCardBottom, l.actionY + l.actionHeight / 2)
        }
    }

    func testGateVisualPhaseMatchesCoreAcrossBothRoutes() {
        for route in RouteCatalog.all {
            for obstacle in route.config.initialContent.obstacles where obstacle.kind == .pulseGate {
                var phases: Set<Int> = []
                for tick in 0..<360 {
                    let time = Double(tick) / 60
                    let phase = GateVisualPhase(obstacle: obstacle, elapsedTime: time)
                    XCTAssertEqual(phase == .dangerous, obstacle.isDangerous(elapsedTime: time))
                    XCTAssertEqual(phase == .warning, obstacle.isWarning(elapsedTime: time))
                    switch phase {
                    case .safe: phases.insert(0)
                    case .warning: phases.insert(1)
                    case .dangerous: phases.insert(2)
                    }
                }
                XCTAssertEqual(phases.count, 3)
            }
        }
    }
}

#if canImport(SpriteKit)
import SpriteKit

final class M10FeedbackTests: XCTestCase {
    func testFeedbackBudgetReplacementAndReset() {
        let layer = ArcadeFeedbackLayer()
        for _ in 0..<50 {
            layer.present(SKNode())
            XCTAssertLessThanOrEqual(layer.children.count, ArcadeFeedbackLayer.capacity)
        }
        let flash = SKNode()
        flash.name = "flash"
        layer.present(flash, replacingNamed: true)
        let replacement = SKNode()
        replacement.name = "flash"
        layer.present(replacement, replacingNamed: true)
        XCTAssertNil(flash.parent)
        XCTAssertEqual(layer.children.filter { $0.name == "flash" }.count, 1)
        XCTAssertLessThanOrEqual(layer.children.count, ArcadeFeedbackLayer.capacity)
        layer.clear()
        XCTAssertTrue(layer.children.isEmpty)
    }
}
#endif
