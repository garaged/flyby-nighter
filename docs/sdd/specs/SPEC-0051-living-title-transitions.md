# SPEC-0051 — Living title and continuous presentation

Status: Accepted — owner approved 2026-11-30
Milestone: M11-B
Intent: EXP-01, EXP-03, EXP-05, EXP-07.

- R1: Title animates retained background architecture, ship/engine accents and subtle route-specific preview; title presentation clock advances independently while core remains in title. Avoid expensive rebuilding, distracting motion or oscillating layout.
- R2: Route selection provides immediate visual/audio confirmation; prominent Play/Retry remains actionable without waiting. Launch and result transitions are brief, interruptible and coexist with immediate controls. No mandatory intro or fake loading. No simulation ticks until Play.
- R3: Reduced motion produces an attractive static composition with essential feedback. Backgrounding, focus loss and interruption pause/clear presentation time and effects; no time jumps or stacked transitions.
- R4: Title → playing → outcome → replay/route choice transitions drive a common presentation/audio mode. No unrelated silent cut caused by lifecycle bugs. Preserve score, mute/reset/help discoverability and M10 readable panels.
- R5: Use existing original vector language and retained resources; no new unreviewed assets or network dependencies.

Evidence: controlled-clock presentation tests, mode transition/restart/lifecycle and input tests, retained-node bounds, actual-device title/game/result screenshots and playtest. Perceived continuity is a human acceptance gate, not guaranteed by animation count.

### Owner acceptance correction (2026-12-04)
R6: Increase title hierarchy and hero prominence with original retained vector art, route-accent composition, improved wordmark and contrast. Preserve immediate Play, controls, reduced motion and readable compact layouts. Evaluate title aesthetics on actual devices rather than treating a render test as subjective approval.
