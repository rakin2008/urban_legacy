# URBAN LEGACY — Phase I.1 social AI integrated checkpoint

Base: H cinematic checkpoint (itself based on H.1). The 40 rendered cinematic clips and previous features remain in this full project. No later phase is merged.

## Integrated gameplay
- Stable procedural street residents retain their independent routines, hunger/fatigue, walking, phone/reading/eating poses and remembered conversations. Existing legacy relationship score and Social special ability remain; added independent per-day trust and dialogue count. Legacy memory migrates by using the existing relationship score as initial trust. Campus residents now remember the most recent reply and daily trust separately from old bond/social behavior.
- Nearby resident invitations: at trust 2 or more, a free resident can accept an optional neighbourhood walk. Busy/low-trust/remote residents cannot start a walk. The NPC moves toward a point on its existing validated sidewalk route, is labelled WALK and has a distance HUD with explicit cancel button. The player must reach the same point; NPC's arrival alone does not complete it. No teleport or automatic completion.
- A single active invitation persists in actual checksummed inventory. Completion increments trust, bond and completion count, offers existing social skill activity where eligible, and is limited per resident/day. Cancellation and time expiry clear the plan. Future group long-distance invitations belong to the physical travel phases O/P.
- Regression discovered: the first daily cap inadvertently changed existing Social special ability/bond progression. Fixed by keeping old relationship score distinct from daily trust. Four relevant suites re-run successfully, with original failing log retained.

## NPC coverage evidence
World census: 22,390 of 22,500 logical 100m cells (99.51%) have at least one eligible street resident route; 67,420 possible procedural identities (not concurrently loaded). All five regions represented. 20 outdoor pedestrian avatar slots are managed by street resident AI (Low caps nearby rendered residents at 9); 8 campus individuals use needs/schedules. 16 driver slots have existing traffic behavior, not full independent resident lifestyle. The whole-game 65–70% NPC AI population coverage has **not** been established: venue workers, transit passengers, visitors and other categories still need census/integration. Do not confuse geographical route coverage with NPC percentage.

## Runtime gate
Godot 4.8 headless, isolated saves. 18 runtime suites, **711 passing assertions**, plus 3 map-census checks. The selected final logs have zero assertion failures or script errors. Four suites re-run after the trust regression fix; unrelated full regression suites ran earlier in this checkpoint.

| Suite | Pass |
|---|---:|
| boundary11 | 22 |
| campus14 | 38 |
| character_effects_f | 25 |
| character_f | 111 |
| cinematic_g | 49 |
| graphics13 | 31 |
| interaction_g | 39 |
| navigation_h | 43 |
| recreation16 | 64 |
| session11 | 23 |
| shop23 | 33 |
| social_i | 27 |
| street_ai19 | 49 |
| student15 | 40 |
| student_ai18 | 15 |
| vehicle_g | 32 |
| video_h | 28 |
| world11 | 42 |
| **Total** | **711** |

## Remaining
- I.2: broader NPC population lifecycle across venues/transport, valid campus study meetups, richer NPC-initiated invitations, verify proportion by actor category. I is not fully closed. Keep phase order; travel-specific group invites require physical travel implementation.
- H media: 40 stylized original motion-illustration videos, 11 actually connected to legacy chapter/metro; 29 for future destinations/new W chapters. No full-motion photoreal AI model was available. New mission openings/endings, chapter endings, actual tour triggers and realistic scenery still depend on later corresponding phases. Voice currently depends on Bengali Android text-to-speech, not newly recorded narration.
- Android rendering, device FPS and exported APK remain untested; no claim of visual/device acceptance.
