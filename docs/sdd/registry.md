# SDD Registry

| ID | Title | Status | Milestone | Notes |
|---|---|---:|---|---|
| ADR-0001 | Originality and IP boundaries | Accepted | Foundation | Required constraint for every future spec. |
| ADR-0002 | Apple-first Swift and SpriteKit | Accepted | Foundation | M0 runtime target and architecture direction. |
| SPEC-0001 | Product brief | Proposed | Foundation | Defines the game identity and non-goals. |
| SPEC-0002 | M0 minimal playable version | Proposed | M0 | One map, player flight, shooting, enemies, obstacles, gifts, win/fail loop. |
| SPEC-0003 | Core gameplay loop | Proposed | M0 | Start, play, score, damage, death, win, restart. |
| SPEC-0004 | One-map world design | Proposed | M0 | Original first map, hazards, pacing, completion target. |
| SPEC-0005 | Player controls and firing | Proposed | M0 | Movement, aiming/firing model, input assumptions. |
| SPEC-0006 | Enemies, obstacles, and gifts | Proposed | M0 | First catalog of attackers, hazards, and powers. |
| SPEC-0007 | M0 acceptance tests and quality gates | Proposed | M0 | Manual and automated validation expectations. |
| SPEC-0012 | M1 game feel | Proposed | M1 | Movement, firing, powers, fairness, restart feel, route duration target. |
| SPEC-0013 | M1 map pacing | Proposed | M1 | Route sections, spawn timing, gift reachability, pressure ramp. |
| SPEC-0014 | M1 visual readability | Proposed | M1 | HUD, route progress, player feedback, gifts, hazards, overlays. |
| SPEC-0015 | M1 playtest validation | Proposed | M1 | Repeatable manual playtest script and validation note format. |
| SPEC-0016 | Apple app shell | Implemented | M2 | Native macOS, iPhone, and iPad shells validated with the shared SpriteKit scene. |
| SPEC-0017 | Touch controls | Implemented | M2 | Drag movement, hold-to-fire, safe-area layout, orientation, resizing, and lifecycle behavior validated. |
| SPEC-0018 | macOS controls | Implemented | M2 | Keyboard/click controls, focus recovery, pause/resume, and stale-input clearing validated. |
| SPEC-0019 | Audio event adapter | Implemented | M3 | Adapter-side mapping from deterministic core events to tested audio and visual cues validated. |
| SPEC-0020 | Placeholder SFX | Implemented | M3 | Original runtime-generated tones and mute behavior validated across app shells. |
| SPEC-0021 | Feedback events | Implemented | M3 | Brief flashes, pulses, HUD emphasis, and bounded camera impulses manually validated. |
| SPEC-0022 | Second route | Implemented | M4 | Glass Tide content, cross-platform selection, route-specific HUD, completion, and regression validation passed. |
| SPEC-0023 | Score system | Implemented | M4 | Linear score breakdown, explicit no-combo policy, and result presentation validated. |
| SPEC-0024 | Local high score | Implemented | M4 | Route-specific local persistence, new-best feedback, relaunch behavior, and debug reset validated. |
| SPEC-0025 | Playtest onboarding | Implemented | M5 | Title-overlay guide model, controls/scoring/best-score copy, and cross-platform readability validation passed. |
| SPEC-0026 | Playtest reset and settings | Implemented | M5 | Reset/mute launch guidance is visible in app and documented for macOS and Xcode scheme use. |
| SPEC-0027 | First tester packaging | Implemented | M5 | Local macOS and iPhone/iPad build handoff guide, smoke matrix, and evidence template validated. |
| SPEC-0028 | Release identity | Implemented | M6 | Tester-visible app name, version, build, channel, and feedback token validated. |
| SPEC-0029 | Release candidate checklist | Implemented | M6 | Repeatable gates, smoke checks, evidence fields, and failure blocking validated. |
| SPEC-0030 | Distribution boundaries | Implemented | M6 | Deferred TestFlight/App Store/notarization/telemetry guardrails validated. |
| SPEC-0031 | Visual identity system | Implemented | M7 | Original title/tagline/palette token model and tests validated. |
| SPEC-0032 | Icon and launch assets | Implemented | M7 | Placeholder policy and future binary art checklist validated. |
| SPEC-0033 | Title and menu polish | Implemented | M7 | Corrected title/help tagline integration and readability validation passed. |
| SPEC-0034 | First-tester build automation | Implemented | M8 | Build plan model, helper scripts, Makefile commands, and CI command coverage validated. |
| SPEC-0035 | Release bundle manifest | Implemented | M8 | Manifest fields, local bundle shape, generated files, and distribution boundary validated. |
| SPEC-0036 | Tester feedback workflow | Implemented | M8 | Feedback template, triage categories, privacy guidance, and handoff bundle workflow validated. |
| SPEC-0037 | Weapons and directional fire | Implemented | M9 | Independent optional aim, input continuity and power patterns. |
| SPEC-0038 | Enemy patterns and environmental interactions | Implemented | M9 | Readable telegraphs, authored encounters and collision fairness. |
| SPEC-0039 | Power interactions and damage | Implemented | M9 | Gift replacement/refresh, shield, invulnerability and event order. |
| SPEC-0040 | Scoring, streaks and difficulty | Implemented | M9 | Encounter-local bonus, authoritative ledger and legacy score isolation. |
| SPEC-0041 | Gameplay integration and acceptance | Implemented | M9 | Deterministic tick driver, route witnesses and owner acceptance; quantitative profiling deferred to M15. |

