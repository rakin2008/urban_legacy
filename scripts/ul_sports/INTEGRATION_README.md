# URBAN LEGACY — Football & Cricket Stadium Upgrade Pack (Phases T & U)
Date: 2026-12-31 | Engine: Godot `4.8-stable` (`gl_compatibility` / GLES3)

This is a **100% standalone, drop-in upgrade pack** designed specifically so you can add it into ANY updated version of `URBAN LEGACY` (including another Antigravity account/ID with upgraded characters or graphics) **without overwriting `world.gd`, `human.gd`, `city10.gd`, `mobile_hud.gd`, or any custom graphics/models!**

## Files Included in This Pack
- `scripts/ul_sports/sports_teams.gd` — 8 Football clubs & 8 Cricket clubs, **2 National Teams (`Bengal Tigers Football` & `Bengal Tigers Cricket XI`)**, **3 Stadium Presets (`mirpur_shere_bangla`, `gulistan_national_football`, `fifa_classic`)**, crests, jersey numbers `#10`/`#9`, home/away/GK colors, and 8 original fictional sponsors.
- `scripts/ul_sports/sports_career.gd` — **Club → Reserve → Squad → Starting XI → Club Captain → National Team** progression system (`do_training`, `record_match_performance`, `is_national_selected`, `to_dict`/`from_dict`) for both Football & Cricket.
- `scripts/ul_sports/sports_input.gd` — Backwards-compatible with `ul_tuvw/sports_input.gd` + curl shot, penalty trajectory, cricket loft/power/timing grades, touch deadzone.
- `scripts/ul_sports/football_match.gd` — Backwards-compatible with `ul_stu/football_match.gd` + 3D ball physics with Magnus curl, pass/shoot/tackle, yellow/red cards, active player switching, GK diving, extra time, and **full Penalty Shootout mode (5-round + sudden death)**.
- `scripts/ul_sports/cricket_match.gd` — Backwards-compatible with `ul_stu/cricket_match.gd` + coin toss, 2 innings, directional batting (loft/power/timing grades), 5 bowling types (`fast/swing/spin/yorker/bouncer`), 4/6/wicket/LBW/caught detection, and **Super Over tie-breaker**.
- `scripts/ul_sports/sports_tournament.gd` — Persistent **6 tournaments** (8-team knockout, 4-team floodlight league, Penalty Masters, Bengal T20 Trophy, Campus Floodlight Cup, Super Over Challenge) + **12 playable Bengali sports missions** (6 Football + 6 Cricket) with duplicate-safe `TAKA` + `Legacy Bond (LB)` rewards.
- `scripts/ul_sports/sports_stadium_3d.gd` — Procedural **3D Stadium Builder** supporting:
  - **Mirpur Sher-e-Bangla National Cricket Stadium (`mirpur_shere_bangla`)**: green/red stands, white sightscreens at both ends, 22-yard pitch, stumps, 30-yard circle, floodlights.
  - **Gulistan National Football Stadium (`gulistan_national_football`)**: royal-blue/gold stands, terracotta athletics track apron, goals + mesh nets, roof canopy, floodlights.
  - **Urban Legacy Arena (`fifa_classic`)**: yellow/blue FIFA-style arena.
  - **Zero hardcoded character meshes** — uses optional `spawn_player_cb` so your upgraded articulated characters plug right in!
- `scripts/ul_sports/sports_hud_broadcast.gd` — Broadcast-style scoreboard (`HOM 0 - 0 AWY | 03:35 | 1st half`), Penalty shootout dot tracker (`● ○ ○ ○ ○  1` / `○ ○ ○ ○ ○  0` `PENALTIES`), Cricket live scoreboard (`MIR 42/2 (3.2) | TGT 55 | NEED 13 (10b)`), and golden triangle active player marker helper.
- `scripts/ul_sports/sports_pack_adapter.gd` — Safe duck-typed integration bridge (saves tournaments under `"ul_sports_pack_v1"` and club/national career under `"ul_sports_career_v1"`).
- `tests/sports_pack_test.gd` & `tests/sports_pack_test.tscn` — Complete Godot 4.8 headless verification suite.

## Exact Drop-In Integration (Zero Overwrites!)
1. Copy `scripts/ul_sports/` into `<your_project>/scripts/ul_sports/` and `tests/sports_pack_test.*` into `<your_project>/tests/`.
2. In your `world.gd` (or sports launcher), add 3 tiny lines:
```gdscript
var sports_pack := preload("res://scripts/ul_sports/sports_pack_adapter.gd").new()
# Inside _ready() after HUD is created:
sports_pack.attach_to_world(self, hud)
sports_pack.load_from_services(services11)
# Inside _physics_process(dt) when sports_pack.active_sport != "":
sports_pack.tick(dt, move_input, sprinting)
```
3. To start matches/tournaments from any menu/button:
```gdscript
# Quick Football Match (day or night floodlights):
sports_pack.launch_football_match("mirpur_royals", "dhaka_mariners", 180.0, true)
# Penalty Shootout:
sports_pack.launch_penalty_shootout("mirpur_royals", "dhaka_mariners", true)
# Quick Cricket Match (T20/short-over, night or day):
sports_pack.launch_cricket_match("mirpur_kings_xi", "dhaka_thunder_xi", 2, true)
# Start an 8-team knockout tournament:
sports_pack.tournament.start_tournament("fb_dhaka_cup", "mirpur_royals")
sports_pack.save_to_services(services11)
```
4. **Using your upgraded articulated characters from your other ID:** Pass a `spawn_cb` Callable when launching (`build_stadium("football", home, away, is_night, spawn_cb)`), keeping your custom character meshes, faces, clothes, and 17-bone skeleton 100% untouched!
5. Run verification in Godot 4.8 headless:
```bash
godot --headless --path . res://tests/sports_pack_test.tscn
```

## Handover Note
- Save data is serialized cleanly as a single Dictionary under `services11` key `"ul_sports_pack_v1"` — **does NOT alter `session11.gd` checksum format (`user://mirpur03.cfg`)**.
- All brands, teams, and players are 100% original fictional creations.
- Android hardware FPS/GPU benchmarking is NOT claimed without testing on a real device.
