# URBAN LEGACY — Unified Master Development Plan

> **Authoritative rule:** The original A–Z roadmap and sub-phase numbering inside `URBAN_LEGACY_Antigravity_Transfer.zip` (`handoff/UrbanLegacy_PhaseA_MasterChecklist.md`, `TRANSFER_START_HERE.md`, `handoff/START_HERE.md`, and `PHASE_*.md`) are preserved verbatim in order. The 5-part Master Development Plan and 3-block Updated Roadmap **supplement** those phases and assign new requirements/bug fixes to their appropriate original phases without renaming, rearranging, or replacing any phase.

## Project Identity
- **Name:** URBAN LEGACY (`0.10.0` baseline)
- **Engine:** Godot Engine `4.8-stable` (`4.8.stable.official.6b1d9928d`), `gl_compatibility` renderer
- **Target:** Android ARM64 (primary mid-range Android target, incl. Vivo Y17s)
- **Genre:** Realistic 3D Open-World, Action, Adventure, Lifestyle, Sports, and Story
- **World:** Bangladesh-inspired 15 km × 15 km (225 km²) streamed world (Dhaka, Mirpur, Mirpur-2, Dhaka Commerce College, Madhabdi, village, hills, woodland, coast)
- **Baseline Verified Checkpoint:** **Phase I.3A** (re-verified in Godot 4.8 headless on 2026-12-29)
- **Active Next Sub-phase:** **Phase I.3B** (Phase I remains OPEN until lifestyle AI coverage target 65–70% and acceptance gates are evaluated)

## Mandatory Development Rules
1. Maintain one cumulative Godot project; never rebuild from scratch or replace working systems with prototypes.
2. Preserve all 12 character profiles, faces/textures/models/LODs, 200 ordinary shops (600 worker identities), USE fixes, 40 cinematic assets (11 connected, 29 future), and existing saves (`user://mirpur03.cfg`, checksummed via `session11.gd`).
3. Gameplay features must be genuinely playable (not menus/buttons/stubs alone).
4. Optimize without sacrificing gameplay features across LOW, MEDIUM, HIGH, and ULTRA presets.
5. Never claim device FPS, Android test results, or photorealism without actual evidence.
6. Test every sub-phase in Godot before advancing. Keep full handover docs ready for cross-AI transfer (Antigravity ↔ ChatGPT).

## Unified A–Z Roadmap (Original Phases + Supplemental Requirements)

