#if canImport(SpriteKit)
import SpriteKit

/// A scene-owned registry, not a global pool. The core remains the source of IDs.
final class RetainedEntityNodes<Node: SKNode> {
    private var nodes: [Int: Node] = [:]
    private let parent: SKNode

    init(parent: SKNode) { self.parent = parent }

    var count: Int { nodes.count }
    func node(for id: Int) -> Node? { nodes[id] }

    func reconcile<State>(_ states: [State], id: (State) -> Int,
                          make: (State) -> Node, update: (Node, State) -> Void) {
        let active = Set(states.map(id))
        for key in Array(nodes.keys) where !active.contains(key) {
            nodes.removeValue(forKey: key)?.removeFromParent()
        }
        for state in states {
            let key = id(state)
            let node: Node
            if let existing = nodes[key] {
                node = existing
            } else {
                node = make(state)
                nodes[key] = node
                parent.addChild(node)
            }
            update(node, state)
        }
    }

    func clear() {
        for node in nodes.values { node.removeFromParent() }
        nodes.removeAll(keepingCapacity: true)
    }
}
#endif
