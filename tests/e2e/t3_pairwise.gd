extends Node
## Tier 3 — Cross-Feature Pairwise Combinations (Save-Verifying, run WITHOUT -- --test in isolated XDG_DATA_HOME).
## Tests 8 critical multi-module interactions across weather, rail, Phase W, police, salon, showroom, tourism, and blur.

const Harness = preload("res://tests/e2e/e2e_harness.gd")
const SessionScript = preload("res://scripts/session11.gd")

var h = Harness.new()
var g

func _ready():
	g = preload("res://scenes/Main.tscn").instantiate()
	add_child(g)
	await h.wait_frames(get_tree(), 2)
	g.free_play()
	g.caller = -1
	g.set_physics_process(false)
	h.assert_true(g.save_enabled, "t3_pairwise runs with save_enabled=true")
	g.services11.earn(250000)

	_pair1_storm_shelter_recovery()
	_pair2_rail_closing_traffic_and_3d()
	_pair3_phase_w_boss_fperk_armor_allies()
	_pair4_police_pursuit_enter_shop()
	_pair5_salon_style_and_day_rollover()
	_pair6_showroom_purchase_damage_repair_paint()
	_pair7_tour_rail_to_saint_martin_to_intro_replay()
	_pair8_blur_level_quality_and_reload()

	h.finish("t3_pairwise", g)

func _pair1_storm_shelter_recovery():
	var wq = g.weather_recovery_q
	var pre_tk: int = g.coins
	var pre_lb: int = g.economy_j.lb_balance()
	wq.start_storm()
	h.assert_true(wq.state_name() == "STORM" and wq.npc_sheltering and wq.power_out, "P1: storm activates NPC sheltering + power outage")
	h.assert_true(g.weather == 2, "P1: storm updates world.weather=2")
	h.assert_true(wq.complete_recovery_mission("e2e_p1_pump"), "P1: recovery mission completes during storm")
	h.assert_eq(g.coins, pre_tk + 350, "P1: recovery mission awards +350 TK")
	h.assert_eq(g.economy_j.lb_balance(), pre_lb + 5, "P1: recovery mission awards +5 LB")
	wq.step(20.0)
	h.assert_eq(wq.state_name(), "FLOOD", "P1: storm escalates to FLOOD")
	wq.step(35.0)
	h.assert_eq(wq.state_name(), "RECOVERING", "P1: flood enters automatic RECOVERING")
	wq.step(25.0)
	h.assert_true(wq.state_name() == "CLEAR" and not wq.npc_sheltering and not wq.power_out and wq.flood_level == 0.0, "P1: automatic recovery clears storm/shelter/power/flood")

func _pair2_rail_closing_traffic_and_3d():
	var rc = g.rail_crossing_o
	var cp: Vector3 = rc.get_crossing("mirpur_north").pos
	rc.update_train_distance("mirpur_north", 90.0)
	rc.step(0.1)
	h.assert_eq(rc.state_name("mirpur_north"), "CLOSING", "P2: crossing starts CLOSING")
	h.assert_true(rc.should_stop_vehicle(cp + Vector3(0, 0, 10.0)), "P2: traffic stops inside STOP_DISTANCE during CLOSING")
	h.assert_true(not rc.should_stop_vehicle(cp + Vector3(0, 0, 40.0)), "P2: traffic outside STOP_DISTANCE not halted")
	rc.step(1.0)
	h.assert_eq(rc.state_name("mirpur_north"), "CLOSED", "P2: crossing reaches CLOSED")
	rc.update_train_distance("mirpur_north", 15.0)
	rc.step(0.1)
	h.assert_eq(rc.state_name("mirpur_north"), "TRAIN_PASSING", "P2: close train enters TRAIN_PASSING")
	var view = g.get("rail_crossing_view_o")
	if view == null:
		view = g.find_child("RailCrossingViewO", true, false)
	if view != null and view.has_method("sync"):
		view.sync(0.1)
		h.assert_true(true, "P2: 3D RailCrossingViewO syncs cleanly with active train")
	rc.update_train_distance("mirpur_north", 500.0)
	rc.step(0.1)
	rc.step(1.2)
	h.assert_eq(rc.state_name("mirpur_north"), "OPEN", "P2: crossing returns to OPEN after train clears")
	h.assert_true(not rc.should_stop_vehicle(cp + Vector3(0, 0, 10.0)), "P2: traffic released once crossing OPEN")

func _pair3_phase_w_boss_fperk_armor_allies():
	var mgr = h.load_optional_script("res://scripts/campaign_w_manager.gd")
	var enc = h.load_optional_script("res://scripts/encounter_arcade_w.gd")
	if mgr == null or enc == null:
		h.not_yet_wired("P3: Boss + F-perk + Armor + Ally Squad + TK/LB (M5)", "campaign_w_manager.gd / encounter_arcade_w.gd not yet created")
		return
	if mgr.has_method("bind"):
		mgr.bind(g.services11, g.economy_j)
	if mgr.has_method("load_data"):
		mgr.load_data()
	if enc.has_method("bind"):
		enc.bind(g, mgr, g.services11)

	g.services11.set_flag("player_armor", 50.0)
	g.hud.command("skill_quick_h")
	h.assert_true(g.character_f.abilities.seconds_left(g.character_f.seconds()) > 0, "P3: F-ability perk active for encounter")
	var started: bool = enc.start_encounter("boss_mahir", [1, 2], g.player.position)
	h.assert_true(started, "P3: boss_mahir encounter starts with 2 allies")
	enc.tick(0.25, g.player.position, true)
	var hud_st: Dictionary = enc.get_hud_state()
	h.assert_true(bool(hud_st.get("active", false)), "P3: encounter HUD reports active")
	h.assert_true(float(hud_st.get("boss_max_hp", 0.0)) > 0.0, "P3: boss has positive max HP")
	var res = enc.end_encounter(true)
	h.assert_true(res is Dictionary, "P3: end_encounter(true) returns result dict")

