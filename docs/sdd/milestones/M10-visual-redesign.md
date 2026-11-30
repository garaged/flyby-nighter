# M10 — Professional visual redesign

Status: General manual acceptance passed; closure-head CI and merge authorization pending.
Baseline: merged M9, f1620f477f1a37b337b668d8a92ba6fe7f8bf64c, version 0.9.0 (m9-dev).
Target: 0.10.0 local visual alpha (m10-dev, mobile build 3); no automatic release or distribution.

## Intent

EXP-01, EXP-02, EXP-05, EXP-07. Make Flyby Nighter immediately attractive and distinctive, make danger and rewards easier to read, and make successful combat satisfying without complicating the accepted M9 controls or gameplay. M9 owner feedback: performance and memory are fine, the game is fun enough and playability quite good, but it is still very simple. M10 addresses presentation and feedback; M11 addresses additional gameplay/content variety. Simplicity is not a defect by itself.

## Proposed visual direction

Modern illustrated 2.5D industrial science-fiction arcade art: dark layered corridors, original compact metallic spacecraft, luminous engine/weapon accents, crisp silhouettes and restrained cinematic effects. The implied world history remains environmental; no campaign, copied art, or new lore requirement. Use original authored vector/path compositions and reusable baked textures where useful; avoid low-resolution pixel-art imitation and expensive photorealism. The player must immediately distinguish threats, pickups, their own fire and safe openings even in grayscale. See [art direction and experience proposal](../../implementation/M10-art-direction.md).

## Detailed contracts

| ID | Scope | Player outcome |
|---|---|---|
| SPEC-0042 | Visual language and semantic palette | Distinct identity; readable foreground, danger and rewards |
| SPEC-0043 | Spacecraft, enemies, gifts and hazards | Instantly recognizable roles and state; accurate hit geometry |
| SPEC-0044 | Route environments and parallax | Two memorable spaces with visual depth, without changing gameplay |
| SPEC-0045 | Combat animation and feedback | Satisfying motion, impacts, recovery and progress without obstruction |
| SPEC-0046 | HUD, title, results, icon and launch | Clear, attractive entry, gameplay status and immediate retry |
| SPEC-0047 | Rendering architecture, asset pipeline and acceptance | Stable presentation, original asset provenance, reproducible checks |

## Implementation sequence

1. Freeze M9 core and control/scoring baselines; characterize current render tree and layout. Establish visual tokens, semantic style, reusable asset/geometry helpers and tests.
2. Deliver player/enemy/gift/hazard art as one scene-integrated vertical slice, including telegraphs, weapon direction and shield state.
3. Create distinct route backgrounds and parallax using retained layers; preserve logical geometry and touch mapping.
4. Add bounded effects and animations; improve HUD, title, route selection, result and retry experience. Integrate approved app icon and launch assets with the mobile target.
5. Validate contrast, asset provenance, deterministic gameplay regressions, node lifetime, layout, builds and packaging. Compare before/after on devices and capture screenshots. Fix regressions before acceptance.

## Gates

No simulation rule, encounter placement, score policy, difficulty or control change without separate accepted intent. The previous M9 gameplay acceptance remains the regression floor. Owner accepted the experience direction and all six detailed contracts on 2026-11-28. Art assets must be reviewed before integration; approval of a concept is not automatically approval of arbitrary external assets. One branch/PR, meaningful batches, no per-file technical approval. Full CI and Mobile CI on exact head, physical-device experience acceptance, named evidence and explicit merge authorization. M9's quantitative performance deferral remains tracked in M15; M10 must screen for visual performance regressions and record observations, not claim unmeasured gains.

## Implementation progress

Visual alpha candidates integrated, original icon approved to proceed and native export validated; static catalog and launch assets committed. See [validation record](../../implementation/M10-validation.md) for exact CI evidence and remaining device review. All six specs Implemented with general owner acceptance and documented evidence limitations; closure-head CI and explicit merge authorization pending.

## Visual alpha feedback and remediation (2026-11-30)

Owner reported 15/16 functional checks passing, with title attractiveness pending and ambiance too simple despite distinguishable routes. Richer retained scenery and title refinement committed; revised CI passed. Owner subsequently accepted general testing and transferred residual dynamic title, sound and capability feedback to M11. Sprites and firing accepted as-is. Owner also requested increased movement area and cave/labyrinth-like routes. These alter gameplay geometry and are proposed as the first M11 slice, before adding content; see [M11 navigation priority](M11-navigation-priority.md). No simulation changes in M10. See [validation evidence](../../implementation/M10-validation.md).

## Closure decision

On November 30, 2026, owner accepted general M10 testing and explicitly moved dynamic title, continuous sound and stronger capability acquisition/active/expiry feedback into M11. See [validation record](../../implementation/M10-validation.md) for evidence limits and [M11 immersive arcade scope](M11-navigation-priority.md) for carryover. No merge authorization yet.
