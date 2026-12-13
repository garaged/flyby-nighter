# M11 — Immersive arcade experience

Status: M11 foundation qualitatively accepted and merged through PR #11. See closure note and validation for evidence limits. Boss details remain Proposed under SPEC-0054 for M11-C.

## Intent and order

EXP-01–05, EXP-07. The game should feel alive and continuous from opening to replay, with meaningful spatial decisions. Preserve the accepted simple controls, quick retries, readable danger, three-hit recovery philosophy and local-only operation. [Owner-directed scope](M11-navigation-priority.md) is the product baseline.

| Phase | Contracts | Deliverable |
|---|---|---|
| A: navigation | 0048–0050 | Aspect-aware flight space and true cave geometry; two existing routes retrofitted and verified |
| B: continuity | 0051–0053 | Dynamic title and coherent transitions, original continuous ambience and concurrent cues, persistent power presentation |
| C: expansion | 0054 | Additional distinct routes and bosses using validated foundations |
| Whole milestone | 0055 | Integrated deterministic, device and experience acceptance |

## Key product recommendations for a single review

1. Retain forward auto-scroll and existing movement/fire/optional aim. Expand real flight space, especially landscape; portrait remains supported with sufficient reaction distance, not a shrunken fake wide field.
2. True curved/sloping passages, chambers, fork/rejoin islands. Wall contact costs shield or HP under existing invulnerability; steer/slide back into the safe passage, never instant death solely for a wall touch. A projectile hits solid terrain before a target behind it. Enemies may not fire from inside solid terrain.
3. Title has living scenery, ship motion and ambience. Play and Retry remain immediate; transitions run alongside gameplay, never delay controls.
4. Distinct Rapid/Spread/Shield activation, visible ongoing state, weapon sound and expiry/absorption cues. Keep the current ability rules. Provide discoverable sound toggle and independent ambience/SFX volume; respect mute, interruptions and reduced motion.
5. Deliver two excellent retrofitted routes before expanding the catalog. Recommend at least one additional genuinely distinct route and one boss as the first content slice, then expand as quality and verification allow. The portfolio's 6–8 routes, 3–4 bosses, 8–12 enemy archetypes remain aspirational, not required at the cost of quality. Agree any material reduction at the milestone gate.

## Implementation and evidence sequence

- Characterize M10 on the exact merged head; measure viewport coverage/ship scale, core coordinates, spawn/cull rules, playback/lifecycle and score persistence. Preserve legacy configurations and witnesses.
- Tests first: aspect/camera transforms, authored geometry validator, swept walls and projectile occlusion, route reachability with legal inputs, recovery order. Implement world-coordinate vertical slice and matching terrain renderer; avoid parallel screen/core geometry definitions.
- Retrofit Neon Rift and Glass Tide. Produce fixed deterministic witnesses and assess reaction distance on compact and wide viewports. No art hiding solid boundaries.
- Implement title and capability presentation and audio in adapter-owned batches, using cached original audio, bounded concurrent voices, lifecycle tests and visual/readability tests. Use source-controlled synthesis or original assets; no network runtime, external service or copied material. Audio and animation must not mutate simulation.
- Add new route/boss content only after A/B pass automated integration. Run full regression, packaging, mobile build, CI exact head and consolidated physical acceptance. Review pacing, fairness, sound balance and enjoyment; no manufactured metrics.

## Scope boundaries

No final production soundtrack (M14; original interim note-level music is now in M11), progression grind (M12), public release (M16), new signing, telemetry, account, external services or paid dependencies. Quantitative M9/M10 deferred profiling stays tracked in M15, but M11 must fix observed performance regressions and record available before/after data. One milestone branch/PR after M10 closure, no per-slice technical approvals. No version bump before validated candidate. Target version remains 0.10.x content alpha; choose exact patch/build at handoff.

## December 4 owner-directed presentation refinement

Owner accepted the previous title, rotation, navigation and audio-session corrections and requested actual attractive main-screen music, simpler gameplay music and route-specific obstacle textures. Amend SPEC-0052/R6 and SPEC-0049/R6; both are presentation-only, with no new route mechanics. Original title/route/outcome compositions replace the drone in the playback path. Neon Rift uses armored depot panels; Glass Tide uses fractured crystalline stone. No external service, copied assets or new license dependencies. Final richer soundtrack production remains M14. Physical music, readability and performance acceptance plus both exact-head CI workflows required before closure. SPEC-0054 remains Proposed; non-horizontal routes future design.


## Foundation closure and next content slice

M11-A/B foundation was qualitatively accepted by the owner and merged in PR #11 at `a22ce8006f4470a07411bf2495036de116819fbd`. Exact candidate `a092514b27c2138045ffe60d41068319eda4a96e` passed both workflows; individual physical-device results not supplied remain unverified. Preserve the historical handoff and results in [M11 validation](../../implementation/M11-validation.md). Additional content and multidirectional flight are the separate [M11-C proposal](M11C-content-expansion.md); SPEC-0054 remains Proposed pending detailed product approval.
