# URBAN LEGACY — Phase I.2A, venue NPCs
Base: verified Phase I.1 integrated Godot project, cinematic media retained. I.2A is an incremental checkpoint; Phase I is not fully closed.

## Gameplay
- Four existing venues (Mirpur Market, Madhabdi Bazar, City Mall, River Leaf Restaurant) now have 12 stable named customer identities (3 per venue, only the room being visited is instantiated). Time-based routine includes arrival/absence, browsing, queueing, phone, reading, rest and restaurant meals. Their state is deterministic from clock and identity; it can be calculated while offscreen without allocating distant actors.
- Ten existing clerk positions keep services accessible and animate stocking, writing and serving based on the clock. They are not full independent lifestyle residents. Existing property owner, legacy staff, product stock, service menu and purchase/handover animation preserved.
- Nearby visitor greets player and can be spoken to through the actual world action and HUD. Replies are contextual to venue/activity and persistent; trust increments at most once per game day. Memory survives venue teardown/revisit. Real phone and book props, existing meal pose. Room lifecycle releases actor references. Customer walking uses authored simple aisle targets, not a complete navigation mesh or seated dining simulation.
- Shop interaction has priority over visitor chat, so prior commerce remains usable.
- Fixed first restaurant schedule test by allowing staggered lunchtime from 11:30 rather than noon exactly. Initial interaction regression returned an intermittent ObjectDB shutdown warning; rerun passed without that warning. Earlier logs retained. No new risky activity systems.

## Tests
Godot 4.8 headless runtime; 11 selected suites, **383 passing checks**, including 37 new venue tests. All selected final logs ended OK with no reported errors/warnings. Relevant venue, commerce, interaction and abilities rerun after schedule correction.

| Suite | Passing |
|---|---:|
| campus14 | 38 |
| character_effects_f | 25 |
| cinematic_g | 49 |
| interaction_g | 39 |
| navigation_h | 43 |
| shop23 | 33 |
| social_i | 27 |
| street_ai19 | 49 |
| student_ai18 | 15 |
| venue_i | 37 |
| video_h | 28 |
| **Total** | **383** |

## Remaining
I.2B: actual campus study meetup and NPC-initiated activities; further venue worker lifecycle, transit passenger crowd AI and actor-category census. Geographic route coverage from I.1 is not a whole-game NPC coverage percentage. Complete I prior to J, keeping physical travel-specific requirements in N/O/P.

Actual graphical capture of I.2A and Android FPS/voice testing still pending. The separate 41-second I.1 trailer is an edited development preview with earlier Godot screenshots, actual integrated motion-illustration clips and future destination preview clearly labelled; not a new live gameplay recording. Original previous Sound-generated instrumental soundtrack reused.
