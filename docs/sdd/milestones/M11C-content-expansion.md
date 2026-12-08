# M11-C — Multidirectional routes and content expansion

Status: Proposed for one owner review. No gameplay implementation is authorized until the detailed scope is accepted.
Baseline: main a22ce8006f4470a07411bf2495036de116819fbd, merge of PR #11; accepted candidate a092514b27c2138045ffe60d41068319eda4a96e. CI 47362434123 and Mobile CI 47362433482 passed for that candidate, not for this proposal branch.
Intent: EXP-01–05, EXP-07; original, fun-first, responsive and understandable play.

## The proposed player journey — “Ember Relay” (working name)

The pilot enters an abandoned geothermal relay built around a deep volcanic vent. A broad entry gallery introduces dark basalt, amber seams, and insulated relay structures. The route travels right through a loading gallery, then turns upward through a lift shaft; the change is signaled by a visible opening and environmental arrows. At the top, the ship passes diagonally through a fractured service junction into a larger chamber and escapes through an overhead outlet. The route should feel like a connected facility with a reason for each space, not a set of disconnected obstacles. Approximate 60–120 seconds is a tuning target, including the boss, not a guarantee.

1. **Approach and teach:** generous horizontal approach, one relay sentry and an obvious open shaft; enough warning to reposition before ascent. Player learns that the same screen-relative controls and directional fire still work.
2. **Ascent:** broad shaft with staggered protrusions and an island splitting two navigable lanes. A wall-mounted ambusher signals before firing into a lane. Alternate safe space and pressure so the player can recover from a hit.
3. **Junction:** a diagonal transition through a broken service passage; the exit is visible before lateral correction is required. A defensive carrier shields a sentry from some firing angles; positioning or waiting for an opening is rewarded. Avoid forcing a pickup.
4. **Climax and escape:** a larger relay chamber houses the boss. Scroll settles before the encounter, resumes only after a clear, and a short calm escape leads to the ordinary results screen. A loss gets the existing immediate retry.

A preliminary material direction: charcoal basalt with warm orange cracks; pale ceramic relay panels and subdued red warning geometry; distant machinery and slow thermal haze remain behind the authoritative solid edge. Enemy shots, damage and pickups use distinct shape/motion as well as color. A locally synthesized route variation uses the existing musical vocabulary, quieter than gameplay cues. These are proposals, not assets already made or copied references.

## Proposed encounter behaviors

- **Relay sentry:** fixed to a visible wall socket, telegraphs an aimed shot, then fires along a line visible and avoidable within the chamber. It cannot fire through solid terrain.
- **Shaft ambusher:** remains in a visible recess; a charge cue precedes a short burst across one lane, followed by a cooldown. Its attack depends on the authored wall normal, rather than a rightward-screen assumption. The alternate passage and reaction window must remain viable.
- **Screen carrier:** a moving defensive unit projects a short, clearly drawn shield facing an authored direction. It exposes a flank or retracts the shield on a predictable cycle; it does not permanently seal a narrow passage. Existing attacks and movement remain usable.

## Proposed boss — Relay Warden

An original stationary maintenance mechanism spans the chamber's background, while only visibly marked surfaces participate in combat. The player keeps normal movement and directional fire in an ample chamber; its outer body is not an invisible damage source. It teaches the same lane-reading and flank choices as the route.

- **Acquire:** warning lights highlight one of two emitter lanes before it fires a brief, dodgeable pulse. Attack lanes do not cover all safe space.
- **Vent:** after a small, fixed number of attacks, the core opens with a distinctive silhouette and sound for a meaningful vulnerability window. Player shots during the closed state visibly deflect; terrain still occludes shots. A player can damage the opening without a powerup.
- **Change:** at a health threshold, add a second sequential lane pulse, each separately telegraphed, never simultaneous unavoidable coverage. Keep a safe reachable region and preserve the vent opportunity. Attack timing pauses while gameplay is paused.
- **Resolve:** depletion awards completion once, stops hostile attack generation, clears or safely resolves outstanding shots, then presents a short readable exit. Damage, shield, invulnerability and retry use existing rules.

Initial tuning proposal, to be adjusted by real play: warning at least 1.2 seconds, attack at most 0.5 seconds, vulnerable window at least 2.5 seconds, and at least 0.8 seconds between sequential warnings. Verify these values against the slowest supported movement and actual available safe path; if geometry/input cannot support them, revise the encounter rather than asserting fairness. Health should require a few successful openings rather than a long endurance test. No one-hit attacks. Bound the number and lifetime of projectiles.

