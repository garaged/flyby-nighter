# M10 — implementation and validation record

Status: General M10 testing accepted by owner on 2026-11-30; dynamic title, audiovisual continuity and capability feedback transferred to M11. Merge not yet authorized.

Baseline: M9 merged `f1620f477f1a37b337b668d8a92ba6fe7f8bf64c`. Owner accepted M10 on 2026-11-28. No change to M9 simulation, routes, scoring or input contracts is intended.

## Delivered slices

| Spec | In draft | Remaining |
|---|---|---|
| SPEC-0042 | Semantic palette, contrast checks, native typography, HUD backplate | Screenshot/grayscale and actual-size review |
| SPEC-0043 | Original layered vector player, three enemy silhouettes, gift symbols, projectile forms, obstacle patterns, shield/recovery/telegraph state | Art approval and geometry/readability review |
| SPEC-0044 | Distinct retained industrial/glass backgrounds, three parallax layers, progress/resize handling, reduced motion | Device screenshot and motion review |
| SPEC-0045 | Bounded existing feedback, localized damage/defeat cues, directional muzzle, reduced camera motion, shield/power feedback | Actual dense-combat review; further polish and effect lifecycle tests as needed |
| SPEC-0046 | Responsive layout model, opaque HUD and result/title panel, Play/Replay/Retry affordance, candidate original icon SVG | Icon and launch integrated; verify actual appearance, compact HUD text and safe-area behavior |
| SPEC-0047 | Retained ID-based entity reconciliation, original asset source inventory, palette/layout/lifecycle tests | Asset checksum and format validation added; screenshot matrix, exact final CI, physical acceptance |

## Automated evidence

