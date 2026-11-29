# SPEC-0043 — Entity art and state readability

Status: Accepted — owner approved M10 as one batch on 2026-11-28
Milestone: M10
Intent: EXP-02, EXP-07.

- R1: Original player ship with clear direction, cockpit and engine silhouette. Aim follows M9 input; show shield, active power and invulnerability without implying changed collision bounds.
- R2: Drifter, Needler and Sentry each have recognizable silhouette/weapon structure and existing telegraph state visibly distinct. Do not invent an attack or telegraph timing in rendering.
- R3: Rapid, Spread and Shield use distinct symbols/shapes; friendly and enemy shots distinguishable by geometry and contrast. Static obstacle solid boundary and pulse gate safe/warning/danger states match authoritative core geometry/timing. Glass Shear identity retained.
- R4: Render body anchored to logical position; damageable/harmful area matches existing collision footprint, decorative exhaust/glow clearly non-collidable. Preserve rotation, visibility and removal semantics. No hitbox, weapon or timing changes.
- R5: All entity art original and reviewable; prefer authored vector geometry and controlled texture baking, not unreviewed downloaded assets.

Acceptance: mapping/geometry tests for every existing type and phase; state changes and expiry; screenshot/contact-sheet review at actual gameplay scale; physical gameplay regression for both routes and direction/power/damage.
