# URBAN LEGACY — Phase D/F graphics and character asset rebuild checkpoint
Base: UrbanLegacy_CH_Independent_Fixes_Godot.zip (I.2D + C–H pass). All earlier phase and integration files retained. This is an original procedural 3D asset/material improvement, not a photorealistic AAA asset pack or a complete Android release.

## Phase F — new playable character geometry
- 12 original separately generated fictional character model families, each with three actual skinned ArrayMesh resources (36 new .res files in assets/cast/personas). Prior version shared four body assets; new playable identities select their own mesh family.
- Different cranial/jaw/nose profile geometry, hair silhouettes including swept, shorter, bob and gathered styles, four top cuts, varied short/rolled/full sleeve shapes, hood drape, collar/cuffs, pockets, garment seams, trousers and shoes. Existing original face atlas and outfit colors are retained, not new photoreal face scans.
- All use the existing 17-bone skeleton and compatible normalized skin weights. Walking and other existing animation code, character switching, abilities, clothes selection, and save data are unchanged. Future expressive facial animation and high-detail unique clothing assets remain open.
- Civilians reuse a compatible subset of the new geometry while retaining their separate profile textures/outfits and schedules. This is not a unique sculpt for every NPC.
- Near NPC/player LOD assets are cached with a four-entry high-detail cache; live actors keep their own references. Mid/far retain much lower triangle budgets. Measured asset triangle counts: close 27,944–32,004; mid 5,544–6,064; far 1,904–2,098. These counts are not frame-rate measurements.
- Regeneration: Python + NumPy/SciPy/Pillow, tools/cast/sculpt_personas.py, then Godot --headless -s tools/cast/bake_personas.gd. Source and 36 baked .res files included; intermediate .dat files generated on demand.

## Phase D — original 3D world and material update
- Three original 12-slot PBR atlases (1024 x 768 each) with albedo, normal, and occlusion/roughness/metallic channels. Additional materials: staggered brick/mortar, beveled paving units, corrugated metal roofs, wood grain. Existing 8 materials retained. Actual streamed footpaths, walls, roofs and doors use their new slots. Original Mirpur-area wall/interior shaders share the new atlas.
- Near building facades have real extra geometry: projecting sills, balcony rails, entrance canopy and step, bounded to existing parcels and mesh batch; roadside drain grates. Low quality omits these additions. Existing collision shapes and main road/terrain layout unchanged.
- Region-dependent tree silhouettes including coastal palm forms, more varied hill/village crowns. Trunks/leaves remain batched. No imported copyrighted models.
- Improved glass sky-tint reflection approximation, wall stain/weathering and near automobile paint/tire distinction. Preserved existing normal maps, dust/rust, wet-road reflection, day/night golden-hour lighting, fog, shadows, bloom, ACES, and renderer-aware native effects. Actual Godot GPU shader appearance cannot be certified here.
- Quality presets/LOD, 30/60 FPS caps and streamed chunk budget preserved; mobile frame rate, memory and heat NOT measured.
- Texture regeneration: tools/generate_world_materials14.py uses the original 8-slot atlas and procedural additions; all new textures included.

## Evidence
- Offline Blender CPU previews are renders of actual generated mesh datasets, with approximate display shading: evidence/DFArt/preview/personas_1.png, personas_2.png and world_asset_preview.png. They are not Godot frames or a screenshot of an APK. For reproducibility regenerate intermediate meshes and run tools/cast/preview_personas_blender.py; for the city preview run Godot --headless -s tools/export_world_art_preview.gd, then Blender --background --python tools/preview_world_art_blender.py.
- In this environment a graphical Godot display could not be opened; headless Godot tests validate actual loaded mesh data, material bindings, game scenes and gameplay, not GPU output. Blender CPU previews are independent offline inspection. The artistic style remains semi-realistic procedural rather than photorealistic. No claim of a real-time visual quality target being fulfilled.

## Handoff and remaining work
- Phase D/F requested independent improvements are now integrated; detailed bespoke asset art, realistic facial animation, more diverse vehicle building/interior models and Android/GPU visual acceptance remain a tracked backlog. Do not mark D or F universally complete solely from these tests.
- Preserve original 15×15 km map, 200 ordinary shops, 12 identities, existing physical locations and original Master Integration Pack. Continue I/NPC safe civilian-life work at the user's direction, then dependent phases via the C–H ledger and earlier reports.
- This pass does not modify sensitive gameplay mechanics, story campaign, shop prices, transport schedule or save schema. No APK built.

## Final regression gate — 10 test suites, 560 PASS, 0 failed assertions
All suites ran against the integrated Godot 4.8 project with isolated saves. Latest art and graphics reruns replace earlier same-suite logs. Initial GDScript type-inference error corrected; initial Blender preview failed because its build lacks a denoiser, then successfully rendered with denoising disabled.

| Suite | PASS |
|---|---:|
| art_df | 86 |
| cast95 | 94 |
| character_f | 112 |
| graphics091 | 24 |
| graphics12 | 31 |
| graphics13 | 31 |
| navigation_h | 44 |
| shop200_i | 94 |
| shop200_sites_i | 1 |
| world11 | 43 |
| **Total** | **560** |
