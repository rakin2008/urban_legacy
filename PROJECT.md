# Project: URBAN LEGACY (v0.10.0) — Autonomous Verification, Cinematics, Features & Polish

## Architecture
- **Engine / Target:** Godot Engine `4.8-stable` (`/home/antigravity/.local/bin/godot`), `gl_compatibility` renderer, Android ARM64 / Vivo Y17s target (`1280×720`, 60 FPS cap).
- **Entry Scene:** `scenes/Main.tscn` (`Main` Node3D → `scripts/world.gd`, child `HUD` Control → `scripts/mobile_hud.gd`).
- **Autoloads (`project.godot`):** `CharacterProfiles` (`scripts/character_profiles.gd`), `StoryManager` (`scripts/story_manager.gd`).
- **Subsystems (`scripts/` — 100+ `.gd` modules + 15 GLES3 `.gdshader` files):**
  - Core World & Streaming: `world.gd`, `city.gd`, `layout11.gd`, `terrain11.gd`, `land99.gd`, `poisson_scatter_v.gd`, `graphics_env_v.gd`.
  - Player, Cast & Vehicles: `player.gd`, `human.gd`, `cast_rig.gd`, `rider_ik_v.gd`, `modular_rig_v.gd`, `character_*_f.gd`, `voice_cast_f.gd`, `fleet.gd`, `vehicle.gd`, `vehicle_entry_g.gd`, `vehicle_rig_v.gd`.
  - AI & Living City: `street_life.gd`, `street_ai19.gd`, `npc_steering.gd`, `civilian_routine_i3.gd`, `student_ai18.gd`, `venue_ai_i.gd`, `worker_ai_i.gd`, `npc_census_i.gd`, `police_ai_r.gd`, `civic_tv_influencer_v.gd`, `neighbourhood.gd`.
  - Campaign & Non-Graphic Arcade Combat: `red_vs_blue_w.gd`, `campaign_w_manager.gd`, `encounter_arcade_w.gd`, `arsenal_w.gd`, `rvb_cast_view.gd`, `cases.gd`, `errands.gd`.
  - Sports, Media & HUD: `stadium_sports_t.gd`, `stadium_match_media.gd`, `director.gd`, `mobile_hud.gd`, `city10.gd`, `phone_ui_v.gd`, `lobby_ui_v.gd`, `game_guide_v.gd`, `map_overlay_h.gd`, `sfx.gd`, `car_radio_v.gd`.

## Code Layout
- `scenes/Main.tscn` — Root scene
- `scripts/` — All GDScript modules and GLES3 `.gdshader` files
- `assets/` — Game media (**strictly 0 `.mp4` files**; `.ogv`, `.ogg`, `.png`, `.webp`, `.svg`)
- `assets/cinematics/rvb/` — Converted RVB `.ogv` cinematics
- `assets/cinematics/missions/` — Mission/side-mission/task `.ogv` cinematics (auto-played with narration when present)
- `handoff/` — Source `.mp4` cinematics (`rvb_opening_intro.mp4`, `rvb_mission1_intro.mp4`) kept outside `res://assets/` and NEVER committed
- `story/` — JSON catalogs & manifests (`cinematics_upgrade_manifest.json`, `game_guide_catalog.json`, etc.)
- `urban_cast/` — Villain Pack (`CastDatabase.gd`, `data/factions.json` with `ULC_01..17`)
- `tests/` — Verification suites (`e2e/run_e2e.sh`, `new_systems_test.tscn`, `campaign_w_test.tscn`, `rail_crossing_3d.tscn`, `graphics12.tscn`, `graphics13.tscn`, `graphics091.tscn`, `art_df.tscn`, `cast95.tscn`, `tour99.tscn`, `verify_travel_media.gd`)
- `tools/` — Build/conversion/generation scripts (`build_rvb_cinematics.sh`, `build_mission_cinematics.sh`, `generate_cast_voices.py`)
- Root docs — `DEVELOPMENT_PROGRESS.md`, `NEXT_TASKS.md`, `TEST_RESULTS.md`, `TEST_READY.md`, `BUG_REPORT.md`

## Feature Inventory
Every Survey / Request feature assigned a milestone (none unassigned).

