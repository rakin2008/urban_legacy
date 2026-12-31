# URBAN LEGACY 0.9.1 — Cinematic graphics patch

This is the 0.9 gameplay update with a new original procedural PBR graphics pipeline. The 12 repeatable 1024×1024 albedo / normal / occlusion-roughness-metallic (ORM) / detail maps can be regenerated with tools/generate_pbr.py (Python, NumPy, Pillow).

- Road: procedural cracked tar, grain, dark seams, baked material occlusion, roughness, animated wet-puddle normal, roughness-dependent sky reflections. Weather changes both puddles and wet vehicle paint.
- Buildings: world-aligned concrete detail, surface normals and material occlusion; keeps existing shop/window art.
- Cars: object-local wear, lower-panel dust and rust, surface normals, paint roughness, rain-dependent reflectivity.
- Lighting: late-afternoon start, warm single directional sun, height fog, softer shadow settings, ambient sky reflection, ACES exposure/white, restrained glow.
- Cinematic mode requests SSAO and one local reflection probe; Balanced uses fewer effects; Lite disables SSAO, bloom and the probe and reduces detail. Camera-direction and camera-motion blur uses a small screen-copy filter, not motion-vector blur; UI remains separate. Six waving paper flags use backlit emission as a low-cost translucency approximation.
- On the Android Compatibility renderer, wet-road panorama reflections are **approximations** to reflected surroundings; standard depth/height fog is used, not true volumetric scattering. The project enables native SSR and volumetric fog only in Forward+ Cinematic mode (optional desktop renderer). Paper flags approximate SSS, not true subsurface scattering.
- The original low-poly mesh geometry remains. This is a material/lighting upgrade, not a claim of photorealism or an exact copy of another game.
- Headless tests check resources/settings and gameplay; they do not verify live GPU shader output or Android performance. A real device test is required before claiming frame rate or visual fidelity. Start with Balanced on lower-powered Android devices; try Cinematic in Settings. Existing save data and application package identifier are preserved.
