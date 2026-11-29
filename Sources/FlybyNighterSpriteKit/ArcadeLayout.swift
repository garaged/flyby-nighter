import Foundation

/// Pure point-space layout. One aspect-preserving transform for the M9 field.
struct ArcadeLayout: Equatable {
    let width: Double
    let height: Double
    var margin: Double { min(16, width * 0.04) }
    var hudHeight: Double { min(80, height * 0.23) }
    var usableHeight: Double { max(1, height - hudHeight) }
    var fieldScale: Double { max(0.001, min(width / 400, usableHeight / 600)) }
    var fieldX: Double { (width - 400 * fieldScale) / 2 }
    var fieldY: Double { (usableHeight - 600 * fieldScale) / 2 }
    var progressWidth: Double { max(1, width - margin * 2) }
    var compact: Bool { width < 450 || height < 450 }
    var titleFont: Double { min(36, max(18, min(width * 0.08, height * 0.10))) }
    var bodyFont: Double { compact ? 12 : 15 }
    var overlayWidth: Double { max(1, min(width - margin * 2, 620)) }
}