- `8bbe2973160ed277b07f7a8818e3302733ef7ec5`: CI [46216904339](https://github.com/garaged/flyby-nighter/actions/runs/46216904339) and Mobile CI [46216904357](https://github.com/garaged/flyby-nighter/actions/runs/46216904357) passed. Includes first integrated art, retained nodes, parallax, adaptive layout and reduced motion.
- `f668107213ea07fb5005f233b9c624d5932fb519`: additional feedback, title actions and icon source committed; CI [46217035997](https://github.com/garaged/flyby-nighter/actions/runs/46217035997) and Mobile CI [46217035959](https://github.com/garaged/flyby-nighter/actions/runs/46217035959) were in progress at last observation. No pass claimed.
- Existing M9 core suite remains required, including both route completion witnesses.
- Version 0.10.0/m10-dev and mobile build 3 selected for the local visual alpha; no distribution changes. Initial visual alpha final-head checks passed; revision checks required.

## Remaining engineering work

Review the visual alpha on target devices; targeted state/effect/layout regression tests, approved icon export/catalog and launch integration are committed. Verify exact final head and package; capture actual screenshots and inspect collision-footprint clarity and compact layouts. Record final SHA and device/OS. Compare frame pacing/memory against equivalent M9 runs; formal quantitative profiling remains tracked in M15, but noticeable regressions must be addressed now. Do not infer visual quality or actual device performance from CI.

## Proposed consolidated manual matrix (not executed)

1. Title, route selection, Play, Retry and release/legacy score visibility.
2. Both routes visually distinguishable; foreground gameplay and safe openings easy to read.
3. Player direction, enemy type/attack warning, gift types, shield/recovery, gate phases, friendly/hostile projectiles remain distinct without hue alone.
4. Combat impact and streak feedback satisfy without masking threats; reduced motion and lifecycle/retry cleanup.
5. Both routes complete and fail/retry with M9 controls unchanged; score, persistence, mute/reset unchanged.
6. iPhone portrait/landscape, iPad and macOS resize; HUD/help/results legible, no clipping, touch mapping remains accurate.
7. Original icon and launch appearance; record actual screenshots and source approval.
8. Frame pacing/memory observations compared with M9; report device/OS, tested SHA and any regressions; describe enjoyment and whether visual changes make another run appealing.

Owner agreed to proceed with displayed candidates. No final in-game visual acceptance, merge or public release has occurred.

## Follow-up engineering evidence

- Visual candidate `1a94a59fb0ccc2713df49a45557f0431d5918cbe`: CI 46217098170 and Mobile CI 46217098206 passed.
- Icon generation initially failed because native conversion retained alpha; strict validation remained enabled. Explicit CoreGraphics RGB flattening fixed the export. `12cc1b882340cdb5f9f702ff8f7566598e223764`: CI [46218608277](https://github.com/garaged/flyby-nighter/actions/runs/46218608277) and Mobile CI [46218608308](https://github.com/garaged/flyby-nighter/actions/runs/46218608308) passed, including compact layout, gate phase and feedback budget tests, launch storyboard and generated opaque icon. The final raster is checked in after verifying SHA-256 and PNG header; see [asset provenance](../art/M10-provenance.md).
- Final candidate switches to a checked-in icon and removes temporary generator phase/log output, adds `make validate-art` and updates identity to 0.10.0/m10-dev, mobile build 3. Re-run all checks against new head. No actual device screenshot or measured improvement claimed.

## Owner visual review — 2026-11-30

The referenced alpha candidate was `19e43a9896abf338ffeee3219eac6aad272ea2d3`; CI 46218914335 and Mobile CI 46218914327 both passed. Owner did not separately supply the local SHA/device models or OS versions. Three user-provided screenshots show Neon Rift gameplay in a wide view, Glass Tide gameplay in a macOS window, and Glass Tide completion. No title capture was supplied. Image files are not committed to the repository.

A — Visual identity: 4/4 PASS (ships/enemies, gift symbols, projectile distinction, route atmosphere distinction).

B — Animation/feedback: 4/4 PASS (parallax, enemy/gate readability, combat effects, shield/recovery).

C — Interface: 3/4 PASS (Play/Replay/Retry, HUD/results, icon/launch); PENDING: attractive title and route selection.

D — Regression/performance: 4/4 PASS (both routes completable, responsive directional/touch controls, portrait/landscape/desktop resize, satisfactory performance/memory versus M9).

Qualitative owner feedback: sprites and firing are fine; ambiance remains too simple; ship movement area is too limited; routes feel plain and straight, should feel more like a labyrinth or cave. Do not interpret passing atmosphere distinction as approval of atmospheric quality. Keep M10 open. Existing screenshots show highly repetitive background motifs and a tiny player relative to the apparent world; the uniformly fitted 400x600 logical playfield and 48...320 horizontal center bounds explain the restricted visible movement, especially wide screens. Changing actual geometry requires a separate accepted gameplay contract; no change to core in M10. See proposed [M11 flight space and cave topology priority](../sdd/milestones/M11-navigation-priority.md).

M10 revision: replace single repeating background motif with retained six-module sequences, native low-resolution gradient atmosphere, route-specific recessed machinery/vents/conduits and layered fractured glass details. Update title hierarchy, enlarged hero ship, route-accent card, wider Play action, responsive slots. Keep accepted sprites, HUD/results and controls. Revised visual acceptance requires title/ambiance review, plus quick readability, both-route and performance regression checks. Revised head `10516c90c1450f16af5a559d1823965378c97b1a` passed CI [46439946846](https://github.com/garaged/flyby-nighter/actions/runs/46439946846) and Mobile CI [46439946943](https://github.com/garaged/flyby-nighter/actions/runs/46439946943). No measured performance claim.

## Final owner acceptance and scope transfer — 2026-11-30

Owner: "the general M10 testing can be considered as pass now". General visual alpha acceptance recorded, superseding the earlier pending title check as a closure decision, not evidence of a new item-by-item retest. Owner also stated that the start screen needs to be more dynamic, sound is needed to avoid a flat experience, and acquiring a capability should be more visually evident and have sound feedback to convey continuity. Owner explicitly said to put all of that in M11. The agreed remaining experiential work is tracked in [M11 immersive arcade scope](../sdd/milestones/M11-navigation-priority.md). M10's basic visual language, retained rendering, icon, HUD and functional regressions are accepted; this is not a claim that the final artistic/audio experience is finished. Existing three screenshots and 15/16 checklist remain historical evidence. The exact revised CI head is known, but owner did not independently supply the local tested SHA, full device/OS matrix, grayscale screenshots or numeric profiling; accept qualitative evidence for this alpha, retain screenshot/device screening in M11 and deferred quantitative profiling in M15. This is a documented interpretation of general acceptance and scope transfer, not an assertion that all originally requested evidence was collected. No production code changed after the revised head. Final documentation-head CI and explicit merge authorization remain required.
