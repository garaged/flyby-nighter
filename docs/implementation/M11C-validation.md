# M11-C acceptance

Use the PR head that passed CI and Mobile CI. Record the commit, device, OS,
orientation and result for each check. Leave untested checks open.

| Check | Expected observation |
| --- | --- |
| Route selection | All three routes are reachable through arrows on Mac and side taps on iPhone or iPad. |
| Ember Relay traversal | The gallery turns into the shaft, both shaft lanes are usable, and the diagonal junction leads to the chamber. |
| Terrain and aiming | The basalt boundary matches collisions and blocks shots. Movement and firing remain screen relative through turns. |
| Enemies | The wall sentry announces its shot, the shaft ambusher bursts across the lane, and the carrier shield blocks frontal fire while lit. |
| Warden | Each danger lane is signaled before it becomes harmful. The open core accepts hits, clearing it resumes scrolling, and retry resets the encounter. |
| Presentation | The basalt texture remains anchored through turns, the new music sits below gameplay cues, and pause, resume and mute behave as expected. |
| Adaptive play | Check portrait, landscape and resizing mid-run without moving active objects or producing hidden hazards. |
| Compatibility | Finish Neon Rift and Glass Tide and verify route and width records remain separate, including Ember Relay. |

Physical device evidence is pending. Automated traversal and encounter tests
are supporting evidence for this matrix.
