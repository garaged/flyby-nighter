# SPEC-0043 — Entity art and state readability

Status: Implemented — general owner acceptance; documented evidence limits
Milestone: M10
Intent: EXP-02, EXP-07.

- R1: Original player ship with clear direction, cockpit and engine silhouette. Aim follows M9 input; show shield, active power and invulnerability without implying changed collision bounds.
- R2: Drifter, Needler and Sentry each have recognizable silhouette/weapon structure and existing telegraph state visibly distinct. Do not invent an attack or telegraph timing in rendering.
- R3: Rapid, Spread and Shield use distinct symbols/shapes; friendly and enemy shots distinguishable by geometry and contrast. Static obstacle solid boundary and pulse gate safe/warning/danger states match authoritative core geometry/timing. Glass Shear identity retained.
- R4: Render body anchored to logical position; damageable/harmful area matches existing collision footprint, decorative exhaust/glow clearly non-collidable. Preserve rotation, visibility and removal semantics. No hitbox, weapon or timing changes.
- R5: All entity art original and reviewable; prefer authored vector geometry and controlled texture baking, not unreviewed downloaded assets.

Acceptance: mapping/geometry tests for every existing type and phase; state changes and expiry; screenshot/contact-sheet review at actual gameplay scale; physical gameplay regression for both routes and direction/power/damage.

## Closure evidence

Owner accepted general M10 testing on 2026-11-30. Revised candidate `10516c90c1450f16af5a559d1823965378c97b1a` passed both workflows. See [M10 validation](../../implementation/M10-validation.md) for exact historical checklist, general closure decision, screenshot/device evidence limits and explicitly transferred M11 experience work. No individual retest or quantitative performance claim inferred. Final documentation-head CI and merge authorization pending.
