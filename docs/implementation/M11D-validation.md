# M11-D acceptance

Specification: [SPEC-0057](../sdd/specs/SPEC-0057-five-route-flight.md). Max approved the detailed scope on 2026-12-13. No merge, version change or distribution was authorized.

## Automated evidence and limits

On 2026-12-13, `swift test -c release --jobs 6` (Swift 5.10.1, Linux x86-64) passed all 182 platform-eligible tests. This includes twenty complete, replayed new-route runs (five routes × four flight widths). The Nightglass witness caught a wall from the offscreen entry extending into the later return bend; limiting rear padding for rightward entries removed that unintended obstruction. Updated chamber tests check that the firing position is exposed during both warnings' active lanes, with a distinct safe waiting position.

- `ExpansionRouteTests`: all eight entries and the five new production map configurations; left/right/up/down and diagonal samples, compact and extended width anchoring, each new route's clear/replay/retry at all four supported widths. The fixed-tick witness aims/fires at the final chamber, stays alive using normal controls, and does not prove human difficulty.
- `FlightThreatIntegrationTests`: visible warning before Wisp movement and Sluice fan, avoidable damage, Kite front deflection and side counter, Spindle stripe and both endpoints, live resize preservation. The final chamber logs phase and vulnerability separately from playtesting.
- Retain the two original M9 and M11 witnesses, and run Ember Relay's separate Warden witness. Score persistence and selection exercise route and width isolation. CI and Mobile CI on the exact playtest head are the Apple-platform gates; a Linux Swift test cannot verify these builds or the physical devices.

## Physical playtest (pending)

Start on a compact iPhone in portrait and keep the normal controls. One exploratory run per route first; replay just the first confusing or unfair moment.

1. **Signal Quarry:** Can you see the shaft before the scroll changes, and read the dashed rail before the sweep?
2. **Floodlock Basin:** See the fan, choose a side, and try shooting up as the view moves down.
3. **Copper Switchback:** Does leftward movement feel predictable without flipping controls? Try the marked face, then an open side.
4. **Prism Foundry:** In the split channels, distinguish a warning stripe from a live one. Try navigating around it, then break either endpoint. Check that the wisp doesn't trap a ship in recovery.
5. **Nightglass Crown:** Read horizontal then vertical pulse warnings, find the safe area, use the first core opening, and clear the exit. Retry once to check the opening pattern resets.

Repeat one reversal in landscape, rotate during a warning or turn, and spot-check resizing and four-way fire on Mac. Mute once and verify the signals still read. Check one legacy score remains unchanged and a new route retains its own best. Record head, device, OS and what happened; judge whether each place is memorable and whether difficulty feels like better flying rather than tighter reaction time.
