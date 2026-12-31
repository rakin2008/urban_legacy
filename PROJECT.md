# Project: URBAN LEGACY (v0.10.0) — Autonomous Verification, Cinematics & Polish

## Architecture
- **Engine / Target:** Godot Engine `4.8-stable` (`/home/antigravity/.local/bin/godot`), `gl_compatibility` renderer, Android ARM64 / Vivo Y17s target (`1280×720`, 60 FPS cap).
- **Entry Scene:** `scenes/Main.tscn` (`Main` Node3D → `scripts/world.gd`, child `HUD` Control → `scripts/mobile_hud.gd`).
- **Autoloads (`project.godot`):** `CharacterProfiles` (`scripts/character_profiles.gd`), `StoryManager` (`scripts/story_manager.gd`).
- **Subsystems (`scripts/` — 100 `.gd` modules + 15 GLES3 `.gdshader` files):**
  - Core World & Streaming: `world.gd`, `city.gd`, `layout11.gd`, `terrain11.gd`, `land99.gd`, `poisson_scatter_v.gd`, `graphics_env_v.gd`.
  - Player, Cast & Vehicles: `player.gd`, `human.gd`, `cast_rig.gd`, `rider_ik_v.gd`, `modular_rig_v.gd`, `character_*_f.gd`, `fleet.gd`, `vehicle.gd`, `vehicle_entry_g.gd`, `vehicle_rig_v.gd`.
  - AI & Living City: `street_life.gd`, `street_ai19.gd`, `npc_steering.gd`, `civilian_routine_i3.gd`, `student_ai18.gd`, `venue_ai_i.gd`, `worker_ai_i.gd`, `npc_census_i.gd`, `police_ai_r.gd`, `civic_tv_influencer_v.gd`.
  - Campaign & Non-Graphic Arcade Combat: `red_vs_blue_w.gd`, `campaign_w_manager.gd`, `encounter_arcade_w.gd`, `arsenal_w.gd`, `rvb_cast_view.gd`, `cases.gd`, `errands.gd`.
  - Sports, Media & HUD: `stadium_sports_t.gd`, `stadium_match_media.gd`, `director.gd`, `mobile_hud.gd`, `city10.gd`, `phone_ui_v.gd`, `lobby_ui_v.gd`, `map_overlay_h.gd`, `sfx.gd`, `car_radio_v.gd`.

## Code Layout
- `scenes/Main.tscn` — Root scene
- `scripts/` — All GDScript modules and GLES3 `.gdshader` files
- `assets/` — Game media (788 files; **strictly 0 `.mp4` files**; `.ogv`, `.ogg`, `.png`, `.webp`, `.svg`)
- `assets/cinematics/rvb/` — Target output directory for converted RVB `.ogv` cinematics
- `handoff/` — Source `.mp4` cinematics (`rvb_opening_intro.mp4`, `rvb_mission1_intro.mp4`) kept outside `res://assets/`
- `story/` — JSON catalogs & manifests (`cinematics_upgrade_manifest.json`, etc.)
- `urban_cast/` — Villain Pack (`CastDatabase.gd`, `data/factions.json` with `ULC_01..17`)
- `tests/` — 11 verification suites (`e2e/run_e2e.sh`, `new_systems_test.tscn`, `campaign_w_test.tscn`, `rail_crossing_3d.tscn`, `graphics12.tscn`, `graphics13.tscn`, `graphics091.tscn`, `art_df.tscn`, `cast95.tscn`, `tour99.tscn`, `verify_travel_media.gd`)
- `tools/` — Build/conversion scripts (`build_rvb_cinematics.sh`)
- Root docs — `DEVELOPMENT_PROGRESS.md`, `NEXT_TASKS.md`, `TEST_RESULTS.md`, `TEST_READY.md`, `BUG_REPORT.md`

## Feature Inventory
Every Survey feature assigned a milestone (none unassigned).

