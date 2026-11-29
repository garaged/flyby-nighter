# SPEC-0039 — Power interactions and damage

Status: Implemented — automated and owner-reported functional acceptance passed
Milestone: M9
Intent: EXP-02, EXP-03. Power gifts create clear tactical choices, damage is fair and recoverable.

- R1: One offensive power at a time. Rapid/spread re-collection refreshes timer; collecting the other replaces it immediately. Shield is independent, capped at one charge; collecting shield again does not stack charges. Every actual authored gift may award its points once, even when refreshing a power; offscreen escape awards none.
- R2: Standard ship starts at three HP. Each accepted hit consumes shield before HP; shield or HP loss begins a short invulnerability period (retain approximately 1.15s initially). Ignored hits neither consume shield nor reduce HP. No health pickup or permanent upgrades.
- R3: Declare deterministic order: update timers, apply input and spawn/move, player projectile defeats, hostile projectile/body damage, gift pickup, hazard damage, then completion if still alive. Once terminal, no further awards or damage. Same-tick shield pickup does not retroactively prevent earlier projectile/body damage; can absorb subsequent hazard if not already invulnerable. Make outcome readable.
- R4: Core owns power/damage state and event emission; presentation shows shield, power type/remaining time, accepted damage, recovery and expiry with bounded cues. No misleading damage feedback on ignored hits. Restart clears every transient state.

## Acceptance and tests

R1: overlap/refresh/replace/expiry/shield cap and duplicate pickup tests. R2–R3: simultaneous hits, shield absorption, expiry boundary, fatal hit versus completion, terminal freeze and collision ordering scenarios. R4: adapter event mapping and device playtest; player can tell which gift is active and why damage was absorbed or applied. Retain current three-hit learning philosophy.

## Validation evidence

Candidate d22e2ea2329f773b876cda1429b6b9e532d267bc: CI 46209650210 and Mobile CI 46209650217 passed. Owner reported all manual checks passed on November 28, 2026, including groups B. See [M9 validation record](../../implementation/M9-validation.md) for exact results and limitations. Functional acceptance recorded as reported; integration evidence metadata is tracked under SPEC-0041.