| Phase | Original Scope | Supplemental Requirements & Bug Fixes | Status |
| --- | --- | --- | --- |
| **A** | Project audit, 24 categories, 12 profiles, preserve/upgrade/replace inventory | Re-verify actual checkpoint & docs; audit reported Android bugs | Historical / audited |
| **B** | Godot 4 architecture, save/load, managers | Preserve checksummed `session11.gd` saves & migrate safely | Completed baseline |
| **C** | 15×15 km Bangladesh-inspired map, organic/diagonal roads, flyovers, underpasses, roundabouts | Physical road travel between regions (no teleport default); realistic road environment; railway crossing sync with O | Source built; visual polish pending |
| **D** | Realistic scalable graphics, materials, lighting, day/night, presets (Low/Med/High/Ultra) | Fix High/Ultra bugs, remove cartoon appearance, rendering glitches, preserve good faces | Source built (D/F art rebuild); device/visual gate open |
| **E** | Physical interiors & civic facilities (shops, hospital, bank, court, showroom, workshop, stations, college, hostel, sports) | Restore/verify USE/ENTER/EXIT/DRIVE/RIDE/TALK/BUY/SIT, doors/gates/stairs/lifts, overlapping touch fix | Access Fix pass complete (123 checks); full Android test pending |
| **F** | 12 original character profiles (RAN main, ALIF second major), switching, skills, inventory, cooldowns | Observable gameplay effects for all 12 skills; standalone skill button coordinated with H | Source built; continuous verification |
| **G** | Animations & cinematics (tea, meals, walking, driving, boarding, lift, phone, meetings, sports, story intros/endings, Bengali narration/subtitles, skip/replay) | Coordinate destination cinematics with P and campaign cinematics with W | 11 clips connected; 29 future |
| **H** | Circular minimap, GPS, third-person camera, custom HUD, quick actions, curved HP/armor bars, standalone skill button | Gangstar Vegas-inspired dark full-screen map: pinch zoom, single-finger drag, recenter, waypoints/GPS, icons + pop-up details, gang territories overlay, remove permanent side name list, minimap sync | H.1/H video built; full-screen map upgrade pending |
| **I** | NPC lifestyle, 200 ordinary shops (600 worker IDs), schedules, dialogue, memory, invitations, traffic, vendors, festivals | NPC collision & non-graphic physical reactions; vehicle–NPC reactions; fix unresponsive NPCs; **I.3B:** civilian traffic commuters, platform passengers, spectators, legacy campus scheduling; reach 65–70% sampled outdoor lifestyle AI | **I.3A verified (56.02%); I.3B IN PROGRESS** |
| **J** | Economy, jobs, businesses, bank/ATM, specialized shops, visible items, salon/hair growth, jewellery/gold/diamonds | Dual currency: **TAKA** (normal & expensive incl. supercars/properties) + **LEGACY BOND (LB)** (progression/achievements, exclusive high-tier rewards); no real-money stakes/gambling | Gated behind Phase I |
| **K** | 20–30 vehicle types, cars/motorcycles/buses, wheel steering, handbrake, horn, lights, indicators, condition, ownership, fuel | Fix high-speed driving feel, suspension/grip/acceleration/braking, vehicle camera & speedometer, adjustable motion blur (Off/Low/Medium/High), high-speed streaming lag | Pending (blur/camera bugs logged) |
| **L** | Separate car/bike showrooms, test drives, buy/sell, garages, storage, repair, paint, cosmetics, performance upgrades | Supercars & exclusive LB vehicles; persistent ownership & mods | Pending |
| **M** | 10–15 properties, ads, restaurant meetings, bargaining, viewing, purchase, interiors, upgrades, income; college & 7-floor hostel with lift | Preserve 5000 TK hostel / 2500 TK college monthly fees & functional lift | Pending |
| **N** | Preserve local urban metro independently | Physical entrances, ticket queues, platforms, doors, physical boarding/exit, NPC passengers, announcements, visible Dhaka scenery; no menu-only teleport | Pending (legacy 5-station metro preserved) |
| **O** | Separate tour railway (20+ stops) & island ship itinerary (Saint Martin) | Physical continuous-scenery journeys, functional doors, high-speed train, **railway crossings** (gates, warning lights/sounds, traffic queues, reopen synced with C/I/K) | Pending |
| **P** | Unique Bangladesh destinations (cities, villages, beaches, hills, forests, rivers), hotels, food, wildlife, adventure, hospital | Unique destination intro cinematic after physical arrival & station exit; Bengali narration, subtitles, skip/replay | Pending |
| **Q** | Weather (day-night, rain, fog, storms, floods), NPC shelter, power disruption, optional & automatic recovery, hospital | Regional weather & recovery without requiring player participation | Pending |
| **R** | Fictional non-graphic arcade action, health/armor, wanted system, police NPCs/vehicles, court/bail/jail, switching during custody, military zone | Fix unexpected wanted-star behavior, incomplete pursuit/search/arrest states, police vehicle behavior, persistent consequences | Pending (audit logged) |
| **S** | HPX black-and-gold esports arena, runner/arcade games, tournaments, opponents, spectators, rankings, prizes, trophies | Playable & persistent | Pending |
| **T** | 3D cricket (visible bat/ball, directional batting, shot height/power/timing, bowling, fielding, toss, 2 innings, tournaments) | Preserve working cricket gameplay | Pending |
| **U** | 3D football (larger field, dribbling, passing, curl/finesse, power, team AI, keeper/referee, tournaments) | Preserve working football gameplay | Pending |
| **V** | Smartphone, contacts, calls, messages, NPC social network, property ads, news, sports, festivals, community voting | **Sohan video recording activities** (dance/comedy/gesture animations, framing, recording flow, persistent fictional feed & reactions) | Pending |
| **W** | Replace old missions with 6-chapter, 54-mission campaign; RAN/ALIF shared & individual missions; Bengali dialogue/cinematics; no puzzles/quizzes/memory filler | Physical mission travel; boss/gang identity, story & territory intros; checkpoints, replay; retire old missions at cutover | Design in `story/planning/` |
| **X** | Optimization backlog: **X.1** HUD/skill/map; **X.2** physical travel cleanup; **X.3** armor gear/HUD; **X.4** regional cash & LB; **X.5** Sohan social feed; **X.6** Android/Vivo Y17s optimization | LOD, streaming, texture compression, occlusion culling, pooling, efficient shaders, target stable 30+ FPS mid-range Android | Pending |
| **Y** | Full regression & Android acceptance (FPS, RAM, loading, heat, touch, crashes, save migration, APK install) | All new bug fixes re-verified; truthful test evidence only | Pending |
| **Z** | Final cumulative Godot source ZIP, installable APK, real screenshots, gameplay-footage trailer, full docs | Handover-ready between Antigravity and ChatGPT | Pending |

## Original 24-Category Traceability
`1 W; 2 D; 3 F; 4 J; 5 R; 6 H; 7 H; 8 K/Q; 9 G; 10 X; 11 A/Y; 12 G/W/X; 13 N/O; 14 K; 15 L; 16 M; 17 M; 18 L; 19 R; 20 F/R; 21 P; 22 R/P; 23 I; 24 R.`

## Deferred / Cross-Phase Dependencies
- Full-screen Gangstar Vegas-inspired map (H) syncs with gang territories/bosses (W) and all POI icons (E/J/L/N/O/P/S/T/U).
- Physical metro/train/crossing sync (N/O) depends on road network (C), traffic AI (I), and vehicle physics (K).
- 200 ordinary shops intentionally exclude banks, ATMs, jewellery, car/bike showrooms, garages, and workshops (assigned to J/L).
- Current I.3B work does not advance into J until Phase I acceptance criteria are evaluated.
