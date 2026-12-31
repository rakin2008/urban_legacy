# URBAN LEGACY — E2E Test Infrastructure (`TEST_INFRA.md`)

**Engine:** Godot `4.8.stable.official.6b1d9928d` (`/home/antigravity/.local/bin/godot`)  
**Renderer:** `gl_compatibility` (headless test runner for non-GPU/non-device verification)  
**Target Scope:** Requirement-driven, opaque-box, 4-tier E2E test suite under `tests/e2e/`  
**Sources of Truth:** `PROJECT.md § Feature Inventory`, `PROJECT.md § Interface Contracts`, and `ORIGINAL_REQUEST.md`  
**Hardware-Only Deferrals:** Real Android ARM64 FPS/RAM/thermal/APK/touch tests (`X.6`, `BUG-05` GPU shader visuals, `BUG-09`, `Y`, `Z`) are out of scope for headless VM verification and are NEVER marked passed here.

---

## 1. Suite Layout (`tests/e2e/`)

| File | Tier | Save Mode | CLI Flags | Purpose |
| --- | :---: | :---: | :---: | --- |
| `tests/e2e/e2e_harness.gd` | Shared | N/A | N/A | Shared assertion/reporting helper (`PASS` / `FAIL` / `SKIP [NOT_YET_WIRED]`) |
| `tests/e2e/t1_core_assets.gd/.tscn` | 1 | Non-save | `-- --test` | Feature coverage: 12 chars/36 LODs, combat poses, 24 vehicles/K, 200 shops/600 workers, Access Fix, map/HUD, 40 `.ogv` + `w_ch01..06`, currency SVGs, rail crossing 3D/ticker, J/L/M/O/P/Q/V/R/S/T/U/W contracts |
| `tests/e2e/t1_saves_state.gd/.tscn` | 1 | Save-verifying | *(no `-- --test`)* | Feature coverage: checksummed `user://mirpur03.cfg` saves, `session11.VERSION == 2`, `blur_level` reload, J/L/M/O/P/Q/R/V flags, `player_armor`, `w_campaign_v1` |
| `tests/e2e/t2_boundaries.gd/.tscn` | 2 | Non-save | `-- --test` | Boundary & corner cases: invalid IDs, negative/overflow economy, double-claims, wanted clamping, Restricted Sector 04, indoor exit, armor clamping, null wrist/cup/phone guards, path traversal, non-finite inputs, zoom/blur clamping |
| `tests/e2e/t2_save_corruption.gd/.tscn` | 2 | Save-verifying | *(no `-- --test`)* | Corrupt/tampered checksum rejection, negative wallet rejection, `.bak` fallback, future schema read-only protection, atomic write check |
| `tests/e2e/t3_pairwise.gd/.tscn` | 3 | Save-verifying | *(no `-- --test`)* | 8 pairwise cross-feature interactions: storm+shelter+recovery, rail+stop+3D view, W boss+F-perk+armor+allies+LB/TK, police+indoor, salon+day rollover, showroom+damage+repair+paint, Cox's Bazar→Saint Martin→intro replay, `blur_level`+quality+save/reload |
| `tests/e2e/t4_scenarios.gd/.tscn` | 4 | Save-verifying | *(no `-- --test`)* | 5 multi-feature end-user flows: new player onboarding, commuter/rail/indoor pursuit escape, Campaign W hero arc (with legacy duel fallback check), Bangladesh tour+storm recovery, lifestyle/economy/salon/social loop |
| `tests/e2e/t4_regression_sweep.gd/.tscn` | 4 | Non-save | `-- --test` | Scenario 6: whole-project regression sweep (36 LOD mesh loads, 200 shops/600 unique worker IDs, 54 `story09` legacy episodes intact, 40 `.ogv` files, save guard active under `-- --test`) |
| `tests/e2e/run_e2e.sh` | Runner | Mixed | Auto per suite | Isolated `XDG_DATA_HOME`, `timeout 45`, `SCRIPT ERROR` / `Parse Error` scan, tier filtering, honest PASS/FAIL/SKIP counts and exit codes |

