import FlybyNighterCore

/// Tracks touch ownership independently of UIKit event ordering.
struct TouchCombatInput<ID: Hashable> {
    private var primary: ID?
    private var secondary: ID?
    private var target = Vector2()
    private var aimOrigin = Vector2()
    private var aimTarget = Vector2()

    mutating func begin(_ id: ID, at point: Vector2) {
        guard id != primary, id != secondary else { return }
        if primary == nil {
            primary = id
            target = point
        } else if secondary == nil {
            secondary = id
            aimOrigin = point
            aimTarget = point
        }
    }

    mutating func move(_ id: ID, to point: Vector2) {
        if id == primary { target = point }
        if id == secondary { aimTarget = point }
    }

    mutating func end(_ id: ID) {
        if id == primary { reset() }
        else if id == secondary { secondary = nil }
    }

    mutating func reset() {
        primary = nil
        secondary = nil
        target = Vector2()
        aimOrigin = Vector2()
        aimTarget = Vector2()
    }

    func sample(player: Vector2) -> GameInput {
        guard primary != nil else { return GameInput() }
        let dx = target.x - player.x
        let dy = target.y - player.y
        let movement = Vector2(x: abs(dx) < 18 ? 0 : dx / 120,
                               y: abs(dy) < 18 ? 0 : dy / 120)
            .clampedComponents(min: -1, max: 1)
        let aim = secondary == nil ? FireDirection.forward :
            FireDirection.fromDrag(Vector2(x: aimTarget.x - aimOrigin.x,
                                           y: aimTarget.y - aimOrigin.y))
        return GameInput(movement: movement, isFiring: true, aim: aim)
    }
}
