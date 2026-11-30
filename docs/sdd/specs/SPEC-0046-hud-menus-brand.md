# SPEC-0046 — HUD, menus, icon and launch

Status: Implemented — general owner acceptance; documented evidence limits
Milestone: M10
Intent: EXP-01, EXP-03, EXP-04, EXP-07, EXP-08.

- R1: Attractive title and route selection with clear Play action, original ship/route preview and concise help. Preserve existing keyboard/pointer/touch selection, restart, mute/reset discoverability and local release identity. No new onboarding wall.
- R2: Responsive safe-area HUD: health, score, active power and timer, shield, streak count, progress/sector. Use readable typography, symbols with text where necessary, and contrast/backplates. Avoid overflow/clipping at representative compact and wide sizes; do not obscure gameplay.
- R3: Results emphasize outcome, total, compatible best, clear/streak/gift/HP breakdown and obvious Retry/route selection. Preserve legacy record separation and all scoring values. No blocking celebration.
- R4: Original icon with strong silhouette, text-free square master, safe margins, verified small-size readability; review master before commit. Integrate mobile app icon catalog and compatible launch background, no private API or signing changes. Launch screen minimal and consistent with first in-game surface. macOS local executable identity preserved; no distribution/signing/notarization.
- R5: Reuse layout calculation and style tokens; separate content from placement; support orientation/resize and avoid fixed-width assumptions.

Acceptance: pure layout bounds/non-overlap tests at representative phone/tablet/mac sizes, view snapshot evidence and actual-device screenshots; keyboard/touch selection/start/retry/score/reset/mute regression; verify icon catalog completeness and simulator build. Final marketing screenshots/store metadata deferred M16.

## Closure evidence

Owner accepted general M10 testing on 2026-11-30. Revised candidate `10516c90c1450f16af5a559d1823965378c97b1a` passed both workflows. See [M10 validation](../../implementation/M10-validation.md) for exact historical checklist, general closure decision, screenshot/device evidence limits and explicitly transferred M11 experience work. No individual retest or quantitative performance claim inferred. Final documentation-head CI and merge authorization pending.
