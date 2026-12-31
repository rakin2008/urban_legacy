# URBAN LEGACY — E.1.3 3D Recreation & Campus NPC AI checkpoint
Date: 29 December 2026 (Dhaka)

## New gameplay
- Fifth-floor hostel recreation now renders matches in the actual 3D interior, at its existing furniture, rather than a separate viewport preview of a 2D game.
- Choose one of the other eleven playable profiles as AI opponent (the current player is excluded); Easy, Normal and Hard settings change opponent behavior and timing. Matches are free, without stakes. Player identity and appearance are retained.
- Table tennis: 3D avatars, animated paddles and ball, lane and timing controls, returning shots and scores. Chess: actual 3D board, six distinct piece models, touch selection and legal move validation. Carrom: 3D discs, pockets and aim guide, strikes, friction, collisions and opponent turns.
- Match camera activates and the original player avatar is hidden during play; on exit the player camera and avatar are restored. Procedural gestures and celebrations added. Existing chess and simplified sports rule engines remain, not professional-grade simulations.

## Campus residents
- Eight named persistent records: Nabil, Rafi, Mahir, Tuhin, Sami, Adnan, Riad and Fahim. Each has independent hunger, fatigue, study, social and fitness needs, home floor, activity, time and relationship values.
- Needs and time of day determine meals, sleep, study, class, socializing, phone use and exercise; offscreen records advance with game time and are saved. Travel between locations/floors is simulated as an eight game-minute delay. At most two of these residents are visually active in the currently loaded campus interior/floor, alongside existing routine NPCs.
- Residents walk to assigned destinations, use appropriate poses and 3D book/meal/phone props, and may be approached for friendly conversation with player response choices, saved relationship growth and a suggested study activity (the latter is a dialogue option, not a new follow-up quest).
- Added furniture for resident tasks, retaining the prior lift and fee system: 5,000 TK hostel and 2,500 TK college per thirty in-game days.
- The 15 km × 15 km layout source is byte-identical to E.1.2. No broader world, mission or unrelated feature changes.

## Verification and scope
Godot 4.8, actual headless scene execution with isolated save directories and fixed simulation rate of 60. Includes scripted movement and HUD actions, not manual full-game playthroughs. The initial syntax errors were corrected before successful final targeted suites. Actual rendering on desktop and phone was not verified: the desktop display could not start and Android export prerequisites were missing in this environment. No APK or Vivo Y17s FPS claim.

This is a checkpoint, not a declaration of full-game NPC AI completion: the eight autonomous residents cover college/hostel only, not every exterior NPC. No continuous visible NPC elevator or world traversal, motion capture, full physics table tennis, tournament-certified chess/carrom rules or all-historical-suite certification. The existing E.1.2 rules and previous work are retained. A subsequent gate needs real-device/manual play and expansion of safe NPC routines beyond the campus. No later phase started.

## Final regression results

| Suite | Passing checks | Result |
|---|---:|---|
| boundary11 | 22 | Pass |
| campus14 | 37 | Pass |
| city10 | 9 | Pass |
| graphics13 | 31 | Pass |
| patch94 | 18 | Pass |
| persist | 2 | Pass |
| recreation16 | 64 | Pass |
| session11 | 23 | Pass |
| student15 | 40 | Pass |
| student_ai18 | 15 | Pass |
| touch96 | 8 | Pass |
| world11 | 42 | Pass |
| **Total** | **311** | **12 suites passed** |

Persist reports two true resume checks rather than PASS lines. No error or warning lines in these final runs. Logs: evidence/E113.
