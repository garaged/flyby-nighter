# M11 — proposed navigation-first scope refinement

Status: Proposed for product acceptance after M10 closure. Owner feedback 2026-11-30 motivates this priority, not approval of exact mechanics. M11 formal spec IDs allocated when main and detailed scope are reviewed.

## Intent

The player should feel they are flying through a physical place rather than a small rectangle over a scrolling background. Preserve arcade immediacy, optional directional aim and fast retries.

## Proposed player journey

Start in a wide chamber with space to maneuver. See the first sloping ceiling and floor early enough to steer into the opening. Follow the path as it climbs, dives and narrows; emerge into a wider chamber where enemies attack from different directions. A central rock or machine structure offers an upper or lower path that rejoins. Read an approaching gate while choosing the next gap. Finish with a distinctive navigation/combat climax. The camera follows the route smoothly, not the aim or device orientation. No mandatory backtracking, map management or confusing dead ends in this first version.

## M11-A — flight space and actual topology, before content expansion

- Characterize viewport, player bounds, spawn/despawn and projectile clipping. The M10 400x600 field scaled uniformly into the window, and default center bounds x=48...320, leave much of wide view non-playable. Replace the fixed portrait field assumption with a coherent logical camera/viewport contract; support wide screens naturally, portrait without unfair loss of visibility. No nonuniform stretching or purely cosmetic expansion. Use target-device measurements and actual screenshots to choose the safe playable fraction and ship size.
- World-space authored path geometry: continuous floor/ceiling profiles, ramps, variable widths, chambers and optional split/rejoin obstacles. Render and collide from the same authoritative geometry. Decoration remains clearly separate. Start with continuous forward auto-scroll; literal reverse or free maze exploration is not assumed. Do not add arbitrary camera rotations.
- Define collision and recovery (wall contact, slide versus damage, invulnerability, safe recovery location), reaction-distance and reachability constraints before implementation. Recommended initial model: wall contact causes readable damage with escape/recovery rather than instant death; exact behavior requires acceptance. Maintain player radius clearance and safe maneuvering under supported speed/input.
- Align spawns, pickups, gates, projectiles and telegraph visibility with actual corridor and camera bounds; no invisible walls or unavoidable enemy/hazard combinations. Avoid gaps that require controls beyond accepted capability.
- Use a reusable route grammar and deterministic validation: continuous clearance including ship radius, connected passage, kinematic reachability, full route witnesses at production ticks, wall/projectile intersection and collision order, pause/restart, resize/input conversion and mobile/desktop fairness. Compare score rules/content compatibility; preserve historical records under appropriate namespace if gameplay changes.
- Retrofit Neon Rift and Glass Tide as the first two representative routes with distinct traversal styles. Review both through playable vertical slices before adding more routes or bosses.

## M11-B — content and bosses

After the navigation foundation is accepted, expand route variety, enemy archetypes and boss encounters using the new geometry. Retain roadmap targets of 6–8 routes, 3–4 bosses and 8–12 enemy archetypes as aspirational, not a quota. Prefer genuinely different routes to numerous recolors. Reassess scope if navigation quality requires more effort.

## Gates

M10 visual correction remains separate; do not introduce actual collision geometry in a decorative renderer. One coherent M11 branch/PR after M10 merge, with detailed specs accepted before mechanics implementation. Test-first deterministic core, full regression and physical playtest, including measured movement space, readable ship size, navigation fairness and enjoyment. No public distribution, final music or meta progression.
