# AGENTS.md

## Project

Flyby Nighter is an original retro-inspired arcade shooter. It should borrow only broad genre ideas from early arcade shooters, not protected expression from any specific legacy game.

## Product north star

Modern arcade, fun first. Use modern technology to make the original arcade experience attractive, responsive, visually compelling and enjoyable. Prefer player satisfaction and clarity over feature count, technical novelty or spectacle that interferes with play. Assess every milestone against the accepted player-experience narrative; green CI alone cannot establish fun. Propose simplifications when features do not improve the experience.

## Hard IP boundary

Do not copy or recreate protected material from classic Vanguard or any other arcade title, including ROM/code, sprites, tiles, enemy designs, boss designs, level layouts, zone order, cabinet art, sound effects, music, names, lore, manuals, UI composition, or marketing language that implies endorsement.

Use original names, original art direction, original map grammar, original enemy taxonomy, original audio, and original progression.

## Development mode

This repository uses Intent Driven, Spec Driven and Test Driven Development. Read `docs/sdd/engineering-contract.md` and `docs/sdd/roadmap.md` before planning or implementing a milestone; they define mandatory traceability, architecture, verification and approval gates.

Before implementing any feature:

1. Read `docs/sdd/README.md`.
2. Read `docs/sdd/registry.md`.
3. Read the milestone spec being implemented.
4. Implement only the accepted scope for that milestone.
5. Update the registry when a spec changes status.
6. Add or update tests before or alongside implementation.

## Architecture preference

Keep the gameplay core deterministic and testable. Prefer a small engine-independent simulation layer for player state, enemies, pickups, collisions, scoring, timers, and map rules. Rendering, audio, input, persistence, and platform integration should be adapters around that core.

Avoid burying game rules in rendering callbacks. Avoid frame-rate-dependent logic; use fixed timestep or time-delta code that is deterministic under tests.

## Quality gates

For docs-only changes:

- Keep status labels consistent: Proposed, Accepted, Implemented, Deferred, Rejected (Validation Pending is an intermediate implementation state).
- Keep `docs/sdd/registry.md` updated.
- Record open decisions in `docs/sdd/questions.md`.

For code changes once the project scaffold exists:

- Build must pass.
- Unit tests for deterministic game rules must pass.
- At least one walking-skeleton smoke test must pass for the playable loop.
- New gameplay behavior must have acceptance criteria traced to a spec.

## Codex behavior

When asked to implement a milestone, do not expand scope. If a requirement is unclear, make a conservative assumption, document it, and keep the solution simple within the accepted milestone. Batch vertical slices in one coherent PR; do not seek approval for routine reversible technical decisions. Prefer clear seams and readable code over clever abstractions.

## Experience-first product collaboration

Read `docs/sdd/player-experience.md` before proposing any milestone. Discuss the player's journey, observable interactions and meaningful product choices with the owner; independently handle technical design, tests and implementation within accepted scope. Trace feature requirements to experience IDs or an explicit engineering intent. Do not treat the proposed fiction as final until accepted.
