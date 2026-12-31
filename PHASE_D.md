# URBAN LEGACY — Phase D: Visual Rebuild checkpoint

Date: 29 December 2026. Based on the saved Phase D.1 Godot project, not an older Phase C fallback. Source implementation, desktop OpenGL shader/render verification, comparative screenshots and headless regression are complete. Android/Vivo Y17s installation, FPS and heat/memory performance remain **unverified**; the strict device-performance portion of the Phase D acceptance needs a phone test. No Phase E work started.

## What changed

| D.1 remaining work | Phase D outcome |
|---|---|
| Material and texture quality | Three deterministic original 1024×512 PBR atlases with 8 slots: earth, asphalt, concrete, sand, bark, foliage, glass, painted/metal details. Separate albedo, normal and AO/roughness/metalness channels with mipmaps. Explicit mesh material IDs and world-space texture sampling. Existing authored hub assets retained. |
| Visual 3D geometry | Existing parcel centers, mass collision volumes and original world layout preserved. Regenerated streamed building visuals: roof variants, window surroundings, glazing, frames, plinths, facade bands, selected balcony details, rooftop elements and decorative entrances. Textured grass, paved plot paths, curb lines, crosswalk paint and new visual lamps. |
| Vegetation | Tapered trunks and branches, organic crown meshes, deterministic additional plants and alpha-scissored leaf cards using the previous project foliage texture. Near/far mesh batches and quality-sensitive shadowing. |
| Water and weather surface | Separate water rendering, multidirectional ripples, surface roughness and viewing-angle tint; wet material response linked to existing weather setting. This is visual shading only, not a flood/wave physics simulation. |
| Lighting | Revised daylight/night ambient and directional light balance, fog, shadow distances/bias and high-preset split shadows. Actual nearby night road lights and per-window emissive variation. Rural horizon no longer uses the photographed city skyline. Renderer-aware AO/SSR/volumetric effect settings. |
| Presets | Low, balanced and high select texture detail, resolution scaling, near/far streaming and lighting features. Camera/player/vehicle controls and old gameplay content not redesigned here. |
| Actual visual validation | Godot 4.8 OpenGL Compatibility, Mesa llvmpipe software rasterizer. Six 960×540 screenshots captured from the runtime game scene, plus two matching D.1 baseline viewpoints. Shader/resource errors encountered during development were corrected; final capture logs have no script/shader errors. |

The project includes the exact Godot capture scene and the original-texture generator. The comparison and preview are composed of actual Godot frames, not AI concept art or an offline 3D mockup.

## Source scope and remaining limitations

- Map remains exactly 15 × 15 km. scripts/layout11.gd is byte-identical to D.1. Existing geometry topology and collisions remain compatible. Existing characters, vehicle models, interiors, HUD and old missions are intentionally left in place for their separately scheduled rebuild phases F/K/E/H/W. 
- The scene is improved procedural game art, **not photorealistic** or a replica of an existing commercial game. Some repetitive façades and simplified terrain remain. Coastal cells are still the Phase C road-and-water foundation, and the hill terrain is gentle: the 20 distinct detailed landscapes, ecosystems and attractions belong to the destination/content phase. Decorative doors and façades are not newly accessible services.
- No Android performance claim. Runtime photos are from the desktop software renderer and include scripted camera placement, not a full manual playthrough. Preserved existing game version metadata for compatibility.
- Real renderer: V-Sync not supported in the virtual software display; system speech-dispatcher absent. Tests used dummy audio and did not test voice output. No script/shader errors in the final regression and capture logs.

## Verification (18 suites, 429 checks; zero failures)

| Suite | Passed checks |
|---|---:|
| boundary11 | 22 |
| cast95 | 70 |
| chapter98 | 16 |
| city10 | 9 |
| field10 | 14 |
| graphics091 | 24 |
| graphics12 | 31 |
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
| **Total** | **429** |

Includes all 332 Phase B checks, 42 Phase C map checks, 24 previous graphics assertions and 31 new graphics assertions. Tests verify actual mesh construction/material IDs, texture atlas sizes, all three graphics presets, solid building shapes, rain/night material parameters, night road lights, vegetation and ocean mesh, and rural sky correction. These are selected runtime/state tests, not all possible user paths.

## Short real rendering smoke benchmark

Godot 4.8, OpenGL Compatibility, Mesa llvmpipe CPU rasterization, 960×540 viewport. Eight frames per preset after three warm-up frames, uncapped test, same static city view. This measures wall-time frame intervals on this software desktop renderer only.

| Preset | Render scale | Streamed world-material triangles (headless sample) | Average ms/frame | Approx. software FPS |
|---|---:|---:|---:|---:|
| Low | 0.68 | 43,385 | 62.9 | 15.9 |
| Balanced | 0.84 | 106,213 | 163.2 | 6.1 |
| High | 1.00 | 163,167 | 185.6 | 5.4 |

The mesh counts are sampled from the graphic test's city chunk window and exclude legacy/dynamic actors and the separate leaf-card batch. The frame sample includes the rendered scene; this is not comparable to a hardware-GPU Android FPS test. Low renders faster in this environment. Mobile target and APK need actual device validation.

## Reproduction and evidence

Run a clean import with Godot 4.8. Test with isolated HOME; never use a real player save. Example:

```sh
godot --headless --import
env -u XDG_DATA_HOME -u XDG_CONFIG_HOME -u XDG_CACHE_HOME HOME="$(mktemp -d)" godot --headless --fixed-fps 60 res://tests/graphics12.tscn -- --isolated
```

Real graphics (requires a working display): run `res://tests/visual_capture12.tscn` with `-- --out=ABSOLUTE_OUTPUT_DIRECTORY`. Run `res://tests/visual_benchmark12.tscn` for the short 3-preset sample. The archive contains original frames, matching D.1 baseline frames, final raw logs, graphics capture and benchmark logs under evidence/D. The source version field remains 0.10.0; the archive is labelled Phase D.
