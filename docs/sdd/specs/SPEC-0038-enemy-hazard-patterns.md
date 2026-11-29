# SPEC-0038 — Enemy patterns and environmental interactions

Status: Implemented — automated and owner-reported functional acceptance passed
Milestone: M9
Intent: EXP-02, EXP-03. Recognize danger, choose a response and learn from mistakes.

- R1: Retain Drifter aimed attack, Needler rush and Sentry lane attack; add readable pre-attack cues and distinguish their timing. Drifter locks aim at cue end/shot boundary according to one documented rule; no homing after firing. Needler telegraphs its approach before contact. Sentry warns before lane shots. Exact initial warning duration proposed 0.4–0.8 seconds, tune by device playtest. No boss/new enemy taxonomy.
- R2: Hazard safe/danger phase and warning must correspond to core collision state. Maintain clearly reachable gaps; no damaging invisible geometry. Preserve Glass Shear identity and teach before combining.
- R3: Deterministic authored encounter sequences have stable IDs, explicit spawn order and bounded lifetime. Offscreen entities cannot fire or award removal points; escape/despawn is distinct from defeat. No random unavoidable combinations.
- R4: Both routes use introduction, repetition, combination and climax. Increase meaningful encounter density rather than empty duration. Target 60–120 seconds where justified by pacing; preserve legacy route identities. Author completion and recovery fixtures before accepting new configurations.

## Acceptance and tests

R1–R3: simulation verifies phase/event order, collision timing, spawn and despawn, distinct movement patterns, no invisible hits and bounded entities; verify high-speed crossing collisions with swept tests or a documented equivalent. R4: full authored route runs with fixed input fixtures, including success, loss, gift opportunities and timing variation at adapter boundary. Manual: player identifies cues, can describe a counter, and distinguishes both routes. Visual warnings must not rely exclusively on color.

## Validation evidence

Candidate d22e2ea2329f773b876cda1429b6b9e532d267bc: CI 46209650210 and Mobile CI 46209650217 passed. Owner reported all manual checks passed on November 28, 2026, including groups B and C. See [M9 validation record](../../implementation/M9-validation.md) for exact results and limitations. Functional acceptance recorded as reported; integration evidence metadata is tracked under SPEC-0041.
