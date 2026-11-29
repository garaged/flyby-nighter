# M10 — art direction and player experience proposal

Status: Proposed for one product review. No final artwork or production change yet.

## Experience walkthrough

The app opens on a quiet night-flight hangar/corridor composition, an original ship silhouette and a clean title. The primary action is unmistakable: Play the selected route. The two existing routes have distinct preview treatments. Help and reset/mute guidance stay available without becoming the dominant screen. A player can begin as quickly as in M9.

Neon Rift feels like flying through dark machinery: cool cyan circuitry, deep navy structure, distant machinery and moving ribs. The player ship has a luminous cockpit, directional nose and engine exhaust; enemies have different silhouettes and attack cues. Friendly shots read as compact bright streaks, hostile shots as warmer, distinct projectiles. A gift carries an icon and clear outline, making it a deliberate opportunity. When an attack is imminent, a warning mark and shape motion communicate it before impact. Pulse gates look safe, charging or dangerous exactly when the existing simulation says so.

Glass Tide feels like crossing fractured translucent industrial structures: slate-indigo recesses, amber edges and pale glass facets. Its signature crossing gates retain their recognizable Glass Shear markings and collision timing. Distinct visual rhythm and structure, not a recolored identical backdrop. The scene may suggest depth but remains a readable 2D playfield.

On damage, a short, localized impact and shield/HP state make the consequence clear. On a successful defeat, a small bounded burst and visible score/streak feedback provide satisfaction. Completion or failure brings a clear result hierarchy: score, compatible best, breakdown, Retry and route choice. No unskippable celebration, added menu friction, or change to the M9 scoring rule. Streak UI labels count, not a score multiplier.

## Visual language

- Dark navy/graphite, high-value cool player/neutral accents, restrained warm hostile accents, amber warnings, distinct reward markers. M7 palette tokens remain a reference, expanded deliberately rather than scattered magic colors.
- Foreground silhouettes and symbols must remain legible at physical phone sizes and without hue. Avoid neon on neon. Ambient decoration has lower luminance/detail than interactive objects. Text and important status indicators use measured contrast on their actual opaque/backplate backgrounds.
- Original layered vector silhouettes with metallic shading, trim and engine glow. Player: compact swept form with clear aim direction. Drifter: articulated rounded/diamond silhouette. Needler: narrow thrust-oriented form. Sentry: broad armored form with obvious lane weapon. These are proposed shapes, not final asset approval.
- Rapid: repeated bolt/chevron mark; Spread: branching mark; Shield: enclosing ring/hex mark. Static obstacles read as physical structure. Pulse gates use a boundary, warning symbol/pattern and danger fill, never color alone.
- Favor small localized effects, depth from parallax and deliberate movement over full-screen flashes. No excessive bloom, persistent shake or animation that masks danger. Maintain clear presentation when motion is reduced.
- Use native typography and readable hierarchy. Prefer score/health/power/progress elements over dense sentences. Keep version, legacy score and debug/help accessible but secondary.

## Baseline findings from merged M9

The current scene uses primitive SKShapeNode silhouettes, unfilled/filled rectangles and small colored projectile circles; renderEnemies/renderGifts/renderObstacles/renderProjectiles rebuild children each render. RouteBackdropNode rebuilds sector wash, rails, stars and flow lines each render and does not take route identity. HUD uses fixed offsets and a 220pt progress track. The logical 400x600 corridor is uniformly fitted into available space; on landscape, the gameplay area may be narrow. Keep collision geometry and coordinate mapping intact; fill unused space with clearly noninteractive atmosphere/HUD rather than stretching geometry. Layout improvements must be verified on both orientations. M7 defined palette and placeholder icon guidance; mobile project currently generates launch screen and has no final icon assets. Use approved original icon source and reproducible catalog integration.

## Decisions for owner

Recommend this single cohesive industrial illustrated/vector direction, not nostalgic pixel art or photorealism. Recommend keeping M9 gameplay unchanged, making the two routes visually distinct, and introducing a professional HUD/title/results/icon as one milestone. M10 is not a content expansion. Once this direction is approved, the agent can autonomously implement technical details and present cohesive original asset previews for review before final integration.
