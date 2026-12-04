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

    func testSoundControlFitsAndHasMinimumTouchAreaOnSupportedScreens() {
        for (width, height) in [(320.0, 568.0), (568, 320), (390, 844), (1024, 768)] {
            let layout = ArcadeLayout(width: width, height: height)
            XCTAssertGreaterThanOrEqual(layout.soundControlHeight, 44)
            XCTAssertGreaterThanOrEqual(layout.soundControlWidth, 44)
            XCTAssertTrue(layout.containsSoundControl(x: width - 1, y: height - 1))
            XCTAssertFalse(layout.containsSoundControl(x: 0, y: 0))
            XCTAssertLessThanOrEqual(layout.soundControlX + layout.soundControlWidth, width)
            XCTAssertLessThanOrEqual(layout.soundControlY + layout.soundControlHeight, height)
        }
    }

    func testIndependentMixerControlsFitAndDoNotCoverOverlay() {
        for (width, height) in [(320.0, 568.0), (568, 320), (390, 844), (844, 390), (1024, 768)] {
            let layout = ArcadeLayout(width: width, height: height)
            for channel in ArcadeAudioChannel.allCases {
                let x = layout.volumeControlX(channel)
                XCTAssertGreaterThanOrEqual(x, -0.001)
                XCTAssertEqual(layout.volumeChannel(x: x + layout.soundControlWidth / 2, y: height - 1), channel)
                XCTAssertFalse(layout.containsSoundControl(x: x + layout.soundControlWidth / 2, y: height - 1))
            }
            XCTAssertGreaterThanOrEqual(layout.soundControlY + 0.001, height / 2 + layout.overlayHeight / 2)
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
    func testSoundControlConsumesOverlayTapAndTogglesWithoutStartingRun() {
        let scene = FlybyNighterScene(size: CGSize(width: 320, height: 568))
        let initial = scene.isAudioEnabled
        XCTAssertTrue(scene.handleSoundControl(at: CGPoint(x: 319, y: 567)))
        XCTAssertEqual(scene.isAudioEnabled, !initial)
        XCTAssertTrue(scene.isRouteSelectionAvailable)
        XCTAssertFalse(scene.handleSoundControl(at: CGPoint(x: 1, y: 1)))
        scene.startOrRestartRun()
        XCTAssertFalse(scene.handleSoundControl(at: CGPoint(x: 319, y: 567)))
    }

    func testVolumeControlsConsumeTapWithoutStartingOrChangingRoute() {
        let scene = FlybyNighterScene(size: CGSize(width: 320, height: 568))
        let layout = ArcadeLayout(width: 320, height: 568)
        let before = scene.audioMix
        let route = scene.selectedRouteID
        XCTAssertTrue(scene.handleSoundControl(at: CGPoint(x: CGFloat(layout.volumeControlX(.ambience) + 10), y: 567)))
        XCTAssertEqual(scene.audioMix.ambience, (before.ambience + 25) % 125)
        XCTAssertEqual(scene.audioMix.effects, before.effects)
        XCTAssertEqual(scene.audioMix.enabled, before.enabled)
        XCTAssertEqual(scene.selectedRouteID, route)
        XCTAssertTrue(scene.isRouteSelectionAvailable)
    }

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
