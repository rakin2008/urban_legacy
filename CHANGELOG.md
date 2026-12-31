# URBAN LEGACY — Changelog

## 2026-12-29 — Phase I.3B (Godot 4.8 headless verified)
- **Added:** Deterministic commuter/traveler identities & clock/traffic routines for all 16 pooled traffic occupants (`scripts/street_life.gd`).
- **Added:** Clock-based platform passenger routines (`passenger_tick`) and stadium spectator routines (`scripts/life.gd`).
- **Added:** `civilian_i3_*` routine metadata on scheduled legacy college students & hostel resident (`scripts/campus14.gd`).
- **Added:** Non-graphic vehicle/sprinting-player close-pass dodge & startle reaction with cooldown (`scripts/street_ai19.gd`).
- **Updated:** Deduplicated census splits `traffic`, `legacy_campus`, `platform_passengers`, and `spectators` into live `*_lifestyle` vs static buckets strictly checking live `civilian_i3_activity` metadata (`scripts/npc_census_i.gd`).
- **Added:** Unified cross-AI handover docs (`MASTER_PLAN.md`, `DEVELOPMENT_PROGRESS.md`, `BUG_REPORT.md`, `NEXT_TASKS.md`, `TEST_REPORT.md`, `CHANGELOG.md`, `PHASE_I3B.md`) and `evidence/I3B/*.log`.
- **Verified:** Godot 4.8 headless — 9 suites, **410 passing assertions**, **0 failures**. `census_i3` sampled outdoor actor-observations rose from `214/382 (56.02%)` to `382/382 (100.0%)`.

## 2026-12-29 — Phase J.1 (Godot 4.8 headless verified)
- **Added:** `scripts/economy_j.gd` — dual-currency manager (**TAKA** + **Legacy Bond**), bank/ATM ledger (last 50 entries), duplicate-safe daily jobs, jewellery/gold/diamond valuables registry, denomination breakdown helper.
- **Updated:** `scripts/world.gd` (bound `economy_j` to `services11`), `scripts/city10.gd` (display `LB` alongside `TK` in status header).
- **Added:** `tests/economy_j.tscn` & `tests/economy_j.gd` (40 checks incl. real disk save), `PHASE_J1.md`, `evidence/J1/*.log`.
- **Verified:** `economy_j` 40/40, `shop200_i` 94/94, `access_fix` 123/123, `touch96` 8/8 — **265 PASS, 0 FAIL**.

## 2026-12-29 — Phase J.2 & Phase K Motion Blur (Godot 4.8 headless verified)
- **Added (J.2):** Interactive `bank`, `jewellery`, and `notes` pages in `scripts/city10.gd` wired to `economy_j` + 4 original fictional currency SVG assets in `assets/currency/`.
- **Fixed (K / BUG-04):** Added persistent `blur_level` (`Off/Low/Medium/High`), `set_motion_blur()`, and forward-speed scaled motion blur in `scripts/world.gd`.
- **Added:** `tests/motion_blur_k.tscn` & `tests/motion_blur_k.gd`, `PHASE_J2_K.md`, `evidence/J2_K/*.log`.
- **Verified:** `motion_blur_k` 18/18, `economy_j` 40/40, `vehicle_g` 32/32, `access_fix` 123/123, `shop200_i` 94/94, `touch96` 8/8 — **315 PASS, 0 FAIL**.

## 2026-12-29 — Phase J.2 & Phase K UI/Stability Polish (Godot 4.8 headless verified)
- **Updated (`scripts/city10.gd`):** Rendered all 4 imported fictional currency SVG textures (`ul_note_100.svg`, `ul_note_500.svg`, `ul_note_1000.svg`, `ul_legacy_bond.svg`) directly on the `notes` page alongside denomination counts & small-change summary.
- **Updated (`scripts/mobile_hud.gd`):** Added interactive **`MOTION BLUR / OFF | LOW | MEDIUM | HIGH`** toggle button in the `SETTINGS` screen wired to `g.set_motion_blur()`.
- **Updated (`scripts/vehicle.gd`):** Added speed-scaled steering damping (`4.3` → `3.15`), clamped roll/pitch lerp factors (`clampf(..., 0, 1)`), and heavier roll damping for `BUS`/`TRUCK`.
- **Fixed (`tests/motion_blur_k.gd`):** Explicit `String` typing on `fpath`; added 4 `Texture2D` load checks and 4 Settings UI toggle cycle checks.
- **Verified:** `motion_blur_k` 26/26, `economy_j` 40/40, `vehicle_g` 32/32, `access_fix` 123/123, `shop200_i` 94/94, `touch96` 8/8 — **323 PASS, 0 FAIL** (`evidence/J2_K_polish/`).

