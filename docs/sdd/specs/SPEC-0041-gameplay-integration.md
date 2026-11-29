# SPEC-0041 — Gameplay integration and acceptance

Status: Implemented — owner accepted alpha; documented evidence deferral
Milestone: M9
Intent: EXP-01–04, EXP-07; prove the actual game experience, not merely individual algorithms.

- R1: Preserve deterministic core/platform separation. Production driver uses a fixed 1/60 second simulation tick, bounded catch-up (initial max 0.25s per frame), discards excess wall time rather than simulating interruption jumps, clears accumulated time on pause/restart. Document sample-and-hold input per tick; equivalence applies to identical tick input sequences, not arbitrary differing input sampling. Existing legacy update API characterized; reject non-finite/negative frame deltas. Test collision crossings or prove conservative bounds for all supported speeds.
- R2: Full authored route scenarios include witnessed completion for each, failure and retry, gifts, score ledger consistency, stable event ordering and unique projectile/entity IDs by namespace. Fixed fixtures and seeds where randomness exists; no randomness required for authored routes. Bound entities and per-frame work. No hidden game rule in SpriteKit.
- R3: Maintain route choice, title, score, reset, mute, lifecycle and local packaging. Update playtest help for new controls and release identity only after implementation is validated. Reconcile historical docs using evidence; do not relabel unverified acceptance.
- R4: Run make validate, make mobile-build and package-first-tester; both workflows green on exact final SHA. Physical iPhone/iPad and macOS test matrix: initial entry, controls, cue readability, damage/power response, score, retry, orientation/lifecycle, responsiveness. Baseline and after measurements of frame time and memory on named devices; establish budgets from measurements before claiming improvement. Record actual evidence and unresolved issues.
- R5: Player experience gate: player understands what happened, can make deliberate combat choices, finds both routes distinct, and wants another attempt. Capture qualitative observations; no invented fun score. Owner accepts scope and final manual outcome. No public distribution, final art, new routes, boss, progression or music in M9.

## Trace and completion

R1: tick/adapter and collision boundary tests; R2: integration/replay fixtures; R3: existing regression suite plus help/persistence/package tests; R4: CI and device evidence; R5: consolidated player journey acceptance. Mark specs Implemented only after required evidence. No approval per technical slice.

## Validation evidence

Candidate d22e2ea2329f773b876cda1429b6b9e532d267bc: CI 46209650210 and Mobile CI 46209650217 passed. Owner reported all manual checks passed on November 28, 2026, including groups A–E. See [M9 validation record](../../implementation/M9-validation.md) for exact results and limitations. Owner confirmed the exact checkout SHA, reported satisfactory performance/memory and good playability despite simplicity, and authorized merge. Named device/OS and quantitative performance evidence are deferred to M15 as a documented closure exception; M10 onward must screen regressions. No numeric performance or explicit voluntary-replay result is claimed.
