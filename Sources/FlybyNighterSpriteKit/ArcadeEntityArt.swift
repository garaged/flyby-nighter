#if canImport(SpriteKit)
import SpriteKit
import FlybyNighterCore

/// Original layered path artwork. Coordinates are normalized to the existing
/// collision radius; exhaust and warning rings are deliberately decorative.
enum ArcadeEntityArt {
    static func polygon(_ points: [(CGFloat, CGFloat)], radius: CGFloat,
                        fill: ArcadeColor, stroke: ArcadeColor, width: CGFloat = 1) -> SKShapeNode {
        let path = CGMutablePath()
        if let first = points.first {
            path.move(to: CGPoint(x: first.0 * radius, y: first.1 * radius))
            for point in points.dropFirst() {
                path.addLine(to: CGPoint(x: point.0 * radius, y: point.1 * radius))
            }
            path.closeSubpath()
        }
        let node = SKShapeNode(path: path)
        node.fillColor = fill.color
        node.strokeColor = stroke.color
        node.lineWidth = width
        return node
    }

    static func circle(_ radius: CGFloat, fill: SKColor, stroke: SKColor, width: CGFloat = 1) -> SKShapeNode {
        let node = SKShapeNode(circleOfRadius: radius)
        node.fillColor = fill
        node.strokeColor = stroke
        node.lineWidth = width
        return node
    }

    static func line(_ points: [CGPoint], color: ArcadeColor, width: CGFloat = 2) -> SKShapeNode {
        let path = CGMutablePath()
        if let first = points.first { path.move(to: first) }
        for point in points.dropFirst() { path.addLine(to: point) }
        let node = SKShapeNode(path: path)
        node.strokeColor = color.color
        node.lineWidth = width
        node.lineCap = .round
        return node
    }

    private static func orderChildren(_ root: SKNode) -> SKNode {
        for (index, child) in root.children.enumerated() { child.zPosition = CGFloat(index) * 0.01 }
        return root
    }

    static func player(radius: CGFloat) -> SKNode {
        let root = SKNode()
        let engine = polygon([(-0.55,0.3),(-1.75,0),(-0.55,-0.3)], radius: radius,
                             fill: .player, stroke: .friendly)
        engine.name = "engine"
        engine.alpha = 0.65
        root.addChild(engine)
        let body = polygon([(1,0),(0.36,0.34),(-0.16,0.88),(-0.78,0.56),
                            (-0.48,0),(-0.78,-0.56),(-0.16,-0.88),(0.36,-0.34)],
                           radius: radius, fill: .hullShadow, stroke: .hull, width: 1.4)
        body.name = "body"
        root.addChild(body)
        root.addChild(polygon([(0.87,0),(0.18,0.26),(-0.49,0.23),(-0.49,-0.23),(0.18,-0.26)],
                              radius: radius, fill: .hull, stroke: .friendly))
        root.addChild(polygon([(0.48,0),(-0.04,0.19),(-0.29,0),(-0.04,-0.19)],
                              radius: radius, fill: .player, stroke: .panel))
        let rapid = line([CGPoint(x: -radius * 1.1, y: radius * 0.65),
                          CGPoint(x: -radius * 1.7, y: radius * 0.65)],
                         color: .friendly, width: 2)
        rapid.name = "rapidIndicator"
        rapid.isHidden = true
        root.addChild(rapid)
        let spread = line([CGPoint(x: radius * 0.4, y: radius * 0.45),
                           CGPoint(x: radius * 1.05, y: radius * 0.85),
                           CGPoint(x: radius * 0.4, y: radius * 0.45),
                           CGPoint(x: radius * 0.4, y: -radius * 0.45),
                           CGPoint(x: radius * 1.05, y: -radius * 0.85)],
                          color: .reward, width: 2)
        spread.name = "spreadIndicator"
        spread.isHidden = true
        root.addChild(spread)
        let shield = circle(radius + 5, fill: .clear, stroke: ArcadeColor.shield.color, width: 2)
        shield.name = "shield"
        shield.isHidden = true
        root.addChild(shield)
        let recovery = circle(radius + 2, fill: .clear, stroke: ArcadeColor.friendly.color, width: 1.5)
        recovery.name = "recovery"
        recovery.isHidden = true
        root.addChild(recovery)
        return orderChildren(root)
    }

