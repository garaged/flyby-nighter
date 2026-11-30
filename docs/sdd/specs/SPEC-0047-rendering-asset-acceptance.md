# SPEC-0047 — Rendering architecture, asset pipeline and acceptance

Status: Implemented — general owner acceptance; documented evidence limits
Milestone: M10
Intent: EXP-07, EXP-08 and supporting engineering intent.

- R1: Preserve deterministic Core and M9 contracts, keep SpriteKit presentation in adapter. Separate style, reusable geometry/art factory, retained entity node reconciliation, environment layers, HUD/layout and effects according to responsibilities; no new framework unless demonstrated need.
- R2: Reconcile active nodes by stable entity ID/type and update only state-dependent properties; clear on route/restart/lifecycle as appropriate. Bound transient effects, retained layers and projectile nodes by active objects + documented finite pool/cap. No unconditional per-frame graph rebuild. Cache static geometry/texture assets outside frame loop; avoid speculative pooling.
- R3: Record asset provenance (source path, author/generation method, license/ownership, modifications, approved revision); prefer source-controlled original vector/path art, reproducible raster export if used, asset inventory and validation of required resources. No network runtime dependency, copied protected material or unreviewed binary assets. No external asset service or paid dependency without authorization.
- R4: Test style, state mapping, geometry/layout, retained-node lifecycle, effect limits, asset integrity/catalog and original M9 deterministic route witness, scoring and input regression. Both CI workflows pass exact final head and packaging succeeds. Screenshot matrix: title, each route during combat/telegraph/gift, damage, results; portrait/landscape iPhone, iPad and macOS. Label actual captures vs concept sketches.
- R5: Compare equivalent M9 and M10 gameplay on named available devices, note observed frame pacing/memory and any regression; capture numerical measurements where available, do not invent budgets/results. Fix noticeable regressions now; formal deferred M9 baseline/current profiling remains M15. Owner verifies art/readability, controls, enjoyment and visual coherence before merge. No public distribution.

Acceptance trace: R1 core regression suite and code review; R2 lifecycle/invariant tests; R3 asset manifest and checks; R4 CI and screenshot evidence; R5 physical device acceptance. Document limitations and actual tested SHA.

## Closure evidence

Owner accepted general M10 testing on 2026-11-30. Revised candidate `10516c90c1450f16af5a559d1823965378c97b1a` passed both workflows. See [M10 validation](../../implementation/M10-validation.md) for exact historical checklist, general closure decision, screenshot/device evidence limits and explicitly transferred M11 experience work. No individual retest or quantitative performance claim inferred. Final documentation-head CI and merge authorization pending.
