# Engineering contract

Status: Accepted engineering direction for the next cycle; effective when this planning PR is merged. Applies to human and AI contributions.

## IDD — Intent Driven Development

Start every milestone with player outcome, rationale, observable success, constraints and non-goals. The owner-approved modern-arcade, fun-first intent governs tradeoffs: use technical excellence to improve responsiveness, visual appeal, usability and enjoyment rather than maximizing feature count or complexity. Assess enjoyment qualitatively through actual playtesting; do not manufacture quantitative evidence of fun. Every requirement must trace to an intent; every code change must trace to a requirement or a documented defect. Prefer the simplest solution that achieves the outcome. If the implementation contradicts intent, revise the design rather than gaming acceptance tests. Record assumptions, alternatives and reasons in the PR. Escalate material changes in gameplay semantics, scope, privacy, cost, licensing or release decisions; resolve reversible technical choices autonomously.

## SDD — Spec Driven Development

Use stable IDs and numbered requirements (e.g. SPEC-0037/R1), explicit invariants, failure cases, examples, acceptance criteria and evidence mapping. Specs are Proposed, Accepted, Implemented, Deferred or Rejected; use Validation Pending only as an intermediate state after code exists. Accepted means owner-approved detailed scope, not merely a roadmap entry. Keep registry and milestone documents synchronized; record architecture decisions as ADRs where enduring tradeoffs exist. No gameplay code without accepted scope or explicit bounded spike. A spike is disposable evidence, not production implementation.

## TDD and verification

Write a failing behavior test before or alongside a minimal implementation; demonstrate failure when practical, then green and refactor. Characterize existing behavior before changing it. Tests assert contracts, not private implementation details. Avoid changing expected results merely to pass CI. Each new bug receives a regression test where technically feasible. Use seeded inputs and controlled clocks; report seed, scenario and tick when a simulation fails.

| Layer | Required evidence where applicable |
|---|---|
| Unit | State transitions, edge cases, boundaries, timers, score arithmetic, collision and power rules |
| Property/invariant | No invalid health, duplicate awards, impossible state or nondeterministic replay; bounded resources and values |
| Simulation | Complete routes, scripted input, enemy patterns, power interactions, win/loss/restart, multiple seeds and time partitions consistent with declared tick semantics |
| Integration | Core-to-adapter event mapping, input conversion, persistence migration/corruption, audio lifecycle, asset loading |
| Regression | Existing two routes, scoring/high scores, reset/mute, title/results, packaging and platform behavior |
| Platform | macOS and iOS builds; physical iPhone/iPad touch, layout, interruption, audio and performance; controller when applicable |
| Manual | Playability, fairness, legibility, sound and perceived responsiveness that automation cannot establish |

Use risk-based coverage, not test counts or arbitrary coverage targets. Test failure paths, malformed data and boundaries. Record actual commands, commit, environment, results and limitations; do not equate simulator build with device acceptance. No fabricated results. Performance budgets must be defined from measured baseline and agreed target devices; report frame-time distribution, memory and relevant energy/latency measures rather than claiming unmeasured improvements.

## Architecture and code quality

Core simulation stays deterministic and independent of SpriteKit, SwiftUI, UIKit, AppKit, AVFoundation and platform storage. Inject time/seeded randomness at explicit boundaries. Use stable event ordering, explicit tick semantics and replayable input where needed. Rendering, audio, input, persistence and platform lifecycle are adapters; they translate events rather than duplicating rules. Keep asset and route definitions data-driven where this reduces duplication and allows validation. Do not create generic frameworks before a real repeated need.

- SRP: cohesive types own one reason to change; separate simulation, content, rendering and platform policy.
- OCP: add content through validated definitions or narrow extension seams, not growing conditionals everywhere; avoid premature plug-in frameworks.
- LSP: substitutable implementations preserve behavior, invariants and error contracts.
- ISP: small consumer-oriented protocols; no broad catch-all interfaces.
- DIP: core rules depend on domain abstractions/value types, not frameworks; inject effects at composition boundaries.
- DRY: one authoritative rule/configuration and shared fixtures when semantics match. Duplication of knowledge is worse than small local repetition; avoid abstractions that couple unrelated behaviors.
- KISS/YAGNI: prefer native Swift, value semantics, explicit dependencies, readable names, bounded complexity and no speculative systems. Keep concurrency ownership explicit; UI effects on appropriate platform isolation.
- Security/privacy: validate imported or persisted data, bound resource use, avoid secrets and personal data in logs/artifacts, no new network calls or dependencies without need and review. Record third-party licenses and original asset provenance.

## Milestone execution and gates

1. Baseline: inspect main, relevant code/tests, specs and latest CI; identify regressions and unknowns.
2. Design: batch product decisions, define requirements and a trace matrix (intent → requirement → test/evidence), acceptance criteria, migration/compatibility, risk and non-goals.
3. Approval: accept detailed scope before implementation; no per-slice approval for reversible technical work.
4. Implementation: branch from verified main, draft PR, implement vertical slices with tests; review own diff for coupling, duplication, complexity, safety and performance.
5. Automated gate: run make validate, make mobile-build if not already covered, make package-first-tester when relevant; CI and Mobile CI must pass on exact final head. Add targeted scenarios and workflow checks for new risk. Do not weaken gates to obtain green results.
6. Manual gate: provide one consolidated device/playtest matrix and record owner evidence against tested SHA; distinguish untested rows from passed rows.
7. Closure: reconcile docs/registry, update PR with decisions, test results, unresolved risks, screenshots if relevant; verify final head checks. Merge only with explicit authorization; verify main after merge.

Definition of ready: accepted intent/specs, testable criteria, bounded scope, dependencies understood and unresolved material decisions identified. Definition of done: criteria traced and met, tests and CI green, no critical regressions, manual acceptance where needed, docs and evidence current, limitations disclosed. A passing build alone is not done.

## Pace and review

Batch repository reads and writes where the connector permits, keep progress reports at meaningful boundaries, and avoid repeated approval requests for routine technical choices. Prefer one coherent milestone PR over numerous micro-PRs; separate only when dependency, risk or reviewability demands it. No direct main edits, destructive history rewriting or unapproved merges. Document any connector limitations and do not claim local Xcode execution when only CI evidence exists.
