# SPEC-0037 — Weapons and directional fire

Status: Accepted — owner approved full M9 proposal
Milestone: M9
Intent: EXP-01, EXP-02. Make attacking an off-axis threat a deliberate choice without complicating normal play.

## Requirements

- R1: Default forward hold-to-fire and existing movement/start/retry controls remain available. Optional cardinal aiming is independent of movement; explicit aim returns to forward when released. No firing merely from aim input alone.
- R2: Touch primary contact moves toward an ongoing target and fires while held. Secondary contact uses a relative drag to choose cardinal aim; below a configurable dead zone it is forward. Deterministic tie rule (horizontal on equal magnitudes). Releasing a secondary contact must not stop primary movement/fire; releasing primary clears all active gameplay input. Cancel, interruption, restart and route switch clear ownership and transient state. Existing keyboard Space fire, WASD/arrows movement; I/J/K/L aim with last-pressed active direction, release falls back to remaining active direction or forward. Avoid conflicting menu shortcuts.
- R3: Core owns direction, cooldown and projectile pattern. Rapid changes cadence; spread rotates a three-shot pattern around chosen direction. Projectiles originate at the corresponding ship edge, travel consistently and never depend on rendering callbacks. Preserve legacy forward behavior in baseline configurations.
- R4: Provide clear aim feedback and power duration indication with existing art style. No required new onscreen button, inventory or ammo system. Mobile touch layout must not obscure danger.

## Acceptance and tests

R1–R3: unit tests for cardinal velocities, origin, spread rotation, cooldown, rapid expiry, neutral fallback, conflicting input and no duplicate shots; integration tests for independent contact/key identity and cancellation. R4: physical iPhone/iPad and macOS playtest: first-time user can fire without instruction, intentionally redirect, release and resume without stuck fire. Record occlusion and control comfort. Compare responsiveness to M8 baseline; tuning may change within the accepted experience.
