# SPEC-0044 — Route environments and parallax

Status: Implemented — general owner acceptance; documented evidence limits
Milestone: M10
Intent: EXP-05, EXP-07.

- R1: Original visually distinct Neon Rift (cool industrial circuitry/machinery) and Glass Tide (faceted glass/amber industrial structures) environment styles. Retain route identities, exact authored content and progress.
- R2: Background, distant structures and nearer decorative elements use different restrained motion speeds tied to authoritative route progress; stable layout at resize, pause, restart, terminal state. No decorative collision or simulation dependency.
- R3: Keep the logical 400x600 corridor uniformly mapped with consistent input conversion; decorative side/top space may extend beyond it. Do not crop active entities, stretch hit geometry or alter movement range. No foreground structure occluding danger.
- R4: Reuse retained layers and bounded repeated tiles/geometry, avoid per-frame full rebuild. Keep exit cue and sector progress readable. Provide reduced-motion-compatible static/minimal parallax path at presentation boundary.

Acceptance: route-style mapping, progress/resize/wrap and node-bound tests; before/after screenshots both routes portrait/landscape and macOS; complete M9 route replay/physical navigation regression. No claim of new playable route.

## Closure evidence

Owner accepted general M10 testing on 2026-11-30. Revised candidate `10516c90c1450f16af5a559d1823965378c97b1a` passed both workflows. See [M10 validation](../../implementation/M10-validation.md) for exact historical checklist, general closure decision, screenshot/device evidence limits and explicitly transferred M11 experience work. No individual retest or quantitative performance claim inferred. Final documentation-head CI and merge authorization pending.