---

## 2. Execution Rules & Isolation

1. **Save-verifying tests (`t1_saves_state`, `t2_save_corruption`, `t3_pairwise`, `t4_scenarios`) MUST run WITHOUT `-- --test`** because `scripts/world.gd:187` sets:
   ```gdscript
   save_enabled = not OS.get_cmdline_user_args().has("--test")
   ```
2. **Non-save tests (`t1_core_assets`, `t2_boundaries`, `t4_regression_sweep`) MUST run WITH `-- --test`**.
3. **Every test runs inside its own isolated `XDG_DATA_HOME`** with `timeout 45` so tests are order-independent, self-contained, and never pollute the user's save directory.
4. **No `/tmp` scratch leakage:** `run_e2e.sh` creates temp directories under `${E2E_TMP_ROOT:-$PROJECT_ROOT/.e2e_tmp}` and cleans them up on exit via `trap`.

---

## 3. Running the Suite

From `/home/antigravity/urban_legacy`:

```bash
# Run all 4 tiers (strict: exits 0 only when FAIL=0 and SKIP=0)
./tests/e2e/run_e2e.sh all

# Run a single tier
./tests/e2e/run_e2e.sh 1
./tests/e2e/run_e2e.sh 2
./tests/e2e/run_e2e.sh 3
./tests/e2e/run_e2e.sh 4

# Pre-M6 baseline CI check (fails on real FAIL/SCRIPT ERROR, allows NOT_YET_WIRED skips)
./tests/e2e/run_e2e.sh all --allow-unwired
```

### Environment Variables
- `GODOT_BIN` — path to Godot binary (default: `/home/antigravity/.local/bin/godot`)
- `E2E_TIMEOUT` — per-test timeout in seconds (default: `45`)
- `E2E_TMP_ROOT` — base directory for isolated `XDG_DATA_HOME` sandboxes (default: `$PROJECT_ROOT/.e2e_tmp`)

---

## 4. Honest Result Semantics & Exit Codes

Every assertion produces one of three outcomes — **no fake passes**:
- **`PASS`**: Live runtime code/asset genuinely satisfied the requirement/contract.
- **`FAIL`**: Real defect, regression, broken contract, `SCRIPT ERROR`, `Parse Error`, or timeout.
- **`SKIP [NOT_YET_WIRED]`**: Target M1–M6 feature file/method/wiring is not yet present on disk. Recorded transparently so M6/M7 tracks completion cleanly without falsifying test status.

| Exit Code | Meaning |
| :---: | --- |
| `0` | All checks passed (`FAIL=0, SKIP=0`, or `FAIL=0` when `--allow-unwired` is explicitly passed) |
| `1` | One or more real `FAIL`, `SCRIPT ERROR`, `Parse Error`, missing file, or `timeout` |
| `2` | Zero real failures, but one or more `NOT_YET_WIRED` skips remain (pending M1–M6) |

---

## 5. Known Variances
- **Non-deterministic fields:** `social_feed_v` post IDs embed `Time.get_ticks_msec() % 100000`; tests compare returned `post.id` dynamically instead of hardcoding.
- **M1–M6 concurrency:** `t1_core_assets`, `t1_saves_state`, `t2_boundaries`, `t3_pairwise`, and `t4_scenarios` probe optional new APIs (`set_combat_state`, `tick_virtual_trains`, `clear_siren_on_indoor`, `campaign_w_manager`, `encounter_arcade_w`, S/T/U modules, `w_ch01..06` in `director.gd`) dynamically so they validate immediately once each milestone lands.
- **Audio in headless mode:** Every scene test calls `g.sound.finish_audio()` prior to `get_tree().quit(...)` to prevent lingering audio teardown issues.
- **Static `ObjectDB` exit leak (`BUG-07`):** Tracked separately under `campus14`; `run_e2e.sh` still catches all `SCRIPT ERROR` / `Parse Error` / `ERROR: Failed to load script`.
