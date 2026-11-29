#if canImport(SpriteKit)
import SpriteKit
import FlybyNighterCore

/// Noninteractive scenery is retained until route or viewport changes.
@available(iOS 15.0, macOS 12.0, tvOS 15.0, *)
final class RouteBackdropNode: SKNode {
    private var configuredRoute: RouteID?
    private var configuredSize = CGSize.zero
    private let distant = SKNode()
    private let middle = SKNode()
    private let near = SKNode()
    private let exit = SKNode()
    private let tileWidth: CGFloat = 180
    private var layers: [(SKNode, CGFloat)] { [(distant, 0.12), (middle, 0.36), (near, 0.72)] }

    func render(routeID: RouteID, routeProgress: Double, routeLength: Double,
                sceneSize: CGSize, visible: Bool, reducedMotion: Bool = false) {
        isHidden = !visible
        guard visible, sceneSize.width > 0, sceneSize.height > 0 else { return }
        if configuredRoute != routeID || configuredSize != sceneSize {
            rebuild(routeID: routeID, size: sceneSize)
        }
        for (layer, speed) in layers {
            layer.position.x = reducedMotion ? 0 : -CGFloat(routeProgress * Double(speed))
                .truncatingRemainder(dividingBy: tileWidth)
        }
        let fraction = routeLength > 0 ? min(1, max(0, routeProgress / routeLength)) : 0
        exit.isHidden = fraction < 0.9
        exit.alpha = CGFloat(min(0.75, max(0.15, (fraction - 0.9) * 6)))
    }

    private func rebuild(routeID: RouteID, size: CGSize) {
        removeAllChildren()
        configuredRoute = routeID
        configuredSize = size
        let isGlass = routeID == .glassTide
        let accent: ArcadeColor = isGlass ? .warning : .player
        let material: ArcadeColor = isGlass ? .glass : .structure
        let base = rectangle(CGRect(origin: .zero, size: size), fill: .void, alpha: 1)
        addChild(base)
        let wash = rectangle(CGRect(x: 0, y: size.height * 0.12, width: size.width, height: size.height * 0.76),
                             fill: .panel, alpha: 0.65)
        addChild(wash)
        for (index, pair) in layers.enumerated() {
            let layer = pair.0
            layer.removeAllChildren()
            layer.position = .zero
            layer.zPosition = CGFloat(index + 1)
            addChild(layer)
        }
        // Each layer has enough periodic tiles to cover the viewport plus the wrap margin.
        let count = Int(ceil(size.width / tileWidth)) + 2
        for i in 0..<count {
            let x = CGFloat(i) * tileWidth
            let h = size.height
            distant.addChild(rectangle(CGRect(x: x + 18, y: h * 0.20, width: 91, height: h * 0.60),
                                       fill: material, alpha: 0.16))
            for j in 0..<5 {
                let y = h * (0.24 + CGFloat(j) * 0.12)
                distant.addChild(rectangle(CGRect(x: x + 33, y: y, width: 42, height: 2),
                                           fill: accent, alpha: 0.14))
            }
            if isGlass {
                let facet = ArcadeEntityArt.polygon([(0,-1),(0.7,-0.1),(0.22,1),(-0.4,0.1)],
                                                     radius: h * 0.28, fill: .glass, stroke: .warning)
                facet.position = CGPoint(x: x + 70, y: h * 0.5)
                facet.alpha = 0.12
                middle.addChild(facet)
            } else {
                middle.addChild(rectangle(CGRect(x: x + 12, y: h * 0.18, width: 12, height: h * 0.64),
                                          fill: .structure, alpha: 0.64))
                let conduit = ArcadeEntityArt.line([CGPoint(x: x + 24, y: h * 0.25),
                    CGPoint(x: x + 72, y: h * 0.37), CGPoint(x: x + 130, y: h * 0.37)], color: accent)
                conduit.alpha = 0.16
                middle.addChild(conduit)
            }
            for y in [h * 0.045, h * 0.91] {
                let block = rectangle(CGRect(x: x + 4, y: y, width: 156, height: h * 0.045),
                                      fill: material, alpha: 0.4)
                near.addChild(block)
                near.addChild(rectangle(CGRect(x: x + 12, y: y + 3, width: 55, height: 2),
                                        fill: accent, alpha: 0.3))
            }
        }
        for y in [size.height * 0.11, size.height * 0.89] {
            let rail = ArcadeEntityArt.line([CGPoint(x: 0, y: y), CGPoint(x: size.width, y: y)], color: accent)
            rail.alpha = 0.20
            rail.zPosition = 4
            addChild(rail)
        }
        exit.removeAllChildren()
        exit.zPosition = 5
        let marker = ArcadeEntityArt.line([CGPoint(x: size.width - 20, y: size.height * 0.15),
                                          CGPoint(x: size.width - 20, y: size.height * 0.85)], color: .secondary)
        exit.addChild(marker)
        addChild(exit)
    }

    private func rectangle(_ rect: CGRect, fill: ArcadeColor, alpha: CGFloat) -> SKShapeNode {
        let node = SKShapeNode(rect: rect)
        node.fillColor = fill.color
        node.strokeColor = .clear
        node.alpha = alpha
        return node
    }
}
#endif
