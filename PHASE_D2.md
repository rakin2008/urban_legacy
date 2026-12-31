# URBAN LEGACY — Phase D.2 graphics checkpoint

29 December 2026. Continued from the verified Phase D source checkpoint. The 15 × 15 km layout source is byte-identical to D. This is a graphics-only incremental release; no new story, characters, service locations or other gameplay packages were constructed in this phase.

## 12 requested techniques

| Technique | Actual implementation / limitation |
|---|---|
| Procedural textures | New deterministic periodic 512×512 RGBA weathering texture (cracks, dust, puddle coverage, oxidation); original 8-slot PBR atlas retained. Mipmaps enabled; generator included. |
| Normal map | Existing terrain and hub normal maps retained, with wet-surface ripple blending and two-direction coastal water ripples. Not physical dents/deformation. |
| Roughness | Local dry dust/oxidation roughness, wet surface roughness, low-roughness puddles, and metalness modulation; prior PBR vehicle paint remains. |
| Golden hour | Morning and evening warm color, low-angle sun, time-linked terrain and foliage uniforms. |
| Soft shadows | Revised distance, blur and cascade presets. Sunlight angular softness depends on renderer support; compatibility result examined visually, no exact physical penumbra claim. |
| Ambient occlusion | Original material AO, crack AO and new building base-height contact shading; native screen-space AO enabled on Forward+ High/Ultra only. |
| Subsurface scattering | Thin-paper and foliage backlighting approximation based on sun/view direction, not full physical SSS. |
| Reflections | Localized puddles and water reflect an approximate panoramic sky; native scene SSR enabled on Forward+ High/Ultra only. Compatibility is not a geometric mirror. |
| Volumetric fog | Distance and height-haze fallback; native volumetric setting enabled on Forward+ High/Ultra only; no native Forward+ render validation. |
| Bloom | HDR environment glow on Balanced/High/Ultra with preset values and increased lamp emissive intensity; low disables glow. |
| Motion blur | Bounded five-tap directional camera screen blur, high/ultra only during active motion; clears on teleport and pause. No per-object motion vectors; HUD stays unblurred by the canvas layer. |
| ACES | ACES tone mapping remains configured; exposure/contrast retained. |

## Quality settings

| Preset | Scale | Frame cap (not achieved FPS) | Highlights |
|---|---:|---:|---|
| Low | 0.68 | 30 | lower world detail, no directional shadows/bloom/blur |
| Balanced | 0.84 | 30 | normal detail, shadows, glow |
| High | 1.00 | 60 | higher detail, cascaded shadows, optional motion blur |
| Ultra | 1.00 | 60 | increased crack detail/shadow distance and softness, stronger glow, optional wider blur; native SSR step/volume distance increased where available |

Saved quality indices 0–2 are preserved; Ultra is index 3. Existing HUD graphics selector cycles all four presets. High and Ultra share the bounded streaming window. These presets are visual targets, not Android FPS warranties.

## Evidence and quality gate

All 19 headless suites completed, 460 checks passed (including two persistence assertions and 31 new D.2 assertions), zero failed checks in final logs. A prior run found a reflection-probe visibility regression; restored previous behavior and reran the complete suite. Eight actual 960×540 Godot runtime frames captured using the OpenGL Compatibility Mesa llvmpipe software renderer, including city day, sunset, dry/wet street, night rain, woodland, hills, coast and gameplay HUD. A darker first night render motivated stronger lamp and ambient lighting; these captures are from the final run. The render is still procedural art with simplified/repeated buildings; it is not photorealistic. Forward+ native effects are configured and renderer-gated, but not visually tested on a Forward+ GPU. Android APK install, Vivo Y17s FPS, memory and heat remain unverified. The next phase is not started; device validation remains a strict gate. Virtual display lacks V-Sync and speech library; voice output not tested.

| Suite | Passed |
|---|---:|
| boundary11 | 22 |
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
| **Total** | **460** |

## Reproduce

Open project.godot in Godot 4.8, import all assets. Run tests/graphics13.tscn with an isolated save directory; actual capture scene is tests/visual_capture13.tscn (user argument --out=ABSOLUTE_PATH). Latest raw logs and screenshot files are in evidence/D2. Older reports refer to previous revisions. New source checkpoint changes only graphics/shaders, the graphics selector, test scenes and the weathering asset.
