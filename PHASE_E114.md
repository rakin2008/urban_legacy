# URBAN LEGACY – Phase E.1.4: Open-world civilian NPC routine checkpoint
Date: 29 December 2026 (Dhaka)

## World coverage
This extends E.1.3's eight campus residents to the entire addressable outdoor map using local, procedural resident identities rather than placing all models in memory. The layout11.gd world geometry source is unchanged (15 km × 15 km). All 20 exterior pedestrian model slots use the new controller; the existing 16 traffic driver models retain their pre-existing traffic logic. Not every special NPC type is included.

| Region | Cells with eligible routes / all cells | Generated resident keys |
|---|---:|---:|
| City | 2,823 / 2,828 | 10,960 |
| Villages and fields | 10,921 / 11,020 | 32,254 |
| Hills and tea plantations | 5,847 / 5,850 | 17,446 |
| Mangrove woodland | 1,629 / 1,632 | 3,250 |
| Coast | 1,170 / 1,170 | 3,510 |
| Total | 22,390 / 22,500 (99.51%) | 67,420 |

Census generated from actual production route rules in Godot, not an estimated percentage. All twenty tourism destination neighborhoods (3 × 3 cells around the anchors) have valid routes; actual pooled-model assignments also tested at samples in all five regions. The route rules exclude unsafe water, intersection roundabout and highway strips; the Saint Martin area's exposed curb edges allow coastal pedestrian routes after the initial test identified submerged shoulders. The remaining 110 cells have no eligible route. Geometry-level collision/path testing at every resident location was not performed.

99.51% is geographic cell coverage, not the percentage of all game NPC categories or a claim that 67,420 characters are concurrently alive. The 67,420 stable procedural keys represent potential local residents computed on demand; faraway routine state is reconstructed from clock and seed, not continuously simulating all of them.

## Behavior and interaction
- Unique local stable keys from cell and slot, deterministic names, face/clothing/scale, region-specific civilian role, staggered daily schedule and hunger/fatigue/social parameters.
- Residents shift among walking, work breaks, food, rest, socializing, phone use, reading and stretching. Actual 3D avatars walk toward local shoulder destinations and show relevant gestures/props. Nighttime home state is offscreen; no full home interiors or visible commute across the map. Work/social activities are local poses or walking, not complete job or group simulations. Existing characters are not overwritten.
- Proximity greeting and contextual CHAT action when no higher-priority service or existing scripted interaction occupies the action. Two friendly dialogue choices, relationship growth, area details, and return to gameplay. Saved memory follows the resident's key on revisit; up to 2,048 interacted residents are retained (oldest record evicted when full).
- 20 pooled models maximum (nine on low preset), selected by proximity. A 76 m visual radius, small local route cache, sampled activity update and existing skeleton LOD limit memory and CPU load; no measured phone frame-rate claim.
- Campus 8-person needs AI, 3D recreation, and 5,000 TK hostel / 2,500 TK college fee systems unchanged.

## Verification
Godot 4.8 headless gameplay, real scene code, isolated saves, scripted inputs and state probes. The initial destination test found 19/20, then passed 20/20 after coastal curb route correction. Final new tests include 49 gameplay assertions and 3 full-map census assertions. Prior campus/recreation/world/graphics/session/touch and related checks rerun.

| Suite | Passing checks | Status |
|---|---:|---|
| boundary11 | 22 | Pass |
| campus14 | 37 | Pass |
| city10 | 9 | Pass |
| graphics13 | 31 | Pass |
| patch94 | 18 | Pass |
| persist | 2 | Pass |
| recreation16 | 64 | Pass |
| session11 | 23 | Pass |
| street_ai19 | 49 | Pass |
| street_census19 | 3 | Pass |
| student_ai18 | 15 | Pass |
| touch96 | 8 | Pass |
| world11 | 42 | Pass |
| **Total** | **323** | **13 suites passed** |

Persist reports two true values rather than PASS lines. Final logs are in evidence/E114; prior E.1.3 logs retained. The source changes address civilian pedestrian routines and friendly interaction only. Fixed vendors, mission-specific cast, other indoor staff and special-purpose NPC behavior have not been migrated to this independent routine engine. NPC debug census does not prove physical pathfinding in all 22,500 cells; path routes use static logical sidewalk/curb strips, not complete navmesh-based routing or guarantees against every obstruction. Android build/play, manual rendering and device FPS are not verified because the display and Android export prerequisites were unavailable in the previous checkpoint. No APK and no claim of every NPC receiving individual AI. No later major phase begun.