## Architecture alternatives

1. **Rotate or mirror the whole existing simulation per segment.** Reuses the horizontal assumptions, but frame switching changes coordinates for live entities and projectiles; non-right-angle passages, world-aligned aiming and continuity become fragile. Rejected for production.
2. **Separate horizontal and vertical engines.** Simpler first demo but duplicates combat, collision, scoring, resize and tests. Rejected.
3. **One fixed 2D world with a progress path and explicit transforms (recommended).** Route progress is monotonic arc-length along authored segments. A sampled path supplies center, tangent and normal; the world remains stable while the camera follows the center. Terrain and entity positions exist in world coordinates, while player input and four-way fire remain screen-relative through the inverse camera transform. The initial route uses a world-upright camera and a continuous, bounded camera path through curves/joins; do not rotate the display at turns. This avoids forced control rotation and motion sickness, and is especially readable on phones. A route-local frame may simplify authored placement, but is never a replacement for world collision. Camera orientation is an explicit independent contract for future use, not permission to add rotating cameras now.

World-space terrain uses one authoritative validated geometry representation and common collision/occlusion queries; adapt existing cross sections into that representation or provide a verified legacy adapter. Avoid assuming that a local coordinate transform makes collisions exact at bends. A route may contain piecewise-linear/curved centerline segments with continuous positions and bounded tangent changes; transitions must not teleport entities or shots, introduce fictitious collision motion, or reorder fixed-tick events. If the chosen geometric representation cannot faithfully reproduce accepted behavior, retain the legacy profile behind the same narrow interface and document the difference.

Progress controls scheduled spawns and completion; world geometry controls collision; camera transforms control presentation and input. World vectors govern projectiles after launch. Spawn visibility and culling use camera bounds plus authored margins and deterministic active limits, including direction changes; do not despawn a still-visible or reachable threat. Implement a swept movement/occlusion path against the same world geometry used to render solid edges. Reject invalid/nonfinite paths, discontinuities, self-intersecting or ambiguous passage geometry unless specifically supported, insufficient clearances, and transitions without usable reaction distance. Route playback and deterministic simulation remain independent of rendering cadence.

### Baseline limitations and compatibility

- `FlightSpace` selects widths 400–1600 at fixed height 600, offsets spawns on X, and derives width score versions. `FlightCamera` is a scale/translation mapping without rotation.
- `CaveProfile` is a piecewise-linear floor/ceiling function ordered by world X with rectangular islands and world-X clipping. `M11Routes` places content using spawn progress + X. These are not general 2D topology.
- Core content scheduling, movement and scene/backdrop contain rightward-scroll assumptions; `RouteBackdropNode` scrolls its layers on X. Selection/material style has explicit route cases. Audit all consumers, including projectile cull, touch conversion, score keys and resizing before migrating.
- Current fixed and adaptive width scoring namespaces, existing records, collision damage, aim, input and route witnesses remain unchanged for both accepted routes. Characterize the actual baseline first; keep exact comparisons where determinism permits. Preserve safe deferred narrowing and clear stale touches. Do not rewrite historical bests.
- New route has its own stable identifier and score version. Any changed existing-route gameplay that affects fairness is a product decision; a new namespace alone does not authorize a regression.

## Proposed requirements and traceability

SPEC-0056 is the proposed direction/coordinate contract; SPEC-0054 remains Proposed and is refined in its own file. Numbers below are binding only if accepted.

| Requirement | Intent | Evidence |
|---|---|---|
| 0056/R1–R3: world, path, frame, transforms and continuous transitions | EXP-02, EXP-07 | Round trips, path/normal validation, seam continuity and deterministic replay, including reverse, ascending, descending and diagonal synthetic routes |
| 0056/R4–R6: movement/aim, terrain, spawn/cull/resize | EXP-01–03, EXP-07 | Touch and keyboard mapping; actual swept collisions/occlusion; orientation and resize state; bounded offscreen activity |
| 0056/R7: accepted route and score preservation | EXP-03–04 | Existing route witnesses, replay and persistence regressions without weakened assertions |
| 0054/R1–R5, R6–R9: one memorable route, distinct enemies, fair boss and original presentation | EXP-02, EXP-05 | Geometry checks plus legal-input full combat and boss witnesses; state/telegraph/retry tests; listening and device review |
| 0055 integration | EXP-01–05, EXP-07 | Core/adapter integration, existing regressions, exact-head CI and Mobile CI, consolidated device matrix |