| # | Feature | Description | Milestone | Source |
|---|---------|-------------|-----------|--------|
| 1 | Fix `cricket_national_intro` test failure | Update stale assertion in `tests/new_systems_test.gd:220` to accept verified Phase 8d `smatch:stadium_cricket_*` or fallback `"cricket_national_intro"` | M1 | survey_1 |
| 2 | Fix two-finger map pinch test failure | Fix under-scaled spread drag in `tests/new_systems_test.gd:337` (`mc.x + 250`, ratio `1.54 > 1.3`) preserving exact pinch math | M1 | survey_1 |
| 3 | Fix Optical Scope toggle bug | Fix `scripts/arsenal_w.gd:220` (`not has_scope() or ... < 4.0`) + align `cycle_scope_zoom()` at `:231` | M1 | survey_1 |
| 4 | Fix `civic_tv_influencer_v.gd:479` `look_at()` ERROR | Use `root.look_at_from_position(...)` with coincident-point guard before `world.add_child(root)` | M1 | survey_1, survey_3 |
| 5 | Full 11-suite Godot 4.8 verification | Run & verify all 11 test suites (`e2e`, `new_systems_test`, `campaign_w_test`, `rail_crossing_3d`, `graphics12/13/091`, `art_df`, `cast95`, `tour99`, `verify_travel_media.gd`) to `0 FAIL, 0 SKIP, 0 SCRIPT_ERRORS` | M1 | survey_1, survey_2 |
| 6 | RVB Cinematics MP4→OGV conversion | Install `ffmpeg` (`libtheora`/`libvorbis`), run `tools/build_rvb_cinematics.sh`, run Godot `--headless --import`, verify `director.gd:video_path()` loads `res://assets/cinematics/rvb/*.ogv`, update `story/cinematics_upgrade_manifest.json`, keep 0 `.mp4` in `assets/` | M2 | survey_2 |
| 7 | `director.gd:play_scenic_clip()` polish | Connect `video.finished.connect(stop_video)` and respect `video_muted` in `scripts/director.gd:260-278` | M2 | survey_2 |
| 8 | Reliability, leak & mobile perf polish | Fix `world.gd` `flash97` leak/zero-`dir`/`await`/`_exit_tree`, `mobile_hud.gd` `await`/`is_inside_tree` guards, `car_radio_v.gd` dir cache + `AudioStream` guard, `sfx.gd` `AudioStream` guards, `city10.gd` SVG cache, `errands.gd`/`neighbourhood.gd` `look_at` guards, `map_overlay_h.gd` `set_zoom(NAN)` guard, `stadium_sports_t.gd` national football rotation (`ban_bhu` reachable), investigate/fix `BUG-07` exit leak | M2 | survey_2, survey_3, challenger_m1_2 |
| 9 | Honest handover doc sync & final 11-suite pass | Update `DEVELOPMENT_PROGRESS.md`, `NEXT_TASKS.md`, `TEST_RESULTS.md`, `TEST_READY.md`, `BUG_REPORT.md`; keep Phases Y & Z (Android hardware) & 33 external `.ogv` upgrades honestly marked pending; re-verify all 11 suites | M2 | survey_2 |

## Milestones
| # | Name | Scope | Dependencies | Status |
|---|------|-------|-------------|--------|
| M1 | Test Failure Fixes & Full 11-Suite Verification | Fix 3 FAILs + 1 `look_at()` ERROR; run and verify all 11 test suites to `0 FAIL, 0 SKIP, 0 SCRIPT_ERRORS` | none | DONE (11/11 suites PASS; Gate PASS) |
| M2 | RVB Cinematics, Runtime Polish, Leak Cleanup & Final Handover | Install `ffmpeg`, convert RVB `.ogv` + Godot `--import`; apply P1/P2 reliability/perf/leak polish; update status docs; final 11-suite verification | M1 | IN_PROGRESS |

## Interface Contracts & Critical Invariants (MUST PRESERVE)
- 12 original Blue characters (`scripts/character_profiles.gd`: `CODES="RATFHNJKSBMU"`) + 17 Villain Pack (`urban_cast/data/factions.json`: `ULC_01..17`).
- `assets/art/app.webp` intact and preloaded (`scripts/mobile_hud.gd:1072`).
- `Fleet.STOCK` = 24 (`scripts/fleet.gd`), `SPOT_CATEGORIES` = 28 (`scripts/map_overlay_h.gd`), `phone_ui_v.APPS` = 27 (`scripts/phone_ui_v.gd`).
- `grass.instance_count` = 160 & `MAX_ROAD_LAMPS` = 5 (`scripts/city.gd`).
- 17 rig bones with `JOINTS[13] == "Hand.R"` (`scripts/cast_rig.gd`).
- `world14` / `pbr` / `weathering` uniforms (`scripts/city.gd`, `scripts/terrain11.gd`, `scripts/land99.gd`, `scripts/terrain_visual12.gdshader`).
- `Forward+` env booleans (`scripts/world.gd:48,363,445-451`).
- Zero `.mp4` files inside `res://assets/`.
- Strictly fictional, non-graphic arcade-style combat/boss/gang/police/market gameplay.
- Save-verifying Godot tests (`new_systems_test.tscn`, `campaign_w_test.tscn`) MUST run WITHOUT `-- --test` in isolated `XDG_DATA_HOME` with `timeout 45`.
- NEVER claim real Android hardware FPS/RAM/thermal/GPU High-Ultra or APK install testing passed without an actual Android device.
