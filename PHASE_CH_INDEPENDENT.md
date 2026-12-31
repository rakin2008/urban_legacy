# URBAN LEGACY — C–H independent backlog checkpoint (after I.2D)
Date: 2026-12-29. Base: UrbanLegacy_PhaseI2D_Shop200_Integrated_Godot.zip. This is a targeted maintenance pass, not a claim that every C–H requirement is finished.

## Changes integrated in actual project
- C: elevated flyover side railings now have segmented, sloped physical collision boxes following the deck. The elevated deck and lower crossing remain distinct.
- D/E: five regional facade treatments (Dhaka trim, Madhabdi facade details, village/hill stepped roofs, coast canopy), existing shop IDs/anchors retained. Shop200 room now has region-specific floor finishes, category-specific furnishings for all ten categories (seven fixture families), coarse furniture collision shapes, corrected product shelf spacing and height. A shared interior room is still streamed on entry; unique handmade buildings and photoreal art are not claimed.
- F: six distinct original garment pattern modes across the 12 playable characters, retaining the prior rig, identities, outfits and skills. The pattern shader supplements existing fabric texture. This is not new face/body models.
- G/I: clerk walking direction and stock/serve orientation, one greeting on approach per visit to the counter, reset when leaving proximity. Existing shop payment and inventory paths retained.
- H: GPS remaining-distance projection updates inside the current cached route cell, avoiding rebuild each frame. This is still the existing approximate road planner, not a full navigation graph.
- I.2D preservation: 200 ordinary shops, 190 physical additional sites, 10 legacy counters, 600 logical worker identities, existing purchase/save path, all earlier files and supplied integration drafts. The ten legacy counters retain their existing interior system rather than the new room generator.

## Open dependency ledger (not completed in this pass)
| Earlier phase | Remaining | Integrate/checkpoint |
|---|---|---|
| C | Detailed destination terrain/props and station roads; full entrance and route continuity | O/P together with destination and ship geometry; regional content before final device validation |
| D | Bespoke realistic asset art; native GPU visual validation, real-device performance and thermal tuning; many effects remain shader approximations | Asset work can continue when available; X–Z visual/device gate |
| E | Remaining legacy counter/staff polish, realistic unique models, apartments/physical venues and regional vehicle stores | I for workers; J–M for vehicles, properties, specialized civilian venues |
| F | Unique high-detail cast meshes, facial/animation art, further ability hooks in relevant new gameplay | Art pass and corresponding S–W activities; X–Z verification |
| G | Chapter/destination narrative openings and endings, Bengali narration and skip/replay; physical tour/metro transition animation | N/O/P/W; prior 40 clips preserved, future clips are not yet wired into all gameplay |
| H | Full road routing for expanded metro/tour/ship; contextual USE/travel feedback on new physical systems; APK-specific UI/controls validation | N/O/P/W and X–Z |
| I | Wider civilian NPC lifestyle and population coverage target of 65–70%; do not confuse logical identities with live simulated population | Stay in I until independently implementable NPC coverage is checked |
| S–W | Original safe competitive sports, story, events, phone posts and community features | Integrate matching supplied patches and user's feedback at appropriate phase |

Remaining independent art work is not silently reclassified as finished. Future checkpoint must review this ledger and original handoff, keep 15×15 km map, 12 characters, 5000 TK hostel and 2500 TK college fees, 200 ordinary shops, physical travel and the separate urban metro. No Android APK or device test in this pass.

## Godot 4.8 verification
Final headless testing using actual game scenes and isolated saves. 12 suites, 476 passing assertions, 0 failed assertions. An initial shop greeting test selected the exact minute boundary and failed two assertions; changed the test to select the middle of the intended minute and reran successfully. No real-device or visual GPU acceptance in this checkpoint.

| Suite | PASS |
|---|---:|
| boundary11 | 22 |
| campus14 | 38 |
| character_f | 112 |
| graphics13 | 31 |
| group_study_i | 21 |
| hostel_group_i | 13 |
| navigation_h | 44 |
| shop200_i | 94 |
| shop200_sites_i | 1 |
| shop23 | 34 |
| worker_i | 23 |
| world11 | 43 |
| Total | 476 |

Raw logs: evidence/CH_independent.
