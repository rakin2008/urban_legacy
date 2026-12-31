# Urban Legacy 0.10.0 | Godot 4.8 | Android ARM64

See UPDATE10.md for new features, controls and limitations in Bengali. This unsigned export preset needs Godot 4.8 export templates and the Android SDK. The distributed APK was signed separately. Signing credentials are not included.

## Verification

The 16 headless test scenes in tests/results10 have 350 PASS lines plus 54 episode entry checks. The matching scene names are under tests. Run each in a separate temporary XDG_DATA_HOME with godot --headless --fixed-fps 60 tests/city10.tscn -- --test, substituting its name. Omit --test for save10, patch94, patch95, touch96 and patch96. These tests write simulated save files. Never run save10 against a real save. Tests patch96 and patch97 now sample arrival relative to the scheduled arrival time to accommodate intermediate stops. The touch96 run emitted a warning about two objects at shutdown. A verbose isolated rerun did not reproduce it. No Android device, live player save transfer, memory profile or FPS test was available. The real-time simulation checks use direct inputs, programmatic travel and staged objectives. They are not full manual playthroughs. Desktop screenshots come from tests/view10.tscn with scripted positioning and accelerated transitions.

## Earlier releases

# 0.9.9 verification

123 successful headless checks and 54 story entries on Godot 4.8. See tests/results99 for the outputs of tour99 (tourfinal.log), chapter98, mirpur98, patch97 and story09. Simulated controls and direct scene setup were used, including some direct position changes to isolate test cases. The tour tests walk across the bridge and follow the trail centerline on three hikes. These tests ran on desktop, not on a physical Android phone. The APK signature and ZIP integrity passed. No hardware FPS, device install or full campaign playthrough is implied. The following 0.9.8 results are historical.

# 0.9.8 checks

Godot 4.8 headless, fixed simulation rate 60. The 12 scenes below returned success. Raw logs are in tests/results98. There were 282 PASS assertions and 54 separate episode entry checks. Some checks repeat for different places, characters or calls.

- chapter98 checks the cast rules, all episode IDs, opening sequence, skip cleanup, arcade shop payments, 3v3 player count, wing pass, nighttime incident and police response.
- mirpur98 checks incoming call routing, clothing, food, lake seating, fish, tea, greeting, five destinations, scoring, cases, vehicle response and foliage.
- story09 opens every episode. patch97, patch96, touch96, patch94, patch95, ride94, graphics091, cast95 and major09 cover earlier mechanics.

Run from the project folder using an isolated temporary XDG_DATA_HOME for each test and godot --headless --fixed-fps 60 tests/chapter98.tscn -- --test. Substitute each scene name. Omit --test for patch94, patch95, touch96 and patch96. Save tests write temporary player data.

These simulations use scripted inputs, travel, time advances and forced outcomes for some case stages. They do not prove every mission is playable through the ending. Rendered examples were captured separately on desktop Mesa software OpenGL. No Android hardware, installation, in-place save upgrade, thermal or 30 FPS benchmark has been verified.
