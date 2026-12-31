# URBAN LEGACY — Phase H.1 integrated checkpoint
Base: UrbanLegacy_PhaseG2_Integrated_Godot.zip / matching G2 project. Master Integration Pack G/H/I draft's circular minimap, GPS and quick-action concepts were adapted into the actual mobile HUD; no second competing Control or project copied. Source files from G2 retained. No I or later gameplay module has been merged in this checkpoint.

## Implemented in Godot
- Circular in-game outdoor minimap, vector road geometry sampled from the actual warped 15×15km layout, diagonal/arterial curves, landmark and metro points, existing local NPC and parked-vehicle markers, compass, player heading, clipped route and goal marker. Default heading-up, optional north-up. Indoor existing venue/floor/door UI preserved.
- One navigation controller shared by minimap and large map. Select a landmark, touch the map canvas, drag local view, toggle full map/local, recenter and clear. Manual waypoint persists through the actual checksummed inventory save. When no manual waypoint is set, eligible existing story/job/social mission destination restores automatic route. Map route placement does not teleport the player; original legacy quick-travel and story GO controls remain separate until physical-travel migration in N/W. The route uses existing layout11.map_route, an approximate authored grid/warped-road path, not a traffic-aware turn-by-turn navigation solver.
- Overview is a 1024×1024 original painted map texture generated from the actual Godot layout export. Static overview becomes one texture draw rather than thousands of road/terrain drawing operations per frame. Live pins/route/player remain dynamic. Local minimap roads are cached by logical cell with a hard limit of 1800 endpoints; GPS rebuilt on 24m quantization or target change rather than each frame. Long world route tested; no fresh mid-range device FPS benchmark.
- Contextual quick actions with mode/proximity validation and existing City Options retained. Existing character/shop/vehicle state services used. No additional unsafe or crime-specific quick actions created. Context hides phone/character selection while driving.
- Mobile controls: wheel steering default (touch drag), optional previous left/right arrows, independent simultaneous gas/steering touches, release cleanup, button sizing 85/100/115%; existing draggable custom HUD positions persist. Near/normal/wide collision-aware third-person camera presets and recenter control. Existing phone camera and cinematic modes remain separate; existing graphics quality presets unchanged.
- Fixes found while working: test initially checked map UI immediately after a mode change (pieces are populated on next draw); adjusted to test rendered touch state. Test's inferred variant type made explicit. Previous intermittent audio/resource teardown warnings removed from final selected vehicle/interaction runs by stopping physics/audio before quitting. All final chosen runtime logs passed without assertion failure, script error or engine warning.

## Latest story and arrival requirements (design only)
- Updated W requirements with user's explicit AI-video intro for chapter, area and individual missions, including fictional boss and rival team introductions, distinct abilities/difficulty, Bengali narration/subtitles, skip/replay, mission closing sequences. New area intro only after valid physical arrival; rail and ship exit contracts separate. Previous Saint Martin ship itinerary retained.
- Added story/planning/area_encounter_cinematics_design.json: 6 distinct chapter storyboards, 23 area storyboard and independent fictional arcade rival challenge records (22 rail destinations + boat-only Saint Martin), original fictional rivals and stylized fantasy abilities, and 18 optional chapter/mission encounter designs linked to 54 newly authored W mission outlines. This is a discretionary design count, not a user mandated number. User wants many boss/team challenges; original draft campaign's 218 base objective descriptions retained and extra encounter metadata is design-only.
- No AI-generated video, area encounter, full new campaign, or ship gameplay has been implemented by H. Original legacy 54 episodes remain historical playable baseline until W cutover. Do not equate storyboard records with playable missions. Drafts are not achievements. Chapters and venues still need actual scene/quest integration, original/authorized audiovisual media, AI opponents, persistence and tests in their relevant phases. Existing G in-engine cinematic remains distinct from separate generated video.

## Godot runtime gate
Godot 4.8 headless main-scene tests and isolated saves. 43 new H assertions cover circular projection/clipping, route creation without teleport, local/full map, pan/tap, route caching and world-scale distance, original overview resource, mode/state restoration, saved waypoint file, context quick actions, touch controls and custom HUD settings. Automated regression of 14 selected prior suites. Final logs in evidence/H1 plus separate design-integrity results. Asset texture inspected directly, not a rendered game screenshot. No visual game/Android acceptance or APK exported.

| Suite | Passing assertions |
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
| street_ai19 | 49 |
| student15 | 40 |
| vehicle_g | 32 |
| world11 | 42 |
| **Total** | **641** |


## Remaining phase gates
- G device/audio/visual QA, advanced animation polish, actual AI video media and all new chapter/arrival hooks still depend on O/P/W. H full visual/Android QA remains pending (headless tests are not visual/device tests). GPS is approximate; no traffic-aware rerouting. Legacy travel buttons remain distinct from new GPS, remove/replace as appropriate in the required physical travel phase.
- I next: expand autonomous NPC coverage, actual invitations/travel, daily schedules, dialogue and persistent memories. Measure real active NPC coverage; 65–70% is target, not measured success. J/K/L/M economy, ownership and unique regional physical shops, garages, workshops, showrooms and properties; N urban metro and physical mission travel; O/P intercity travel, 22 rail destinations, separate Saint Martin ship journey, scenery; Q dynamic weather/recovery; R/S/T/U/V/W age-appropriate rivals, esports, sports, events/social and complete new playable story; X/Y/Z device optimization, QA and deliverables. Do not skip or mark complete prematurely.
