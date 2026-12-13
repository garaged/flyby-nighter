# Development roadmap — M9–M16

Status: Accepted product direction (owner approval in planning conversation, 2026-11-28). Detailed feature contracts remain Proposed until explicitly accepted. Baseline: main ad630e3b9337e2e031293c7b808724c971d1ad0e, M8, 0.8.0 first-tester. No implementation is authorized by this planning PR.

## Intent and success

Deliver an original, immediately readable, mobile-first arcade shooter that rewards repeated short runs, navigation and directional aggression. Preserve the 60–120 second authored-route target, fast retries, fair telegraphs, original expression and offline-first experience. Prefer player-visible improvements over infrastructure work with no demonstrated need. The goal is a polished first public release, not maximum feature count. The owner-approved north star is **modern arcade, fun first**: use modern visuals, sound, performance and UX to amplify classic arcade immediacy and appeal. Fun is the ultimate product goal; every milestone must demonstrate a player-facing benefit or an explicit supporting need. See [player experience narrative](player-experience.md).

## Milestone portfolio

| Milestone | Outcome | Scope | Exit evidence |
|---|---|---|---|
| M9 Advanced gameplay | Combat worth mastering | XL: weapons, directional firing, enemy patterns, power interactions, environmental hazards, damage fairness, combos and difficulty curves | Deterministic combat scenarios, route regression, physical-device playtest |
| M10 Visual redesign | Readable, original professional art | XL: ship/enemy silhouettes, layered corridors, parallax, effects, semantic color palette, HUD, menus, icon and launch art | Asset provenance, contrast/readability checks, device screenshot matrix, frame pacing |
| M11 Immersive arcade experience | A living world, meaningful flight and continuous feedback | XL: responsive flight space, authored cave topology, dynamic title, original ambient/audio feedback, persistent capability cues; then route/enemy/boss variety (original target ranges aspirational) | Geometry reachability, route witnesses, sound/state/lifecycle checks, human navigation and audiovisual playtest |
| M12 Progression | Reasons to return without grind | L: arcade/endless, difficulty, performance unlocks, medals, local stats, ship variants, challenges, achievements | Persistence migration and corruption tests, score integrity, progression reachability, replay sessions |
| M13 Mobile UX | Comfortable play on real devices | L: touch precision, occlusion, adaptive layouts, orientation, haptics, controller support, settings, reduced motion, interruptions | iPhone/iPad physical matrix, macOS regression, accessibility and input tests |
| M14 Audio | Cohesive original sound | L: final composed soundtrack, expanded route themes, sound design and advanced mixing building on M11's basic audio/ambience and capability feedback | Asset provenance, event mapping, mute/interruption/polyphony tests, listening sessions |
| M15 Stabilization | Release-quality reliability | L: balancing, performance, frame pacing, memory, battery, audio latency, persistence and full regression | Measured budgets on named physical devices, including deferred M9 baseline/current frame-time and memory evidence; no unresolved release blockers, reproducible RC evidence |
| M16 Public release | Approved 1.0.0 distribution | L: signing, TestFlight, metadata, screenshots, privacy/support, archive and submission | Signed archive, external beta acceptance, release checklist and explicit owner authorization |

Dependencies: M9 establishes mechanics; M10 establishes asset grammar; M11 uses both; M12 builds on content and scoring; M13 validates the resulting experience (mobile smoke checks begin in M9); M11 introduces basic layered audio and reactive state feedback; M14 refines the final sound identity using stable event contracts; M15 verifies all; M16 distributes only after approval. Cross-cutting regressions are fixed in the milestone introducing them. Do not postpone basic mobile usability or performance until their named milestones.

## Release checkpoints

- M9: gameplay alpha 0.9.0.
- M10–M11: visual/content alpha 0.10.0.
- M12–M14: feature-complete beta 0.11.0.
- M15: 1.0.0 release candidate.
- M16: 1.0.0 public release, subject to owner approval.

Versions are planning targets, not automatic version bumps or store commitments. Content ranges are targets, not permission to ship filler. Reduce scope before compromising fairness, originality or stability.

## Scope guardrails

