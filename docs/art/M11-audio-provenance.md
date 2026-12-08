# M11 synthesized audio provenance

The M11 sound effects and ambient beds are synthesized locally from source in
`Sources/FlybyNighterSpriteKit/PlaceholderAudioPlayer.swift` and
`Sources/FlybyNighterCore/AmbientBed.swift`. They are original project-authored
waveforms, not samples from a third party. No runtime download or third-party
asset is involved.

The current ambient beds are temporary four-second periodic sine/harmonic
loops. They require device listening and lifecycle verification, and do not
represent the final composed soundtrack planned for M14.

M11 adds cached synthesized launch, weapon-mode, expiry and shield cues, a
bounded concurrent voice pool, independent mixer levels and a two-slot ambient
crossfade. These remain project-authored signals, not recorded samples.

## Original music refinement

Owner requested actual title music and simpler gameplay music. `Sources/FlybyNighterCore/ArcadeMusic.swift` contains original AI-assisted note sequences, rhythms, chord progressions and synthesis. No external melody, samples, artist imitation, service or license dependency. Rendered PCM is cached locally in memory on a dedicated worker; no bundled recordings or network calls. Previous drone synthesis retained only as a historical regression fixture, not used by the music playback path. Final musical quality requires listening acceptance; M14 remains available for richer production.
