# URBAN LEGACY — Test Report (Phase I.3B)

Date: 2026-12-29
Engine: `Godot Engine v4.8.stable.official.6b1d9928d` (Linux x86_64 headless)
Isolation: Each run used a clean temporary `XDG_DATA_HOME` directory. Save-verifying suites ran without `-- --test` (because `world.gd:167` disables `save_enabled` when `--test` is present).

## I.3A Baseline Verification
| Suite | Mode | PASS | FAIL | Result |
| --- | --- | ---: | ---: | --- |
| `census_i3` | `-- --test` | 1 | 0 | `214/382 = 56.02%` (Preset 0: `51.92%`, Preset 1: `60.92%`) |
| `civilian_i3` | save | 37 | 0 | PASS |
| `street_ai19` | save | 49 | 0 | PASS |

## I.3B Post-Change Verification
| Suite | Mode | PASS | FAIL | Exit Code | Log |
| --- | --- | ---: | ---: | ---: | --- |
| `census_i3` | `-- --test` | 1 | 0 | 0 | `evidence/I3B/census_i3.log` (`382/382 = 100.0%`) |
| `civilian_i3` | save | 37 | 0 | 0 | `evidence/I3B/civilian_i3.log` |
| `street_ai19` | save | 49 | 0 | 0 | `evidence/I3B/street_ai19.log` |
| `access_fix` | `-- --test` | 123 | 0 | 0 | `evidence/I3B/access_fix.log` |
| `shop200_i` | save | 94 | 0 | 0 | `evidence/I3B/shop200_i_save.log` |
| `campus14` | `-- --test` | 38 | 0 | 0 | `evidence/I3B/campus14.log` |
| `venue_i` | `-- --test` | 37 | 0 | 0 | `evidence/I3B/venue_i.log` |
| `worker_i` | `-- --test` | 23 | 0 | 0 | `evidence/I3B/worker_i.log` |
| `touch96` | save | 8 | 0 | 0 | `evidence/I3B/touch96_save.log` |
| **Total** | | **410** | **0** | **0** | |

## Honest Caveats
- **Android Hardware:** Not tested in this remote Linux VM. No FPS, RAM, thermal, touch-screen, or APK-install results claimed.
- **Rendered Graphics:** Headless execution validates logic, collision, save/load, and asset loading — not visual photorealism or High/Ultra GPU shaders.
- **Census Scope:** `382/382 = 100.0%` measures sampled outdoor visible actor-observations across 5 regions × 4 times × 2 presets (street residents + traffic commuters). It is not a whole-game percentage including unloaded interiors or future-phase NPCs.
