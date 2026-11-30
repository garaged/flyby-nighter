# SPEC-0042 — Visual language and semantic palette

Status: Implemented — general owner acceptance; documented evidence limits
Milestone: M10
Intent: EXP-01, EXP-02, EXP-07.

- R1: One presentation-owned style definition for semantic roles (background, player, friendly fire, hostile fire, warning, danger, reward, text, secondary text, shield, route accents). Preserve or document evolution of M7 tokens; no gameplay dependencies.
- R2: Apply hierarchy consistently: interactive foreground and imminent threats dominate background detail; danger/reward/aim/state remain distinguishable by silhouette, icon or pattern as well as color. No decoration that can be mistaken for an active object.
- R3: Use measured sRGB relative-luminance contrast for HUD text on its actual background: target at least 4.5:1 for normal text and 3:1 for large text and meaningful indicators. Treat these as design targets, not a claim of formal accessibility compliance. Use opaque backplates where changing scenery defeats contrast.
- R4: Original industrial illustrated 2.5D direction, readable at phone scale. Use native typography; avoid protected asset/name/layout imitation.

Acceptance: tests for token uniqueness, role completeness, valid colors and defined contrast pairs; grayscale and actual-device screenshots of combat/HUD; visual approval of coherent direction and non-color cues. No changes to core.

## Closure evidence

Owner accepted general M10 testing on 2026-11-30. Revised candidate `10516c90c1450f16af5a559d1823965378c97b1a` passed both workflows. See [M10 validation](../../implementation/M10-validation.md) for exact historical checklist, general closure decision, screenshot/device evidence limits and explicitly transferred M11 experience work. No individual retest or quantitative performance claim inferred. Final documentation-head CI and merge authorization pending.
