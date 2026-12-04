import Foundation
import FlybyNighterCore

/// Pure point-space layout. One aspect-preserving transform for the M9 field.
struct ArcadeLayout: Equatable {
    let width: Double
    let height: Double
    var flightSpace: FlightSpace = .compact
    var margin: Double { min(16, width * 0.04) }
    var compact: Bool { width < 450 || height < 450 }
    var hudHeight: Double { min(compact ? 64 : 76, height * 0.23) }
    var usableHeight: Double { max(1, height - hudHeight) }
    var preferredFlightSpace: FlightSpace {
        FlightSpace.select(viewSize: Vector2(x: width, y: usableHeight))
    }
    private var camera: FlightCamera? {
        FlightCamera(worldOrigin: Vector2(), worldSize: flightSpace.size,
                     viewSize: Vector2(x: width, y: usableHeight))
    }
    var fieldScale: Double { camera?.scale ?? 0.001 }
    var fieldX: Double { camera?.viewOrigin.x ?? 0 }
    var fieldY: Double { camera?.viewOrigin.y ?? 0 }
    var soundControlWidth: Double { min(108, max(1, width / 3)) }
    var soundControlHeight: Double { min(44, max(1, height)) }
    var soundControlX: Double { max(0, width - soundControlWidth) }
    var soundControlY: Double { max(0, height - soundControlHeight) }
    func containsSoundControl(x: Double, y: Double) -> Bool {
        x >= soundControlX && x <= soundControlX + soundControlWidth &&
        y >= soundControlY && y <= soundControlY + soundControlHeight
    }
    func volumeControlX(_ channel: ArcadeAudioChannel) -> Double {
        soundControlX - soundControlWidth * (channel == .effects ? 1 : 2)
    }
    func volumeChannel(x: Double, y: Double) -> ArcadeAudioChannel? {
        guard y >= soundControlY && y <= soundControlY + soundControlHeight else { return nil }
        for channel in ArcadeAudioChannel.allCases {
            let start = volumeControlX(channel)
            if x >= start && x < start + soundControlWidth { return channel }
        }
        return nil
    }
    var progressWidth: Double { max(1, width - margin * 2) }
    var titleFont: Double { min(36, max(16, min(width * 0.08, height * 0.10))) }
    var bodyFont: Double { compact ? 12 : 15 }
    var overlayWidth: Double { max(1, min(width - margin * 2, 620)) }
    var overlayHeight: Double { max(1, min(height - 2 * soundControlHeight, 360)) }
    var hudRow: Double { min(compact ? 14 : 18, max(1, (hudHeight - 12) / 3)) }
    var hudLeftWidth: Double { max(1, progressWidth * 0.62 - 6) }
    var hudRightWidth: Double { max(1, progressWidth - hudLeftWidth - 12) }

    // Overlay slots in centered coordinates. These slots are shared by placement
    // and text fitting so dynamic score strings cannot cover the next action.
    var titleY: Double { overlayHeight * 0.32 }
    var previewY: Double { overlayHeight * 0.44 }
    var routeY: Double { overlayHeight * 0.16 }
    var detailsTop: Double { overlayHeight * 0.06 }
    var actionY: Double { -overlayHeight * 0.22 }
    var actionHeight: Double { min(36, overlayHeight * 0.13) }
    var detailsHeight: Double { max(1, detailsTop - actionY - actionHeight / 2 - 5) }
    var instructionTop: Double { actionY - actionHeight / 2 - 7 }
    var instructionHeight: Double { max(1, instructionTop + overlayHeight / 2 - 7) }

    // Dedicated title slots: eyebrow, wordmark, hero, route card, action and help.
    var titleEyebrowY: Double { overlayHeight * 0.43 }
    var titleWordmarkY: Double { overlayHeight * 0.35 }
    var titleHeroY: Double { overlayHeight * 0.19 }
    var titleHeroScale: Double { min(1.0, overlayHeight * 0.19 / 72) }
    var titleDisplayFont: Double { min(48, max(16, min(overlayWidth * 0.10, overlayHeight * 0.125))) }
    var titleArtworkScale: Double { min(overlayWidth * 0.82 / 240, overlayHeight * 0.20 / 80) }
    var titleRouteY: Double { overlayHeight * 0.015 }
    var titleDetailsTop: Double { -overlayHeight * 0.025 }
    var titleDetailsHeight: Double { overlayHeight * 0.115 }
    var titleCardTop: Double { overlayHeight * 0.075 }
    var titleCardBottom: Double { -overlayHeight * 0.15 }
}
