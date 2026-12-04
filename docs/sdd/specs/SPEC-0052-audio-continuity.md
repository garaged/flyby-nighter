# SPEC-0052 — Original layered audio and lifecycle

Status: Accepted — owner approved 2026-11-30
Milestone: M11-B
Intent: EXP-01, EXP-02, EXP-03, EXP-07.

- R1: Original restrained title/route ambient beds and distinct launch, selection, shot, enemy, warning, damage, pickup, expiry, shield-use and outcome cues. Route atmosphere distinct; ambience remains subordinate to important cues. No copied music, final composed soundtrack deferred M14.
- R2: Replace serial per-event synthesis with precomputed cached buffers and bounded concurrent SFX voices, separate ambience and SFX mixer paths, explicit priority and eviction/drop policy (pickup/damage/warnings ahead of repetitive shot cues). Keep at most one active ambience mode with bounded crossfade; no unbounded scheduled queue. No synthesis or blocking work in simulation/render tick.
- R3: Safe gain staging, click-free envelopes and loop boundaries, explicit mute plus discoverable sound toggle, independent ambience/SFX settings with bounded local values. Respect existing --mute-audio, ambient/silent-mode policy on iOS, interruption, route change and application lifecycle. Stop stale voices and loops on reset; do not auto-unmute or resume inappropriate audio.
- R4: Use adapter-owned event/state projection; core contains no AVFoundation or playback clock. Audio unavailable/engine start failure is recoverable without preventing play. No microphone, network, account or permission requirement.
- R5: Record original synthesis source/asset provenance. Provide deterministic tests for cue routing, cache/voice policy, priority under rapid fire, loop/transition idempotence, volume/mute, interruption and lifecycle; physical listening tests for audible continuity, fatigue, clipping/clicks and responsiveness. Report actual device and evidence, no invented latency metric.

Acceptance: title → launch → sustained flight → capability pickup amid firing → expiry → outcome → retry; no stale/stacked sounds, clear priority and continuity. Silent and reduced-motion modes retain full playability.

### Owner-directed musical refinement (2026-12-04)
R6: Replace temporary drone loops with original structured music: a memorable title motif, restrained route-specific rhythmic/melodic loops and a calmer outcome variation. Keep independent Music/SFX gain and the accepted audio session/lifecycle policy. Cache bounded, gap-free loops, generate off the UI/render thread, and never block Play for music. No external music service or third-party samples. M14 retains final soundtrack production and optional richer arrangements; this is a playable original composition candidate subject to listening acceptance.
