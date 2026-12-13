#if canImport(SpriteKit)
import SpriteKit
import FlybyNighterCore

/// Noninteractive environment: retained depth layers and distinct architecture.
/// No apparent foreground wall is introduced until the core owns cave geometry.
@available(iOS 15.0, macOS 12.0, tvOS 15.0, *)
final class RouteBackdropNode: SKNode {
    private var configuredRoute: RouteID?
    private var configuredSize = CGSize.zero
    private let distant = SKNode()
    private let middle = SKNode()
    private let near = SKNode()
    private let exit = SKNode()
    private var layers: [(SKNode, Double)] { [(distant, 0.10), (middle, 0.31), (near, 0.65)] }

    func render(routeID: RouteID, routeProgress: Double, routeLength: Double,
                sceneSize: CGSize, visible: Bool, reducedMotion: Bool = false, verticalTravel: Double = 0,
                horizontalTravel: Double? = nil) {
        isHidden = !visible
        guard visible, sceneSize.width > 0, sceneSize.height > 0 else { return }
        let style = ArcadeEnvironmentStyle(routeID: routeID)
        if configuredRoute != routeID || configuredSize != sceneSize {
            rebuild(style: style, size: sceneSize)
        }
        for (layer, speed) in layers {
            layer.position.x = CGFloat(style.offset(progress: horizontalTravel ?? routeProgress, speed: speed, reducedMotion: reducedMotion))
            layer.position.y = CGFloat(reducedMotion ? 0 : -verticalTravel * speed * 0.12)
        }
        let fraction = routeLength > 0 ? min(1, max(0, routeProgress / routeLength)) : 0
        exit.isHidden = fraction < 0.9 || RouteID.flightExpansion.contains(routeID)
        exit.alpha = CGFloat(min(0.65, max(0.12, (fraction - 0.9) * 5)))
    }

    private func rebuild(style: ArcadeEnvironmentStyle, size: CGSize) {
        removeAllChildren()
        configuredRoute = style.routeID
        configuredSize = size
        let base = SKSpriteNode(texture: atmosphereTexture(glass: style.routeID == .glassTide), color: ArcadeColor.void.color, size: size)
        base.anchorPoint = .zero
        base.zPosition = -1
        addChild(base)
        for (index, pair) in layers.enumerated() {
            let layer = pair.0
            layer.removeAllChildren()
            layer.position = .zero
            layer.zPosition = CGFloat(index + 1)
            addChild(layer)
        }
        let w = CGFloat(ArcadeEnvironmentStyle.tileWidth)
        for i in 0..<style.tileCount(width: Double(size.width)) {
            let variant = style.module(at: i)
            let origin = CGFloat(i) * w
            let h = size.height
            distant.addChild(distantModule(style: style, variant: variant, x: origin, w: w, h: h))
            middle.addChild(style.routeID != .glassTide
                ? industrialModule(variant: variant, x: origin, w: w, h: h)
                : glassModule(variant: variant, x: origin, w: w, h: h))
            near.addChild(edgeModule(style: style, variant: variant, x: origin, w: w, h: h))
        }
        exit.removeAllChildren()
        exit.zPosition = 5
        let marker = ArcadeEntityArt.line([CGPoint(x: size.width - 20, y: size.height * 0.15),
                                          CGPoint(x: size.width - 20, y: size.height * 0.85)], color: .secondary)
        marker.alpha = 0.55
        exit.addChild(marker)
        addChild(exit)
    }

