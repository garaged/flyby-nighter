#if canImport(SpriteKit)
import FlybyNighterCore

public enum VisualFeedbackCue: Equatable, Sendable {
    case playerShot
    case poweredShot(PowerKind)
    case runStarted
    case enemyRemoved
    case enemyGuarded
    case playerDamaged
    case giftCollected(GiftKind)
    case shieldUsed
    case powerExpired(PowerKind)
    case runCompleted
    case runFailed
}

struct GameEventFeedback: Equatable {
    let audioCue: PlaceholderAudioCue?
    let visualCue: VisualFeedbackCue?
}

enum GameEventFeedbackMapper {
    static func feedback(for event: GameEvent, power: PowerKind? = nil) -> GameEventFeedback? {
        switch event {
        case .playerFired:
            if let power {
                return GameEventFeedback(audioCue: power == .rapid ? .rapidShot : .spreadShot,
                                         visualCue: .poweredShot(power))
            }
            return GameEventFeedback(audioCue: .playerShot, visualCue: .playerShot)
        case .runStarted:
            return GameEventFeedback(audioCue: .launch, visualCue: .runStarted)
        case .enemyRemoved:
            return GameEventFeedback(audioCue: .enemyRemoved, visualCue: .enemyRemoved)
        case .enemyGuarded:
            return GameEventFeedback(audioCue: .shieldUsed, visualCue: .enemyGuarded)
        case .playerDamaged:
            return GameEventFeedback(audioCue: .playerDamaged, visualCue: .playerDamaged)
        case .giftCollected(let kind):
            let cue: PlaceholderAudioCue
            switch kind {
            case .rapid: cue = .rapidCollected
            case .spread: cue = .spreadCollected
            case .shield: cue = .shieldCollected
            }
            return GameEventFeedback(audioCue: cue, visualCue: .giftCollected(kind))
        case .shieldUsed:
            return GameEventFeedback(audioCue: .shieldUsed, visualCue: .shieldUsed)
        case .powerExpired(let kind):
            return GameEventFeedback(audioCue: kind == .rapid ? .rapidExpired : .spreadExpired, visualCue: .powerExpired(kind))
        case .routeCompleted:
            return GameEventFeedback(audioCue: .runCompleted, visualCue: .runCompleted)
        case .runFailed:
            return GameEventFeedback(audioCue: .runFailed, visualCue: .runFailed)
        case .enemyFired,
             .enemySpawned,
             .giftSpawned,
             .obstacleSpawned,
             .damageIgnored:
            return nil
        }
    }
}
 
/// Preserve exact event order even when a render frame contains several
/// simulation ticks, an expiry, a shot and a replacement pickup.
struct WeaponFeedbackState {
    var power: PowerKind?

    mutating func feedback(for event: GameEvent) -> GameEventFeedback? {
        switch event {
        case .runStarted:
            power = nil
        case .giftCollected(.rapid):
            power = .rapid
        case .giftCollected(.spread):
            power = .spread
        case .powerExpired(let kind):
            if power == kind { power = nil }
        default:
            break
        }
        return GameEventFeedbackMapper.feedback(for: event, power: power)
    }
}
#endif
