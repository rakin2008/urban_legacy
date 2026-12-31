# URBAN LEGACY — post D/F art, physical USE access correction
Date: 2026-12-29. Source: the latest integrated D/F Art Rebuild, not a draft or reset.
## Implemented
- Shared exterior access resolver in world.gd supplies the same ENTER / ENTER SHOP / DRIVE / RIDE choice to the action label and actual handler. Non-mission physical entry now enters any of 20 existing authored interiors with one touch, while retaining the old venue menu, action flow for story objectives, shop counters, hours and indoor activities.
- Player's own parked vehicle selection uses the physical footprint (within 2.55 m), not simply the center of the car. Nearby owned parked vehicle interaction can work from different sides without a hidden exact driver-door position.
- If necessary, a collision-checked short walking route goes around the parked car to the driver door, then the existing door/boarding animation plays. If the door is obstructed, boarding is refused. Moving vehicles are rejected as parked access targets. Driving is locked during the visual sequence; exit animation and normal state restoration retained.
- Actual room doorway EXIT is prioritized over incidental indoor dialogue/activities. College gate enters the college instead of being intercepted by the teacher. Existing railway ticket/platform logic and hostel ground-floor restriction retained.
- Overlapping mobile control circles now select the nearest control center (including USE/ENTER). Keyboard and touch command API retained. The earlier legacy check test's obsolete VISIT->inside sequence now accepts direct entry; this broad legacy test itself was not run here.
- The face texture atlas and all D/F assets are byte-identical to the previous art checkpoint. Original face atlas SHA256: ad28a16001fd419d6f193e1c3b6d7d87180afa6146da7a1931272586626b7460.

## Verification
Actual Godot 4.8 headless scene execution, isolated save directories. Test access_fix uses the real HUD touch handler and checks every one of the 20 playable landmark interiors, including all five metro stations and the exterior return point; the college gate, closed venue, four parked car approaches, boarding animation, blocked approach, moving car exclusion and overlapping control are checked. shop200_i exercises storefront entry and transactions in all five shop regions (representative, not all 190 locations).
| Suite | PASS |
|---|---:|
| access_fix | 123 |
| vehicle_g | 32 |
| touch96 | 8 |
| navigation_h | 44 |
| campus14 | 38 |
| venue_i | 37 |
| shop200_i | 94 |
| shop23 | 34 |
| art_df | 86 |
| Total | 496 |
All final suites had zero failed assertions. One intermediate assertion incorrectly expected no other parked vehicle when the tested vehicle was moving; corrected to check the actual moving car is not selected, and reran. Final access gate passed. Godot may emit existing resource cleanup warnings on exit. Logs: evidence/AccessFix/.

## Limits and next checkpoint
- Entry only exists at authored physical access points, not all decorative houses/facades. There are 20 authored landmark rooms and 190 standalone shop storefronts (the 10 legacy counters are included in the existing 200 ordinary-shop registry). No generic interiors were fabricated for every facade. Shops tested across all five regions, not every physical storefront individually in this pass.
- This patch does not change assets/missions/transport/economy or the existing save schema. It does not add other vehicle or gameplay mechanics. Continue from this source, using the earlier C–H and D/F reports for remaining independent work and I-phase dependency ledger.
- Photorealism has not been achieved. The D/F assets are original procedural game meshes and materials, not scanned photoreal geometry; realistic art, material/lighting polish, skin and animation validation remain future work. Do not claim an APK visual result without actual graphical/mobile testing.
- Headless Godot verifies interaction/state/collision/asset loading, not rendered appearance, Android touch hardware, FPS, thermal performance, or actual APK export. No new APK in this turn.
