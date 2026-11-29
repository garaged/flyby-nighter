# SPEC-0042 — Visual language and semantic palette

Status: Accepted — owner approved M10 as one batch on 2026-11-28
Milestone: M10
Intent: EXP-01, EXP-02, EXP-07.

- R1: One presentation-owned style definition for semantic roles (background, player, friendly fire, hostile fire, warning, danger, reward, text, secondary text, shield, route accents). Preserve or document evolution of M7 tokens; no gameplay dependencies.
- R2: Apply hierarchy consistently: interactive foreground and imminent threats dominate background detail; danger/reward/aim/state remain distinguishable by silhouette, icon or pattern as well as color. No decoration that can be mistaken for an active object.
- R3: Use measured sRGB relative-luminance contrast for HUD text on its actual background: target at least 4.5:1 for normal text and 3:1 for large text and meaningful indicators. Treat these as design targets, not a claim of formal accessibility compliance. Use opaque backplates where changing scenery defeats contrast.
- R4: Original industrial illustrated 2.5D direction, readable at phone scale. Use native typography; avoid protected asset/name/layout imitation.

Acceptance: tests for token uniqueness, role completeness, valid colors and defined contrast pairs; grayscale and actual-device screenshots of combat/HUD; visual approval of coherent direction and non-color cues. No changes to core.