## Slices and dependency order

1. **Characterize** existing baseline: fixed-tick states, X-based assumptions, score keys, camera/resize, platform input and render/audio resource ownership. Preserve current route tests and capture reproducible baseline observations.
2. **Foundation:** tests first for path sampling, transforms and every direction; introduce world/path seams and adapt existing content incrementally. Prove collision, culling, spawning and legacy replay before the new route. No special-case second engine.
3. **Route:** author and validate the connected environment; horizontal-to-ascending-to-diagonal segments, fair transitions, terrain, visual material and screen-relative input on narrow and wide fields. Establish noncombat and full combat completion witnesses.
4. **Encounters:** implement the approved enemy and boss state machines in core with deterministic telegraphs, vulnerability, budgets, scoring and retry. Rendering/audio consume states/events. Integrate route music and original material with provenance.
5. **Integration and acceptance:** regression, packaging/build as applicable, CI and Mobile CI on identical final candidate SHA, consolidated physical test matrix. Iterate on actual device feedback; leave qualitative observations separate from automated results.

Each slice is one coherent part of the milestone branch and draft PR. If full world-space conversion risks breaking the accepted routes, stop and report the compatibility issue; do not silently reduce checks or change rules.

## Risk-based verification and acceptance

- Test basis orthogonality/round-trip, camera forward/inverse, screen-relative fire, no discontinuity across joins, stable projectile direction, input reset on resize/focus loss, portrait/landscape iPhone, iPad and resizable Mac.
- Test synthetic left/right/up/down/diagonal paths and transitions even if the first new route uses only a subset; reverse and descending are architectural capability tests, not promises of extra authored routes.
- At each join test collision sweep and occlusion, valid terrain, safe clearances, visible telegraphs, player recovery, spawn/cull margins and active-count limits; use the actual player speed, ship radius and fixed tick. A geometry check alone is not a completion witness.
- Record deterministic seeds, tick inputs and relevant time partitions; test authored route completion, both shaft lanes where intended, all boss phases and loss/retry. Repeat existing Neon Rift and Glass Tide witnesses at supported width classes and adaptive resize without weakening fixtures.
- Test boss vulnerability, telegraph-before-hit, no overlapping unavoidable attacks, terrain interaction, bounded shot lifetimes, zero duplicate awards, failure/retry, pause/resume, score isolation and corrupted persistence handling where applicable.
- Verify texture cache/node/voice bounds, music/SFX mixing, mute and interruptions; benchmark against an observed baseline rather than inventing frame-time or memory numbers. Original sources and licenses are documented before use; no paid service or external dependency without approval.
- Gate: `make validate`, `make mobile-build`, applicable packaging, CI and Mobile CI successful on the exact final candidate. No claim of physical acceptance from simulated tests.
- Manual matrix after automated gate: record candidate SHA, device/OS, input and orientation; walkthrough/understanding, direction changes and real playable bounds; both old routes; new route and both lanes; enemy readability, boss fairness/openings, damage and retry; live resize/background/interruption; score persistence; music/SFX balance; visual separation and sustained responsiveness. Mark PASS/FAIL/NOT RUN explicitly and report qualitative enjoyment.

## Risks and scope boundaries

The hardest risks are seam geometry versus swept collision, reaction distance in portrait, active entities during turns, score compatibility and mobile rendering cost. A continuous world and collision authority mitigate but do not prove correctness. A fixed world-upright camera keeps controls predictable, though a tall shaft must still be framed to reveal adequate hazards before they can hit. If the intended camera cannot satisfy visible warning distance across devices, adjust speed/framing/layout rather than claim success.

No more than one new route and one boss are required for this first slice. No unlock grind, final soundtrack production (M14), quantified release profiling replacement (M15), public distribution, version bump or merge. Existing content ranges remain aspirational. The proposed fiction and names are working material; originality and asset provenance apply to every contribution.

## Batched owner decisions

Approve or revise together: (1) Ember Relay journey and connected horizontal → ascent → diagonal route; (2) fixed world-upright camera and screen-relative movement/firing at turns; (3) three enemy roles and Relay Warden's telegraphed lane attacks/open-core windows, including target timings as tunable starting points; (4) one route and one boss as the M11-C content scope. Approval of this detailed scope permits implementation; it does not authorize merge or release.
