# M10 original asset provenance and review

Status: Owner approved proceeding with shown visual candidates on 2026-11-28; final in-game visual acceptance remains pending. No public release.

| Source | Origin | Role | Status |
|---|---|---|---|
| Sources/FlybyNighterSpriteKit/ArcadeEntityArt.swift | Original project-authored procedural vector geometry, AI-assisted; no external reference assets used | Player, enemy, gift, hazard and projectile art | Integrated in draft |
| Sources/FlybyNighterSpriteKit/RouteBackdropNode.swift | Original project-authored procedural industrial/glass geometry, AI-assisted | Route environments | Integrated in draft |
| docs/art/M10-icon-candidate.svg | Original project-authored SVG, AI-assisted, derived from the shown ship silhouette; approved to proceed in conversation | Text-free square icon master | Source retained; explicit width/height added without changing geometry |
| Apps/FlybyNighterMobile/Assets.xcassets/AppIcon.appiconset/AppIcon.png | Native macOS SVG render via sips; flattened with public CoreGraphics/ImageIO to opaque sRGB PNG | Mobile app icon | Checked in; 1024×1024, 8-bit RGB, no alpha |
| Apps/FlybyNighterMobile/LaunchScreen.storyboard | Original minimal launch surface matching night palette | Native launch background | Integrated |

Raster generation: Mobile CI run 46218608308, job 141208174925, commit 12cc1b882340cdb5f9f702ff8f7566598e223764; build and icon export passed. Exact PNG bytes retrieved via the GitHub connector from the temporary handoff output, SHA-256 matched to runner output and PNG IHDR checked before creating Git blob db3a07285b6c4be746c6dbc6051d6eeb04070749. SHA-256: `496065b4f20991c9a0bcf02c31c1b5605a04dd3e0b43b48154c6b05f66c1613e`. The temporary build-time generator and log transfer have been removed from ordinary builds. The source and optional native export helpers remain; no network or third-party runtime dependency.

To regenerate deliberately on macOS:

```bash
bash scripts/art/export-icon.sh docs/art/M10-icon-candidate.svg /tmp/FlybyNighter-AppIcon.png
```

Review actual artwork and small-size legibility before replacing the checked-in raster; exporter versions can produce different bytes. Update the checksum only after intentional approved art replacement. `make validate-art` checks the committed checksum, PNG dimensions, color type and absence of alpha. It does not need to regenerate the icon. Native platform typography only; no font files distributed. No third-party images, external asset services or downloaded art. Final actual-device appearance, icon sizing and launch screenshot evidence remain pending.


## November 30 visual refinement

Original atmosphere gradient is generated locally using CoreGraphics; modular machinery, support, conduit and glass facet shapes remain project-authored AI-assisted vector geometry. Title route card and hero composition reuse the original ship and semantic palette. No external imagery or new binary assets. In-game appearance still requires owner review.

## M11 route material refinement

`Sources/FlybyNighterSpriteKit/TerrainMaterial.swift` defines original AI-assisted industrial plating and fractured mineral patterns rendered locally with CoreGraphics. No external reference images or downloaded textures. Two small cached textures, world-aligned bounded tile layer clipped to authoritative cave paths, and static obstacle texture fills. Gate warnings and collision silhouettes remain unchanged. Actual device readability and performance require playtest.
