import Foundation
import FlybyNighterCore

/// Material identity is independent of collision and hazard state.
enum TerrainMaterial: CaseIterable, Hashable {
    case armoredDepot, crystalRock, basaltRelay
    case quarryStone, basinSteel, copperBusbar, kilnCeramic, nightglass

    init(route: RouteID) {
        switch route {
        case .neonRift: self = .armoredDepot
        case .glassTide: self = .crystalRock
        case .emberRelay: self = .basaltRelay
        case .signalQuarry: self = .quarryStone
        case .floodlockBasin: self = .basinSteel
        case .copperSwitchback: self = .copperBusbar
        case .prismFoundry: self = .kilnCeramic
        case .nightglassCrown: self = .nightglass
        }
    }

    static let tileSize = 256.0

    static func phase(progress: Double) -> Double {
        guard progress.isFinite else { return 0 }
        let value = progress.truncatingRemainder(dividingBy: tileSize)
        return value < 0 ? value + tileSize : value
    }

    static func columns(width: Double) -> Int {
        guard width.isFinite, width > 0 else { return 0 }
        return Int(ceil(min(width, FlightSpace.panoramic.width) / tileSize)) + 1
    }

    static func rows(height: Double) -> Int {
        guard height.isFinite, height > 0 else { return 0 }
        return Int(ceil(min(height, FlightSpace.panoramic.height) / tileSize))
    }
}

#if canImport(SpriteKit)
import SpriteKit

/// A small repeatable, original material atlas. Textures are generated once
/// per material, not per obstacle or frame. Contrast belongs to collision
/// outlines and warning states; interior material details remain restrained.
enum TerrainTextureAtlas {
    private static var cache: [TerrainMaterial: SKTexture] = [:]

