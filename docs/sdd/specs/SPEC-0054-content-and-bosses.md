# SPEC-0054 — Distinct content and boss encounters

Status: Accepted — owner approved M11-C detailed scope on 2026-12-08
Milestone: M11-C
Intent: EXP-02, EXP-05, EXP-06.

- R1: Begin only once navigation and audiovisual continuity have functioning verified vertical slices. Recommend one additional original route and one boss first; further content incrementally authored in the same milestone branch. Roadmap ranges 6–8 routes, 3–4 bosses, 8–12 enemy archetypes remain aspirational; discuss actual delivered scope rather than manufacture filler.
- R2: Each route has a distinct navigation challenge, atmosphere and encounter rhythm, authored from validated geometry. New enemy behavior adds a decision, not merely HP/color; no borrowed names/layouts/assets.
- R3: Boss in a navigable chamber, with readable phases and openings, deterministic telegraph and vulnerability rules, bounded projectiles, recoverable mistakes, fair completion. Propose a distinct first boss encounter narrative and detailed attack semantics before implementing it; no arbitrary one-hit attack. Do not invent boss state in rendering.
- R4: Add data-driven catalog/selection and compatible local bests; existing two routes remain accessible, no required unlock grind or account. Preserve old score namespaces.
- R5: Validate route and boss reachability, complete deterministic witnesses, phase/transition/terminal/retry/scoring invariants, all supported input modes and physical play. Content quantity subordinate to quality and time spent on A/B.

Acceptance: player can describe meaningful differences across routes and explain how to counter the boss. The first M11-C route and boss mechanics are accepted as described below; timing is subject to playtesting.


## M11-C detailed scope — accepted

Working treatment and timings: [M11-C proposal](../milestones/M11C-content-expansion.md). The owner approved this refinement on 2026-12-08.

- R6: Deliver one connected original geothermal relay route with rightward entry, ascending shaft and diagonal junction, culminating in a chamber and short escape. Teach, repeat and combine mechanics with visible route direction, generous entry, a split shaft lane and recovery space. Preserve original material provenance, readable hazard silhouettes and subordinate route music.
- R7: Introduce mechanically distinct wall sentry, lane ambusher and directional defensive carrier with visible cues, cooldowns and meaningful safe responses. Terrain blocks their projectiles as it does the player's. Do not require optional powerups.
- R8: Relay Warden uses telegraphed lane pulses followed by open-core vulnerability. The later phase adds sequential, individually warned pulses; an attainable safe region and recurring firing opportunity remain. Proposed initial minimum warning 1.2 s, maximum pulse 0.5 s, minimum opening 2.5 s, sequential-warning separation at least 0.8 s; verify against real movement and geometry and tune if necessary. No unavoidable or one-hit damage, excessive endurance health or unbounded projectile generation. Its state and awards are authoritative in the core.
- R9: For the new route and boss, provide full legal-input deterministic completion, terminal-state and retry witnesses, phase/telegraph/occlusion tests, score isolation, mobile orientation/resize regressions, visual/audio resource bounds and recorded device playtest. Preserve previously accepted route evidence and rules.
