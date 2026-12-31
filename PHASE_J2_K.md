# URBAN LEGACY — Phase J.2 & Phase K (Motion Blur) Checkpoint Report

Date: 2026-12-29
Engine: `Godot Engine v4.8.stable.official.6b1d9928d` (Linux x86_64 headless)
Base: Verified `J.1` checkpoint

## Delivered
### Phase J.2 — Bank/ATM, Jewellery & Fictional Currency Notes
1. **`scripts/city10.gd`:**
   - Added interactive `bank`, `jewellery`, and `notes` pages reachable from `CITY SERVICES` (`home`).
   - **Bank / ATM (`bank`):** Live wallet `TK`, bank `TK`, `LB`, ledger count, most recent transaction readout, and `dep500`/`dep2000`/`wit500`/`wit2000` buttons wired to `economy_j`.
   - **Jewellery & Gems (`jewellery`):** Buy/sell UI for `Gold Ring`, `Gold Chain`, `Diamond Pendant`, `Heritage Watch` (`TK`), and `Legacy Crest` (`LB` exclusive, non-resellable) with live owned counts.
   - **Wallet Notes (`notes`):** Live fictional denomination breakdown cards (`TK 1000`, `500`, `200`, `100`, `50`, `20`, `10`) plus `LB` progression token count.
2. **Original Fictional Currency SVG Artwork (`assets/currency/`):**
   - `ul_note_100.svg`, `ul_note_500.svg`, `ul_note_1000.svg`, `ul_legacy_bond.svg` (clearly labeled fictional in-game currency).

### Phase K (`BUG-04`) — Adjustable Motion Blur & Forward-Speed Scaling
1. **`scripts/world.gd`:**
   - Added `blur_level` (`0 = Off`, `1 = Low`, `2 = Medium`, `3 = High`), `BLUR_NAMES`, and `set_motion_blur(level)` helper.
   - Persisted `blur_level` in `user://mirpur03.cfg` (`pref("blur_level", 1)` and `save()`).
   - Fixed `_process(dt)` so motion blur respects `blur_level` (instead of hardcoded `quality >= 2`), clears immediately on `Off`, reduces turn-only smear while driving, and scales naturally with forward vehicle speed with safe per-level caps (`0.0`, `0.0016`, `0.0030`, `0.0046`).

## Verification Results (Godot 4.8 Headless)
| Suite | Mode | PASS | FAIL | Exit Code |
| --- | --- | ---: | ---: | ---: |
| `motion_blur_k` | save | 18 | 0 | 0 |
| `economy_j` | save | 40 | 0 | 0 |
| `vehicle_g` | `-- --test` | 32 | 0 | 0 |
| `access_fix` | `-- --test` | 123 | 0 | 0 |
| `shop200_i` | save | 94 | 0 | 0 |
| `touch96` | save | 8 | 0 | 0 |
| **Total** | | **315** | **0** | **0** |

Logs saved under `evidence/J2_K/`.

## Remaining Caveats
- Android real-device GPU check for motion blur visual feel, FPS, and High/Ultra presets remains pending.
- Remaining Phase K scope (expanding toward 20–30 vehicle types, deeper suspension/tyre grip tuning, speedometer HUD polish) stays queued for subsequent passes.
