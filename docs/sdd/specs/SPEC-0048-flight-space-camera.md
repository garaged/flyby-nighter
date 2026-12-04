# SPEC-0048 — Flight space, world coordinates and camera

Status: Accepted — owner approved 2026-11-30
Milestone: M11-A
Intent: EXP-01, EXP-02, EXP-07. The visible flight space should actually be usable.

- R1: Core owns canonical route/world coordinates and deterministic movement. Presentation projects through a single invertible uniform-scale camera transform. No independently simulated screen geometry, nonuniform stretching or viewport-dependent damage rules.
- R2: Use aspect-aware visible flight space; camera may vary framing, not authoritative route progress. Establish a common simulation envelope and authored reaction-distance contract so narrow portrait view cannot silently introduce unfair attacks. Recommend landscape-first full-width lookahead with portrait adapted framing; never force orientation without owner decision. Preserve same legal control semantics across supported viewports.
- R3: Player can move substantially farther horizontally than M10 while retaining forward visibility and a readable ship. Initial design target: usable horizontal center travel at least 60% of visible gameplay width in wide layouts, and no invisible decorative playable-looking area. Verify actual geometry and screenshots; tune targets from physical evidence, not an arbitrary stretch. Camera and HUD must not clip active threats or pickups before their reaction window.
- R4: Input conversion maps through exactly the inverse presentation transform. Resize, focus loss, interruption and restart clear or remap transient touch targets without a jump or stuck fire; aim stays independent of camera and movement.
- R5: Spawns, projectile culling, enemy escape and safe bounds derive from shared world/camera contract, not hard-coded 400/600/376/378 values. Bound active content and reject invalid dimensions; no gameplay advance from presentation callbacks.

Evidence: characterize M10 actual bounds and render scale; pure round-trip and resize tests for representative compact/wide/iPad/mac sizes, deterministic fixed-tick replays, visibility/reaction-distance scenarios, touch and keyboard integration, device screenshots and measured usable travel. Same route scores must not be mixed if actual difficulty differs by ruleset. No simulation dependence on view rendering cadence.

### Owner acceptance correction (2026-12-04)
R6: During an active run, widening immediately expands real flight bounds; narrowing applies once the ship is within the narrower rectangle. Until then the existing complete field remains visible, avoiding teleportation or invisible threats. Preserve position, progress, health, power, score, live entities and projectiles; only future unspawned content is adjusted to the entry edge. Clear transient input on the transition. Adaptive runs have a separate score namespace; revised terrain uses v2 namespaces, retaining previous M11/M9 records unchanged. Test both orientation directions, deferred shrink, input, and active state continuity.