| SPEC-0042 | Visual language and semantic palette | Implemented | M10 | Original visual hierarchy and contrast. |
| SPEC-0043 | Entity art and state readability | Implemented | M10 | Original ship, enemies, gifts and hazards. |
| SPEC-0044 | Route environments and parallax | Implemented | M10 | Distinct layered environments; preserve geometry. |
| SPEC-0045 | Combat animation and feedback | Implemented | M10 | Bounded state-driven visual effects. |
| SPEC-0046 | HUD, menus, icon and launch | Implemented | M10 | Responsive UI and original branding. |
| SPEC-0047 | Rendering architecture, asset pipeline and acceptance | Implemented | M10 | Retained rendering, provenance and regression gates. |

| SPEC-0048 | Flight space, world coordinates and camera | Implemented | M11 | Foundation qualitatively accepted and merged; individual physical evidence limitations are recorded in [M11 validation](../implementation/M11-validation.md). |
| SPEC-0049 | Authored cave topology and terrain collision | Implemented | M11 | Foundation qualitatively accepted and merged; individual physical evidence limitations are recorded in [M11 validation](../implementation/M11-validation.md). |
| SPEC-0050 | Route navigation, pacing and compatibility | Implemented | M11 | Foundation qualitatively accepted and merged; individual physical evidence limitations are recorded in [M11 validation](../implementation/M11-validation.md). |
| SPEC-0051 | Living title and continuous presentation | Implemented | M11 | Foundation qualitatively accepted and merged; individual physical evidence limitations are recorded in [M11 validation](../implementation/M11-validation.md). |
| SPEC-0052 | Original layered audio and lifecycle | Implemented | M11 | Foundation qualitatively accepted and merged; individual physical evidence limitations are recorded in [M11 validation](../implementation/M11-validation.md). |
| SPEC-0053 | Capability activation, active feedback and expiry | Implemented | M11 | Foundation qualitatively accepted and merged; individual physical evidence limitations are recorded in [M11 validation](../implementation/M11-validation.md). |
| SPEC-0054 | Distinct content and boss encounters | Accepted | M11-C | Owner approved detailed route and boss scope on 2026-12-08. |
| SPEC-0055 | Integrated immersive arcade acceptance | Implemented | M11 | Foundation qualitatively accepted and merged; per-row physical evidence limitations documented in [M11 validation](../implementation/M11-validation.md). |
| SPEC-0056 | Multidirectional route, world and camera | Accepted | M11-C | [M11-C scope](milestones/M11C-content-expansion.md), owner approved 2026-12-08. |
| SPEC-0057 | Five-route multidirectional flight progression | Validation Pending | M11-D | [Detailed scope](milestones/M11D-five-route-flight.md) approved by Max on 2026-12-13. |

## Next-cycle planning

The [M9–M16 roadmap](roadmap.md) records accepted product direction; the [player experience](player-experience.md) is the primary product discussion artifact. The [M9 plan](milestones/M9-advanced-gameplay.md) has accepted specifications SPEC-0037 through SPEC-0041; owner accepted the entire M9 proposal. See [baseline review](../implementation/M9-baseline-review.md). Historical M0/M1 implementation and local acceptance are documented in [M0 scaffold evidence](../implementation/M0-apple-scaffold.md) and [M1 validation](../implementation/M1-validation.md). The original Proposed labels are retained where per-criterion evidence is incomplete; this is a historical documentation gap, not a claim that those milestones have no implementation. M9 functional specs 0037–0040 have passed automated and owner-reported manual acceptance. SPEC-0041 Implemented with qualitative alpha acceptance and a documented M15 profiling deferral; M9 merged after closure-head CI passed. [M10 visual redesign](milestones/M10-visual-redesign.md) SPEC-0042–0047 implemented and general owner acceptance recorded, with dynamic title, audiovisual continuity and capability feedback transferred to [M11](milestones/M11-navigation-priority.md). Evidence limitations in [M10 validation](../implementation/M10-validation.md); M10 merged after final CI passed. See [M9 validation](../implementation/M9-validation.md).

## Implementation rule

No gameplay code should start until the relevant milestone specs are accepted or explicitly narrowed for a spike.

M11 detailed planning: [immersive arcade milestone](milestones/M11-immersive-arcade.md), [baseline review](../implementation/M11-baseline-review.md). Owner accepted SPEC-0048–0053 and SPEC-0055 on 2026-11-30; SPEC-0054 boss details were subsequently approved for M11-C on 2026-12-08. M10 merged at 1817cb4efc214bc92412436b346ee2f325fdb5a0.

M11 foundation merged through PR #11 at `a22ce8006f4470a07411bf2495036de116819fbd`; owner acceptance is qualitative and does not fill missing per-criterion physical evidence. M11-C detailed scope and SPEC-0054/0056 were accepted on 2026-12-08; see [M11-C](milestones/M11C-content-expansion.md).