    static func texture(for material: TerrainMaterial) -> SKTexture? {
        if let cached = cache[material] { return cached }
        let size = Int(TerrainMaterial.tileSize)
        let space = CGColorSpace(name: CGColorSpace.sRGB) ?? CGColorSpaceCreateDeviceRGB()
        guard let ctx = CGContext(data: nil, width: size, height: size, bitsPerComponent: 8,
                                  bytesPerRow: 0, space: space,
                                  bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return nil }
        func color(_ r: CGFloat, _ g: CGFloat, _ b: CGFloat) -> CGColor {
            SKColor(red: r, green: g, blue: b, alpha: 1).cgColor
        }
        func fill(_ rect: CGRect, _ value: CGColor) {
            ctx.setFillColor(value)
            ctx.fill(rect)
        }
        func line(_ points: [CGPoint], _ value: CGColor, _ width: CGFloat = 1) {
            guard let first = points.first else { return }
            ctx.beginPath()
            ctx.move(to: first)
            for point in points.dropFirst() { ctx.addLine(to: point) }
            ctx.setStrokeColor(value)
            ctx.setLineWidth(width)
            ctx.strokePath()
        }
        func facet(_ points: [CGPoint], _ value: CGColor) {
            guard let first = points.first else { return }
            ctx.beginPath()
            ctx.move(to: first)
            for point in points.dropFirst() { ctx.addLine(to: point) }
            ctx.closePath()
            ctx.setFillColor(value)
            ctx.fillPath()
        }

        switch material {
        case .armoredDepot:
            fill(CGRect(x: 0, y: 0, width: size, height: size), color(0.10, 0.15, 0.19))
            // Modular armored storage panels with inset plating, vent banks
            // and structural ribs. The 128 x 64 grid joins across tile edges.
            for row in 0..<4 {
                for col in 0..<2 {
                    let x = CGFloat(col * 128)
                    let y = CGFloat(row * 64)
                    let shade = CGFloat((row + col) % 3) * 0.025
                    fill(CGRect(x: x + 3, y: y + 3, width: 122, height: 58),
                         color(0.18 + shade, 0.25 + shade, 0.29 + shade))
                    fill(CGRect(x: x + 7, y: y + 7, width: 114, height: 49),
                         color(0.13 + shade, 0.19 + shade, 0.23 + shade))
                    line([CGPoint(x: x + 7, y: y + 56), CGPoint(x: x + 121, y: y + 56)],
                         color(0.34, 0.41, 0.43), 2)
                    for dx in [CGFloat(12), 116] {
                        for dy in [CGFloat(12), 51] {
                            ctx.setFillColor(color(0.38, 0.44, 0.45))
                            ctx.fillEllipse(in: CGRect(x: x + dx - 2, y: y + dy - 2, width: 4, height: 4))
                        }
                    }
                    if (row + col).isMultiple(of: 2) {
                        for vent in 0..<5 {
                            fill(CGRect(x: x + 30, y: y + 17 + CGFloat(vent * 6), width: 66, height: 3),
                                 color(0.09, 0.13, 0.16))
                        }
                    } else {
                        fill(CGRect(x: x + 23, y: y + 24, width: 82, height: 16),
                             color(0.18, 0.28, 0.30))
                        line([CGPoint(x: x + 23, y: y + 24), CGPoint(x: x + 105, y: y + 40)],
                             color(0.26, 0.34, 0.36), 2)
                    }
                }
            }
        case .basaltRelay:
            fill(CGRect(x: 0, y: 0, width: size, height: size), color(0.18, 0.15, 0.16))
            for row in 0..<8 {
                let y = CGFloat(row * 32)
                let tint = CGFloat(row % 3) * 0.025
                fill(CGRect(x: 0, y: y + 3, width: CGFloat(size), height: 26), color(0.23 + tint, 0.18 + tint, 0.16 + tint))
                line([CGPoint(x: 0, y: y + 4), CGPoint(x: 88, y: y + 12),
                      CGPoint(x: 168, y: y + 3), CGPoint(x: CGFloat(size), y: y + 4)],
                     color(0.45, 0.27, 0.15), 1.5)
            }
        case .quarryStone, .basinSteel, .copperBusbar, .kilnCeramic, .nightglass:
            let base: (CGFloat, CGFloat, CGFloat)
            let seam: (CGFloat, CGFloat, CGFloat)
            switch material {
            case .quarryStone: base = (0.27,0.25,0.22); seam = (0.43,0.40,0.31)
            case .basinSteel: base = (0.10,0.24,0.25); seam = (0.24,0.40,0.37)
            case .copperBusbar: base = (0.29,0.17,0.12); seam = (0.49,0.30,0.18)
            case .kilnCeramic: base = (0.27,0.23,0.29); seam = (0.42,0.36,0.45)
            default: base = (0.13,0.16,0.27); seam = (0.30,0.34,0.49)
            }
            fill(CGRect(x: 0, y: 0, width: size, height: size), color(base.0, base.1, base.2))
            let join = color(seam.0, seam.1, seam.2)
            for row in 0..<8 {
                let y = CGFloat(row * 32)
                for col in 0..<4 {
                    let x = CGFloat(col * 64)
                    switch material {
                    case .quarryStone:
                        let cut = CGFloat((col * 13 + row * 7) % 18)
                        line([CGPoint(x: x,y: y+1),CGPoint(x: x+34,y: y+cut+3),CGPoint(x: x+64,y: y+1)],join)
                    case .basinSteel:
                        fill(CGRect(x: x+4,y: y+3,width: 56,height: 2),join)
                        for bolt in [x+8,x+56] { fill(CGRect(x: bolt,y: y+23,width: 2,height: 2),join) }
                    case .copperBusbar:
                        for rib in 0..<3 {
                            fill(CGRect(x: x+8+CGFloat(rib)*15,y: y+4,width: 4,height: 24),join)
                        }
                    case .kilnCeramic:
                        for inset in [CGFloat(0),6] {
                            line([CGPoint(x:x+inset,y:y+14),CGPoint(x:x+16+inset,y:y+26),CGPoint(x:x+43+inset,y:y+14)],join)
                        }
                    default:
                        line([CGPoint(x:x+4,y:y+4),CGPoint(x:x+26,y:y+28),CGPoint(x:x+55,y:y+7)],join)
                        fill(CGRect(x:x+30,y:y+18,width: 2,height: 2),join)
                    }
                }
            }
        case .crystalRock:
            fill(CGRect(x: 0, y: 0, width: size, height: size), color(0.20, 0.22, 0.32))
            // A periodic irregular triangulation: shared vertices wrap at
            // tile edges. Original mineral facets and muted fracture seams.
            func vertex(_ col: Int, _ row: Int) -> CGPoint {
                let c = (col % 4 + 4) % 4
                let r = (row % 4 + 4) % 4
                let jx = CGFloat((c * 17 + r * 31 + 5) % 29 - 14)
                let jy = CGFloat((c * 37 + r * 11 + 7) % 27 - 13)
                return CGPoint(x: CGFloat(col * 64) + jx, y: CGFloat(row * 64) + jy)
            }
            for row in -1...4 {
                for col in -1...4 {
                    let a = vertex(col, row), b = vertex(col + 1, row)
                    let c = vertex(col, row + 1), d = vertex(col + 1, row + 1)
                    let shade = CGFloat(((col * 7 + row * 13) % 4 + 4) % 4) * 0.025
                    facet([a,b,c], color(0.23 + shade, 0.25 + shade, 0.35 + shade))
                    facet([b,d,c], color(0.15 + shade, 0.18 + shade, 0.28 + shade))
                    line([a,b,d], color(0.35, 0.39, 0.49), 1.4)
                    line([a,c,d], color(0.12, 0.15, 0.23), 1.6)
                    line([b,c], color(0.42, 0.45, 0.53), 1)
                }
            }
        }
        guard let image = ctx.makeImage() else { return nil }
        let texture = SKTexture(cgImage: image)
        texture.filteringMode = .linear
        cache[material] = texture
        return texture
    }

