# SPEC-0055 — Integrated immersive arcade acceptance

Status: Accepted — owner approved 2026-11-30
Milestone: M11
Intent: EXP-01–05, EXP-07 and supporting engineering.

- R1: Keep core deterministic and engine independent. Characterize M10 exact merged SHA and retain old configs/fixtures; new gameplay changes tested first. Camera/terrain share authoritative geometry; audio/title/feedback are presentation-owned. Verify core tick equivalence and event order.
- R2: Trace 0048–0054 requirements to unit/invariant, simulation, integration and device/manual evidence. Include invalid geometry, corner collision, branch and actual authored route witnesses, versioned persistence, audio failure/mute/interrupt/restart, retained nodes and effects/voice caps, input mapping and all existing regression gates. Never weaken tests to pass.
- R3: Both exact-head workflows green, make validate/mobile-build/package-first-tester and asset validation. Verify icon/launch unchanged unless approved; version/manifest aligned only for validated candidate. No public distribution or signing changes.
- R4: Consolidated physical review: opening/route select/launch, wide/portrait maneuvering and ship readability, slopes/narrowings/branch choices, wall recovery and shots, capability acquisition/use/expiry, ambient continuity with rapid fire, mute/reduced motion, results/retry and actual route/boss completions. Record SHA, device/OS, screenshots, listening observations and performance/memory regressions; no CI claim of human fun.
- R5: Compare with M10 baseline, document actual delivered content, unresolved limitations and human enjoyment. Numerical profiling remains M15 where not available, but address noticeable regressions now. No merge before manual acceptance and explicit authorization.

Trace: 0048 camera/input and visibility; 0049 geometry/sweep/occlusion; 0050 reachability/persistence; 0051 presentation lifecycle; 0052 audio policy and listening; 0053 event-state consistency; 0054 authored boss/route tests; 0055 exact-head integration and owner acceptance. Record every evidence result and exception honestly.

### Refinement acceptance (2026-12-04)
Retest only affected presentation plus regression: title music melody and musical appeal, route music distinctness and lack of fatigue, Music/SFX balance, silent mode/mute/interrupt/retry and Xcode runtime warnings; texture distinction on both routes, alignment during scrolling/rotation, safe vs solid vs pulse gate readability, and responsiveness. Confirm exact SHA, device/OS and owner observations. Previous acceptance is preserved against its historical SHA; no new gameplay or score rules.