## 2026-12-29 — Phase H (Map Overlay) & Phase R (Police AI) (Godot 4.8 headless verified)
- **Added (`scripts/map_overlay_h.gd`):** Continuous zoom (`0.55–2.8`), pinch-zoom helper, 4 fictional gang territories with boss/story info, selection resolver.
- **Updated (`scripts/mobile_hud.gd`):** Integrated territories overlay, `+`/`−` zoom buttons, and `HIDE LIST` / `LIST` toggle into `map_view()`.
- **Added (`scripts/police_ai_r.gd`):** Event-based `0..5` wanted stars with cooldown, `CLEAR/PATROL/PURSUIT/SEARCH/ARREST` state machine, evasion decay, non-graphic patrol pursuit & `city10` custody handoff, disk persistence.
- **Updated (`scripts/world.gd`):** Bound `police_ai`, wired into `register_incident()`, `update_civic()`, and `close_case()`.
- **Added:** `tests/phase_hr.tscn` & `tests/phase_hr.gd`, `PHASE_H_R.md`, `evidence/H_R/*.log`.
- **Verified:** `phase_hr` 23/23, `navigation_h` 44/44, `motion_blur_k` 26/26, `economy_j` 40/40, `access_fix` 123/123, `vehicle_g` 32/32 — **288 PASS, 0 FAIL**.

## 2026-12-29 — Phase O, L/M, & V Foundations (Godot 4.8 headless verified)
- **Added (`scripts/rail_crossing_o.gd`):** 4 railway crossings, `OPEN/CLOSING/CLOSED/TRAIN_PASSING/OPENING` state machine, warning light/bell flags, traffic-stop check.
- **Added (`scripts/social_feed_v.gd`):** Persistent fictional social feed (40-post cap, likes/comments/shares) + Sohan video recording flow (`dance_wave`, `comedy_skit`, `street_gesture`, `city_vlog`).
- **Added (`scripts/assets_lm.gd`):** Showroom/workshop vehicle ownership/repair/paint + 3 businesses (7-day capped income) + 6 homes (view-before-buy & door access).
- **Updated (`scripts/world.gd`):** Declared, bound, and stepped managers (`rail_crossing_o.step(dt)`).
- **Added:** `tests/phase_olv.tscn` & `tests/phase_olv.gd`, `PHASE_OLMV.md`, `evidence/O_L_M_V/*.log`.
- **Verified:** `phase_olv` 39/39, `phase_hr` 23/23, `economy_j` 40/40, `motion_blur_k` 26/26, `navigation_h` 44/44, `access_fix` 123/123 — **295 PASS, 0 FAIL**.

## 2026-12-29 — Live Gameplay UI & AI Wiring (Godot 4.8 headless verified)
- **Updated (`scripts/street_life.gd`):** Live AI traffic now stops automatically when `world.rail_crossing_o.should_stop_vehicle(car.position)` is true.
- **Updated (`scripts/mobile_hud.gd`):** Rendered live Wanted Stars (`★`) and Police AI state (`PURSUIT` / `SEARCH`) badge directly beneath the minimap during active wanted levels.
- **Updated (`scripts/city10.gd`):** Added interactive **`properties`** (`Properties / Biz` — view-first homes & 7-day capped business income) and **`social`** (`Sohan / Social` — frame → record → post → like → share) pages reachable from `CITY SERVICES`.
- **Expanded (`tests/phase_olv.gd`):** Added 8 UI hook assertions (total 47/47 PASS).
- **Verified:** `phase_olv` 47/47, `phase_hr` 23/23, `motion_blur_k` 26/26, `economy_j` 40/40, `access_fix` 123/123, `street_ai19` 49/49 — **308 PASS, 0 FAIL** (`evidence/LIVE_WIRING/`).

