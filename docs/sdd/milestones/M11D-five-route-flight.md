# M11-D: Five-route flight progression
Status: Proposed; detailed scope pending owner approval. Request: December 13, 2026. Depends on the M11-C world-path foundation (PR #12); that route and the two original routes are preserved, not counted among the five.
Intent: EXP-01–05, EXP-07. [Behavior and evidence](../specs/SPEC-0057-five-route-flight.md).

## Player journey
The first new route gives you time to understand a threat. The next uses the same controls in the other direction. By the fifth you should be choosing **where to go, what to shoot, and when**, without a new button or a longer health bar. Each route introduces one enemy behavior by itself before asking the player to read it alongside terrain or a familiar enemy. Working names and tuning are provisional.

| Order | Route and flow | New enemy and counter | Pacing and difficulty step |
| --- | --- | --- | --- |
| 1 | **Signal Quarry**: a pale cut-stone gallery turns into a broad ascent and exits right. | **Rail Wisp**: briefly traces its cross-shaft sweep before moving on that line. Hold in a marked recess, then fire up or across when the lane opens. | One threatening lane at a time. Show the wisp in open space before the shaft. Generous approach and clear recovery after the bend. |
| 2 | **Floodlock Basin**: a turquoise pump gallery drops down a shaft and bends out diagonally. | **Sluice Bloom**: visibly swells, then sends one slow fan along the shaft. Swap sides during the tell and fire back up at its exposed underside. | The threat now reaches along the direction of travel. Teach downward flight first, then ask for a side change before the diagonal exit. Two separate windows, not simultaneous fans. |
| 3 | **Copper Switchback**: copper busways guide a leftward gallery into a climbing diagonal and back to the right via two readable bends. | **Mirror Kite**: turns a marked guard toward one cardinal face and commits until the guard drops. Get to the open face or wait out the cycle; a guarded hit gives an unmistakable deflection cue. | Horizontal reversal without reversing controls. A familiar wisp then encourages a flank, but does not erase the wait-and-dodge option. |
| 4 | **Prism Foundry**: ceramic heat shields divide a descent into two offset channels before a diagonal climb rejoins them. | **Spindle Pair**: linked machines project a warning stripe, then briefly energize only the stripe between them. Use the alternate lane or shoot either endpoint to break it. | First planned overlap: one familiar kite can demand attention during the link warning. One visible escape lane remains usable, including after taking a hit. |
| 5 | **Nightglass Crown**: a dark observatory combines a climb, a leftward gallery and a diagonal descent into an open final chamber. | **Crown Loom**: a machine projects sequential lane patterns, with a visible reset and exposed core between sequences. Read the safe wedge, reposition, then aim toward the opening. | Remixes earlier enemy counters on approach. In the chamber, difficulty comes from sequencing and choosing a firing angle, not more HP, overlapping unavoidable attacks or longer waiting. Short quiet exit. |

## Choices reflected in this proposal
- Five additional routes, all selectable for practice; the route selector presents them in progression order, without mandatory unlocks. Preserve the original three and their records.
- Screen-relative four-way fire and movement stay familiar. Add turn/exit cues and correct reverse/down presentation as needed. No rotating camera, extra control gesture, or second simulation engine.
- Prefer one genuinely new signature enemy per route and selective earlier-enemy combinations over five boss fights. Only the final set piece needs a short chamber hold; it reuses the existing encounter lifecycle.
- Distinct original solid-edge materials and compact route ambience using the existing audio system, not production soundtrack work. No external assets or services, release/version change, monetization, or merge authorization.
- If an authored layout cannot offer a fair response in compact portrait, simplify the layout or stagger threats. Do not trade away reaction time for spectacle.
