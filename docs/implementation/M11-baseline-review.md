# M11 — initial baseline review

Reviewed source: M10 closure head 9605e94e016a14c8bcb2ee9499c6c947c157ac11 (both previous revised gameplay workflows green; closure-head workflows queued at review). This is source inspection, not a runtime or device measurement. Planning-only branch from reviewed M10 head while merge gate is blocked; synchronize with merged main before implementation.

| Observation | Source | Design response |
|---|---|---|
| Aspect-fit hardcoded 400x600 field; center movement x48...320/y48...552, speed260 | ArcadeLayout, GameConfig, applyMovement | SPEC-0048 camera/flight space; measure actual coverage and keep one inverse input mapping |
| Enemy and gate spawn positions x376/378 and screen-space movement/culling; route progress separate | M9Routes, spawnContent, advanceWorldContent | SPEC-0048–0050 shared coordinate contract and real terrain |
| Core already has bounded 60 Hz frame driver and relative swept projectile/body hit helpers | M9Combat, update/resolveCollisions | Reuse fixed tick and extend collision ordering to authoritative solid geometry; do not duplicate physics in SpriteKit |
| Collision order player fire → hostile projectile/body → gifts → obstacles; terminal guards and shield-first damage | resolveCollisions, applyDamage | SPEC-0049 define wall contact and occlusion without duplicate damage/awards |
| Title render uses routeProgress (zero before run); current scene update continues rendering but core returns no events in title | FlybyNighterScene.update/render, FixedStepDriver | SPEC-0051 independent controlled title clock, no core advancement |
| PlaceholderAudioPlayer creates PCM each event and schedules serially on one player node, no priority/ambience | PlaceholderAudioPlayer, GameEventFeedbackMapper | SPEC-0052 cached cues and bounded mixer/voices with explicit lifecycle |
| Generic pickup cue; expiry has no audio; scene processes events after fixed-step batch | GameEventFeedbackMapper, handleGameEvents | SPEC-0053 typed ordered cue projection and persistent authoritative active-state view |
| Mobile lifecycle only calls scene pause; scene clears inputs, no explicit audio lifecycle in baseline | FlybyNighterMobileApp, setLifecyclePaused | SPEC-0051/0052 explicit pause/resume and teardown without stale audio |
| M9 high-score namespace used by M10; geometry changes affect difficulty | M10 accepted scope; inspect persistence before implementing | SPEC-0050 preserve historical records and new compatible ruleset |

## Open product decisions (batch)

Recommend auto-scroll with real caves and optional fork/rejoin rather than free-roaming maze; wall damage/recovery rather than instant death; no mandatory cutscenes; original low-key audio with distinct power state feedback; keep existing ability durations and scoring except versioned records for changed geometry. Content amount and boss details to be reviewed after the foundation is demonstrably playable. Technical decisions delegated within accepted scope. No production change before detailed scope acceptance and M10 merge.

## Verification plan

Read existing tests and score store before modifying. Capture actual equivalent device M10 baseline if available; no numerical baseline invented. Keep deterministic legacy route fixtures. Review actual M10 closure CI and main before opening M11 PR; initial planning branch does not authorize bypassing the merge gate. See SPEC-0048–0055 and milestone plan.

## M10 closure and M11 approval

M10 merged at `1817cb4efc214bc92412436b346ee2f325fdb5a0` after closure head `9605e94e016a14c8bcb2ee9499c6c947c157ac11` passed CI and Mobile CI on rerun. Owner approved the proposed M11 navigation and audiovisual scope on 2026-11-30. Boss attack semantics remain a later product decision.
