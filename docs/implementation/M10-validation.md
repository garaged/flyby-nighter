# M10 — implementation and validation record

Status: Visual implementation in progress; first integrated candidate passed CI. Original asset review and physical device acceptance pending.

Baseline: M9 merged `f1620f477f1a37b337b668d8a92ba6fe7f8bf64c`. Owner accepted M10 on 2026-11-28. No change to M9 simulation, routes, scoring or input contracts is intended.

## Delivered slices

| Spec | In draft | Remaining |
|---|---|---|
| SPEC-0042 | Semantic palette, contrast checks, native typography, HUD backplate | Screenshot/grayscale and actual-size review |
| SPEC-0043 | Original layered vector player, three enemy silhouettes, gift symbols, projectile forms, obstacle patterns, shield/recovery/telegraph state | Art approval and geometry/readability review |
| SPEC-0044 | Distinct retained industrial/glass backgrounds, three parallax layers, progress/resize handling, reduced motion | Device screenshot and motion review |
| SPEC-0045 | Bounded existing feedback, localized damage/defeat cues, directional muzzle, reduced camera motion, shield/power feedback | Actual dense-combat review; further polish and effect lifecycle tests as needed |
| SPEC-0046 | Responsive layout model, opaque HUD and result/title panel, Play/Replay/Retry affordance, candidate original icon SVG | Final icon approval/export/catalog and launch integration; verify compact HUD text and safe-area behavior |
| SPEC-0047 | Retained ID-based entity reconciliation, original asset source inventory, palette/layout/lifecycle tests | Full asset validation, screenshot matrix, exact final CI, physical acceptance |

## Automated evidence

- `8bbe2973160ed277b07f7a8818e3302733ef7ec5`: CI [46216904339](https://github.com/garaged/flyby-nighter/actions/runs/46216904339) and Mobile CI [46216904357](https://github.com/garaged/flyby-nighter/actions/runs/46216904357) passed. Includes first integrated art, retained nodes, parallax, adaptive layout and reduced motion.
- `f668107213ea07fb5005f233b9c624d5932fb519`: additional feedback, title actions and icon source committed; CI [46217035997](https://github.com/garaged/flyby-nighter/actions/runs/46217035997) and Mobile CI [46217035959](https://github.com/garaged/flyby-nighter/actions/runs/46217035959) were in progress at last observation. No pass claimed.
- Existing M9 core suite remains required, including both route completion witnesses.
- Version remains 0.9.0 until visual alpha candidate is verified. No distribution changes.

## Remaining engineering work

Review the visual draft on target devices; refine small-screen text/layout and collision-footprint clarity, add targeted state/effect regression tests, review original asset candidates, export and integrate approved icon and launch treatment, verify package and capture actual screenshots. Record final SHA and device/OS. Compare frame pacing/memory against equivalent M9 runs; formal quantitative profiling remains tracked in M15, but noticeable regressions must be addressed now. Do not infer visual quality or actual device performance from CI.

## Proposed consolidated manual matrix (not executed)

1. Title, route selection, Play, Retry and release/legacy score visibility.
2. Both routes visually distinguishable; foreground gameplay and safe openings easy to read.
3. Player direction, enemy type/attack warning, gift types, shield/recovery, gate phases, friendly/hostile projectiles remain distinct without hue alone.
4. Combat impact and streak feedback satisfy without masking threats; reduced motion and lifecycle/retry cleanup.
5. Both routes complete and fail/retry with M9 controls unchanged; score, persistence, mute/reset unchanged.
6. iPhone portrait/landscape, iPad and macOS resize; HUD/help/results legible, no clipping, touch mapping remains accurate.
7. Original icon and launch appearance; record actual screenshots and source approval.
8. Frame pacing/memory observations compared with M9; report device/OS, tested SHA and any regressions; describe enjoyment and whether visual changes make another run appealing.

No final art approval, manual acceptance, merge or release has occurred.
