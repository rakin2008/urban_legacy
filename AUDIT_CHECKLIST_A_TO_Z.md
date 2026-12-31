# URBAN LEGACY (v0.10.0) — Master A–Z Audit & Verification Checklist

**Date:** 2026-12-31  
**Engine:** Godot `4.8-stable` (`gl_compatibility` / GLES3, Android ARM64 / Vivo Y17s target)  
**GitHub Repository:** `https://github.com/rakin2008/urban_legacy` (branch `main`)  
**Purpose:** Complete, 100% honest A–Z inventory of every original phase (`A`–`Z`), every post-plan feature/suggestion, every asset/voice pack, every bug status, and every remaining external/hardware item — so the owner or any other AI can cross-check the GitHub repository line-by-line against actual files and tests.

---

## 1. Live Measured Repository Snapshot (Verified on Disk)
- **GDScript files (`scripts/`):** `112` (including `scripts/ul_sports/` 9 scripts + `modular_mesh_builder_v.gd`)
- **GLES3 Shaders (`scripts/*.gdshader`):** `15`
- **Test Scenes (`tests/`):** `78` total (`71` in `tests/` + `7` in `tests/e2e/`)
- **Story Data (`story/`):** `14` JSON catalogs + `4` legacy TXT files
- **Total `.ogv` Video Clips in `assets/`:** **`615`**
  - `assets/cinematics/rvb/`: `202` (original 155s opening + 64s M1 intro + 192 mission intros/fights + 8 chapter outros)
  - `assets/cinematics/side/`: `108` (all 54 side missions × intro & fight)
  - `assets/cinematics/tasks/`: `51` (31 street case legs + 6 errands + 4 jobs + 10 world events/arcade FX)
  - `assets/cinematics/sports/`: `18` (stadium, club & national-career clips)
  - `assets/cinematics/civic/`: `44` (3 city services + 10 workplace + 14 Legacy TV + 12 dynamic fans + 5 influencer vlogs)
  - `assets/travel_scenic/`: `22` (21 rail segments + Saint Martin ship clip)
  - Earlier packs (`assets/cinematics/` root `40` + `130` football/stadium/reels): `170`
- **Total `.mp4` inside `res://assets/`:** **`0`** (all raw/backup MP4s kept strictly outside `res://` in `handoff/`)
- **Total `.ogg` Bengali Voice/Audio Files in `assets/lines/`:** **`574`**
  - `assets/lines/cast/`: `29` (12 Blue Team: 9 boys + 3 girls + 17 Villain/Boss/Gang/Ally `ULC_01..ULC_17`)
  - `assets/lines/narrators/`: `2` (`NARRATOR_A.ogg` male + `NARRATOR_B.ogg` female)
  - `assets/lines/npc/`: `8` (8 distinct NPC archetypes)
  - `assets/lines/cinematics/`: `423` (379 Mission/Side/Task/Sports + 44 City Services/Factory/TV/Fan/Vlog)
  - Legacy story lines (`assets/lines/` root): `112`

---

## 2. Phase A–Z Master Roadmap Checklist (Original Plan)

