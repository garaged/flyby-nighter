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

M9 advanced gameplay and combat (0.9.0 gameplay alpha) passed automated and owner-reported manual acceptance. Quantitative performance profiling is tracked for M15; M10 professional visual redesign is in development on its milestone branch: 0.10.0 local visual alpha candidate, final verification and physical visual acceptance pending.

- [Development roadmap M9–M16](docs/sdd/roadmap.md)
- [Engineering contract](docs/sdd/engineering-contract.md)
- [M9 milestone plan](docs/sdd/milestones/M9-advanced-gameplay.md)
- [M10 visual redesign](docs/sdd/milestones/M10-visual-redesign.md) and [validation](docs/implementation/M10-validation.md)

Local validation: `make validate`; packaging: `make package-first-tester`. Public distribution remains deferred. See [M9 validation and playtest matrix](docs/implementation/M9-validation.md).

- [Player experience narrative](docs/sdd/player-experience.md) — primary product discussion and player journey.
