# Player experience narrative — the night run

Status: Proposed creative treatment within the accepted M9–M16 roadmap. The owner reviews the experience, fiction and player-facing choices; technical design and implementation are delegated within accepted scope.

## Accepted product north star — modern arcade, fun first

Owner direction (2026-11-28): Flyby Nighter is an arcade game that takes advantage of modern technology. It should have great visuals and a great user experience, be attractive to the player, and above all be fun. This is the governing product intent, not an optional polish task.

Preserve arcade immediacy: quick entry, responsive controls, readable action, meaningful skill, satisfying feedback and fast retries. Use modern technology to improve these qualities: original high-quality visuals, fluid presentation, expressive sound, adaptive touch/controller input, accessibility, reliable local progress and smooth performance. Do not add complexity simply because technology permits it.

When tradeoffs arise, prefer an enjoyable, clear and satisfying game over feature count, graphical spectacle that obscures danger, elaborate progression, or engineering novelty. Modern does not mean abandoning the arcade identity. A mechanic earns its place by improving player decisions, excitement, mastery or the desire to play again.

For each milestone, playtest the actual experience: what felt satisfying, what was confusing or tedious, whether failure felt fair, whether presentation supported play and whether the player wanted another run. Use concrete observations and voluntary replay as signals, not proof of universal enjoyment or invented metrics. Simplify, rebalance or remove features that do not serve this intent, subject to accepted scope and material product decisions. Technical correctness is necessary, not sufficient.

## The promise

You are a night-run pilot threading a small craft through hostile neon corridors. You survive by reading the environment, choosing when and where to fire, and making quick decisions about unstable power gifts. A run lasts roughly one or two minutes. Failure should make you want to try again immediately, not feel punished by menus or grinding.

The player is the protagonist. The world should imply a larger history without requiring a campaign, dialogue tree or long exposition. Proposed fiction: a network of industrial transit corridors has become dangerous after an unexplained systems breakdown. The pilot undertakes short crossings through increasingly hostile sectors. Machines, damaged infrastructure and unusual energy phenomena tell that story visually. This is an original working premise, not approved final lore; no borrowed names, characters, maps or protected expression.

## The journey, told from the player's perspective

### 1. First contact — I want to fly

I open the game on my phone. A striking silhouette and dark luminous corridor establish its mood before I read anything. The title, a clear Play action and a small route choice are enough to orient me. I can learn by playing, rather than reading a manual. Audio, motion and accessibility settings are available without blocking entry. Returning players can resume their preferred setup.

The first route begins with enough safe space to discover movement and firing. A threat announces itself before attacking. I understand that an obstacle, an enemy projectile and a gift are different things even without relying solely on color. When I take damage, the response explains what happened without obscuring the next threat.

### 2. The first run — I learn the rules through action

The corridor moves, and I must choose where to fly. An enemy pressures me from a different angle; another encounter rewards timing rather than continuous fire. A gift changes my tactical possibilities. I choose whether reaching it is worth the danger. The controls let me express that choice without fighting the phone or covering the important part of the screen.

The route teaches through a sequence of safe introduction, recognizable repetition, combination and climax. Pressure increases, but dangerous situations have a readable cause and a plausible response. My ship and enemy patterns feel consistent enough to learn. The environment is not decoration: it shapes my movement and firing opportunities.

### 3. Failure — I know what to try differently

I misread an attack or take an avoidable risk. Damage is clear; the game gives me a fair opportunity to recover where the accepted rules allow it. If I lose, the result explains the outcome and score in a compact view. Retry is the obvious next action, and I can change route if I prefer. I am not forced to repeat a tutorial, watch an advertisement or pay to continue.

On my next attempt I recognize the pattern, make a better decision and get further. The central emotional loop is curiosity → tension → feedback → understanding → mastery.

### 4. First success — I earned it

I clear the route. The result celebrates completion, shows meaningful performance and compares my result with a compatible personal best. I can understand why a better run scored more. The game invites me to replay for mastery or try another challenge rather than making progression a mandatory chore.

Combat, power and score systems support this feeling: successful positioning and timing matter, combinations are legible, rewards are attributable to my actions, and high scores are not silently mixed across incompatible scoring rules.

### 5. The world opens — every route has a reason to exist

As I explore, the corridors tell different pieces of the same world history through their shapes, machinery, ambient sound and encounters. A route might emphasize tight navigation, another attack timing, another power selection; these are design examples, not final route names or layouts. A boss encounter is an authored culmination of previously learned ideas, with readable phases and a recoverable learning path. I should remember routes for their decisions and atmosphere, not only their colors.

The proposed release contains 6–8 routes and 3–4 boss encounters if quality supports those targets. Introduce new enemy archetypes only when they create distinct decisions. Keep authored runs compact and allow fast retries.

### 6. Returning — I choose my own challenge

I come back for a quick run, a personal best, a medal, a new ship style, a challenge or a longer endless survival session. Difficulty options let me learn or test my mastery without making scores misleading. Unlocks recognize performance and expand choices; they do not make older challenges trivial through permanent power inflation.