    /// Small cached texture; no per-frame rasterization or external resources.
    private func atmosphereTexture(glass: Bool) -> SKTexture? {
        let space = CGColorSpace(name: CGColorSpace.sRGB) ?? CGColorSpaceCreateDeviceRGB()
        guard let ctx = CGContext(data: nil, width: 128, height: 256, bitsPerComponent: 8,
                                  bytesPerRow: 0, space: space,
                                  bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else {
            return nil
        }
        let center = glass ? SKColor(red: 0.13, green: 0.15, blue: 0.24, alpha: 1)
                           : SKColor(red: 0.065, green: 0.14, blue: 0.20, alpha: 1)
        let colors = [ArcadeColor.void.color.cgColor, center.cgColor, ArcadeColor.void.color.cgColor] as CFArray
        if let gradient = CGGradient(colorsSpace: space, colors: colors, locations: [0, 0.51, 1]) {
            ctx.drawLinearGradient(gradient, start: .zero, end: CGPoint(x: 0, y: 256), options: [])
        }
        guard let image = ctx.makeImage() else { return nil }
        return SKTexture(cgImage: image)
    }

    private func distantModule(style: ArcadeEnvironmentStyle, variant: Int, x: CGFloat,
                               w: CGFloat, h: CGFloat) -> SKNode {
        let root = SKNode()
        let start = x + CGFloat(variant % 3) * 19
        let tower = rectangle(CGRect(x: start + 12, y: h * 0.19, width: w * 0.55,
                                     height: h * (0.52 + CGFloat(variant % 2) * 0.12)),
                              fill: style.material, alpha: 0.18)
        root.addChild(tower)
        for row in 0..<7 {
            let y = h * (0.24 + CGFloat(row) * 0.075)
            let length = CGFloat(18 + ((variant * 13 + row * 11) % 47))
            root.addChild(rectangle(CGRect(x: start + 24, y: y, width: length, height: 1.5),
                                    fill: style.accent, alpha: 0.16))
            if row % 2 == 0 {
                root.addChild(rectangle(CGRect(x: start + 30 + length, y: y, width: 4, height: 2),
                                        fill: .secondary, alpha: 0.24))
            }
        }
        return root
    }

    private func industrialModule(variant: Int, x: CGFloat, w: CGFloat, h: CGFloat) -> SKNode {
        let root = SKNode()
        // Recessed machinery bays, diagonal supports, coolant conduits and turbine silhouettes.
        let bay = CGRect(x: x + 10, y: h * 0.16, width: w - 24, height: h * 0.68)
        root.addChild(rectangle(bay, fill: .panel, alpha: 0.60))
        root.addChild(rectangle(CGRect(x: bay.minX + 5, y: bay.minY + 4, width: 7, height: bay.height - 8),
                                fill: .hullShadow, alpha: 0.45))
        let brace = ArcadeEntityArt.line([CGPoint(x: x + 20, y: h * 0.82),
            CGPoint(x: x + w * 0.42, y: h * 0.60), CGPoint(x: x + w * 0.86, y: h * 0.60)],
            color: .structure, width: 8)
        brace.alpha = 0.70
        root.addChild(brace)
        switch variant % 3 {
        case 0:
            for n in 0..<2 {
                let radius = min(w * 0.18, h * 0.09)
                let fan = ArcadeEntityArt.circle(radius, fill: ArcadeColor.void.color,
                    stroke: ArcadeColor.hullShadow.color, width: 4)
                fan.position = CGPoint(x: x + w * 0.59, y: h * (0.34 + CGFloat(n) * 0.32))
                fan.alpha = 0.55
                for blade in 0..<6 {
                    let angle = CGFloat(blade) * .pi / 3
                    let spoke = ArcadeEntityArt.line([.zero, CGPoint(x: cos(angle) * radius * 0.75,
                                                                      y: sin(angle) * radius * 0.75)],
                                                     color: .hullShadow, width: 4)
                    fan.addChild(spoke)
                }
                root.addChild(fan)
            }
        case 1:
            for n in 0..<4 {
                let y = h * (0.30 + CGFloat(n) * 0.105)
                let pipe = ArcadeEntityArt.line([CGPoint(x: x + 26, y: y),
                    CGPoint(x: x + w * 0.34, y: y), CGPoint(x: x + w * 0.49, y: y + h * 0.045),
                    CGPoint(x: x + w * 0.87, y: y + h * 0.045)], color: .hullShadow, width: 5)
                pipe.alpha = 0.54
                root.addChild(pipe)
            }
        default:
            for n in 0..<5 {
                root.addChild(rectangle(CGRect(x: x + 32 + CGFloat(n) * 30, y: h * 0.27,
                                               width: 14, height: h * 0.46),
                                        fill: .hullShadow, alpha: 0.22))
            }
        }
        for n in 0..<3 {
            root.addChild(rectangle(CGRect(x: x + 24 + CGFloat(n) * 12, y: h * 0.77,
                                           width: 6, height: 2), fill: .player, alpha: 0.30))
        }
        return root
    }

    private func glassModule(variant: Int, x: CGFloat, w: CGFloat, h: CGFloat) -> SKNode {
        let root = SKNode()
        // Fractured slabs, internal seams and distant mineral veins, not solid obstacles.
        for n in 0..<3 {
            let r = min(w * 0.32, h * (0.17 + CGFloat((variant + n) % 3) * 0.035))
            let shape = ArcadeEntityArt.polygon([(0,-1),(0.82,-0.27),(0.45,0.84),(-0.18,1),(-0.76,0.10)],
                radius: r, fill: .glass, stroke: .hullShadow)
            shape.position = CGPoint(x: x + w * (0.21 + CGFloat(n) * 0.29),
                                     y: h * (0.35 + CGFloat((variant + n) % 3) * 0.14))
            shape.zRotation = CGFloat((variant + n) % 5 - 2) * 0.22
            shape.alpha = 0.20 + CGFloat(n % 2) * 0.06
            let facet = ArcadeEntityArt.polygon([(0,-1),(0.45,0.84),(-0.18,1),(-0.12,0.08)],
                radius: r, fill: .secondary, stroke: .glass)
            facet.alpha = 0.23
            shape.addChild(facet)
            let vein = ArcadeEntityArt.line([CGPoint(x: -r * 0.4, y: -r * 0.3),
                CGPoint(x: 0, y: r * 0.1), CGPoint(x: r * 0.2, y: r * 0.65)],
                color: .warning, width: 1.5)
            vein.alpha = 0.34
            shape.addChild(vein)
            root.addChild(shape)
        }
        return root
    }

    private func edgeModule(style: ArcadeEnvironmentStyle, variant: Int, x: CGFloat,
                            w: CGFloat, h: CGFloat) -> SKNode {
        let root = SKNode()
        // Decoration hugs screen edges and stays visibly behind the playable world.
        for top in [false, true] {
            let y = top ? h * 0.94 : h * 0.025
            let panel = rectangle(CGRect(x: x + 3, y: y, width: w - 6, height: h * 0.035),
                                  fill: style.material, alpha: 0.50)
            root.addChild(panel)
            let count = 3 + variant % 3
            for n in 0..<count {
                let start = x + 12 + CGFloat(n) * (w - 25) / CGFloat(count)
                root.addChild(rectangle(CGRect(x: start, y: y + h * 0.01, width: 15, height: 2),
                                        fill: style.accent, alpha: 0.31))
            }
        }
        return root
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
