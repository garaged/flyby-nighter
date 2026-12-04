# SPEC-0050 — Route navigation, pacing and compatibility

Status: Accepted — owner approved 2026-11-30
Milestone: M11-A
Intent: EXP-02, EXP-04, EXP-05.

- R1: Retrofit Neon Rift as industrial ducts with staggered ramps, machine chambers and a meaningful split/rejoin; Glass Tide as crystalline caverns with different slopes, narrowing and openings. Original route identity retained. No cosmetic-only caves. Teach, repeat, combine, climax; begin in generous safe airspace. Target 60–120 seconds if pacing supports it.
- R2: Authored encounter locations, gifts and gates align with validated topology. Telegraphs and safe gaps visible before required movement; combine obstacles/enemies only after teaching. Avoid unavoidable combinations. No mandatory backtracking or route map in this milestone.
- R3: Preserve base weapon/power/damage/score contracts unless explicitly amended by terrain rules. Changed route geometry warrants a new scoring ruleset namespace per route; preserve older M9/M10 and legacy records separately, label incompatible bests, debug reset clears only game namespaces. No migration rewriting earned records.
- R4: Full authored routes must have reproducible legal-input completion witnesses, including intended fork alternatives and a wall-contact recovery case. Automated pilots may use real core, not disabled hazards or extra HP. Include loss, retry, score consistency, deterministic replay and bounded resources; preserve previous route witnesses.
- R5: Tune spacing and speed within approved intent using actual playtest; report why any pacing/encounter change improves the experience.

Evidence: geometry/encounter validation, route fixtures with recorded seeds/tick inputs, branch traversal and recovery, persistence tests across score versions, device navigation fairness and route distinctiveness.

### Owner acceptance correction (2026-12-04)
R6: Existing horizontal routes should feel like travel through changing vertical terrain layers, rather than alternately protruding walls in a flat corridor. Use coupled upper/lower ramps, altitude changes, narrower connecting passages and larger relief chambers. Preserve safe entry, split/rejoin navigation, existing enemy/power contracts and full combat completion witnesses at every width; no new directional route mechanics or boss scope. Reassess qualitative difficulty and sense of travel on device.
