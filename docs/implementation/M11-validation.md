# M11 navigation and audiovisual acceptance

Status: M11 foundation qualitatively accepted and merged; final-candidate CI passed. Individual physical-device results were not supplied for every criterion. Historical candidate instructions and observations remain below. SPEC-0054 remains Proposed.

## Decisions and traceability

| Contract | Implementation and automated evidence |
|---|---|
| SPEC-0048 | Four aspect-aware logical widths (400/800/1200/1600), viewport projection and actual movement/spawn bounds; flight-space and layout tests. Original candidate retained logical space on resize; revised candidate expands live and safely defers narrowing. |
| SPEC-0049 | Shared authored cave profile and solid islands, swept movement and projectile occlusion, collision/recovery and topology tests. |
| SPEC-0050 | Both existing routes retrofitted; geometry traversal and deterministic full combat witnesses across all widths. M9 configuration remains available for regression; M11 high scores are isolated by route and width. |
| SPEC-0051 | Animated title, immediate play/retry, launch feedback, reduced-motion handling. |
| SPEC-0052 | Original synthesized audio, bounded voices, independent ambience/SFX controls, crossfade, master mute and lifecycle handling; mixer and audio lifecycle tests. |
| SPEC-0053 | Distinct Rapid/Spread/Shield active and expiry/absorption feedback; event ordering, state and presentation tests. |
| SPEC-0055 | Full validation workflow, mobile build and this manual matrix. |

## Recorded automated evidence

- 95c5f86: CI 47118512355 and Mobile CI 47118512348 passed.
- 6e0136d: CI 47293008749 and Mobile CI 47293008860 passed.
- 4117e59: CI 47293411061 and Mobile CI 47293411092 passed.
- d41b748: CI 47293989310 and Mobile CI 47293989319 passed.
- 221d674: CI 47294373601 and Mobile CI 47294373550 passed, including both routes at four widths.
- df6f420 and 37fc9ac: Mobile CI 47294761214 and 47295138674 passed; final consolidated CI results must be verified on the PR.
- Require both workflows to pass on the exact candidate head, not merely on earlier slices.

## Manual handoff

From a clean checkout of the PR branch on a Mac:

```sh
git fetch origin feature/m11-immersive-arcade
git switch --detach FETCH_HEAD
git rev-parse HEAD
make validate
make mobile-build
make run-macos
```

Use the existing mobile Xcode project/scheme and a physical iPhone and iPad; no new signing or distribution changes are required. Record SHA, device, OS, orientation, results and screenshots/video of defects. Repeat with `make run-macos-muted` if needed. Do not reset historical scores as part of ordinary testing.

| ID | Scenario | Expected observation |
|---|---|---|
| A | Title and route select; launch and retry | Living scene, immediate input, no blocking transitions, readable menu/HUD. |
| B | Phone portrait/landscape, iPad and resizable Mac window | Real usable flight space, readable ship and hazards; resize preserves active state; wider orientation expands actual bounds; narrower orientation applies when safe. |
| C | Both cave routes and fork/rejoin islands | Solid boundaries match art; meaningful upper/lower decisions and adequate reaction time. |
| D | Wall collision, shield and recovery | Shield/HP follows normal invulnerability rules; ship can steer out; terrain blocks projectiles. |
| E | Full Neon Rift and Glass Tide runs | Reasonable pacing, no unreachable pickups, hidden attacks, unfair traps or inability to finish. |
| F | Rapid, Spread, Shield acquisition and expiry/absorption | Distinct visible and audible feedback, active state and duration/charge match behavior. |
| G | Master mute and independent ambience/SFX controls | Channels adjust independently; mute preserves mix; no stale/stacked loops or clipping. |
| H | Background/foreground, interruptions, silent mode, reduced motion | No stuck sound/input; playback respects settings and resumes only appropriately; reduced motion remains readable. |
| I | Score persistence, route and width changes, retry | Best scores remain isolated by route/width; previous M9 records are not overwritten; replay clears transient state. |
| J | Sustained play and qualitative comparison with M10 | Stable frame pacing, responsive touch/keyboard, coherent audio, improved immersion. |

