# Flyby Nighter

An original retro-inspired arcade shooter built around fast tunnel navigation, directional shooting, score chasing, and handcrafted sci-fi hazards.

## Development workflow

This project uses Intent Driven, Spec Driven and Test Driven Development.

Start here:

- `AGENTS.md` for AI/Codex implementation rules.
- `docs/sdd/README.md` for the SDD workflow.
- `docs/sdd/registry.md` for spec status.
- `docs/sdd/roadmap.md` for the current milestone sequence.
- `docs/sdd/player-experience.md` for the player-facing product intent.

## Current target

M8 is merged and validated (0.8.0). M9 advanced gameplay and combat is in development on its milestone branch: 0.9.0 gameplay alpha candidate, automated alpha validation and 25/25 owner-reported manual gameplay checks passed; integration evidence metadata, final closure-head checks and merge pending.

- [Development roadmap M9–M16](docs/sdd/roadmap.md)
- [Engineering contract](docs/sdd/engineering-contract.md)
- [M9 milestone plan](docs/sdd/milestones/M9-advanced-gameplay.md)

Local validation: `make validate`; packaging: `make package-first-tester`. Public distribution remains deferred. See [M9 validation and playtest matrix](docs/implementation/M9-validation.md).

- [Player experience narrative](docs/sdd/player-experience.md) — primary product discussion and player journey.
