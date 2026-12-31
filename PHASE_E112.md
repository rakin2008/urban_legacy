# URBAN LEGACY — E.1.2 Student Life and Recreation checkpoint
Date: 29 December 2026 (Dhaka)

## New college fee (requested during this update)
- College monthly fee: 2,500 in-game TK every 30 in-game days. Separate from the hostel's unchanged 5,000 TK.
- Physical fee office in the college central corridor, with a labelled interaction point. Insufficient funds and payment away from the office are blocked.
- First payment grants 30 days; early subsequent payments extend the existing due date; late payments start a new 30-day period (no arrears, eviction or attendance blocking). Unpaid new accounts start with a 30-day grace period. Both accounts use the existing shared wallet and are tracked separately from character study skills.
- Persistent college receipt history (up to 24), due-day information and phone status. Notices three days before and on the due date, combined when both facilities' reminders coincide.

## Student and hostel additions
- Retained the physical seven-storey hostel, lift, library skills, class attendance, reading animation, study persistence and previous 15 × 15 km world layout.
- The prior E.1.2 draft's single wandering resident was revised: active-floor resident follows time-based positions and has study poses on study floors. Two additional college students have staggered destinations for class sessions, canteen at lunch, library after class and corridor/exit at other times. They follow corridor door waypoints rather than teleporting through partitions. Their positions are simulated only while the campus interior is loaded; this is not an independent timetable for every NPC across the entire world or between floors.
- Six existing hostel errands now show 4.5-second activity scenes with task-specific 3D props (trays, books, supplies box and watering can), arm gestures and prop motion. Rewards are issued only after completion; cancellation gives no payment and allows retry. These are procedural animations, not motion-captured or fully hand-tracked object interactions.
- Fifth-floor recreation section of Residence B retains existing beds on the other side of the partition, with collidable table tennis, chess and carrom tables and a physical interaction point. The actual games are touch-controlled 2D mini-games opened from the 3D room, not full 3D character-vs-character matches. No stakes or entry fees.

## Playable recreation
- Table tennis: three-lane control, timing window, return action, rallies, points and first-to-five match against a simple opponent.
- Chess: legal move checks, automatic simple capture-priority opponent, king safety, castling, en passant, automatic queen promotion, checkmate/stalemate, basic material/50-move/repetition draws. No selectable underpromotion, advanced AI, or exhaustive full-rule tournament certification.
- Carrom: aim/strike, disc collisions, friction, wall rebounds, pockets, automated rival turn and first-to-four score. Simplified any-coin practice rules, not official tournament rules.
- Finished matches/wins are saved for the active character. Leaving mid-match awards no win. No additional money reward or paid entry.

## Scope and limitations
Godot 4.8 headless test runs are genuine and logs are included. Gameplay captures could not be taken because the desktop display failed to start. Android export was attempted, but the installed environment lacks the matching Android export templates, debug keystore, valid Java SDK setup, and Android platform-tools. No APK or Vivo Y17s performance claim. A prior recreational test run produced an intermittent two-object shutdown warning; a verbose standalone rerun exited cleanly but the original warning was not conclusively root-caused. No later phase started. No full-world NPC autonomy, full bespoke activity animations, or real-device testing claimed.

## Final regression results

| Suite | Passing checks |
|---|---:|
| boundary11 | 22 |
| campus14 | 37 |
| city10 | 9 |
| graphics13 | 31 |
| patch94 | 18 |
| persist | 2 |
| recreation16 | 52 |
| session11 | 23 |
| student15 | 40 |
| touch96 | 8 |
| world11 | 42 |
| **Total** | **284** |

All eleven suites exited successfully on the final source. New recreation16 suite contains 52 focused assertions, including real HUD touch events. The remaining historical suites were not all rerun. Map layout source is byte-identical to E.1.1.
