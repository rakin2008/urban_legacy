# URBAN LEGACY — tested E.2.3 → Phase F integration checkpoint
Source: exact UrbanLegacy_E22_Draft.zip → E.2.3 checkpoint → F. Reviewed all 16 nested archives in UrbanLegacy_Master_Integration_Pack.zip. F5 was cumulative; merged only its roster, skills and abilities modules rather than layering duplicate F1–F4 versions. Reworked F5 controller and picker/HUD into the project's existing mobile HUD and authoritative activity callbacks. No standalone project.godot copied.

## Phase F actual gameplay
- 12 original playable models and profiles retained. Two-page touch character roster, per-character levels, ability information, item ownership, persisted selection and cooldown. Switch during free-roam on foot outdoors; blocked while story, inside, mounted, in a job or other incompatible activity. Existing story-driven identity changes remain.
- 20-second active boost / 90-second cooldown, monotonic saved gameplay clock, separate XP, unique event keys, 10,000 XP cap, active state transient on reload. Actual completed gameplay events grant XP rather than UI clicks.
- All 12 distinct gameplay effects tested:
  1. RAN — memory sequence displays more slowly.
  2. ALIF — completed hostel help task earns 20 TK extra.
  3. Tamim — extra knowledge for study/class.
  4. Farabi — completed ordinary delivery reward +25 TK.
  5. Hyper — completed cycle delivery reward +20 TK.
  6. Arnob — new photo post gives 5 creative points.
  7. Jarif — ordinary workshop repair discount 10 TK.
  8. Hanif — table tennis return timing window expanded.
  9. Sinha — selected chess piece gets legal destination hints.
  10. Brishty — rhythm practice timing tolerance increased.
  11. Rashmila — reading gives extra knowledge.
  12. Ummamma — first friendly conversation with a resident per day earns extra bond.
These are fictional gameplay effects, not real-world ability recommendations. Values and balancing are provisional. Actual individual 3D models are the existing cast, not newly sculpted faces/costumes; cinematic animation overhaul comes in G. Ability XP progress applies to the matching channel; all 12 core effects tested.

## Performance and graphics
Preserved existing ACES tone mapping, lighting, weathered materials, scalable rendering presets, streaming and LOD. New products cache reusable mesh/material geometry across visits and limit small shelf prop render range to 19m; tiny props do not cast dynamic shadows. This reduces allocation and shadow workload, without disabling shop catalog/gameplay on Low. Restaurant sign remains visible on Low. Mid-range phone target remains 30fps balanced, higher presets 60fps cap; these are caps, not measured performance. No rendered visual comparison, APK or real Android FPS/thermal test obtained.

## Final Godot 4.8 verification (12 suites, 513 PASS, 0 FAIL)
| Suite | Passing assertions |
|---|---:|
| character_f | 111 |
| character_effects_f | 25 |
| shop23 | 31 |
| student15 | 40 |
| recreation16 | 64 |
| street_ai19 | 49 |
| world11 | 42 |
| session11 | 23 |
| campus14 | 37 |
| tour99 | 38 |
| graphics13 | 31 |
| boundary11 | 22 |
Final log files in evidence/F1. Headless actual scene tests with isolated saves and scripted input; no visual/device test. Initial compile inference issue fixed; first F test job cancellation retained mounted state, test updated to dismount; effect suite initially used wrong hostel level, corrected to actual recreation floor and rerun. No reported script errors or failing assertions in final selected suites. Existing original 27 landmarks retained plus River Leaf restaurant; 15×15km world unchanged. Earlier full E.2.3 report kept in project.

## Integration sequence and outstanding work (not implemented in this checkpoint)
- E.2.3: tested civilian commerce checkpoint; remaining refinement: bespoke realistic product assets, more regional physical storefronts and separate property buildings; later art/asset/venue work remains.
- F: roster/skill/ability functionality checked in merged game. No device/visual acceptance; new cast art and extended animations remain.
- G: 06 cinematic + G portions of 07; actual cinematic scene or video, Bengali narration, skip/replay, existing animation integration. No cinematic update yet.
- H/I: 07 HUD/GPS/camera and civilian NPC social improvements; must combine existing UI and resident memory rather than competing systems.
- J/K/L/M: 08–10 economy/vehicle/property modules; physical venue integration, canonical save keys, distinct buildings, transactions and driving controls. Existing property23 provides independent 12-unit system; avoid double charging.
- N/O/P/Q: 10–12 metro, tours, 22 proposed destinations, weather. No 49-station network, platform queues, destination introductions or dynamic flooding implemented by F. Must place real geometry/routes and preserve old metro/tour systems. Physical arrival/exit and mission travel bridges required.
- R: review 13 for age-appropriate fictional content only.
- S/T/U: 14–15 plus safe relevant 16 sports input; standalone 56-pass prototype is not merged-game evidence.
- V/W: 13/16 festivals, original in-game advertisements, community votes/construction, new non-graphic multi-stage story. No mass copy; the three mission examples are not a full campaign. Integrate sequentially.
Do not mark later phases complete or rely on standalone patch test logs. Preserve this source checkpoint; continue G when next work begins.
