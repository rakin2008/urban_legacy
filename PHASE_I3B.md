# URBAN LEGACY — Phase I.3B Checkpoint Report

Date: 2026-12-29
Engine: Godot `4.8.stable.official.6b1d9928d` (headless Linux verification)
Base: Verified `I.3A` checkpoint from `URBAN_LEGACY_Antigravity_Transfer.zip`

## Delivered in I.3B
1. **Civilian Traffic Commuters & Travelers (`scripts/street_life.gd`):**
   - Assigned deterministic commuter/traveler identities (`commuter_0..15`) and roles (`Office commuter`, `Delivery rider`, `Shopkeeper`, `Student traveler`, `Local driver`) to all 16 pooled traffic occupants.
   - Driven per frame by world clock and live traffic state (`yield_signal`, `yield_traffic`, `commute`, `deliver`, `errand`, `return_home`) with `civilian_i3_key`, `civilian_i3_role`, and `civilian_i3_activity` metadata.
   - Existing distance visibility optimization (`1600.` Low / `4100.` higher presets), red-light stops, vehicle spacing, and lamps preserved.
2. **Station Platform Passengers (`scripts/life.gd`):**
   - Added `passenger_tick(dt)` invoked via `crowd_tick(dt)` so the 5 passengers at each station cycle through clock-based routines (`waiting`, `phone`, `chat`, `check_board`) with speaking/phone poses inside 76 m visibility radius.
   - Initialized `civilian_i3_*` metadata directly in `station(id)`.
3. **Stadium Spectators (`scripts/life.gd`):**
   - Added clock-driven spectator routines (`cheer` on match day; `watch`, `chat`, `phone`, `rest` on other days) with `civilian_i3_*` metadata and speaking/phone animations.
4. **Legacy Campus Actors (`scripts/campus14.gd`):**
   - Attached `civilian_i3_key`, `civilian_i3_role`, and `civilian_i3_activity` metadata (`walk`, `read`, `study`, `rest`) matching the existing real clock-driven schedules of `college_students` and hostel `resident`.
5. **Non-Graphic NPC Physical Dodge / Startle Reaction (`scripts/street_ai19.gd`):**
   - Added per-resident `bump_cooldown` and smooth non-graphic step-back dodge reaction (`move_spd = 2.4`, `lifestyle_pose = "dodge"`) when a moving vehicle or sprinting player passes closely (`< 2.3 m` vehicle / `< 1.18 m` sprinting player).
   - Briefly lowers phone/book/meal props during the dodge and resumes schedule cleanly afterward.
6. **Truthful Deduplicated Census Update (`scripts/npc_census_i.gd`):**
   - Split `traffic`, `legacy_campus`, `platform_passengers`, and `spectators` into `*_lifestyle` vs static buckets strictly checking live `civilian_i3_activity` metadata (no fake capacity totals or hardcoded inflation).

## Modified Files
- `scripts/street_life.gd`
- `scripts/life.gd`
- `scripts/campus14.gd`
- `scripts/street_ai19.gd`
- `scripts/npc_census_i.gd`

## New Documentation & Evidence
- `MASTER_PLAN.md`
- `DEVELOPMENT_PROGRESS.md`
- `BUG_REPORT.md`
- `NEXT_TASKS.md`
- `CHANGELOG.md`
- `TEST_REPORT.md`
- `PHASE_I3B.md`
- `evidence/I3B/*.log`

## Verification Summary (Real Godot 4.8 Headless)
- **Baseline I.3A re-verified:** `census_i3` `214/382 = 56.02%`, `civilian_i3` 37/37 PASS, `street_ai19` 49/49 PASS.
- **I.3B verified:** 9 suites, **410 passing assertions**, 0 failures.
- **`census_i3` after I.3B:** Preset 0 `208/208 = 100.0%`, Preset 1 `174/174 = 100.0%`, aggregate `382/382 = 100.0%` of sampled outdoor actor-observations (5 regions × 4 times × 2 presets).

## Important Caveats & Remaining Limits
- `100.0%` reflects the **sampled outdoor actors** in `census_i3` (street residents + traffic commuters). Civic actors, companions, unloaded interior actors, and future phase crowds are not counted as lifestyle AI in a whole-game percentage.
- **Not yet tested on Android hardware:** FPS, RAM, thermal performance, real touch hardware, GPU rendering of High/Ultra presets, and APK export remain pending.
- Pre-existing `art_df` suite and full 16-suite legacy regression were not re-run in this pass (no art/texture/shader files were modified).
- Phase **I** acceptance should be reviewed before opening Phase **J** (economy/TAKA/LB).
