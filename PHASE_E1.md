# URBAN LEGACY — Phase E.1 college and hostel source checkpoint

Continued from verified Phase D.2. The separate newer-chat UrbanLegacy_E1_Prototype.zip was compared byte-for-byte against D.2; its only changes were prototypes/e1/campus.gd, campus.tscn and README.md. Those original files are preserved under prototypes/e1 as a standalone historical prototype. The new integrated implementation uses scripts/campus14.gd; it does not rely on the standalone scene. No new map layout changes, mission rewrite or unrelated gameplay changes.

## New implementation

- Existing college entrance loads a new 24 × 20 m walkable interior with central corridor, two separate classrooms, library and canteen area, windows, signs, classroom boards, desks, chairs, bookshelves and collision shapes. Original campus exterior retained.
- Hostel exterior is rebaked at seven occupied levels (ground plus six upper storeys). Interior has seven physically stacked 4.2 m levels, floor slabs, shaft, gate colliders, different furnished areas and floor signs: reception, dining hall, study lounge, residence A, residence B, library, covered roof garden. The existing player enters the building using the normal entrance system.
- Lift is a real visible moving cabin with two sliding cabin-door panels, seven landing gates and bounded animated travel. Player selects a floor near the panel; player position follows the cabin during the ride, with movement locked. At arrival the destination gate opens, floor height and saved floor state update. Ground floor exit required; direct upper-floor exit blocked. Reception booking and floor services now require proximity. Removed the old global menu floor teleport. Legacy service menu can still guide the player and is retained for other systems.
- Existing college staff and one active hostel floor resident are represented in the interior. Hostel booking and study/meal/rest service states use existing player state. NPCs are simple stationary characters, not a full independently simulated hostel population.
- D.2 city map remains exactly 15 × 15 km; layout11.gd is byte-identical. Existing overall graphics and other gameplay systems retained. Only hostel exterior model and two interior systems, their HUD access and related test route changed.

## Gate and limitations

20 headless suites, 497 passing checks (460 from D.2 including the adapted hostel service navigation, plus 37 E.1 checks), zero final failed checks. Initial map suite hit the 65-second test timeout with 37 successful assertions; it was rerun with 240 seconds and all 42 passed. Six actual desktop Godot OpenGL Compatibility screenshots, scripted camera positions. New checks include seven destinations, correct landing colliders, room booking, blocked remote/unauthorized selection, moving cabin/player, floor height, library activity, exit and cleanup. Headless tests intentionally use direct scripted placement for deterministic access, not end-to-end human navigation. The college and hostel are original procedural approximations rather than exact real buildings; doors/fixtures and furniture are simplified. Building entry still loads the existing separate interior zone; lift player movement uses the analytic floor controller, not independent rigid-body elevator physics. No stairway or independent student schedules yet. D.2 Android/Vivo Y17s performance remains unverified, as does this E.1 update's mobile performance; no APK provided. Next E.2 not started. 

The region-specific vehicle showroom/garage/workshop request remains scheduled: distinct premises in E.4, regional vehicle stock/model generation in K, ownership and customization in L. Nothing from those later phases has been added here.

## Tests
| Suite | Passed |
|---|---:|
| boundary11 | 22 |
| campus14 | 37 |
| cast95 | 70 |
| chapter98 | 16 |
| city10 | 9 |
| field10 | 14 |
| graphics091 | 24 |
| graphics12 | 31 |
| graphics13 | 31 |
| major09 | 25 |
| mirpur98 | 41 |
| patch94 | 18 |
| patch97 | 28 |
| persist | 2 |
| ride94 | 11 |
| save10 | 7 |
| session11 | 23 |
| touch96 | 8 |
| tour99 | 38 |
| world11 | 42 |
| **Total** | **497** |

Open project.godot in Godot 4.8. Test scene: res://tests/campus14.tscn, isolated save. Actual render capture: res://tests/visual_capture14.tscn with -- --out=ABSOLUTE_PATH. Raw logs and six frames are under evidence/E1. Older phase reports and standalone prototype are retained for provenance, not the current implementation.
