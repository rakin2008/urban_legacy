# URBAN LEGACY — Phase G integration checkpoint
Base: Phase F integrated Godot project, using the Master Integration Pack 06 cinematic and 07 interaction parts. The original project's existing 3D stage, 54 mission openings, 12 character rigs, HUD, shops, hostel, metro and save service were extended rather than replaced. H/I or later source modules have not been merged yet.

## Actual changes tested in Godot 4.8
- Six distinct chapter intros, with three Bengali cues each, three camera shots, original live 3D character models and a chapter-specific civilian supporting role where cast size permits. Existing 54 mission opening sequences remain. Intro on first view, optional skip to the mission opening, seen-state saved via existing inventory save system, chapter journal replay without changing active mission. New narration calls existing Bengali Android TTS when available; subtitles do not depend on TTS. No newly recorded voice tracks, no copyrighted video/music added.
- Metro station introduction on real station departure through the exit after a ticketed metro journey, not simply entering a station. Seen once per existing station; normal visits do not trigger. Corrected an existing loading transition interaction which otherwise immediately closed the new cinematic. Five existing station IDs supported. Added 22 authored intercity destination intro records (three unique/localized cues each); they are content records only. Physical intercity station geometry, rail integration, landscape views, local adventure gameplay and actual exit triggers for these 22 locations remain part of later world/rail phases. Do not count them as playable destinations.
- Integrated nine timed pose clips from G2 into actual existing human bone rig, with interpolation, cancellation, and neutral restoration. Connected tea vendor preparation, serving and drinking; shop buyer/clerk handover plus change and product delivery; fruit/food use; phone opening/call; lift journey; friendly conversation opening; transit cabin and non-forced vehicle exit. Existing prop meshes and rig used. Existing driver/swimming poses take priority. No new vehicle door rig, no full-body custom vehicle entry animation, no new bespoke motion capture, no expanded population-wide animation coverage.
- Existing 15×15 km map, visual presets, number of products/characters and fees unchanged. Per-human timeline is idle when no gesture is running; cinematic uses bounded existing actor models and a single fill light. No fresh device FPS or visual benchmark; no APK exported.

## Godot test evidence
Headless tests on main scene, isolated saves, with real ticket purchase/boarding/arrival/door transition, 3D stage, cue changes, skip/replay, actual rig sampling and tea, shop and lift interactions. Final suite logs in evidence/G1. No failed assertions or script errors in the final selected suite runs. These are automated logic/runtime checks, not visual acceptance or Android QA.

| Suite | Passing assertions |
|---|---:|
| boundary11 | 22 |
| campus14 | 38 |
| character_effects_f | 25 |
| character_f | 111 |
| cinematic_g | 48 |
| graphics13 | 31 |
| interaction_g | 39 |
| recreation16 | 64 |
| session11 | 23 |
| shop23 | 33 |
| street_ai19 | 49 |
| student15 | 40 |
| world11 | 42 |
| **Total** | **565** |


## Remaining main plan / phase gate
- G: Chapter/replay and interaction integration checked; new destination introductions depend on the full rail network. Remaining visual acceptance and Bengali TTS on a real Android device, richer environment-specific motion, vehicle doors and full-body entry animations. Source for destination intros must be connected at actual intercity exits later. G checkpoint does not mean all cinematic/animation requirements are done.
- H/I: Minimap/GPS/camera/quick actions, resident NPC independent life and social behavior, actual coverage measurement on active chunks. Retain original controls.
- J/K/L/M: distinct regional showrooms, garages, workshops, separate shops, vehicle and property catalog, physically approachable vendors and property owners, negotiation and transactions, driving controls. Keep existing E commerce and F character data.
- N/O/P/Q: urban metro expansion including free boarding/exit as specified for the new metro, queues/crowds, independently ticketed intercity touring with 20+ stops and 15-second segments, authentic destination scenery and unique activities, environmental events and recovery; preserve old working urban metro and connect authored G intro records. No copied footage without suitable rights.
- R: age-appropriate fictional story conflicts and rival characters only.
- S/T/U: original esports minigames, cricket batting/bowling and football tournaments, improved inputs and opponent AI.
- V/W: festivals, original in-game ads and announcements, community voting, visible world changes and new multi-stage mission campaign. Draft story examples do not constitute a complete story.
- X–Z: reconcile remaining original master checklist; final visual optimization, full regression and Android export/device QA. Do not claim final phase definitions or requirements have been exhausted before matching the actual master plan.