    static func obstacle(_ obstacle: ObstacleState, material: TerrainMaterial) -> SKShapeNode {
        let node = ArcadeEntityArt.obstacle(obstacle)
        if obstacle.kind == .staticObstacle, let texture = texture(for: material) {
            node.removeAllChildren()
            node.fillTexture = texture
            node.fillColor = .white
        }
        // Pulse gates keep their existing danger stripes and warning marks.
        return node
    }
}

/// Clip retained material tiles against the exact authoritative terrain path.
/// Tiles scroll by world phase; they never stretch as the visible cave changes.
final class TerrainMaterialLayer: SKCropNode {
    private let terrainMask = SKShapeNode()
    private var material: TerrainMaterial?
    private var columns = 0
    private var rows = 0
    private var tiles: [SKSpriteNode] = []

    override init() {
        super.init()
        terrainMask.fillColor = .white
        terrainMask.strokeColor = .clear
        terrainMask.lineWidth = 0
        maskNode = terrainMask
    }

    required init?(coder: NSCoder) { return nil }

    func clearMask() {
        terrainMask.path = nil
        isHidden = true
    }

    func render(material: TerrainMaterial, width: Double, height: Double,
                progress: Double, verticalProgress: Double? = nil, path: CGPath) {
        let nextColumns = TerrainMaterial.columns(width: width)
        let nextRows = TerrainMaterial.rows(height: height + (verticalProgress == nil ? 0 : TerrainMaterial.tileSize))
        guard nextColumns > 0, nextRows > 0,
              let texture = TerrainTextureAtlas.texture(for: material) else { clearMask(); return }
        let side = CGFloat(TerrainMaterial.tileSize)
        if self.material != material || columns != nextColumns || rows != nextRows {
            removeAllChildren()
            tiles.removeAll(keepingCapacity: true)
            self.material = material
            columns = nextColumns
            rows = nextRows
            for _ in 0..<(columns * rows) {
                let tile = SKSpriteNode(texture: texture, size: CGSize(width: side, height: side))
                tile.anchorPoint = .zero
                addChild(tile)
                tiles.append(tile)
            }
        }
        let phase = CGFloat(TerrainMaterial.phase(progress: progress))
        let verticalPhase = CGFloat(TerrainMaterial.phase(progress: verticalProgress ?? 0))
        for (index, tile) in tiles.enumerated() {
            tile.position = CGPoint(x: CGFloat(index % columns) * side - phase,
                                    y: CGFloat(index / columns) * side - verticalPhase)
        }
        terrainMask.path = path
        isHidden = false
    }
}
#endif