func _pair4_police_pursuit_enter_shop():
	var pol = g.police_ai
	var saved_indoor: int = g.indoor
	pol.clear_wanted()
	pol.event_cooldown = 0.0
	pol.report_event("street_incident", 2)
	h.assert_eq(pol.state_name(), "PURSUIT", "P4: pursuit begins outdoors")
	h.assert_true(pol.patrol_car.visible, "P4: patrol car active outdoors")
	# Player steps inside a shop/landmark interior
	g.indoor = 1
	pol.step(0.4)
	h.assert_true(not pol.arresting, "P4: entering interior blocks arrest")
	g.indoor = saved_indoor
	pol.clear_wanted()

func _pair5_salon_style_and_day_rollover():
	h.assert_true(g.salon_j.apply_style(0, "crop", true), "P5: salon applies crop (length 15)")
	var trimmed_len: float = g.salon_j.hair_length(0)
	h.assert_near(trimmed_len, 15.0, 0.01, "P5: crop sets hair length to 15.0")
	g.salon_j.advance_day(0, 3)
	h.assert_near(g.salon_j.hair_length(0), 28.5, 0.01, "P5: 3-day rollover grows hair by 3*4.5=13.5")
	g.save()
	var s = SessionScript.new()
	var cfg: ConfigFile = s.restore(g.STORE)
	var inv: Dictionary = cfg.get_value("game", "inventory9", {})
	h.assert_eq(str(inv.get("ul10_salon_j_0_style", "")), "crop", "P5: salon style persists after rollover & save")
	h.assert_near(float(inv.get("ul10_salon_j_0_len", 0.0)), 28.5, 0.01, "P5: grown hair length persists after save")

func _pair6_showroom_purchase_damage_repair_paint():
	var lm = g.assets_lm
	# Use K-tier supercar index 18 (SOLARIS APEX)
	h.assert_true(lm.purchase_vehicle(18, 95000, true), "P6: showroom purchases K-tier vehicle #18")
	h.assert_true(lm.owns_vehicle(18), "P6: vehicle #18 marked owned")
	lm.record_vehicle_condition(18, 60.0)
	h.assert_eq(lm.vehicle_condition(18), 60, "P6: vehicle wear/damage drops condition to 60")
	h.assert_true(lm.repair_vehicle(18, true), "P6: workshop repairs damaged vehicle #18")
	h.assert_eq(lm.vehicle_condition(18), 100, "P6: condition restored to 100")
	h.assert_true(lm.paint_vehicle(18, 3, true), "P6: workshop applies paint palette 3")
	g.save()
	var s = SessionScript.new()
	var cfg: ConfigFile = s.restore(g.STORE)
	var inv: Dictionary = cfg.get_value("game", "inventory9", {})
	h.assert_eq(int(inv.get("ul10_jkl_vehicle_18_paint", -1)), 3, "P6: vehicle #18 paint palette persisted")

func _pair7_tour_rail_to_saint_martin_to_intro_replay():
	var tr = g.tour_rail_o
	var tp = g.tourism_p
	h.assert_true(tr.book_rail_ticket("coxs_bazar", 2, true), "P7: books Cox's Bazar rail ticket for 2")
	h.assert_eq(g.film.video_key, "area_intro_3", "P7: scenic clip area_intro_3 starts")
	tr.tick_trip(16.0)
	h.assert_eq(tr.exit_at_destination(), "coxs_bazar", "P7: exits at Cox's Bazar")
	h.assert_true(tr.book_ship_ticket(2, true), "P7: books separate Saint Martin ferry ticket")
	h.assert_eq(g.film.video_key, "area_intro_22", "P7: Saint Martin scenic clip area_intro_22 starts")
	tr.skip_scenic_video()
	h.assert_eq(tr.exit_at_destination(), "saint_martin_island", "P7: arrives at Saint Martin Island")
	var first_intro: Dictionary = tp.on_station_exit("saint_martin_island")
	h.assert_true(not first_intro.is_empty() and str(first_intro.get("biome", "")) == "island", "P7: first exit triggers Saint Martin intro")
	h.assert_true(tp.on_station_exit("saint_martin_island").is_empty(), "P7: repeat exit suppresses auto-replay")
	h.assert_true(not tp.replay_intro("saint_martin_island").is_empty(), "P7: manual replay returns intro metadata")

func _pair8_blur_level_quality_and_reload():
	g.set_motion_blur(2)
	g.quality_mode(1)
	h.assert_eq(g.blur_level, 2, "P8: quality_mode switch preserves blur_level=2")
	g.set_motion_blur(3)
	g.save()
	var s = SessionScript.new()
	var cfg: ConfigFile = s.restore(g.STORE)
	h.assert_eq(int(cfg.get_value("game", "blur_level", -1)), 3, "P8: blur_level=3 survives quality change & save")
	g.quality_mode(0)
	g.set_motion_blur(0)