No mandatory account, online leaderboard, telemetry, monetization or permanent power grind in the initial release. No external service, privacy change, paid dependency, signing secret, public upload or distribution without explicit authorization. Preserve the M6/M8 local-only boundary until superseded by an accepted M16 decision. Avoid copied protected art, names, layouts, sounds and code; record asset authorship, origin, license and modification history. The dark neon modern 2D illustrated/vector direction is preferred, with final asset decisions in M10.

## Operating model

Use [engineering contract](engineering-contract.md) for IDD/SDD/TDD and quality gates. One coherent implementation branch and draft PR per milestone, with vertical slices and meaningful commits, not approval per file. Detailed spec IDs allocated from SPEC-0037 without reuse; registry is canonical. Product direction approval does not silently approve detailed mechanics, budgets or external actions. Batch unresolved product choices into one milestone review; proceed autonomously inside accepted scope. M9 also reconciles stale README, M0/M1 records and design questions using historical evidence rather than retroactively inventing acceptance.

## Roadmap governance

Before each milestone, review current main, existing tests and prior decisions; specify player intent, measurable requirements, non-goals, dependencies, risks, test plan and acceptance evidence. Replan remaining milestones when feedback materially changes priorities. Record scope decisions and tradeoffs in the PR and appropriate spec/ADR. Do not claim planned features are implemented. No implementation begins until the owner requests it and the relevant detailed scope is accepted.

## Experience narrative

[Player experience narrative](player-experience.md) is the primary artifact for product discussion. Each milestone proposal must show the changes to the player journey before detailed technical scope is accepted. Trace accepted specs to experience IDs and use journey-based manual acceptance alongside automated evidence.

## M9 closure note

Owner accepted the 0.9.0 gameplay alpha with good playability, satisfactory qualitative performance/memory and feedback that the game remains simple. Named device/OS and numerical performance evidence are deferred to M15 (regression screening remains required in M10–M14). Preserve the accepted M9 control and gameplay contracts while improving presentation and content. See [M9 validation](../implementation/M9-validation.md).

## M10 playtest feedback — proposed M11 priority change

Owner review on 2026-11-30: sprites/firing and functional gameplay acceptable; ambiance remains simple; movement occupies too little of the apparent world; routes should feel like a labyrinth or cave rather than straight paths. M10 general testing subsequently accepted; residual dynamic presentation/audio/capability feedback moved to M11. Before expanding the number of routes or bosses, propose M11-A: responsive flight space and navigable authored cave topology; see [navigation priority](milestones/M11-navigation-priority.md). M11 content targets remain aspirational and subordinate to this foundation. Owner explicitly approved adding dynamic title, sound and capability feedback to M11 and accepted general M10 testing. Owner accepted detailed navigation, presentation, audio, capability and integration scope on 2026-11-30. M10 has merged; SPEC-0054 boss details remain for later review.

December 4 M11 playtest: owner confirmed the navigation, title and audio corrections were addressed and requested a preliminary original musical score instead of drones and differentiated solid obstacle materials. These refine M11 presentation; M14 retains final production soundtrack, future multidirectional route design remains separate. No new boss scope or release authorization.


## M11 foundation closure and M11-C proposal

The owner qualitatively accepted the M11 navigation and audiovisual foundation and PR #11 merged at `a22ce8006f4470a07411bf2495036de116819fbd`. Exact final candidate `a092514b27c2138045ffe60d41068319eda4a96e` passed CI and Mobile CI. Missing individual physical-device evidence is not inferred; see [validation](../implementation/M11-validation.md).

[M11-C](milestones/M11C-content-expansion.md) proposes one original multidirectional route and one boss, after a shared deterministic world/path foundation. The owner approved the route, boss mechanics and SPEC-0054/0056 detailed scope on 2026-12-08; implementation is authorized. M12 follows the accepted content scope; M14 retains final soundtrack production, M15 measured release profiling and M16 approved distribution. No automatic version bump.

## M11-D: five additional routes

[Five-route flight progression](milestones/M11D-five-route-flight.md) proposes five additional routes beyond the existing three, with new enemy behaviors and progressively combined multidirectional flight challenges. Detailed scope was approved on 2026-12-13; M11-C remains a separate acceptance gate. No release or version change.
