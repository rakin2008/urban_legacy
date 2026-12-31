# URBAN LEGACY — Cross-AI Transfer Handover (2026-12-30)

Open the extracted Godot 4.8 project containing `project.godot`. **Do NOT rebuild from scratch.**

- **Engine:** Godot `4.8-stable` (`gl_compatibility` renderer, Android ARM64 target)
- **Verified Checkpoint:** **Wave 1 (M1–M5) + Remediation Fixes Complete | Phases I.3B–R Core + 3D Rail Crossings + 4 Multi-Shot V2 Cinematics**
- **Exact Next Step:** **M6 Integration** (wire the 7 exact `SKIP` items from `tests/e2e/run_e2e.sh all`, integrate `campaign_w_manager.gd`/`encounter_arcade_w.gd` into `world.gd`/`mobile_hud.gd`/`map_overlay_h.gd`, and merge S/T/U modules from `handoff/UrbanLegacy_Master_Integration_Pack.zip`).
- **Latest Verified Tests (Godot 4.8 headless, 2026-12-30):**
  - `tests/e2e/run_e2e.sh all`: **347 PASS, 0 FAIL, 7 SKIP (all M6-tagged), 0 SCRIPT_ERRORS**
  - `tests/campaign_w_test.tscn`: **all PASS, 0 FAIL, 0 SCRIPT_ERRORS**
  - `tests/rail_crossing_3d.tscn`: **22 PASS, 0 FAIL**
- **Hardware Note:** Real Android device FPS/RAM/thermal/GPU High-Ultra/APK install tests are **NOT yet verified** (requires physical Android hardware such as Vivo Y17s). Never claim device testing passed without real measurement.

## Preserved Assets & Systems (Do Not Remove or Break)
- All 12 original character profiles & 36 persona LOD `.res` files (re-baked clean: `degen=0, windFlip=0, severe=0`)
- All 26 vehicle `.res` models + 18 door splits (re-baked clean: `drift=0/26, DOORS_OK=18/18`) & `Fleet.STOCK` indices `0..23`
- All 200 ordinary shops (600 deterministic worker IDs; excludes banks/jewellery/garages/showrooms/workshops)
- Access Fix USE/ENTER/DRIVE/RIDE handler & 20 accessible interiors (`access_fix` 123/123)
- Atomic SHA-256 checksummed saves (`user://mirpur03.cfg` via `scripts/session11.gd`)
- All 40 cinematic `.ogv` clips (`area_intro_22`, `area_intro_5`, `area_intro_7`, `w_ch01` upgraded to Multi-Shot V2; `chapter_0`, `area_intro_0`, `area_intro_3` upgraded to realistic V1)
- Strict safety rule: Keep all combat, boss, gang, villain, and police gameplay strictly **fictional, non-graphic arcade-style action** (zero real-world harmful mechanics).
- Testing rule: Save-verifying tests MUST run **without** `-- --test` inside isolated `XDG_DATA_HOME` with `timeout 45`.

## Authoritative Roadmap (A–Z Preserved)
See `MASTER_PLAN.md`, `DEVELOPMENT_PROGRESS.md`, `NEXT_TASKS.md`, `PROJECT.md`, `TEST_INFRA.md`, `TEST_READY.md`, and `CHANGELOG.md` for full details.
- **Done (headless):** A, B, C (core), D (M1/M2/M3 art/shader/mesh upgrade), E, F, G (core + V2 clips), H, I (I.3B 100% + M4 AI), R (police AI/patrol/siren/military zone).
- **Backend Ready / M6 Wiring Pending:** J (`economy_j`/`salon_j`), K (`blur_level` load & showroom 8→24), L/M (`assets_lm`), O (`dhaka_central` clip align & live train ticker), P (`tourism_p` 5→23), Q (`weather_recovery_q`), S/T/U (drafts in `handoff/UrbanLegacy_Master_Integration_Pack.zip`), V (`social_feed_v` polish), W (54-mission `campaign_w_manager.gd` + `encounter_arcade_w.gd` + `factions_bosses_w.json` HUD/map cutover), X.2–X.5.
- **Hardware-Only Deferred:** C/D/H/K/X.6/Y/Z real Android device testing & final signed APK export.
