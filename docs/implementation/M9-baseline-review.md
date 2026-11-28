# M9 baseline and player experience review

Baseline: main 14d65fd1d90878b7a5ac05cef8d78be4853a1734 (M8 game code unchanged by PR #8).
Status: historical pre-implementation source inspection completed; runtime and device baseline pending. No balance claims from source inspection. Owner subsequently accepted this proposal; see M9-validation.md for implementation progress.

## Existing behavior

- Neon Rift: 54 seconds nominal, five authored enemies, three gifts and four obstacles. Glass Tide: approximately 57.1 seconds, six enemies, three gifts and seven obstacles, including Glass Shear. Both scroll horizontally with fixed authored spawn progress.
- Input: keyboard movement via WASD/arrows, Space fires; touch computes movement relative to ship position when touch events arrive and fires while held. Both use forward fire, except spread gift.
- Rapid reduces cooldown; spread adds angled projectiles; offensive gifts replace/refresh the current offensive power. Shield absorbs one damaging contact independently. Three HP, temporary invulnerability, immediate retry.
- Drifter aims at current ship position, Needler crosses rapidly, Sentry fires leftward. Existing audio/visual feedback mapper has no pre-attack cue. Pulse gate has time-based safe/danger phases.
- Linear points and completion/HP bonuses; core increments score while SpriteKit ScoreLedger separately reconstructs it; UserDefaults keys partition by route only. SPEC-0023 intentionally excludes timing combos because current density rewards spawn timing more than skill.

## Risks and proposed mitigation

| Finding | Evidence / action |
|---|---|
| Variable delta simulation can change collision, spawn and fire behavior; point samples can miss fast projectiles | FlybyNighterGame.update and scene update; define bounded fixed tick driver, test schedule equivalence and crossing collisions |
| Touch target sampled only on events; arbitrary touch endings clear movement and fire | Scene touches callbacks; track primary touch identity and target, sample each frame, clear on lifecycle; test adapter input state |
| No advance enemy-fire feedback event | fireEnemies and GameEventFeedback; add phase cue using core state, no rendering-owned timing |
| Score knowledge duplicated | core score, ScoreLedger and result HUD; core-owned award ledger, presentation read-only; isolate old scores when policy changes |
| Offscreen enemies/gifts marked removed/collected without points; obstacles remain active | advanceWorldContent; explicit despawn semantics and bounded entities; no new points from escape |
| Existing route completion test removes authored content | M4RoutesTests; baseline replay smoke with authored routes; later provide witnessed completion input fixtures and failing scenarios |

Baseline test added in this PR uses the actual authored routes, identical 60 Hz inputs, repeated runs, terminal transition, score reconciliation, ID uniqueness and restart. It is characterization, not a claim that all routes can be completed or that every encounter is fun. Runtime verification pending CI.

## Proposed player journey for M9

I enter Neon Rift with my familiar controls. The first attack teaches a recognizable cue. I can keep firing forward while flying, then deliberately redirect fire at an off-axis threat using an optional second control. I do not have to aim manually to enjoy the opening. I take a rapid or spread gift and immediately understand its advantage and remaining duration. A pulse gate warns me and offers a readable escape. Later, a compact group of enemies lets me earn a visible streak bonus by destroying multiple targets without taking damage; escaping a dangerous encounter is still a valid choice. Shield absorbs a mistake; a hit gives me a brief opportunity to recover. The final result explains base points and bonus, keeps my old record separately, and invites a quick retry. Glass Tide stresses navigation and timing rather than duplicating Neon Rift.

## Recommended product choices (one batch)

1. Keep forward hold-to-fire as default. Optional second touch direction (relative drag, four cardinal directions, dead zone falls back to forward) and optional keyboard I/J/K/L aim; WASD/arrows + Space remain valid. Avoid mandatory twin-stick controls.
2. Evolve the existing three enemy types with recognizable cues and short combinations; retain the existing gift taxonomy. One offensive power at a time plus independent one-hit shield. No inventory, complex stacking or new boss.
3. Retain three HP and recoverability. Hazards never silently change damage rules; introduce safe gaps and warning phases, not surprise difficulty.
4. Reward short authored encounter streaks, not long timers across empty route sections. Start with a capped bonus for successive kills within an encounter without HP loss; no penalty to base score. A shield save is not HP loss. Old route records preserved in separate legacy namespace, never silently compared.
5. Densify the two routes through teach/repeat/combine/climax rather than padding. Target about a minute to two minutes only where pacing supports it; preserve fast retries. Exact values are initial tuning proposals, adjustable using evidence within accepted bounds.

These recommendations were accepted together by the owner before implementation. Technical mechanisms, refactoring and tests do not require separate approval. See M9-validation.md for current progress.
