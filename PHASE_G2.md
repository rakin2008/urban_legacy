# URBAN LEGACY — Phase G.2 tested checkpoint
Base: UrbanLegacy_PhaseG1_Integrated_Godot.zip / corresponding G1 project. G1 preserved. No other phase source was merged. This checkpoint extends G personal vehicle animation and locks the new-story and Saint Martin planning requirements. It does not mark W, O or P as implemented.

## Actual merged Godot functionality
- Offline door-baking tool splits the original vertex-painted meshes into existing body and independently hinged driver's-side panel, preserving normals, colours, wheel data and original closed asset. 13 models baked: car0–car3, storm, rosso, eclipse, SUV, pickup, van, medic, bus and truck. Door body assets load only on first use, the temporary door node exists only during animation and the original shared mesh is restored after exit/skip. Normal traffic receives no new animated door nodes.
- For existing parked personal vehicles, the proximity-driven boarding path requires approaching the door, uses a side camera, gradual body step/crouch/sit pose and opening/closing door, locks control during the 1.8-second animation, then returns to driving. Actual dismount animates from seat to the available exterior point. Bike mount uses the same body transition without a door. Skip/force and original programmatic mount paths restore coherent state. Damaged/unsupported mesh or blocked side keeps safe existing fallback; no animation added to the legacy AI-traffic acquisition branch. Existing car economy remains scheduled for K/L.
- Fixed pre-existing seated-state interception of the normal driving EXIT action. Fixed one GDScript type-inference compile error in transition camera ray query. Initial runtime exit check caught the seated interception; subsequent selected runs passed. Earlier G1 cinematic, tea, payments, lift and other tested systems preserved.
- Body motion is procedural rather than hand-authored mocap/IK, and visual fidelity/hand-to-door contact, passenger doors and full fleet motion remain to be evaluated visually. 13 geometry resources were loaded/checked; gameplay entry/exit tests used the parked default car and bike, not a full visual approval of every vehicle. No additional Android APK or real-phone performance measurement.
- Added Saint Martin introduction record (three Bengali cues) to cinematic catalog, separate from 22 land/train destination records. It is an authored content record, not playable island or ship implementation.

## New campaign — separate W design, NOT playable
- Read recovered Phase A master checklist and Master Integration Pack handoff. They place new missions in Phase W, no old puzzles, individual and joint story arcs, 12 backgrounds, Bengali dialogue and intro/end cinematics. The actual old 54 episodes remain only as the current project's historical baseline until W can replace them. Do not present them as a rebuilt campaign.
- story/planning/campaign_w_design.json contains 54 newly written, distinctly titled proposed missions across 6 chapters (54 is a deliberate parity with the prior campaign count, not a new user-specified count), 218 ordered objective descriptions, all 12 playable characters leading missions, unique Bengali mission openings/endings, chapter intro cue sets and endings, fictional rivals and safe adventure/sport/community narratives. All mission goals are design descriptions rather than verified playable objective event IDs.
- The design validator checks 54 unique new titles with no exact old title match, 12 leads, support roster, four or more objectives, distinct opening and ending lines, chapter cinematics, no named puzzle/quiz objectives, boat transfer and return. All 13 authoring integrity checks passed. These do not count as Godot gameplay checks.
- story/planning/CAMPAIGN_W_REQUIREMENTS.md explicitly records the W cutover gate and the latest Saint Martin request: separate train to Cox's Bazar, walking to ship terminal, ship ticket, crowds/queues, scheduled departure and missed-ship rebooking, 3–4 accessible decks, sea view, NPC activity, island pier intro, island missions and return ship ticket. Ship, station/port and island integration belong to O/P. No new travel or mission gameplay claimed.

## Godot automated regression (actual main scene)
Godot 4.8 headless isolated-save runs on the current project. Selected runtime checks, not visual or device validation. Final log files under evidence/G2. Final logs: no failed assertions, script errors or engine warnings reported in the selected runs.

| Suite | Passing assertions |
|---|---:|
| boundary11 | 22 |
| campus14 | 38 |
| character_effects_f | 25 |
| character_f | 111 |
| cinematic_g | 49 |
| graphics13 | 31 |
| interaction_g | 39 |
| recreation16 | 64 |
| session11 | 23 |
| shop23 | 33 |
| street_ai19 | 49 |
| student15 | 40 |
| vehicle_g | 32 |
| world11 | 42 |
| **Total** | **598** |


## Gate and next checkpoint
- G: actual animations/cinematics checked for the integrated subset. Visual verification could not be performed: local display server startup failed. Android Bengali TTS and Android device acceptance also remain unverified. Chapter endings for the new story depend on W mission integration. Arrival intro records for 22 rail destinations and boat-only island must be bound to actual O/P travel exits. Realistic door pose polish and remaining custom animations/visual acceptance remain pending; no later phase claimed completed.
- H/I next after relevant G fixes/acceptance: circular minimap, GPS, quick action, HUD/camera, autonomous resident NPC routines and measurement of coverage.
- J/K/L/M: full economy, regional car/bike showrooms/workshops/garages, catalogue and ownership, physical store/property systems.
- N/O/P/Q: metro and independent intercity touring, original/authorized scenery, 22 rail destination environments plus Saint Martin boat extension, storm/flood recovery.
- R/S/T/U/V/W: age-appropriate fictional conflicts, original sports and esports, events, phone feed, voting and fully playable replacement campaign. New mission design is ready for review, not integrated as gameplay.
- X/Y/Z: actual Android optimization and device testing, full regression, deliverable APK and verified media. Preserve old checklist and project source.
