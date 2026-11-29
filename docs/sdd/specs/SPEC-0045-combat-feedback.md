# SPEC-0045 — Combat animation and feedback

Status: Accepted — owner approved M10 as one batch on 2026-11-28
Milestone: M10
Intent: EXP-02, EXP-03, EXP-04, EXP-07.

- R1: Directional muzzle/engine effects, projectile trails, defeat impact, gift pickup, shield absorption and damage recovery visually communicate existing events/states; player HP and power duration remain authoritative.
- R2: Localized short effects, bounded particle/node count and lifetime, predictable restart/route-change cleanup, no effect on input, collision, score or simulation clock. Do not show damage on ignored hits. Score/streak feedback reflects actual award/count rather than a fictitious multiplier.
- R3: No persistent shaking, strobing or flashes that obscure threats. Provide a reduced-motion path for decorative motion and camera effects; respect platform reduced-motion preference when available or explicit adapter setting. Critical cues remain visible in all modes.
- R4: Completion/failure feedback is distinct and immediately interruptible by existing retry/route selection. Existing placeholder audio/mute contract preserved; final audio deferred M14.

Acceptance: event-to-visual mapping tests, bounded lifecycle/cleanup and reduced-motion behavior; playtest dense combat and rapid fire for readability and responsive retry, no misleading effects.
