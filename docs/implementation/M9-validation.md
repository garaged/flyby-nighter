# M9 — implementation and validation record

Status: Implementation in progress; production combat changes committed, validation blocked.
Owner accepted the full proposed M9 experience before implementation. No gameplay version bump, acceptance, merge or distribution has occurred.

## Implemented changes awaiting verification

| Spec | Work in branch | Evidence to execute |
|---|---|---|
| SPEC-0037 | Cardinal aim, rotated spread, neutral forward, two-contact touch ownership, keyboard fallback, shared desktop adapter | M9CombatTests, TouchCombatInputTests, physical touch/keyboard play |
| SPEC-0038 | Needler approach warning, cooldown-derived attack cues, safe gate warning, expanded authored route encounters, explicit escape/expiry and swept projectile/body collisions | M9EncounterTests, M9RouteExperienceTests, physical telegraph and hazard review |
| SPEC-0039 | Existing rapid/spread/shield rules retained; core damage order and HP-loss streak reset, duplicate and fatal-exit scenarios | Existing core tests and M9EncounterTests |
| SPEC-0040 | Capped encounter-local streak bonus, bounded arithmetic, core-owned score breakdown, versioned local bests preserving legacy | M9EncounterTests, LocalHighScoreStoreTests, result screen and persistence review |
| SPEC-0041 | Fixed 60 Hz frame driver, bounded catch-up, lifecycle reset, authored route replay tests and fit of logical field below HUD | M9CombatTests, M9BaselineReplayTests, M9RouteExperienceTests, full CI and device matrix |

## Verification status

- Baseline source inspection: complete. M8 original configurations retained for characterization.
- GitHub Actions: earlier M9 runs cancelled before returning job steps. Owner supplied the runner error: `The configuration 'macos-14-arm64-us-default' is not supported`. GitHub retired macOS 14 runners on November 2, 2026 (https://github.blog/changelog/2026-10-01-github-actions-macos-14-runner-image-retirement/). Both workflows now target the explicitly versioned `macos-15` ARM64 image and record OS, architecture, Swift and Xcode versions. Existing build/test/package gates are unchanged. Fresh CI results pending; no successful build or test run claimed.
- Local isolated Swift language check: confirmed generic optional equality, saturating integer arithmetic and lastIndex closure syntax in a temporary Linux scratch program, not the repository build or suite. Full source transfer from the GitHub connector to that runtime was not available; Apple APIs cannot be validated there.
- Authored-route witness search is committed, but no successful witness has yet been observed. If it fails, inspect the encounters and tune the route or improve the witness strategy; do not weaken assertions by stripping content or granting invulnerability.
- Historical M0/M1 evidence is linked in the registry; gaps in per-criterion historical evidence are not retroactively marked passed.
- Release identity remains M8 pending validated M9 release; align identity, manifest and tests together before closure.

## Local commands

On macOS, use a clean working tree and the current PR head:

```bash
git fetch origin
git switch feature/m9-advanced-gameplay
git pull --ff-only
git rev-parse HEAD
make validate
make mobile-build
make package-first-tester
make run-macos
```

Do not begin formal manual acceptance until automated build/tests succeed. Use Xcode for physical iPhone/iPad builds with authorized development signing; no external distribution.

## Manual acceptance matrix (all pending)

Record SHA, device, OS, orientation, input mode, baseline/current frame time distribution and memory under equivalent runs, and observations.

1. Enter a route, start and retry without reading lengthy instructions.
2. macOS: WASD/arrows move, Space fires, I/J/K/L aim; release aim restores previous held direction or forward. Test focus loss, route switch, restart and both launch executables.
3. iPhone/iPad: primary drag moves/fires, second contact aims, secondary release preserves primary; primary release, interruption and route change clear input. Check portrait/landscape and finger occlusion.
4. Enemy warning is visible before attack; Needler pause, Drifter aimed shot and Sentry lane shot are distinguishable. Gate warning is safe, danger matches collision. No invisible hazards.
5. Rapid/spread refresh or replace; shield is independent and absorbs one hit. Three HP and recovery protection remain understandable.
6. Complete and fail/retry both routes. Compare pacing and whether repeated encounters feel distinct; inspect Glass Shear, gift reachability and final push.
7. Score breakdown equals live score; streak bonus is understandable, shield preserves it, HP loss and encounter transition reset it. Legacy best is separate; new records persist; reset clears both namespaces.
8. Title/help, mute, score reset and local bundle launch regressions. Inspect HUD text layout and logical field fit on small screens.
9. Enjoyment gate: what was satisfying, confusing, unfair or tedious? Did you voluntarily want another attempt? No invented numerical fun score.

## Known remaining work

Full Swift/Xcode verification and route witness results; tune based on measured/device evidence; inspect any UI clipping or scale issues (aspect-preserving logical corridor can be narrow on landscape devices); confirm cue timing and fixed-step collision boundaries. The M9 release identity bump and final spec status/acceptance follow verification. No public distribution or final art.
