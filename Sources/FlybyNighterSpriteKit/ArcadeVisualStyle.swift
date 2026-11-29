import Foundation

/// Presentation-only colors. The M7 identity remains the historical brand palette.
enum ArcadeColor: UInt32, CaseIterable {
    case void = 0x050812
    case panel = 0x111C2A
    case structure = 0x24364A
    case hull = 0xA9CDDC
    case hullShadow = 0x3E596E
    case player = 0x4DEBFF
    case friendly = 0xD1FAFF
    case hostile = 0xFF9179
    case danger = 0xFF4D6D
    case warning = 0xFFD166
    case reward = 0x6BFF95
    case shield = 0x83B7FF
    case text = 0xF1F6FC
    case secondary = 0xAABDD0
    case glass = 0x6E789C

    var channels: (Double, Double, Double) {
        (Double((rawValue >> 16) & 255) / 255,
         Double((rawValue >> 8) & 255) / 255,
         Double(rawValue & 255) / 255)
    }

    var luminance: Double {
        func linear(_ v: Double) -> Double {
            v <= 0.04045 ? v / 12.92 : pow((v + 0.055) / 1.055, 2.4)
        }
        let (r, g, b) = channels
        return 0.2126 * linear(r) + 0.7152 * linear(g) + 0.0722 * linear(b)
    }

    func contrast(on background: Self) -> Double {
        (max(luminance, background.luminance) + 0.05) /
        (min(luminance, background.luminance) + 0.05)
    }
}

#if canImport(SpriteKit)
import SpriteKit

extension ArcadeColor {
    var color: SKColor {
        let (r, g, b) = channels
        return SKColor(red: CGFloat(r), green: CGFloat(g), blue: CGFloat(b), alpha: 1)
    }
}
#endif