My history belongs to me locally. I can play offline, see progress and adjust settings. No account, online leaderboard or telemetry is required for the initial product. The game respects a short free moment: interruptions, resume and controls work predictably.

### 7. The finished experience — I recognize this game

A consistent original visual and sound identity makes each run feel like part of the same world. The music supports tension and release; weapon, danger and reward cues communicate state. On iPhone and iPad the controls and visual hierarchy feel intentional; on macOS keyboard play is equally coherent. The game is responsive, stable and readable across supported devices.

The intended memory after closing the game is: “I know what I could do better next time, and I want another run.”

## Experience traceability

| Experience ID | Player promise | Primary milestones | Observable acceptance |
|---|---|---|---|
| EXP-01 | Start quickly and understand the controls | M9, M10, M13 | First-time player enters a run and discovers movement/fire without external instructions |
| EXP-02 | Read threats and make meaningful decisions | M9, M10 | Player explains a danger cue and demonstrates a counter; automated rule scenarios corroborate behavior |
| EXP-03 | Learn from failure and retry quickly | M9, M13 | Cause of failure and next action are understandable; retry path and lifecycle do not regress |
| EXP-04 | Earn a clear, trustworthy result | M9, M12 | Score components and compatible personal best are understandable and reproducible |
| EXP-05 | Discover memorable routes and bosses | M10, M11, M14 | Players describe distinct route challenges; each encounter has a purposeful role and fair telegraphs |
| EXP-06 | Return for mastery and variety | M12 | Players can choose a meaningful next goal without mandatory grind or accounts |
| EXP-07 | Enjoy a coherent mobile-first experience | M10, M13, M14, M15 | Physical-device playtest, accessibility review, measured performance and audio evidence |
| EXP-08 | Install and play a trustworthy finished game | M15, M16 | Release candidate acceptance, offline play, privacy/support and approved distribution |

## How product discussion works

The narrative is the primary conversation artifact, not a replacement for specs. Before each milestone, present an experience-focused proposal: a short scene or run walkthrough, what changes for the player, why it matters, example choices and feedback, alternative experiences with tradeoffs, and an explicit list of material decisions. Use sketches or prototypes where they clarify a decision; clearly label unimplemented examples. Discuss experience first, not class structure or test internals.

The owner decides the game fantasy, art and audio direction, challenge/fairness philosophy, interaction feel, progression and release boundaries. The implementation agent translates accepted experience into numbered requirements and tests, chooses architecture, refactors, handles CI and routine implementation autonomously. Surface technical questions only when a choice materially changes the player experience, scope, security, privacy, cost, licensing or release risk. Provide a recommendation and plain-language consequences in those cases.

Trace each accepted feature contract to an EXP ID and intent, or explicitly document its supporting engineering purpose. Update the narrative when accepted product decisions change; keep rejected alternatives in decision records where useful. Manual acceptance uses the player's journey alongside technical evidence, never assumes that green CI establishes fun. Collect playtest observations about confusion, unfairness, satisfying decisions, desire to retry and route distinction; do not invent results or turn observations into numeric targets without baseline evidence.

## First product review — M9

Review a single example run end to end, including the initial input discovery, first enemy encounter, a tactical gift, an environmental threat, damage, successful recovery or loss, and the score/retry screen. Decide how directional shooting should feel on touch, how gifts alter decisions, how forgiving damage should be and what behavior deserves a combo. The agent will inspect the current implementation first and present concrete options grounded in existing behavior. No gameplay code is authorized by this document alone.

## M10 playtest observation and proposed next experience

The owner reports the ship and firing feel good, but the apparent environment exceeds the actual movement area and routes are too straight. The proposed M11 experience is piloting through a real passage: approach a bend, choose a safe altitude, fly through a narrowing, emerge into a chamber, dodge an enemy around a wall and anticipate the next opening. Environment shapes must be authoritative navigable geometry rather than decoration. Retain simple input, immediate retries and readable warnings. See [M11 navigation priority](milestones/M11-navigation-priority.md) for the proposed scope; detailed product decisions remain pending.

## Owner-directed M11 audiovisual continuity — 2026-11-30

I enter a living title screen, with subtle movement, ship energy and an original sound atmosphere that immediately tells me where I am. Choosing a route and launching feels like one continuous experience; no compulsory intro. I steer through actual curved passages and chambers. When I acquire a capability, a distinctive sound and visual activation make the moment rewarding, and a continuing ship/weapon/shield state makes its advantage obvious until it expires or is used. The game tells me when that advantage ends. Combat, navigation, success and retry form a coherent rhythm; the most important cues stay readable even muted or with reduced motion. The owner approved putting these improvements in M11, alongside the navigation-first redesign. Final composed soundtrack and expanded audio polish remain M14; basic sound and feedback are not postponed. See [M11 immersive arcade scope](milestones/M11-navigation-priority.md).
