# URBAN LEGACY — Phase C: World Map Rebuild

29 December 2026. Checkpoint built from the verified Phase B source. Phase C's scripted map implementation and regression gate passed: **16 Godot 4.8 headless test suites, 374 checks (42 new map checks + 332 retained checks), zero reported failures**. This is a source project checkpoint, not an APK or a manual Android playthrough. Phase D has not begun.

## Map work implemented

| Requirement | Implementation / evidence |
|---|---|
| Exact map dimensions | Logical/world bounds −7,500 to +7,500 metres on X and Z; 15 km × 15 km = 225 km². 150 × 150 logical 100m chunks, generated on demand. Walkers and vehicles have separate small collision safety margins at the edges. Old 20 km assertion updated to the requested 15 km requirement. |
| Connected roads | Deterministic variable-spacing, curved regular road network, two diagonal/sinuous arterials plus alternating local diagonal links and narrow urban alleys. The coordinate mapping is shared by roads, nearby traffic, parking, map and ground travel routes. Sampled inverse position error about 2.5 mm maximum. |
| Varied geography | Distinct city, rural field/village, hill, woodland and coastal material/height zones; river and coastal water meshes, exposed road crossings and regional procedural props. No real geographic survey is implied. |
| Height / junctions | Driveable ramp and elevated road deck; crossing remains at terrain level with 5.8 m deck height in the tested centre. Roundabout island has a collision shape. |
| Buildings | Seeded varied building heights, sizes, directions, wing/roof variations, nearby facade details, collision shapes and map footprints. Rural building density is reduced. |
| Actual runtime streaming | Only the surrounding chunks are loaded, with up to a 7×7 candidate window, distance/quality-dependent loading and near/far detail. Unneeded chunks are removed. Five zones tested for actual meshes and local floor height. |
| Map integration | Local map uses curved sampled road lines and generated building footprints. World overview uses the requested dimensions and sampled arterials. Full map displays an objective route derived from the layout; minimap's old visual system remains for Phase H. |
| Existing features | All 27 previous landmark IDs remain in bounds. Existing authored landmark neighbourhoods and local metro approaches are intentionally kept flat and unwarped for compatibility. Riverside Park moved inside bounds to (7050, 7083). Legacy course coordinates are now transformed to the new map. |
| Future travel | Twenty distinct destination anchors reserved in bounds. These are placeholders for actual Phase O/P station content, not twenty finished travel destinations. |

## Scope, known limitations and decisions

- The new world is a procedural foundation with warped connected blocks, not a hand-authored replica of Dhaka, Bangladesh or another existing game. The retained neighbourhoods are still grid-based; some roads remain regular to preserve connectivity. The preview is a technical map generated from Godot layout data, **not a screenshot of game graphics**. 
- Player and car height uses the same runtime surface function used to generate terrain. The flyover's railings are visual geometry; do not infer physical guardrail behavior or a comprehensive physics simulation from the ramp tests. Regular road crossings are generated above the water bed. These are map-level implementations, not finished water/traffic AI.
- The 20 anchor names/order are an initial proposed selection and approximate positions in the fictional world. Actual stations, train journey, detailed adventures, animals and location-specific content belong to O/P. The existing metro and old tourism scenes remain intact.
- Assets are still simple procedural geometry outside historical hubs. Realistic visual rebuild is D. New interiors/services E, characters F, animation G and HUD H are distinct later phases. Existing old missions remain for regression compatibility, to be replaced in W as requested.
- Godot headless runs validate scene construction and selected actual play controllers. They do not establish visual quality, every possible road traversal, complete manual playthrough, Android export/installation or FPS on Vivo Y17s. Graphics capture was attempted but the display server could not start in this environment. The source version metadata remains 0.10.0 for compatibility with the prior checkpoint; this package is labelled Phase C. No new phase started.

## Verification

| Suite | Passed assertions |
|---|---:|
| boundary11 | 22 |
| cast95 | 70 |
| chapter98 | 16 |
| city10 | 9 |
| field10 | 14 |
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
| **Total** | **374** |

All tests use isolated temporary HOME, unset XDG data/config/cache and fixed simulation time. Actual new tests exercise the 15 km boundaries, sampled warped-coordinate inversion, cross-world road route, landmark and destination coordinates, five actual streamed meshes, river/coast zones, physical island, real walking, jump and vehicle integration on the flyover and boundary. No requirement outside Phase C is marked complete by these tests.

Run from an extracted project directory:

```sh
godot --headless --import
env -u XDG_DATA_HOME -u XDG_CONFIG_HOME -u XDG_CACHE_HOME HOME="$(mktemp -d)" godot --headless --fixed-fps 60 res://tests/world11.tscn -- --isolated
```

Raw logs in evidence/C. Do not run save tests against a real player profile. To regenerate the technical map, run `godot --headless --script res://tests/map11.gd` and pass the printed JSON path to `python tools/draw_phase_c_map.py PATH_TO_JSON UrbanLegacy_PhaseC_Map.png` (Pillow required). The map is illustrative of the sampled coordinates, not a surveyed map.
