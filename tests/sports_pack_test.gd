extends Node

const Teams := preload("res://scripts/ul_sports/sports_teams.gd")
const InputHelper := preload("res://scripts/ul_sports/sports_input.gd")
const Football := preload("res://scripts/ul_sports/football_match.gd")
const Cricket := preload("res://scripts/ul_sports/cricket_match.gd")
const Tournament := preload("res://scripts/ul_sports/sports_tournament.gd")
const Stadium3D := preload("res://scripts/ul_sports/sports_stadium_3d.gd")
const BroadcastHUD := preload("res://scripts/ul_sports/sports_hud_broadcast.gd")
const Adapter := preload("res://scripts/ul_sports/sports_pack_adapter.gd")

var passed := 0
var failed := 0

func check(cond: bool, label: String) -> void:
	if cond:
		passed += 1
		print("PASS " + label)
	else:
		failed += 1
		print("FAIL " + label)

func _ready() -> void:
	# 1. Teams & Sponsors
	check(Teams.FOOTBALL_TEAMS.size() == 8, "8 original football teams defined")
	check(Teams.CRICKET_TEAMS.size() == 8, "8 original cricket teams defined")
	check(Teams.SPONSORS.size() == 8, "8 original fictional stadium sponsors defined")
	check(Teams.get_football_team("mirpur_royals").code == "MIR", "Mirpur Royals lookup works")

	# 2. Football Match Engine + Curl Shot + Tackle + Cards + Penalty Shootout
	var fb := Football.new()
	check(fb.start(60.0, "mirpur_royals", "dhaka_mariners", true), "football match starts")
	check(fb.phase == "playing" and fb.half == 1, "football enters 1st half playing")
	check(fb.command_pass(1, 0.8), "football pass executes and switches active player")
	fb.ball_owner_team = 0
	var shot_res := fb.command_shoot(0.4, 0.9, 0.7, 0.25)
	check(bool(shot_res.get("ok", false)) and absf(fb.ball_spin_y) > 1.0, "football curl/finesse shot applies spin")
	fb.step_match_3d(0.25, Vector2(0.5, -0.8), true)
	check(fb.player_stamina < 1.0, "sprinting consumes stamina")
	check(fb.goal(0, "g1") and fb.score[0] == 1, "goal increments home score")
	check(not fb.goal(0, "g1"), "duplicate goal event rejected")
	# Advance to half-time -> 2nd half -> draw -> penalties
	fb.tick(60.0)
	check(fb.phase == "half_time", "reaches half time")
	check(fb.resume_second_half() and fb.half == 2, "resumes 2nd half")
	check(fb.goal(1, "g2") and fb.score == [1, 1], "away equalizer sets draw")
	fb.tick(60.0, true)
	check(fb.phase == "penalties", "draw goes to penalty shootout")
	var pk1 := fb.take_penalty_kick(-0.85, 0.65, 0.9, 0.85)
	check(bool(pk1.ok) and bool(pk1.scored), "penalty corner kick scores vs opposite dive")
	var pk2 := fb.take_penalty_kick(0.0, 0.4, 0.6, 0.0)
	check(bool(pk2.ok) and bool(pk2.saved), "penalty straight at keeper is saved")
	# Dedicated shootout win clinch check
	var fb_pk := Football.new()
	fb_pk.start_penalty_shootout("mirpur_royals", "dhaka_mariners", true)
	for _r in 3:
		fb_pk.take_penalty_kick(-0.85, 0.7, 0.9, 0.85) # home scores
		fb_pk.take_penalty_kick(0.0, 0.4, 0.6, 0.0)    # away saved
	check(fb_pk.phase == "finished" and fb_pk.winner == 0, "penalty shootout clinches 3-0 early win")

	# 3. Cricket Match Engine + Toss + Batting Timing + 4/6 + Bowling + Super Over
	var cr := Cricket.new()
	var toss := cr.coin_toss(true, true, "mirpur_kings_xi", "dhaka_thunder_xi", 2, true)
	check(toss.toss_winner in [0, 1] and cr.overs == 2, "cricket coin toss initializes 2-over match")
	var six_res := cr.play_batting_shot(0.01, 1.0, 15.0, true, "fast")
	check(bool(six_res.ok) and int(six_res.runs) == 6, "perfect lofted timing hits MASSIVE SIX")
	var wkt_res := cr.play_bowling_ball("yorker", 0.95)
	check(bool(wkt_res.ok) and wkt_res.outcome == "wicket", "accurate yorker takes wicket")
	var cr_so := Cricket.new()
	check(cr_so.start_super_over("mirpur_kings_xi", "dhaka_thunder_xi", 0), "super over initializes")
	check(cr_so.super_over_active and cr_so.overs == 1, "super over is 1-over sudden chase")

	# 4. Tournaments (8-team knockout & 4-team league) + 12 Bengali Missions
	var tr := Tournament.new()
	check(tr.TOURNAMENTS.size() == 6, "6 tournaments defined (3 football + 3 cricket)")
	check(tr.MISSIONS.size() == 12, "12 Bengali sports missions defined (6 FB + 6 CR)")
	var cup := tr.start_tournament("fb_dhaka_cup", "mirpur_royals")
	check(cup.size() > 0 and cup.fixtures.size() == 4, "8-team knockout generates 4 QF fixtures")
	var safety := 0
	var champion_reward := {"tk": 0, "lb": 0}
	while safety < 6:
		var fx := tr.next_player_fixture()
		if fx.is_empty():
			break
		var res := tr.record_fixture_result(fx.home, fx.away, 2 if fx.home == "mirpur_royals" else 0, 0 if fx.home == "mirpur_royals" else 2, "mirpur_royals")
		champion_reward = res.reward
		safety += 1
	check(str(tr.active_tournament.champion) == "mirpur_royals", "winning QF/SF/F crowns player champion")
	check(int(champion_reward.tk) == 25000 and int(champion_reward.lb) == 4, "champion receives TAKA + LB reward")
	check("fb_dhaka_cup" in tr.trophies, "trophy recorded")
	var m1 := tr.complete_mission("sp_fb_01", 1)
	var m1_dup := tr.complete_mission("sp_fb_01", 1)
	check(bool(m1.ok) and int(m1.reward.tk) == 2500 and bool(m1_dup.duplicate), "mission reward granted once only")
	# Save/Load round-trip
	var saved := tr.to_dict()
	var tr2 := Tournament.new()
	tr2.from_dict(saved)
	check("fb_dhaka_cup" in tr2.trophies and tr2.completed_missions.has("sp_fb_01"), "tournament & mission state round-trips")

	# 5. 3D Stadium (Football + Night Floodlights + Cricket) & Broadcast HUD
	var stadium := Stadium3D.new()
	add_child(stadium)
	stadium.build_stadium("football", "mirpur_royals", "dhaka_mariners", true)
	await get_tree().process_frame
	check(stadium.seat_count > 1000 and stadium.sponsor_count >= 24, "3D stadium builds full tiered stands and sponsor boards")
	check(stadium._crowd_mm != null and stadium._crowd_mm.multimesh.instance_count > 200, "MultiMesh crowd populated")
	check(stadium.night_mode and stadium._floodlights[0].light_energy > 0.0, "night floodlights active")
	stadium.animate_crowd(0.1, 1.0)
	stadium.build_stadium("cricket", "mirpur_kings_xi", "dhaka_thunder_xi", false)
	await get_tree().process_frame
	check(stadium.sport == "cricket" and stadium._floodlights[0].light_energy == 0.0, "cricket stadium rebuilds in day mode")

	var hud := BroadcastHUD.new()
	add_child(hud)
	hud.update_state(fb_pk.hud_snapshot())
	hud.update_state(cr.hud_snapshot())
	await get_tree().process_frame
	check(is_instance_valid(hud), "broadcast HUD updates football/penalty/cricket snapshots cleanly")

	# 6. Drop-in Adapter
	var ad := Adapter.new()
	ad.attach_to_world(self, hud)
	ad.launch_football_match("mirpur_royals", "dhaka_mariners", 120.0, true)
	ad.tick(0.05, Vector2(0.4, -0.7), false)
	check(ad.stadium.stadium_id == "gulistan_national_football", "football defaults to Gulistan National Football Stadium")
	ad.launch_cricket_match("mirpur_kings_xi", "dhaka_thunder_xi", 2, true)
	check(ad.stadium.stadium_id == "mirpur_shere_bangla", "cricket defaults to Mirpur Sher-e-Bangla National Cricket Stadium")
	ad.close_match()
	check(ad.active_sport == "" and not ad.stadium.visible, "drop-in adapter launches, ticks, and closes cleanly")

	# 7. Club -> Squad -> Starting XI -> Captain -> National Team Career System
	var car = ad.career
	check(Teams.NATIONAL_TEAMS.size() == 2, "2 Bengal Tigers national teams defined (FB + CR)")
	check(Teams.STADIUMS.size() == 3, "3 stadium presets incl. Mirpur Sher-e-Bangla & Gulistan National")
	check(Teams.get_stadium("mirpur_shere_bangla").sightscreens == true, "Mirpur Sher-e-Bangla includes white sightscreens")
	check(Teams.get_stadium("gulistan_national_football").track_apron == true, "Gulistan National includes athletics track apron")
	check(not car.is_national_selected("football"), "football career starts at Trial (not yet National)")
	for _t in 14:
		car.do_training("football", "shooting", 1.15)
	for _m in 8:
		car.record_match_performance("football", true, 2, 1, false)
	check(car.is_national_selected("football"), "club training + strong match form earns National Team call-up")
	check(car.stage_name_en("football") == "National Team", "football career reaches National Team stage")
	var car_saved: Dictionary = car.to_dict()
	var car2 = ad.Career.new()
	car2.from_dict(car_saved)
	check(car2.is_national_selected("football") and int(car2.summary("football").wins) == 8, "career state persists across save/load")

	print("Summary: %d PASS, %d FAIL" % [passed, failed])
	get_tree().quit(0 if failed == 0 else 1)