| # | Feature | Description | Milestone | Source |
|---|---------|-------------|-----------|--------|
| 1 | Fix `cricket_national_intro` test failure | Update stale assertion in `tests/new_systems_test.gd:220` | M1 | survey_1 |
| 2 | Fix two-finger map pinch test failure | Fix under-scaled spread drag in `tests/new_systems_test.gd:337` | M1 | survey_1 |
| 3 | Fix Optical Scope toggle bug | Fix `scripts/arsenal_w.gd:220` & `:231` | M1 | survey_1 |
| 4 | Fix `civic_tv_influencer_v.gd:479` `look_at()` ERROR | Use `root.look_at_from_position(...)` with coincident-point guard | M1 | survey_1, survey_3 |
| 5 | Full 11-suite Godot 4.8 verification | Run & verify all 11 test suites to `0 FAIL, 0 SKIP, 0 SCRIPT_ERRORS` | M1 | survey_1, survey_2 |
| 6 | Git hygiene + RVB Cinematics MP4→OGV | Add `__pycache__/` to `.gitignore`, untrack `tools/__pycache__`; run `tools/build_rvb_cinematics.sh` (`handoff/*.mp4` -> `assets/cinematics/rvb/*.ogv`, mobile-friendly 854x480/720p, `q:v ~6`); Godot `--headless --import`; 0 `.mp4` in `assets/` | M2 | ORIGINAL_REQUEST |
| 7 | Runtime polish + BUG-07 exit leak fix | Finish partial polish in `map_overlay_h.gd`, `neighbourhood.gd`, `errands.gd`, `sfx.gd`, `director.gd`; fix BUG-07 ("2 ObjectDB instances leaked at exit"); update `DEVELOPMENT_PROGRESS.md`, `NEXT_TASKS.md`, `TEST_RESULTS.md` | M2 | ORIGINAL_REQUEST |
| 8 | Voice narration for mission/side-mission/task videos | Dual narrators `NARRATOR_A` (male) / `NARRATOR_B` (female) in `director.gd:_narrate_clip()`, subtitle-synced; original Bengali narration where no subtitle exists; 29-cast voices (`scripts/voice_cast_f.gd`) + `edge-tts` (`bn-BD-NabanitaNeural` / `bn-BD-PradeepNeural`) -> `.ogg` via `tools/generate_cast_voices.py` + `ffmpeg`; generic hook `assets/cinematics/missions/<mission_id>.ogv` + `tools/build_mission_cinematics.sh` with graceful fallback | M3 | ORIGINAL_REQUEST |
| 9 | Boss fight auto-banter | Timed Bengali PG-13 taunts back-and-forth between player/allies and boss/villain/gang during boss fights (subtitle bubble + voice via `say_cast()` in `sfx.gd`/`voice_cast_f.gd`); hook into `encounter_arcade_w.gd` tick / `world.gd` `start_rvb_mission()` / `_RVB_BOSS_MAP`; lines on start, HP thresholds (75/50/25%), player hit, defeat | M4 | ORIGINAL_REQUEST |
| 10 | Free-roam boss/gang/villain bounty | Outside story missions, bosses/gang leaders/villains periodically drive/travel between locations; floating 3D icon + map/minimap icon + HUD toast `"BOSS ON THE MOVE"`; defeating pays tier-scaled TK + LB bounty, cooldowns, duplicate-safe, persisted (`bounty_v1`) | M5 | ORIGINAL_REQUEST |
| 11 | Lobby icon buttons (Free Fire style) | Reference `photo-20261231-143445-i627ad.jpg`: each lobby rail button in `lobby_ui_v.gd` shows icon + label (slanted dark panel, yellow accent, icon on left) via procedural vector draw or small PNG icons; bottom bar (VAULT/WEAPON/PRESET style) as a plus | M6 | ORIGINAL_REQUEST |
| 12 | Locked/unlocked catalog display | Lobby WEAPONS shows ALL guns in catalog (owned unlocked/selectable, others greyed with lock icon + price/unlock requirement); same for GARAGE (all vehicles) and INVENTORY (all items/dresses) | M7 | ORIGINAL_REQUEST |
| 13 | Gameplay throwables | Grenade, flashbang, smoke grenade (+ existing Pulse Grenade / `flashbang_arc` in `arsenal_w.gd`): HUD throw button + selector, arc preview, count/ammo, purchasable in shop, fictional non-graphic effects (flash = white fade + stun NPCs, smoke = particle cloud blocks AI vision, grenade = arcade knockback/damage) | M8 | ORIGINAL_REQUEST |
| 14 | Guide book redesign (FF Journal Book style) | Reference `photo-20261231-143450-njczah.jpg`: open old leather book with two parchment pages, title tab on each page, picture/map on top + description below, side bookmark tabs, page flip navigation; update `scripts/game_guide_v.gd` and `story/game_guide_catalog.json` with ALL game systems (areas/maps, controls, vehicles, transport, shops, jobs & prices, missions, bosses & bounty, throwables, phone apps, radio, illegal market, crafting, etc.) | M9 | ORIGINAL_REQUEST |

