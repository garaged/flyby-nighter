# M9 — Advanced gameplay and combat

Status: Completed — owner accepted alpha and authorized merge; closure CI gate applies
Baseline: M8 game / main 14d65fd1d90878b7a5ac05cef8d78be4853a1734 (roadmap merged).
Target: 0.9.0 gameplay alpha.

## Intent

Make every short run reward positioning, timing, navigation and deliberate combat choices. Preserve immediate controls, fast restart and readable danger. Improve existing routes before multiplying content.

## Accepted detailed specifications

| ID | Contract | Acceptance direction |
|---|---|---|
| SPEC-0037 | Weapon and directional fire | Explicit input semantics, cooldowns, projectile rules, usable touch control, no stale input |
| SPEC-0038 | Enemy patterns and hazard interactions | Telegraphs, deterministic spawn/attack rules, collision fairness, bounded entity counts |
| SPEC-0039 | Power interactions and damage | Explicit stacking/replacement/expiry, damage and invulnerability ordering, no duplicate effects |
| SPEC-0040 | Scoring and difficulty | Explicit combo/multiplier rules, bounded scoring, authored difficulty curve, legacy score compatibility policy |
| SPEC-0041 | Gameplay integration and acceptance | Existing routes remain playable; deterministic scripted scenarios, platform input and manual fairness checks |

Detailed contracts SPEC-0037–0041 accepted by the owner as one batch. See [baseline and example player journey](../../implementation/M9-baseline-review.md). Numerical defaults may be tuned within accepted scope based on evidence.

## Design discovery before implementation

Inspect simulation state, timing, collision, route definitions, input adapters, scoring/persistence and tests. Characterize both existing routes and current firing/power behavior. Resolve in a single design review: directional input scheme on touch and keyboard; weapon/power taxonomy; stacking policy; invulnerability and collision precedence; combo reset/cap and score migration; difficulty and telegraph targets. Use measured baseline to propose balance parameters and mobile performance budgets.

## Implementation sequence after approval

1. Baseline characterization and deterministic fixtures.
2. Combat vertical slice: input → simulation → event → presentation, with existing route regression.
3. Enemy, hazard, power and damage interactions with scenario coverage.
4. Scoring/difficulty and compatibility with local high scores; version scoring rules or isolate incompatible records rather than silently comparing different rules.
5. Integrate both routes, mobile controls and feedback; run full CI and targeted simulations.
6. Reconcile stale README, M0/M1 evidence and design questions; consolidate manual acceptance and PR closure.

## Exit criteria

- Accepted specs trace each rule to deterministic tests and explicit acceptance evidence.
- Identical initial state, seed and tick input yield identical gameplay outcomes under the declared simulation contract.
- Both routes can complete and fail/restart; no regression in high-score persistence, reset, mute, selection or packaging.
- Player can deliberately use each accepted weapon/direction on macOS and physical iPhone/iPad; no stuck input after interruption.
- Damage, hazards and enemy attacks are readable and fair in documented playtests; combo/power edge cases and score overflow/duplicate awards are covered.
- CI and Mobile CI pass exact final head; physical-device acceptance records device/OS/commit and actual observations.
- No final art, extra routes, campaign, accounts, online leaderboard, telemetry, monetization or distribution in M9. No gameplay implementation in the roadmap PR.

## Risks

Input complexity may hurt touch usability; prototype only within approved scope and choose the simplest workable mapping. Increased entities may harm frame pacing; measure before/after. New scoring may invalidate historic high scores; decide compatibility before coding. More mechanics can reduce readability; prioritize telegraphs and remove unnecessary complexity.

## Product review format

Use [the player experience narrative](../player-experience.md), especially EXP-01 through EXP-04. Present a concrete start-to-retry example run with player-facing alternatives and recommended choices. Translate accepted experience into detailed specifications; handle architecture and implementation without requiring routine technical approval.

## Baseline progress

Gameplay implementation and alpha packaging passed both workflows at d22e2ea2329f773b876cda1429b6b9e532d267bc. Owner reported 25/25 manual checks passed on November 28, 2026. All five specs are Implemented with owner acceptance. Exact tested checkout SHA confirmed. Qualitative feedback: performance/memory fine, fun enough, simple but good playability. Quantitative profiling and named device metadata deferred to M15 as documented in [M9 validation record](../../implementation/M9-validation.md). Owner authorized merge; fresh closure-head CI required.