At initial handoff all manual rows were **NOT RUN**; see dated owner results below. Record PASS/FAIL/N/A with reason against the exact tested SHA. Real device rendering, audio behavior and subjective fairness cannot be certified by simulator builds or deterministic witnesses alone.

## Boundaries

No merge, release/version bump or public distribution before acceptance. Existing development identity is retained; use SHA for test identification. SPEC-0054 additional content and boss design remains a product decision. Final soundtrack remains M14; full performance profiling remains M15.

## Owner playtest — 2026-12-04

Candidate `9ec937dcd541b95c1d44f3d6f32fe2b3fe37ff98`: CI 47295760122 and Mobile CI 47295760048 passed. Owner reported all checklist observations PASS except three not confirmed: A title attractiveness, B rotation/resize usable flight area, C route dynamism. Device/OS not supplied. Remaining work: more compelling title composition, usable landscape expansion during a run, stronger vertical travel through terrain, and Xcode AVAudioSession Hang Risk warnings (previous lines 26, 40, 82; initialization also activated synchronously). Preserve passed mechanics/audio/score behavior; non-horizontal routes deferred explicitly. No acceptance or merge yet.

Audio remediation: serialized session negotiation off the owner/UI thread; generation-checked readiness; no playback before activation. Retest cold launch, mute/unmute, background/foreground, interruption and Xcode runtime warnings on physical iOS. Engine node state stays on the scene owner thread.

Resize remediation: expand immediately on a larger class; shrink safely only once the player is within the new bounds, with the previous full field fit meanwhile. Active world positions are unchanged. Adaptive scores use their own namespace; v2 fixed-width scores preserve pre-retune records. Device verification still pending.

Route/title remediation: coupled cave slopes with repeated altitude transitions, inset solid-material detail and depth-dependent vertical parallax; larger title hero, accent framing, stronger wordmark and retained vector trails. New tests check geometry travel and title composition/retention; full route witnesses remain mandatory. Retest A/B/C plus affected audio and score behavior on new head. Original manual results remain historical evidence only.

## Second owner playtest and new refinement — 2026-12-04

Candidate `473729f7d0818cfa0c94cd8bf53450ac1cc89908`: CI 47357221610 and Mobile CI 47357221623 passed. Owner reports the game feels much better and previous comments were addressed properly. Devices/OS not restated; no separate Xcode warning diagnostic transcript supplied. Owner requests actual attractive title music, simpler gameplay music and distinctive obstacle textures per route. New work is a presentation-only refinement before M11 closure, with no combat, collision or scoring changes. SPEC-0054 and non-horizontal routes remain outside this slice.

Music: source-controlled original note-level composition and local synthesis, replacing the production drone beds with four differentiated loops; preserve session negotiation, crossfade, mixer, mute and interruptions. Automated score and PCM tests plus physical listening acceptance required.

Material refinement: Neon Rift armored storage plating/vents/rivets, Glass Tide faceted crystalline rock/fracture seams. Procedural atlas cached per material; world-aligned retained tiles clipped to authoritative solid paths, static obstacles use material texture, active pulse gates retain existing semantic warnings. Tests cover tile coverage, retention, cache identity and obstacle/gate distinction; device visual/performance acceptance required.


## M11 foundation closure — subsequent owner acceptance

The owner reported that the new music and textures were a significant improvement, accepted the M11 foundation qualitatively and authorized merge. PR #11 merged at `a22ce8006f4470a07411bf2495036de116819fbd`; final candidate `a092514b27c2138045ffe60d41068319eda4a96e` passed CI 47362434123 and Mobile CI 47362433482. The earlier matrix and dated observations above remain historical records: device/OS and a per-row physical-device transcript for the final candidate were not supplied, so they are not retroactively marked PASS. This closure records qualitative owner acceptance, not individually verified physical results. SPEC-0054 remains Proposed for M11-C. No version bump or public distribution is implied.