## 2026-12-29 — Phase H Completion (Godot 4.8 headless verified)
- **Updated (`scripts/map_overlay_h.gd`):** Added categorized POI icons for all 28 landmarks (`H/P/M/C/S/G/E/R/T/B/W`), `build_spot_info()`, `draw_poi_icon()`, `draw_popup_card()`, and defaulted `show_side_list = false` (clean wide dark map without permanent side name list).
- **Updated (`scripts/mobile_hud.gd`):** Wired real two-finger multi-touch pinch zoom (`map_touches_h`, `map_pinch_dist_h`, `map_pinch_active_h`), territory popup + GPS waypoint routing on tap, curved HP & Armor rim arcs around circular minimap (`draw_curved_vitals`), and standalone one-tap `skill_quick_h` trigger button beside `characters_f`.
- **Updated (`tests/phase_hr.gd`, `tests/navigation_h.gd`):** Added multi-touch pinch zoom, 28-POI style, popup card/clear, curved armor HUD state, and `skill_quick_h` tests; updated `navigation_h.gd` to open optional `nav_h_list` before tapping `nav_h_2`.
- **Verified:** `phase_hr` 34/34, `navigation_h` 44/44, `character_f` 112/112, `access_fix` 123/123, `touch96` 8/8 — **321 PASS, 0 FAIL** (`evidence/H_COMPLETE/`).

## 2026-12-29 — Phase R Completion (Godot 4.8 headless verified)
- **Updated (`scripts/police_ai_r.gd`):** Added physical pooled police patrol vehicle (`Vehicle`, slot 7) with alternating red/blue roof beacons (`siren_red`/`siren_blue`), pursuit steering/speed & cleanup on `CLEAR`; fictional Restricted Sector 04 military zone (`(-4200, 0, -4200)`, 280 m radius) with warning toast, 3 s trespass escalation, and persisted clearance flag (`police_r_mil_pass`); non-graphic arrest/escort arm gesture before `city10` custody handoff.
- **Updated (`scripts/world.gd`):** Initialized `police_ai.setup_patrol_vehicle()` inside `make_civic_npcs()`.
- **Updated (`scripts/map_overlay_h.gd`):** Added `Restricted Sector 04` perimeter overlay to the interactive map.
- **Expanded (`tests/phase_hr.gd`):** Added patrol car pursuit, alternating siren, arrest escort gesture, restricted zone warning/escalation/clearance, and disk persistence checks (43/43 PASS).
- **Verified:** `phase_hr` 43/43, `navigation_h` 44/44, `vehicle_g` 32/32, `access_fix` 123/123, `phase_olv` 47/47 — **289 PASS, 0 FAIL** (`evidence/R_COMPLETE/`).

## 2026-12-29 — Phases J, K, L, M, O, P, Q Expansion (Godot 4.8 headless verified)
- **Added (`scripts/salon_j.gd`):** 6 hairstyles, daily hair growth, persisted per character.
- **Updated (`scripts/fleet.gd`):** Expanded `Fleet.STOCK` from 18 → **24 vehicles** (supercars, sedan, SUV, bike).
- **Updated (`scripts/assets_lm.gd`):** Expanded to **12 properties** & **4 businesses**, showroom test-drive, bargaining (88–100%), property upgrades (Lv 0–3).
- **Added (`scripts/tour_rail_o.gd`):** **22-stop** tour railway + **Saint Martin** ship itinerary, solo/group booking, announcements, optional exit.
- **Added (`scripts/tourism_p.gd`):** Regional foods, wildlife, hospital linkage, station-exit unique intro cinematic trigger + replay.
- **Added (`scripts/weather_recovery_q.gd`):** `CLEAR/RAIN/STORM/FLOOD/RECOVERING`, power outage, NPC shelter, optional recovery missions (`TAKA`+`LB`), automatic recovery.
- **Updated (`scripts/world.gd`):** Declared, bound, and stepped new managers.
- **Verified:** `phase_jklmopq` 38/38, `phase_olv` 47/47, `phase_hr` 43/43, `vehicle_g` 32/32, `economy_j` 40/40, `access_fix` 123/123 — **323 PASS, 0 FAIL** (`evidence/JKLMOPQ/`).

## 2026-12-29 — Phase O & P Scenic 15-Second Cinematic Video Playback (Godot 4.8 headless verified)
- **Updated (`scripts/director.gd`):** Extended `video_path()` to authorize `area_intro_0..22.ogv` and added `play_scenic_clip(clip_key, subtitle)` using existing `VideoStreamPlayer`.
- **Updated (`scripts/tour_rail_o.gd`):** Mapped all **22 tour railway stops** + **Saint Martin Coral Ferry** to exact matching `area_intro_*.ogv` clips with Bengali scenic captions, auto-start on trip booking, auto-stop at 15 s arrival, and `skip_scenic_video()`.
- **Updated (`scripts/tourism_p.gd`):** Aligned all 5 destination intro clip paths exactly with `assets/cinematics/catalog.json` (`rangamati=0`, `chattogram=1`, `sylhet=2`, `coxs_bazar=3`, `saint_martin_island=22`).
- **Expanded (`tests/phase_jklmopq.gd`):** Verified all 22 stops + ship resolve to real `VideoStream` `.ogv` assets, start/stop properly, and support skip.
- **Verified:** `phase_jklmopq` 44/44, `video_h` 28/28, `cinematic_g` 49/49 — **121 PASS, 0 FAIL** (`evidence/SCENIC_O/`).