## Milestones
| # | Name | Scope | Dependencies | Status |
|---|------|-------|-------------|--------|
| M1 | Test Failure Fixes & Full 11-Suite Verification | Fix 3 FAILs + 1 `look_at()` ERROR; verify all 11 test suites | none | DONE (11/11 suites PASS; Gate PASS) |
| M2 | Git Hygiene, RVB Cinematics, Runtime Polish & BUG-07 Fix | `.gitignore` + untrack `__pycache__`; `tools/build_rvb_cinematics.sh`; polish `map_overlay_h.gd`/`neighbourhood.gd`/`errands.gd`/`sfx.gd`; fix BUG-07; update docs; commit & push | M1 | IN_PROGRESS |
| M3 | Voice Narration & Mission Cinematics Hook | Dual narrators (`NARRATOR_A`/`NARRATOR_B`), 29-cast voices via `edge-tts` + `.ogg`, generic `assets/cinematics/missions/<mission_id>.ogv` hook + `tools/build_mission_cinematics.sh`; commit & push | M2 | PLANNED |
| M4 | Boss Fight Auto-Banter | Timed Bengali PG-13 banter in boss fights (`encounter_arcade_w.gd`, `world.gd`, `sfx.gd`, `voice_cast_f.gd`) on start, 75/50/25% HP, player hit, defeat; commit & push | M3 | PLANNED |
| M5 | Free-Roam Boss/Gang/Villain Bounty | Free-roam roaming bosses/villains with 3D icon, map/minimap icon, `"BOSS ON THE MOVE"` toast, tier-scaled TK+LB bounty, cooldowns, duplicate-safe, persisted `bounty_v1`; commit & push | M4 | PLANNED |
| M6 | Lobby Icon Buttons (Free Fire Style) | Slanted dark panel + yellow accent + left icon + label for all `lobby_ui_v.gd` rail buttons + optional bottom bar; commit & push | M5 | PLANNED |
| M7 | Locked/Unlocked Catalog Display | Full catalog with owned/locked state + lock icon + price/unlock requirement in Lobby WEAPONS, GARAGE, and INVENTORY; commit & push | M6 | PLANNED |
| M8 | Gameplay Throwables | Grenade, flashbang, smoke grenade + Pulse Grenade with HUD button/selector, arc preview, ammo, shop purchase, non-graphic arcade effects; commit & push | M7 | PLANNED |
| M9 | Guide Book Redesign (FF Journal Book) | Leather two-page parchment journal book UI in `game_guide_v.gd` + comprehensive `story/game_guide_catalog.json` covering all game systems; commit & push | M8 | PLANNED |

## Interface Contracts & Critical Invariants (MUST PRESERVE)
- 12 original Blue characters (`scripts/character_profiles.gd`: `CODES="RATFHNJKSBMU"`) + 17 Villain Pack (`urban_cast/data/factions.json`: `ULC_01..17`).
- `assets/art/app.webp` intact and preloaded (`scripts/mobile_hud.gd:1072`).
- `Fleet.STOCK` = 24 (`scripts/fleet.gd`), `SPOT_CATEGORIES` = 28 (`scripts/map_overlay_h.gd`), `phone_ui_v.APPS` = 27 (`scripts/phone_ui_v.gd`).
- `grass.instance_count` = 160 & `MAX_ROAD_LAMPS` = 5 (`scripts/city.gd`).
- 17 rig bones with `JOINTS[13] == "Hand.R"` (`scripts/cast_rig.gd`).
- 96 main / 54 side missions; BOOST only Rare+ while driving; no CAR/BIKE summon buttons; non-skippable loading.
- `world14` / `pbr` / `weathering` uniforms (`scripts/city.gd`, `scripts/terrain11.gd`, `scripts/land99.gd`, `scripts/terrain_visual12.gdshader`).
- `Forward+` env booleans (`scripts/world.gd:48,363,445-451`).
- Zero `.mp4` files inside `res://assets/`. NEVER commit `handoff/`, `.godot/`, or any `.mp4` under `assets/`.
- Strictly fictional, non-graphic PG-13 arcade-style combat/boss/gang/police/market gameplay.
- Save-verifying Godot tests (`new_systems_test.tscn`, `campaign_w_test.tscn`, `rail_crossing_3d.tscn`) MUST run WITHOUT `-- --test` in isolated `XDG_DATA_HOME` with `timeout 45`.
- NEVER claim real Android hardware FPS/RAM/thermal/GPU High-Ultra or APK install testing passed without an actual Android device.