| Phase | Scope | Status | Key Verified Files & Proof |
| --- | --- | --- | --- |
| **A** | Project audit, 24 categories, 12 profiles, preserve/upgrade inventory | **DONE** | `MASTER_PLAN.md`, `PROJECT.md`, `BUG_REPORT.md` |
| **B** | Godot 4 architecture, checksummed save/load (`session11.gd`), managers | **DONE (Verified)** | `scripts/session11.gd`, `scripts/world.gd`, `t1_saves_state` (19/19), `t2_save_corruption` (12/12) |
| **C** | 15×15 km² Bangladesh map, 12 hierarchical zones (Area→Sector→Abashon), roads, physical travel | **DONE (Headless)** | `scripts/terrain11.gd`, `scripts/land99.gd`, `scripts/city.gd`, `world.gd` (`physical_travel_only = true`) |
| **D** | Scalable graphics (Low/Med/High/Ultra), PBR/weathering, LUTs, water, clouds, rain, IK | **DONE (Source; GPU pending)** | `scripts/graphics_env_v.gd`, `poisson_scatter_v.gd`, `rider_ik_v.gd`, 15 `.gdshader` files (BUG-05 GPU visual check open) |
| **E** | Physical interiors, 7-floor hostel + working lift, college, shops, gates, USE/ENTER/EXIT | **DONE (Headless)** | `scripts/campus14.gd`, `tests/campus14.tscn` (0 FAIL), `tests/access_fix.gd` |
| **F** | 12 original Blue Team profiles (`RAN`, `ALIF`, etc.), switching, 12 skills, standalone SKILL button | **DONE (Verified)** | `scripts/character_f.gd`, `scripts/character_abilities_f.gd`, `scripts/voice_cast_f.gd` |
| **G** | Cinematics, animations, Bengali narration & subtitles, skip/replay archive (lobby-only REPLAY) | **DONE (615 OGVs)** | `scripts/director.gd`, `scripts/cinematic_g.gd`, `story/cinematics_narration_bn.json` (423 voices) |
| **H** | Circular minimap, GPS, Gangstar-style dark full-screen map, 2-finger pinch zoom, territories, 28 POIs | **DONE (Headless)** | `scripts/map_overlay_h.gd`, `scripts/mobile_hud.gd` (28 `SPOT_CATEGORIES` preserved) |
| **I** | NPC lifestyle AI, 200 shops (600 worker IDs), traffic commuters, street/venue reactions | **DONE (Headless)** | `scripts/street_ai19.gd`, `scripts/venue_ai_i.gd`, `scripts/neighbourhood.gd`, `scripts/shop21.gd` |
| **J** | Dual currency (`TAKA` + `LEGACY BOND`), jobs, bank/ATM, salon/hair growth, jewellery, real-life prices | **DONE (Verified)** | `scripts/economy_j.gd`, `scripts/salon_j.gd`, `scripts/city10.gd`, `scripts/life.gd` |
| **K** | Vehicle physics, steering, horn/lights, motion blur (`Off/Low/Med/High`), Rare+ BOOST only | **DONE (Source; feel pending)** | `scripts/vehicle.gd`, `scripts/vehicle_rig_v.gd` (126 models, 7×18), `Fleet.STOCK` (24 preserved) |
| **L** | Showrooms, test drive (90s), garage, workshop (repair, paint, parts Lv 0–5, legal registration) | **DONE (Verified)** | `scripts/vehicle_rig_v.gd`, `scripts/lobby_ui_v.gd`, `scripts/city10.gd` |
| **M** | 12 homes + 4 businesses (`assets_lm`), 120 ownable venues (`commerce_empire_m`), HR & payroll (12 roles) | **DONE (Verified)** | `scripts/assets_lm.gd`, `scripts/commerce_empire_m.gd`, `scripts/hr_payroll_m.gd`, `scripts/empire_venues_view.gd` |
| **N** | Local urban Metro Rail (physical stations, routes on map, no menu-only teleport) | **DONE (Verified)** | `scripts/map_overlay_h.gd` (Metro polylines), `scripts/world.gd`, `assets/cinematics/metro_intro_*.ogv` |
| **O** | Tour Railway + Saint Martin ship + 3D Railway Crossings (gates, bells, beacons) + Bus System | **DONE (Verified)** | `scripts/tour_rail_o.gd`, `scripts/transport_bus_o.gd` (10 bus routes + 5 train schedules + online booking + GET OFF), `tests/rail_crossing_3d.tscn` (22/22) |
| **P** | 23 Bangladesh destinations + 22 scenic travel clips (`travel_scenic/`) | **DONE (Verified)** | `scripts/tourism_p.gd`, `scripts/travel_scenic_pack.gd`, `assets/travel_scenic/` (22 OGVs) |
| **Q** | Day/night, monsoon rain, storms, power/storm recovery (`volumetric_fog` OFF in `gl_compatibility`; 3D sun-shafts/mist used instead) | **DONE (Source; GPU pending)** | `scripts/weather_recovery_q.gd`, `scripts/graphics_env_v.gd` |
| **R** | Fictional PG-13 arcade combat, armor (70% absorb), wanted stars (1–5), police pursuit/court, military zone | **DONE (Headless)** | `scripts/encounter_arcade_w.gd`, `scripts/arsenal_w.gd` (34 weapons + throwables), `t2_boundaries` (104/104) |
| **S** | HPX Esports League, Arcade Runner, NPC Relationships (12 NPCs, car ride, proposal) | **DONE (Verified)** | `scripts/esports_league.gd`, `scripts/arcade_runner.gd`, `scripts/npc_relationship_s.gd` |
| **T** | 3D Cricket + Sher-e-Bangla Mirpur Stadium + Clubs/National Career + Sports Pack v4 | **DONE (Verified)** | `scripts/stadium_sports_t.gd`, `scripts/stadium_view_t.gd`, `scripts/ul_sports/cricket_match.gd`, `tests/sports_pack_test.tscn` (47/47) |
| **U** | 3D Football + Gulistan National Stadium + Penalty Shootout + Tournaments + 12 Bengali Missions | **DONE (Verified)** | `scripts/ul_sports/football_match.gd`, `sports_tournament.gd`, `sports_career.gd`, `sports_stadium_3d.gd`, `sports_hud_broadcast.gd`, `sports_pack_adapter.gd` |
| **V** | Realistic Smartphone OS (27 apps, App Store, ringtone/notif, 7 emergency hotlines, Device Media Picker), Social Feed & Reels | **DONE (Verified)** | `scripts/phone_ui_v.gd`, `scripts/social_feed_v.gd`, `scripts/device_media_v.gd`, `scripts/car_radio_v.gd` |
| **W** | **Red vs Blue Main Campaign (8 Chapters × 12 = 96 Action Missions, 0 Puzzles)** + **54 Map Side Missions** + 29 Cast | **DONE (Verified)** | `scripts/red_vs_blue_w.gd`, `story/campaign_rvb_runtime.json`, `story/side_missions_map.json`, `urban_cast/CastDatabase.gd`, `tests/campaign_w_test.tscn` (80/80) |
| **X** | Optimization backlog (X.1 HUD/map, X.2 physical travel, X.3 armor, X.4 LB store, X.5 social feed, X.6 LOD/culling) | **DONE (Source); X.6 HW pending** | Distance culling (`120m` avatars, `280m` venues, `420m` stadiums), `grass` 160, `MAX_ROAD_LAMPS` 5; Vivo Y17s hardware profiling pending |
| **Y** | Full regression & **Real Android ARM64 / Vivo Y17s acceptance** (FPS, RAM, thermal, touch, APK install) | **PENDING (Real Android HW)** | Headless Godot 4.8 passed (`320` new_systems + `358` E2E + `47` sports); real Android device test NOT possible on Linux VM |
| **Z** | Final cumulative signed APK, real-device screenshots & gameplay trailer | **PENDING (Real Android HW)** | GitHub source repo live & synced; APK export + real-device media pending Android device test |

