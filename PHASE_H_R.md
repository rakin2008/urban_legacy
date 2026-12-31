# URBAN LEGACY — Phase H (Map Overlay) & Phase R (Police AI) Checkpoint Report

Date: 2026-12-29
Engine: `Godot Engine v4.8.stable.official.6b1d9928d` (Linux x86_64 headless)
Base: Verified `J.2` & `K` checkpoint

## Delivered
### Phase H (`BUG-06`) — Gangstar Vegas-style Interactive Map Overlay
1. **`scripts/map_overlay_h.gd`:**
   - Smooth continuous zoom (`MIN_ZOOM = 0.55`, `MAX_ZOOM = 2.8`), pinch-zoom ratio helper (`apply_pinch()`), and selection resolver (`select_at()`).
   - Four fictional original gang territories (`Mirpur Signal Syndicate`, `Madhabdi Freight Crew`, `Hill Crest Couriers`, `Harbor Tide Collective`) with translucent overlays, borders, boss identities, and story summaries.
2. **`scripts/mobile_hud.gd`:**
   - Integrated `map_overlay_h` into `map_view()` with darker map canvas, translucent gang territories overlay, `+` / `−` zoom buttons (`nav_h_zin`, `nav_h_zout`), and collapsible side list (`nav_h_list` → `HIDE LIST` / `LIST`) for wide full-screen view with territory/boss popup readout.

### Phase R (`BUG-02`) — Fictional Non-Graphic Police AI & Wanted State Machine
1. **`scripts/police_ai_r.gd`:**
   - Deterministic event-based wanted level (`0..5`) with event cooldown to prevent unexpected jumps.
   - Explicit state machine: `CLEAR`, `PATROL`, `PURSUIT`, `SEARCH`, `ARREST`.
   - Distance-based sight/lose checks (`SIGHT_RADIUS = 52 m`, `LOSE_RADIUS = 68 m`), smooth non-graphic patrol pursuit movement, evasion decay back to `CLEAR`, and non-graphic arrest handoff into existing `city10` custody/court/bail/jail flow.
   - Persistent `wanted_stars` and `state` saved via `services11` flags (`police_r_stars`, `police_r_state`).
2. **`scripts/world.gd`:**
   - Bound `police_ai` to `world` and `services11`, forwarded `register_incident()`, stepped `police_ai.step(dt)` inside `update_civic()`, and called `police_ai.clear_wanted()` on `close_case()`.

## Verification Results (Godot 4.8 Headless)
| Suite | Mode | PASS | FAIL | Exit Code |
| --- | --- | ---: | ---: | ---: |
| `phase_hr` | save | 23 | 0 | 0 |
| `navigation_h` | save | 44 | 0 | 0 |
| `motion_blur_k` | save | 26 | 0 | 0 |
| `economy_j` | save | 40 | 0 | 0 |
| `access_fix` | `-- --test` | 123 | 0 | 0 |
| `vehicle_g` | `-- --test` | 32 | 0 | 0 |
| **Total** | | **288** | **0** | **0** |

Logs stored under `evidence/H_R/`.

## Honest Caveats
- Two-finger pinch gesture hardware testing, real Android GPU rendering of territories, and police **vehicle** pursuit units still need follow-up/device testing.
- Remaining major phases (L showrooms/workshops, M properties, N/O physical metro/tour railway/crossings, P destination cinematics, Q weather recovery, S–W sports/esports/Sohan/campaign, X–Z Android optimization & APK) remain queued.