    static func enemy(_ enemy: EnemyState) -> SKNode {
        let root = SKNode()
        let r = CGFloat(enemy.collisionRadius)
        let silhouette: [(CGFloat, CGFloat)]
        switch enemy.kind {
        case .drifter:
            silhouette = [(-1,0),(-0.4,0.72),(0.25,0.89),(0.79,0.38),(0.79,-0.38),(0.25,-0.89),(-0.4,-0.72)]
        case .needler:
            silhouette = [(-1,0),(0.48,0.67),(0.83,0.33),(0.26,0),(0.83,-0.33),(0.48,-0.67)]
        case .sentry:
            silhouette = [(-0.78,0.56),(-0.38,0.88),(0.46,0.78),(0.82,0.42),(0.82,-0.42),(0.46,-0.78),(-0.38,-0.88),(-0.78,-0.56)]
        }
        root.addChild(polygon(silhouette, radius: r, fill: .hullShadow, stroke: .hostile, width: 1.6))
        root.addChild(polygon([(-0.7,0),(-0.15,0.32),(0.36,0.17),(0.36,-0.17),(-0.15,-0.32)],
                              radius: r, fill: .hostile, stroke: .danger))
        if enemy.kind == .sentry {
            for y in [-0.48, 0.48] {
                let gun = SKShapeNode(rectOf: CGSize(width: r * 0.8, height: r * 0.19), cornerRadius: 1)
                gun.position = CGPoint(x: -r * 0.37, y: r * CGFloat(y))
                gun.fillColor = ArcadeColor.hull.color
                gun.strokeColor = ArcadeColor.hostile.color
                root.addChild(gun)
            }
        }
        let warning = circle(r + 6, fill: .clear, stroke: ArcadeColor.warning.color, width: 2)
        warning.name = "warning"
        let mark = SKLabelNode(fontNamed: "HelveticaNeue-Bold")
        mark.text = "!"
        mark.fontSize = 16
        mark.fontColor = ArcadeColor.warning.color
        mark.position.y = r + 9
        warning.addChild(mark)
        root.addChild(warning)
        return orderChildren(root)
    }

    static func gift(_ gift: GiftState) -> SKNode {
        let r = CGFloat(gift.collisionRadius)
        let root = SKNode()
        root.addChild(polygon([(0,1),(0.87,0.5),(0.87,-0.5),(0,-1),(-0.87,-0.5),(-0.87,0.5)],
                              radius: r, fill: .panel, stroke: .reward, width: 2))
        let symbol: [(CGFloat, CGFloat)]
        switch gift.kind {
        case .rapid: symbol = [(-0.12,0.65),(-0.55,-0.07),(-0.04,-0.07),(-0.22,-0.65),(0.55,0.15),(0.08,0.15),(0.3,0.65)]
        case .spread: symbol = [(-0.58,-0.55),(-0.13,-0.22),(-0.13,0.07),(-0.6,0.55),(0,0.28),(0.6,0.55),(0.13,0.07),(0.13,-0.22),(0.58,-0.55),(0,-0.32)]
        case .shield: symbol = [(0,0.65),(0.6,0.36),(0.45,-0.24),(0,-0.65),(-0.45,-0.24),(-0.6,0.36)]
        }
        root.addChild(polygon(symbol, radius: r, fill: .reward, stroke: .friendly))
        return orderChildren(root)
    }

    static func obstacle(_ obstacle: ObstacleState) -> SKShapeNode {
        let w = CGFloat(obstacle.collisionBox.halfWidth * 2)
        let h = CGFloat(obstacle.collisionBox.halfHeight * 2)
        let node = SKShapeNode(rectOf: CGSize(width: w, height: h))
        if obstacle.kind == .staticObstacle {
            let inset = SKShapeNode(rectOf: CGSize(width: w * 0.7, height: h * 0.76))
            inset.fillColor = ArcadeColor.structure.color
            inset.strokeColor = ArcadeColor.hullShadow.color
            node.addChild(inset)
            let seam = line([CGPoint(x: -w * 0.3, y: -h * 0.3), CGPoint(x: w * 0.3, y: h * 0.3)],
                            color: .hullShadow, width: 2)
            node.addChild(seam)
        } else {
            let stripes = SKNode()
            stripes.name = "stripes"
            for i in 0..<6 {
                let y = -h / 2 + h * (CGFloat(i) + 0.5) / 6
                stripes.addChild(line([CGPoint(x: -w * 0.35, y: y - h * 0.035),
                                       CGPoint(x: w * 0.35, y: y + h * 0.035)], color: .hostile))
            }
            node.addChild(stripes)
            let mark = SKLabelNode(fontNamed: "HelveticaNeue-Bold")
            mark.name = "warning"
            mark.text = "!"
            mark.fontSize = 18
            mark.fontColor = ArcadeColor.warning.color
            node.addChild(mark)
        }
        _ = orderChildren(node)
        return node
    }

    static func projectile(_ projectile: ProjectileState) -> SKNode {
        let r = CGFloat(projectile.collisionRadius)
        let root = SKNode()
        if projectile.owner == .player {
            let trail = polygon([(0,0.42),(-3,0), (0,-0.42)], radius: r, fill: .player, stroke: .player)
            trail.alpha = 0.4
            root.addChild(trail)
            root.addChild(polygon([(1,0),(0,0.58),(-1,0.58),(-1,-0.58),(0,-0.58)],
                                  radius: r, fill: .friendly, stroke: .player))
        } else {
            root.addChild(polygon([(1,0),(0,1),(-1,0),(0,-1)], radius: r, fill: .hostile, stroke: .danger))
        }
        return orderChildren(root)
    }
}
#endif
