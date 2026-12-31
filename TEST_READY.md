# URBAN LEGACY — E2E Test Suite Ready (`TEST_READY.md`)

**Status:** READY (baseline verified; **347 PASS, 0 FAIL, 7 honest `SKIP [NOT_YET_WIRED]`, 0 `SCRIPT_ERRORS`**)  
**Date:** 2026-12-29T22:12:42Z  
**Engine:** Godot `4.8.stable.official.6b1d9928d` (`/home/antigravity/.local/bin/godot`, headless)  
**Infrastructure Doc:** `TEST_INFRA.md`  
**Runner:** `tests/e2e/run_e2e.sh`

---

## 1. Delivered Test Files (`tests/e2e/`)

1. `tests/e2e/e2e_harness.gd` — Shared opaque-box harness (`PASS` / `FAIL` / `SKIP [NOT_YET_WIRED]`, zero fake passes)
2. `tests/e2e/t1_core_assets.gd` + `.tscn` — Tier 1 Feature Coverage (non-save, `-- --test`)
3. `tests/e2e/t1_saves_state.gd` + `.tscn` — Tier 1 Save & Persistence Coverage (save-verifying, NO `-- --test`)
4. `tests/e2e/t2_boundaries.gd` + `.tscn` — Tier 2 Boundary & Corner Cases (non-save, `-- --test`)
5. `tests/e2e/t2_save_corruption.gd` + `.tscn` — Tier 2 Save Corruption, Tamper & `.bak` Fallback (save-verifying, NO `-- --test`)
6. `tests/e2e/t3_pairwise.gd` + `.tscn` — Tier 3 Pairwise Cross-Feature Combinations (save-verifying, NO `-- --test`)
7. `tests/e2e/t4_scenarios.gd` + `.tscn` — Tier 4 Real-World Application Scenarios 1–5 (save-verifying, NO `-- --test`)
8. `tests/e2e/t4_regression_sweep.gd` + `.tscn` — Tier 4 Scenario 6 Regression Integrity Sweep (non-save, `-- --test`)
9. `tests/e2e/run_e2e.sh` — Executable runner supporting `1`, `2`, `3`, `4`, `all`, and optional `--allow-unwired`

---

## 2. Verified Baseline Run Results (2026-12-29T22:12:42Z)

Command:
```bash
./tests/e2e/run_e2e.sh all
```

| Tier | Suite | Mode | PASS | FAIL | SKIP | Exit |
| :---: | --- | :---: | ---: | ---: | ---: | :---: |
| 1 | `t1_core_assets` | `nosave` (`-- --test`) | 98 | 0 | 5 | 2 |
| 1 | `t1_saves_state` | `save` (no `-- --test`) | 18 | 0 | 1 | 2 |
| 2 | `t2_boundaries` | `nosave` (`-- --test`) | 104 | 0 | 0 | 0 |
| 2 | `t2_save_corruption` | `save` (no `-- --test`) | 12 | 0 | 0 | 0 |
| 3 | `t3_pairwise` | `save` (no `-- --test`) | 48 | 0 | 0 | 0 |
| 4 | `t4_scenarios` | `save` (no `-- --test`) | 52 | 0 | 1 | 2 |
| 4 | `t4_regression_sweep` | `nosave` (`-- --test`) | 15 | 0 | 0 | 0 |
| **ALL** | **7 suites** | **isolated `XDG_DATA_HOME`, `timeout 45`** | **347** | **0** | **7** | **2** |

`SCRIPT_ERRORS=0`. Running `./tests/e2e/run_e2e.sh 2` returned `PASS=116 FAIL=0 SKIP=0 SCRIPT_ERRORS=0` (`exit=0`).

---

## 3. Remaining `SKIP [NOT_YET_WIRED]` Items (Pending M6 Integration)

These 7 checks automatically convert to real `PASS`/`FAIL` assertions once M6 lands — **zero fake passes**:
1. `city10 showroom exposes all 24 vehicles (M6)` — currently exposes `8/24`
2. `director.gd video_path() for w_ch01..w_ch06 (M6)` — `w_ch01..06` not yet authorized in `director.gd`
3. `tour_rail_o clip-to-catalog alignment (M6)` — `dhaka_central` still maps to `area_intro_1` (Chattogram)
4. `tourism_p 23 destinations (M6)` — currently defines `5/23`
5. `Phases S/T/U modules (M6)` — missing `esports_league.gd`, `arcade_runner.gd`, `cricket_match.gd`, `football_match.gd`, `sports_input.gd`
6. `world.gd:_ready() blur_level load (M6)` — `blur_level` is persisted on disk but not yet loaded in `_ready()`
7. `S1: city10 X.3 armor shop/pickup API (M6)` — `player_armor` flag works, shop purchase/equip API not yet wired

*(Note: M1–M5 contracts — including `human.gd` combat poses, `color.gdshader` `COLOR.a`, `rail_crossing_o.tick_virtual_trains`, `police_ai_r` `respray`+`custom_coat` & `clear_siren_on_indoor`, `story/factions_bosses_w.json`, `story/campaign_w_runtime.json`, `scripts/campaign_w_manager.gd`, and `scripts/encounter_arcade_w.gd` — were already live on disk by the final run and **passed**!)*

---

## 4. Acceptance Notes & Hardware Deferrals
- Strict runner exit `0` is achieved once all 7 M6 items above are wired and verified.
- Android ARM64 hardware FPS/RAM/thermal/APK install/touch tests (`X.6`, `BUG-05` real GPU shader visuals, `BUG-09`, `Y`, `Z`) remain **DEFERRED (Hardware-Only)**.
- No implementation files under `scripts/`, `tools/`, `models/`, `assets/`, `story/`, or existing `tests/*.gd` were modified.
