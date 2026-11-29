# M10 original asset provenance and review

Status: Candidate review; no final asset approval or public release.

| Source | Origin | Intended role | Status |
|---|---|---|---|
| Sources/FlybyNighterSpriteKit/ArcadeEntityArt.swift | Original project-authored procedural vector geometry, AI-assisted; no external reference assets used | Player, enemy, gift, hazard and projectile candidates | Integrated in draft for in-motion review |
| Sources/FlybyNighterSpriteKit/RouteBackdropNode.swift | Original project-authored procedural industrial/glass geometry, AI-assisted | Route environment candidates | Integrated in draft for review |
| docs/art/M10-icon-candidate.svg | Original project-authored SVG, AI-assisted, derived from candidate ship silhouette | Text-free square app icon source | Not integrated into Xcode; owner preview approval pending |

All sources are versioned in the project; no third-party imagery, fonts, audio, downloaded binary art or external service introduced. Native platform typography is used at runtime; no font files distributed. Candidate approval is separate from M10 direction approval. Before final icon integration: inspect at 1024, 120, 60 and 32 px, verify no confusing resemblance, rasterize reproducibly to opaque RGB PNG, validate catalog references and simulator build. Keep the source and record approved revision. Launch background integration and screenshot matrix still pending.
