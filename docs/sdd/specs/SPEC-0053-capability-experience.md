# SPEC-0053 — Capability activation, active feedback and expiry

Status: Accepted — owner approved 2026-11-30
Milestone: M11-B
Intent: EXP-02, EXP-03, EXP-04, EXP-07.

- R1: Each collected gift emits distinct original visual and audible activation: Rapid accelerating pulse, Spread expanding pulse, Shield enclosing field. Exact creative treatments tunable; never rely on hue alone. Differentiate refresh/replacement from shield recharge using authoritative transitions.
- R2: Persistent ship/weapon visual configuration, recognizable symbol and duration/charge reflect current core activePower/shield. Rapid changes shot character; Spread visually communicates multi-shot firing; Shield field remains while charged. Power state must remain perceptible without reading HUD or hearing sound. Effects never imply increased hitbox.
- R3: Expiry/depletion/replace cues visibly and audibly communicate return to normal. No false expiry on refresh, stale glow after terminal/restart, or sound for ignored damage. Same-tick expiry/collection and shield+offensive power coexistence deterministic; use ordered core events plus relevant state snapshot, not final frame guesswork.
- R4: No new powers, inventory, altered durations, stacking or score changes. Keep existing three-HP, one offensive power and independent shield rules. Bounded transient effects, reduced motion, mute and lifecycle cleanup.
- R5: Prefer concise acquisition animation plus persistent signature over screen-filling celebration. Cue priority above rapid repeated shots; essential state visible muted, no animation delays input.

Evidence: exhaustive mappings for Rapid/Spread/Shield, refresh/replace/expiry and shield absorption, simultaneous event sequence, active weapon firing, restart/route selection, voice/effect limits and HUD consistency; playtest recognize acquired ability, ongoing state and end without reading HUD, then repeat with audio enabled.
