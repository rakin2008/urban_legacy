# URBAN LEGACY — Phase O (Railway Crossing), Phase L/M (Assets & Properties), & Phase V (Sohan Social Feed)

Date: 2026-12-29
Engine: `Godot Engine v4.8.stable.official.6b1d9928d` (Linux x86_64 headless)
Base: Verified `H`/`R` checkpoint

## Delivered
1. **Phase O — `scripts/rail_crossing_o.gd`:**
   - 4 regional railway-road intersections (`mirpur_north`, `madhabdi_east`, `village_bend`, `hill_pass`).
   - State machine: `OPEN` → `CLOSING` → `CLOSED` → `TRAIN_PASSING` → `OPENING` → `OPEN`.
   - Warning light blink, bell audio cue flag, normalized gate barrier angle, and `should_stop_vehicle(pos)` traffic queue check.
   - Stepped inside `world.gd:update_civic(dt)`.
2. **Phase V — `scripts/social_feed_v.gd`:**
   - Persistent fictional social feed (capped at 40 posts) via `services11` (`social_v_posts`) with likes, comments (max 20/post), and shares.
   - Sohan video recording flow (`IDLE` → `FRAMING` → `RECORDING` → posted) supporting `dance_wave`, `comedy_skit`, `street_gesture`, `city_vlog`.
3. **Phase L & M — `scripts/assets_lm.gd`:**
   - Adapted from handoff `08`/`09` drafts and bound to `services11`:
     - **L (Showrooms/Workshops):** `purchase_vehicle`, `vehicle_condition`, `repair_vehicle`, `paint_vehicle` with duplicate-purchase & location guards.
     - **M (Businesses/Properties):** 3 businesses (`cafe`, `bookshop`, `garden_shop`) with 7-day capped income collection + 6 homes (`studio`, `flat`, `village_home`, `townhouse`, `hill_villa`, `coast_resort`) with view-before-buy and owned-door access checks.
4. **Tests:** `tests/phase_olv.tscn` & `tests/phase_olv.gd` (39 assertions incl. disk save persistence).

## Verification Results (Godot 4.8 Headless)
| Suite | Mode | PASS | FAIL | Exit Code |
| --- | --- | ---: | ---: | ---: |
| `phase_olv` | save | 39 | 0 | 0 |
| `phase_hr` | save | 23 | 0 | 0 |
| `economy_j` | save | 40 | 0 | 0 |
| `motion_blur_k` | save | 26 | 0 | 0 |
| `navigation_h` | save | 44 | 0 | 0 |
| `access_fix` | `-- --test` | 123 | 0 | 0 |
| **Total** | | **295** | **0** | **0** |

Logs stored under `evidence/O_L_M_V/`.

## Remaining Work / Honest Caveats
- All new managers are runtime-tested and save-persistent; connecting full 3D visual gates/lights/sounds to `rail_crossing_o`, full 3D Sohan animation/camera UI to `social_feed_v`, and walk-in 3D interiors for all new `homes` remain future integration passes.
- Real Android device testing (FPS, RAM, touch, APK export) remains pending in this remote Linux VM.
