#if canImport(SpriteKit)
import SpriteKit

/// Bounded, transient presentation objects. A restart clears all actions.
final class ArcadeFeedbackLayer: SKNode {
    static let capacity = 12

    func present(_ node: SKNode, replacingNamed: Bool = false) {
        if replacingNamed, let name = node.name {
            for child in children where child.name == name {
                child.removeAllActions()
                child.removeFromParent()
            }
        }
        while children.count >= Self.capacity {
            children.first?.removeAllActions()
            children.first?.removeFromParent()
        }
        addChild(node)
    }

    func clear() {
        for child in children { child.removeAllActions() }
        removeAllChildren()
    }
}
#endif
