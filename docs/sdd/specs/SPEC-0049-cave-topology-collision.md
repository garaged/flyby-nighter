# SPEC-0049 — Authored cave topology and terrain collision

Status: Accepted — owner approved 2026-11-30
Milestone: M11-A
Intent: EXP-02, EXP-03, EXP-05.

- R1: Route definition contains ordered finite world-X cross sections for floor and ceiling; piecewise-linear interpolation forms sloping passages, narrowings and chambers. Optional authored solid islands offer upper/lower passages that rejoin. Stable IDs and deterministic iteration; no procedural randomness required. Render solid boundaries from these same values.
- R2: Validate sorted unique section coordinates, positive finite width, minimum ship-radius clearance, bounded slopes/segments, valid island extents and reachable route endpoints. Distinguish local geometric clearance from actual kinematic reachability under route speed and movement. Check connected paths and sufficient preview/reaction distance; no mandatory dead-end or impossible branch.
- R3: Swept circular player contact tests against segment/solid geometry at production tick, including simultaneous wall/obstacle/projectile contacts and corner crossings. Recommend terrain contact uses existing shield-first damage and invulnerability; constrain/project out along a safe boundary, permit recovery/slide, no repeated HP loss during immunity. No teleport through solid islands, trapped player or wall-only instant death. Document ordering with existing collision events; fatal damage takes precedence over route completion.
- R4: Projectiles intersect solid terrain at their earliest hit; a wall blocks shots toward targets behind it. Stable tie order, no tunneling or double score. Enemy paths and pickup positions must be inside navigable airspace; no firing from solid geometry or unreachable gift.
- R5: Visible solids use distinct boundary/texture treatment. Decoration remains behind terrain and cannot resemble a collidable wall. No render-owned collision or timers.

Evidence: analytic boundary/corner/sweep/tie tests; property checks on valid and malformed geometry, deterministic full route and recovery witnesses, branch reachability, enemy/gift placement and projectile occlusion; mobile/desktop playtest of visible openings and fair recovery. Retain M9 flat configurations as legacy regression fixtures.

### Owner-directed material refinement (2026-12-04)
R6: Distinct original solid-material textures per existing route: armored industrial/storage depot plating for Neon Rift and fractured crystalline rock for Glass Tide. Apply to cave floor, ceiling, islands and ordinary solid obstacle bodies; retain their exact collision outlines and gate warning/danger semantics. Cache a bounded atlas and world-locked repeated tiles clipped to the same terrain paths; no art-owned collision, texture stretching across changing cave shapes or per-frame texture generation. Future routes can select a material independently of geometry. Retest hazard readability, texture motion and device performance.
