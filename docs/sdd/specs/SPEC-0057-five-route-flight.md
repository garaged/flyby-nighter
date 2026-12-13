# SPEC-0057: Five-route multidirectional flight progression

Status: Validation Pending (scope approved 2026-12-13)
Milestone: M11-D
Intent: EXP-01–05, EXP-07. [Player walkthrough and enemy contracts](../milestones/M11D-five-route-flight.md).
Dependency: SPEC-0056 world, terrain, viewport and input contract, with M11-C compatibility evidence.

- **R1: Catalog.** Deliver five selectable, original routes beyond Neon Rift, Glass Tide and Ember Relay, in the proposed order. Assign stable per-route identifiers and independent width-aware scores. Retries restart the selected route. No mandatory unlock, new input, record migration or change to the three existing routes' physics, input, presentation contract or scoring.
- **R2: Real routes.** Use the shared upright camera, monotonic path progress and fixed world. Each route contains at least two authored travel directions; the set exercises right, left, up, down and both positive/negative diagonal components. Show the next usable opening before it must be entered. Terrain drawing, collision and firing occlusion use the same geometry. Neither a resize nor a turn teleports, rotates or reverses input/aim, live shots or enemies. Direction changes affect exit indicators and backdrop travel, not the control axes. Cover compact, intermediate and wide flight spaces.
- **R3: New enemies.** Introduce Rail Wisp, Sluice Bloom, Mirror Kite, Spindle Pair and Crown Loom on their assigned routes, each with an isolated learnable encounter or warning cycle before its first remix. All attack/guard cues use shapes or motion and remain interpretable without sound or color alone. Implement telegraph, commit/active and recover phases where applicable; no damage before the telegraph timer completes. Terrain blocks ordinary shots, including at seams.
- **R4: Difficulty.** Progress from isolated timed lane to side swap, then new firing angle, safe combination, and two-angle sequential chamber patterns. Keep the first three signature teaching encounters unstacked. On route four introduce a planned two-source overlap, and on route five require sequential safe choices; do not make complete lane coverage unavoidable. The final core can be hit on its first visible opening, without a boost. No one-hit attacks or required pickups. Preserve normal failure and quick retry. Aim for the existing 60–120 second authored route target; measure actual playthroughs rather than treating computed scroll time as human pacing.
- **R5: Fairness.** Start new hazards with a target warning floor of 1.2 seconds before damage; lengthen if necessary. The compact viewport must reveal the cue and at least one safe response with enough time for legal movement at normal speed, including the post-hit recovery rules. Neither offscreen arrival nor simultaneous danger may cut this window. Validate reachability with fixed-step readback and legal-input witnesses, not solely clearance math. Distinct silhouette, impact feedback and scenery contrast must remain readable in muted/reduced motion play.
- **R6: Resources.** Keep deterministic seeded simulation, stable phase transitions and bounded spawns, shot life, geometry, textures and audio. Shared metadata drives display, style, scores and selection, without baking route numbers into strings. Fix proven direction/viewport issues at their shared seam. No runtime dependency or camera/engine rewrite.
- **R7: Closure.** Expand the existing automated and manual gates, do not weaken them. No merge, release or store change without separate authorization.

| Evidence | Requirements |
| --- | --- |
| Route table/selection/score tests covering all eight; restart and saved legacy bests; old exact witnesses retained | R1, R7 |
| Geometry and transition tests with left/down and diagonals, world shots across joins, compact/on-resize warning placement; ascending/downward exit cues | R2, R5 |
| State transition tests: wisp commits on time, bloom fans only after tell, kite guard/open-face damage, spindle interruption breaks stripe, Loom phase/two-angle recovery and defeat | R3–R6 |
| Full production-config fixed-step witness per new route on each supported width; no forced pickups or altered rules, deterministic replay, and a negative/alternate-input case for each signature counter | R1–R6 |
| CI, Mobile CI and applicable first-tester package at exact candidate SHA; physical iPhone acceptance in portrait/landscape, muted/active cues and retry; iPad and Mac resize/control spot checks | R5–R7 |

Implement one compact vertical slice first, then the remaining routes in order on one branch. Validate each with a full production-path witness rather than postponing playability until the end.
