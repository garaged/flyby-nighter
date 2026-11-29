import XCTest
@testable import FlybyNighterSpriteKit

final class M10VisualFoundationTests: XCTestCase {
    func testSemanticPaletteContrast() {
        XCTAssertEqual(Set(ArcadeColor.allCases.map(\.rawValue)).count, ArcadeColor.allCases.count)
        for role in [ArcadeColor.text, .secondary, .player, .warning, .reward] {
            XCTAssertGreaterThanOrEqual(role.contrast(on: .panel), 4.5)
        }
        for role in [ArcadeColor.hostile, .danger, .shield, .friendly] {
            XCTAssertGreaterThanOrEqual(role.contrast(on: .void), 3)
        }
        XCTAssertEqual(ArcadeColor.panel.contrast(on: .panel), 1, accuracy: 0.0001)
    }
}

#if canImport(SpriteKit)
import SpriteKit
import FlybyNighterCore

final class M10RetainedNodeTests: XCTestCase {
    func testReconcileRetainsIdentityRemovesExpiredAndClearsForRestart() throws {
        let parent = SKNode()
        let nodes = RetainedEntityNodes<SKNode>(parent: parent)
        var created = 0
        func reconcile(_ ids: [Int]) {
            nodes.reconcile(ids, id: { $0 }, make: { _ in created += 1; return SKNode() },
                            update: { node, id in node.position.x = CGFloat(id) })
        }
        reconcile([1, 2])
        let first = try XCTUnwrap(nodes.node(for: 1))
        let expired = try XCTUnwrap(nodes.node(for: 2))
        reconcile([1, 3])
        XCTAssertTrue(nodes.node(for: 1) === first)
        XCTAssertNil(expired.parent)
        XCTAssertEqual(created, 3)
        XCTAssertEqual(parent.children.count, 2)
        nodes.clear()
        XCTAssertEqual(parent.children.count, 0)
        XCTAssertEqual(nodes.count, 0)
        reconcile([1])
        XCTAssertFalse(nodes.node(for: 1) === first)
    }

    func testPlayerArtHasSeparateDecorativeStateNodes() {
        let node = ArcadeEntityArt.player(radius: 16)
        XCTAssertNotNil(node.childNode(withName: "engine"))
        XCTAssertNotNil(node.childNode(withName: "body"))
        XCTAssertEqual(node.childNode(withName: "shield")?.isHidden, true)
        XCTAssertEqual(node.childNode(withName: "recovery")?.isHidden, true)
    }
}
#endif
