# URBAN LEGACY — H cinematic media checkpoint
Base: H.1 integrated. Original project and previous systems retained.

## What works now
- 40 original animated motion-illustration clips, 640×360, 24 fps, Theora (.ogv), 9–12s each. Programmatically authored distinct landscapes, transitions and stylized fictional arcade rival cards; old chapter intro art includes the corresponding existing game character portrait. No external footage or music. This is animated artwork, NOT photoreal AI motion video or rendered gameplay.
- 6 current chapter intro clips and 5 metro arrival clips wired into the actual existing director. VideoStreamPlayer is behind the interactive HUD. Existing Bengali text cue timing and Android Bengali TTS (if an installed voice is available) remain, along with live 3D backup stage. There are no newly recorded voice tracks; offline clips are silent. Skip marks viewed, cleans video, and returns to the correct game/journal state. Existing live mission opening is not replaced.
- Journal arrival film archive: seen metro station clips can be replayed without changing mission, undiscovered ones cannot be played. Physical metro exit trigger remains unchanged.
- 23 future destination clips (22 rail plus ship-only Saint Martin) and 6 new W chapter clips rendered, media paths added to the design manifest. They are not wired into unbuilt venues/campaign. Regional illustrations are stylized rather than photo-accurate. Individual new mission opening/ending and chapter ending cinematic media remain pending W; no old story passed off as the new story. Long-distance travel scenery videos remain pending O/P.
- No dedicated AI video generation model available in current session; generated motion illustrations are the fallback, not a substitute for the final realistic video acceptance.

## Verified
All 40 files probed and decoded with FFmpeg (evidence/HV/media_validation.json). Three Godot 4.8 headless runtime suites passed: 28 video checks, 49 cinematic G checks, 43 navigation H checks = 120 assertions, zero failures. Tested active playback state, HUD fit, skip/cleanup, replay, verified arrival gate, fallback and preserved story state. Actual Android visual/voice playback and performance not tested. Existing H.1's 641 prior assertions remain historical, not a new full regression here.
- Godot display driver is headless; no on-device video frame or sound benchmark.
- Next phase I: expand social AI; travel invitation integration in relevant travel phase.