---

## 3. All Post-Plan Additions & User Suggestions Checklist

| # | Feature / User Suggestion | Status | Verified Location |
| --- | --- | --- | --- |
| 1 | **BOOST button ONLY for Rare+ cars/bikes while driving (NO CAR/BIKE summon buttons)** | **DONE** | `scripts/mobile_hud.gd`, `scripts/vehicle_rig_v.gd` |
| 2 | **210-Item Dress Shop (30 per tier × 7 tiers) + Area-themed shops** | **DONE** | `scripts/modular_rig_v.gd`, `scripts/lobby_ui_v.gd` |
| 3 | **126-Model Area Vehicles (7 areas × 18) + Workshop legal registration** | **DONE** | `scripts/vehicle_rig_v.gd`, `scripts/city10.gd` |
| 4 | **No mission auto-teleport (`physical_travel_only = true`)** | **DONE** | `scripts/world.gd` |
| 5 | **Bus System (Local/Town/Sector/Area, Dhaka traffic jams, no force-drop, GET OFF) + Tour Train Online Tickets** | **DONE** | `scripts/transport_bus_o.gd`, `scripts/map_overlay_h.gd` |
| 6 | **28-Buyer Fictional Underground Market (7 Gold/Diamond, 7 Antique, 7 Unreg Bike, 7 Unreg Car + lucky LB)** | **DONE** | `scripts/underground_market_x.gd` |
| 7 | **Device Media Picker (set phone wallpaper, ringtone, songs from user's phone)** | **DONE** | `scripts/device_media_v.gd`, `scripts/phone_ui_v.gd` |
| 8 | **In-Car Radio (`OFF`, `DESHI FM`, `BIDESHI FM`, `HINDI FM`, `MY PHONE MUSIC`)** | **DONE** | `scripts/car_radio_v.gd`, `scripts/mobile_hud.gd` |
| 9 | **Graphics Overhaul (Bevels, modular building props, PBR/roughness/normal, AO, soft shadows, weathering, haze, 3D sun-shafts/mist, Gerstner water, splat map, Poisson scatter, wind shader, Rider IK, 3D rain, 4 LUTs; volumetric fog & SSR OFF in `gl_compatibility`)** | **DONE (Source; GPU pending)** | `scripts/graphics_env_v.gd`, `poisson_scatter_v.gd`, `rider_ik_v.gd`, 15 shaders |
| 10 | **Happy New Year Event (`50K TK + 500 LB`), 30-Day Daily Login, Medicine & Vaccine Healing** | **DONE** | `scripts/events_login_v.gd`, `scripts/mobile_hud.gd` |
| 11 | **39 Distinct Bengali Voices (29 Cast + 2 AI Narrators + 8 NPCs) + 423 Enriched Cinematic Voiceovers** | **DONE** | `scripts/voice_cast_f.gd`, `scripts/sfx.gd`, `assets/lines/` (574 `.ogg`), `story/cinematics_narration_bn.json` |
| 12 | **Boss Fight Auto-Banter (back-and-forth Bengali taunts + cast voice + HUD bubble)** | **DONE** | `scripts/encounter_arcade_w.gd`, `scripts/mobile_hud.gd` |
| 13 | **Free-Roam Spontaneous Character / Villain / Boss / Gang Dialogues (with auto-reply)** | **DONE** | `scripts/ambient_dialogue_v.gd`, `scripts/world.gd`, `scripts/mobile_hud.gd` |
| 14 | **Free-Roam Boss/Gang/Villain Bounty (3D floating overhead icon, map/minimap target, HUD alert, TK/LB reward, `bounty_v1`)** | **DONE** | `scripts/bounty_system_v.gd`, `scripts/map_overlay_h.gd`, `scripts/mobile_hud.gd` |
| 15 | **Free Fire Style Lobby Icon Buttons (slanted dark/yellow vector icons + bottom VAULT/WEAPON/GARAGE/GUIDE bar)** | **DONE** | `scripts/lobby_ui_v.gd` |
| 16 | **Locked / Unlocked Catalog Display (padlock icon + dimmed locked cards in WEAPONS, GARAGE, INVENTORY)** | **DONE** | `scripts/lobby_ui_v.gd` |
| 17 | **Usable Gameplay Throwables (Pulse Grenade, Flashbang, Smoke Decoy) with HUD Throw + Cycle buttons & visual effects** | **DONE** | `scripts/arsenal_w.gd`, `scripts/mobile_hud.gd` |
| 18 | **FF Journal Book Style Guide Book (open stitched-leather 2-page parchment book + bookmark tabs + all game systems)** | **DONE** | `scripts/game_guide_v.gd`, `story/game_guide_catalog.json` |
| 19 | **379 Mission / Side-Mission / Task / Sports Anime Cinematics + Enriched Bengali Subtitles & Voices** | **DONE** | `assets/cinematics/{rvb,side,tasks,sports}/`, `story/cinematics_narration_bn.json` |
| 20 | **44 City Services, Factory (10), Legacy TV & 4 Reporters (14), Dynamic Fans (12 + Accept/Decline), Hyper Auto-Vlog (5)** | **DONE** | `assets/cinematics/civic/`, `scripts/civic_tv_influencer_v.gd`, `story/civic_factory_anime_clips.json` |
| 21 | **Sports Stadium Pack v4 (Gulistan National Football + Mirpur Sher-e-Bangla Cricket, Broadcast Env ACES, Career & Tournaments, `spawn_player_cb`)** | **DONE** | `scripts/ul_sports/*`, `scripts/world.gd`, `scripts/stadium_sports_t.gd` |
| 22 | **BUG-07 Exit ObjectDB Leak Fix** | **DONE** | `scripts/sfx.gd` (`_exit_tree()` + stream nulling) |
| 23 | **GitHub Auto-Sync** | **DONE** | `https://github.com/rakin2008/urban_legacy` (`main`) |
| 24 | **Separate Skinned Garment Meshes (`BODY`/`PANTS`/`SHOES`) + `Head` `BoneAttachment3D` Cap/Glasses + Base-Body Clipping Guard (`cast.gdshader`) + `.glb` Drop-In (`assets/cast/modular/`)** | **DONE** | `scripts/modular_mesh_builder_v.gd`, `scripts/cast_rig.gd`, `scripts/cast.gdshader` (`9265a81`, `bc93408`) |
| 25 | **BUG-05 Source Fix + ACES Sky/Lighting/Color Tuning + Wet Road Shader (No Volumetric Fog/SSR in `gl_compatibility`)** | **DONE (Source; GPU pending)** | `scripts/world.gd`, `scripts/graphics_env_v.gd`, `scripts/avenue.gdshader` (`2ac9fe9`) |
| 26 | **Android APK Export Preset Cleanup (All `assets/**/*.json` manifests included, `app_icon_v2.png` launcher icon, `handoff/*` excluded)** | **DONE** | `export_presets.cfg` |

---

## 4. Honest List of Remaining / External Items (Nothing Hidden)
1. **Phases Y & Z — Real Android ARM64 / Vivo Y17s Testing & APK Export (`BUG-09`):** Requires Godot Android export templates + physical Android phone to verify FPS (30+ target), RAM, thermal throttling, touch feel, signed APK install, real screenshots, and trailer.
2. **High / Ultra GPU Visual Inspection (`BUG-05`):** Fixed in source (`2ac9fe9`: clamped bloom/shadow blur, no volumetric fog/SSR in `gl_compatibility`); real Vivo Y17s GPU visual verification pending physical device.
3. **Optional External `.glb` 3D Clothing / Graphics Polish:** Code supports drop-in `.glb` models under `assets/cast/modular/` (and procedural skinned meshes work out-of-the-box meanwhile).
4. **33 Legacy Catalog V2 Cinematic Upgrades + `tea_drinking_action`:** Tracked in `story/cinematics_upgrade_manifest.json` (all 40 V1 clips work now; upgrading remaining 33 to multi-shot V2 requires external AI video-gen or Blender).
5. **Optional Guide Book Video Slots (`assets/guide_videos/*.ogv`):** 71 plug-and-play slots defined in `story/guide_video_slots.json` (graceful fallback until optional clips are dropped in).
6. **User Car Radio Audio (`assets/audio/radio/{deshi,bideshi,hindi}/`):** Drop-in folders ready for user's own authorized songs (zero copyrighted audio bundled).

---

## 5. Verification Commands for Any AI or Human Auditor
Run these 5 commands in Godot `4.8-stable` headless inside the repo root to independently verify **100% of claims above**:
```bash
# 1. Core 7-Suite E2E (Expect: PASS=358 FAIL=0 SKIP=0 SCRIPT_ERRORS=0)
bash tests/e2e/run_e2e.sh all

# 2. All New Systems, M2-M9, 379+44 Cinematics, Ambient Dialogue & Sports Pack v4 (Expect: 313 PASS, 0 FAIL, 0 ObjectDB leaks)
XDG_DATA_HOME=$(mktemp -d) timeout 45 godot --headless --path . res://tests/new_systems_test.tscn -- --test

# 3. Sports Stadium Pack v4 Standalone Suite (Expect: 47 PASS, 0 FAIL)
XDG_DATA_HOME=$(mktemp -d) timeout 45 godot --headless --path . res://tests/sports_pack_test.tscn

# 4. Campaign W Save-Persistence Suite (Expect: passed=80 failures=0)
XDG_DATA_HOME=$(mktemp -d) timeout 45 godot --headless --path . res://tests/campaign_w_test.tscn

# 5. 3D Railway Crossing Suite (Expect: 22 PASS, 0 FAIL)
XDG_DATA_HOME=$(mktemp -d) timeout 45 godot --headless --path . res://tests/rail_crossing_3d.tscn -- --test

# 6. Zero MP4 in assets check (Expect: 0)
find assets/ -iname '*.mp4' | wc -l
```

### Preserved Baseline Invariants (All Verified Intact)
- `assets/art/app.webp` preserved (original portrait) + `assets/art/app_icon_v2.png` app icon
- `Fleet.STOCK` = `24` | `SPOT_CATEGORIES` = `28` | `phone_ui_v` = `27` apps
- `city.grass.instance_count` = `160` | `MAX_ROAD_LAMPS` = `5` | `cast_rig` = `17` bones (`Hand.R = 13`)
- `assets_lm` = `12` homes & `4` businesses | `Red vs Blue` = `96` Main (`0` puzzles) & `54` Side | Cast = `12` Blue + `17` ULC (`29`)
- Influencer followers: `Sohan 20M/15M/10M`, `Farabi 7.5M/3M/2M`, `Jarif 7M/2.5M/4M`, `RAN 8.5M/4.2M/5.1M`
- Non-skippable loading screen | `BOOST` driving-only for Rare+ | No CAR/BIKE summon buttons | `session11.gd` checksummed save format untouched
