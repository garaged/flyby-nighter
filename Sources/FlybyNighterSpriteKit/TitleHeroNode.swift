#if canImport(SpriteKit)
import SpriteKit
import FlybyNighterCore

/// Original retained vector title composition, independent of gameplay.
final class TitleHeroNode: SKNode {
    private let ring = SKShapeNode(ellipseOf: CGSize(width: 204, height: 58))
    private let inner = SKShapeNode(ellipseOf: CGSize(width: 158, height: 42))
    private let trails = SKNode()
    private var streaks: [SKShapeNode] = []

    override init() {
        super.init()
        for node in [ring, inner] {
            node.fillColor = .clear
            node.lineWidth = 1.5
            node.zRotation = 0.12
            addChild(node)
        }
        addChild(trails)
        for index in 0..<12 {
            let length = CGFloat(12 + (index % 4) * 8)
            let node = ArcadeEntityArt.line([.zero, CGPoint(x: length, y: 0)], color: .secondary, width: 1.4)
            node.position = CGPoint(x: CGFloat(index % 6) * 39 - 112, y: index < 6 ? -30 : 30)
            trails.addChild(node)
            streaks.append(node)
        }
    }

    required init?(coder: NSCoder) { return nil }

    func render(route: RouteID, phase: Double, reducedMotion: Bool) {
        let accent = route == .neonRift ? ArcadeColor.player : ArcadeColor.warning
        ring.strokeColor = accent.color.withAlphaComponent(0.68)
        inner.strokeColor = accent.color.withAlphaComponent(0.27)
        let pulse = CGFloat(reducedMotion ? 0.55 : 0.42 + phase * 0.33)
        trails.alpha = pulse
        for (index, node) in streaks.enumerated() {
            node.strokeColor = accent.color
            node.alpha = index.isMultiple(of: 3) ? 0.9 : 0.42
        }
    }
}
#endif