## 2026-12-29 — Realistic Cinematic Video Upgrade Batch 1 (5 Flagship Clips)
- Replaced 5 flat 2D motion-illustration `.ogv` clips with photorealistic `960×540` 24 fps Ken-Burns pan/zoom + fade-in/out Theora `.ogv` videos generated from original AI artwork:
  - `area_intro_22.ogv` (Saint Martin Coral Island, 15s, 9.1 MB)
  - `area_intro_3.ogv` (Cox's Bazar Sunset, 15s, 4.3 MB)
  - `area_intro_0.ogv` (Rangamati Kaptai Lake, 15s, 5.9 MB)
  - `chapter_0.ogv` (Dhaka/Mirpur Rainy Dusk, 12s, 6.5 MB)
  - `w_ch01.ogv` (Fictional Urban Boss Rooftop, 12s, 2.5 MB)
- **Verified in Godot 4.8 headless:** `phase_jklmopq` 44/44, `video_h` 28/28, `cinematic_g` 49/49 — **121 PASS, 0 FAIL**.

## 2026-12-29 — Multi-Shot V2 Cinematics, 3D Physical Railway Crossings & Crowd NPC Crash Fix
- **Updated Cinematics (V2 multi-shot, `xfade` transitions, varied camera motion, Bengali+English caption bars):**
  - `assets/cinematics/area_intro_22.ogv` — Saint Martin Island: aerial island → tropical reef fish school → close-up coral reef fish → wooden boat in waves (15.0s, 4 shots, 4.55 MB).
  - `assets/cinematics/area_intro_5.ogv` — Khulna / Sundarbans: misty forest lake → running wild elephants → leaping spotted deer in mangrove water (15.0s, 3 shots, 5.11 MB).
  - `assets/cinematics/area_intro_7.ogv` — Rangpur Rural Train Route: moving train window view → farmers harvesting rice beside tracks → train crossing sunset river bridge (15.0s, 3 shots, 4.98 MB).
  - `assets/cinematics/w_ch01.ogv` — Urban Boss & Gang Warning: dark rainy Dhaka → rooftop boss & crew → dramatic tight boss close-up → crimson tension close (12.0s, 4 shots, 1.88 MB).
  - **Uploaded MP4 previews to Google Drive:** folder `URBAN_LEGACY_Cinematics_Preview` (`1ke0Mn-mRQc-0RwoEAebgXhxdvtjFhs2C`).
  - **Quota note:** Image generation quota (`gemini-nano-banana-3`) paused after 8 additional frames (~4h 38m remaining); tea-drinking & remaining clips queued for next reset.
- **Added (`scripts/rail_crossing_view_o.gd`):** Physical 3D railway crossings for all 4 intersections (`mirpur_north`, `madhabdi_east`, `village_bend`, `hill_pass`) — steel rails, timber sleepers, crossbuck `X` signs, striped hinged barrier arms synced to `row.gate`, twin alternating emissive red warning beacons synced to `row.warning`/`row.blink`, bell flag, indoor hide, and 260 m distance culling.
- **Updated (`scripts/world.gd`):** Declared, attached, initialized, and per-frame synced `rail_crossing_view_o`.
- **Added (`tests/rail_crossing_3d.tscn` & `tests/rail_crossing_3d.gd`):** **22 PASS, 0 FAIL** (`evidence/RAIL_3D/rail_crossing_3d.log`).
- **Fixed (`scripts/human.gd`):** Added null guards on `cup` (L168) and `phone` (L222) preventing `Nil` `rotation` crashes when crowd NPCs enter `phone_mode` or `sip` without attached prop meshes (verified zero `SCRIPT ERROR` in `story09`).
- **Regression verified (Godot 4.8 headless):** `phase_jklmopq`, `phase_olv`, `video_h`, `cinematic_g`, `rail_crossing_3d` (22/22), `access_fix`, `navigation_h`, `phase_hr`, `recreation16` (0 failures), `chapter98` (0 failures). Pre-existing legacy `story09` entry mismatches (15) remain logged pending Phase W cutover.

