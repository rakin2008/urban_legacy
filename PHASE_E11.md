# URBAN LEGACY — Phase E.1.1 Student Life checkpoint
Date: 29 December 2026 (Dhaka)

## Implemented in the integrated Godot project
- Hostel reservation and recurring fee are both 5,000 in-game TK, payable exclusively at the reception. A payment covers 30 in-game days; early payments extend the existing due date and late payments start a new 30-day period. No automatic eviction or arrears penalty. Existing legacy reservations keep their already stored due date; if absent, they receive an initial 30-day grace period.
- Fee due reminder three days before the deadline and on the due date. Phone displays upcoming, due today, or overdue status. Reception displays the due day and last receipt; recent 24 receipts are saved with amount, date and next due day. Insufficient funds or remote payment cannot change the reservation.
- Physically visit the college library or hostel study lounge/library to pick Science, Literature or Computing. A timed seated reading scene uses a 3D open book, text lines, an animated hinged page and arm motion. Completion increases knowledge and selected subject skill; daily limits and knowledge are saved separately for each playable character. Cancelled scenes do not award skill.
- Campus classroom attendance interaction, with morning (08:00–12:00) and afternoon (13:00–17:00) class sessions. Completed class adds knowledge once per character per day. This is a player attendance schedule, not an autonomous timetable for every NPC.
- Hostel retains seven original physical floors and elevator. A new computer desk corner in the study lounge and six local floor activities: dining trays, study notes, notebook return, room supplies, sorting library books and rooftop watering. Accept at the floor service point, walk to the labelled activity point, then complete; the daily reward is 120 in-game TK once per floor per character. Tasks are short location-based errands, not elaborate story missions or fully animated object-handling sequences.
- The existing 15 × 15 km map layout is byte-identical to Phase E.1. No later phase was started. This update targets student-life features only.

## Verification and remaining work
See evidence/E11 for actual logs. A previous parallel run hit a 65-second wall-clock limit; it was rerun at a higher timeout. A campus suite run passed all assertions but produced a two-instance Godot ObjectDB shutdown warning. A subsequent verbose rerun passed cleanly; the intermittent warning was not conclusively root-caused. The previous draft and reports remain for provenance, not the current fee or implementation.
The code has not received a new desktop visual capture or Android APK/device test. The reading scene is procedural, not a bespoke character animation. Independent NPC academic schedules, a dedicated indoor sports activity/room, further detailed floor-specific animation, and full regression/device testing still remain before the overall student-life phase is considered final. No claim of completion for those remaining features. Earlier E.1's 497 checks are historical, not rerun here in full.

Open project.godot in Godot 4.8. Main targeted test: res://tests/student15.tscn -- --isolated. Test accounts hold in-game currency only.

## Final targeted regression

| Suite | Passing checks |
|---|---:|
| campus14 | 37 |
| city10 | 9 |
| graphics13 | 31 |
| patch94 | 18 |
| persist | 2 |
| session11 | 23 |
| student15 | 40 |
| **Total** | **160** |

All seven final suites exited successfully. Student15 has 40 focused checks including HUD button presses, fee accounting, use proximity, real page mesh, class attendance, save, and character-specific skill. Final campus rerun was clean.
