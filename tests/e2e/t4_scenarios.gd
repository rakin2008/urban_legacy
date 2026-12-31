extends Node
## Tier 4 — Real-World Application Scenarios 1–5 (Save-Verifying, run WITHOUT -- --test in isolated XDG_DATA_HOME).
## Simulates realistic multi-feature end-user gameplay journeys end-to-end.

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
	h.assert_true(g.save_enabled, "t4_scenarios runs with save_enabled=true")

	_scenario_1_new_player_onboarding()
	await _scenario_2_commuter_rail_and_indoor_escape()
	_scenario_3_campaign_w_hero_arc()
	_scenario_4_bangladesh_tour_and_storm_recovery()
	_scenario_5_lifestyle_economy_salon_social()

	h.finish("t4_scenarios", g)

func _scenario_1_new_player_onboarding():
	# Scenario 1: New player boots, checks 12-char roster/LODs, buys armor & coffee, switches blur level, saves & reloads cleanly.
	h.assert_eq(CharacterProfiles.NAMES.size(), 12, "S1: 12-character roster visible")
	var lods_ok := true
	for i in 12:
		if not FileAccess.file_exists("res://assets/cast/personas/persona%d_0.res" % i):
			lods_ok = false
	h.assert_true(lods_ok, "S1: all 12 character LOD0 assets exist")

	# Buy/equip coffee/snack & starter funds
	g.services11.earn(5000)
	var pre_coins: int = g.coins
	h.assert_true(g.services11.spend(40), "S1: buys coffee/snack for 40 TK")
	h.assert_eq(g.coins, pre_coins - 40, "S1: wallet deducted cleanly")

	# Armor acquisition flow (check M6 X.3 armor shop API or flag contract)
	g.services11.set_flag("player_armor", 50)
	h.assert_eq(int(g.services11.read_flag("player_armor", 0)), 50, "S1: starter armor equipped (50)")
	if g.plus != null and (h.has_ref_method(g.plus, "buy_armor") or h.has_ref_method(g.plus, "equip_armor")):
		h.assert_true(true, "S1: city10 exposes X.3 armor shop API")
	else:
		h.not_yet_wired("S1: city10 X.3 armor shop/pickup API (M6)", "player_armor flag works but shop purchase API not yet wired")

	# Switch blur level via HUD command and save
	g.set_motion_blur(0)
	g.hud.command("blur")
	g.hud.command("blur")
	h.assert_eq(g.blur_level, 2, "S1: HUD blur toggle switches Off -> Medium (2)")
	g.save()

	# Fresh reload verification
	var s = SessionScript.new()
	var cfg: ConfigFile = s.restore(g.STORE)
	h.assert_true(cfg != null and s.writable, "S1: checksummed save reloads cleanly")
	h.assert_eq(int(cfg.get_value("game", "blur_level", -1)), 2, "S1: reloaded blur_level == 2")
	h.assert_eq(int(cfg.get_value("game", "wallet", -1)), g.coins, "S1: reloaded wallet matches spend")

func _scenario_2_commuter_rail_and_indoor_escape():
	# Scenario 2: Urban commuter drives a K vehicle, obeys rail crossing, enters interior, triggers police pursuit & escapes indoors.
	var k_idx := 18
	var k_row: Array = g.Fleet.STOCK[k_idx]
	h.assert_eq(str(k_row[10]), "SUPERCAR", "S2: selects K-tier SUPERCAR (SOLARIS APEX)")
	h.assert_true(float(k_row[6]) >= 60.0, "S2: supercar top speed >= 60 m/s")

	# Rail crossing stop/release sequence
	var rc = g.rail_crossing_o
	var cp: Vector3 = rc.get_crossing("mirpur_north").pos
	rc.update_train_distance("mirpur_north", 75.0)
	rc.step(0.1)
	h.assert_true(rc.should_stop_vehicle(cp + Vector3(0, 0, 8.0)), "S2: commuter halts at closing rail crossing")
	rc.update_train_distance("mirpur_north", 450.0)
	rc.step(1.5)
	rc.step(1.5)
	h.assert_true(not rc.should_stop_vehicle(cp + Vector3(0, 0, 8.0)), "S2: commuter proceeds after crossing reopens")

	# Trigger police pursuit outdoors
	var pol = g.police_ai
	pol.clear_wanted()
	pol.event_cooldown = 0.0
	pol.report_event("commuter_speeding", 1)
	h.assert_eq(pol.state_name(), "PURSUIT", "S2: police pursuit starts outdoors")

	# Enter Commerce College interior (#1) via Access Fix during daytime
	g.clock = 12.0
	g.travel(1)
	await h.wait_frames(get_tree(), 2)
	g.interact()
	if g.mode == "loading":
		g.complete_load()
	await h.wait_frames(get_tree(), 1)
	h.assert_eq(g.indoor, 1, "S2: commuter enters interior (indoor=1)")
	pol.step(0.3)
	h.assert_true(not pol.arresting, "S2: indoor shelter prevents arrest during pursuit")

	# Exit cleanly back outdoors
	g.player.position = g.ROOM + Vector3(0, 0, 8.3)
	g.interact()
	if g.mode == "loading":
		g.complete_load()
	if g.mode == "cinema98":
		g.film.cleanup()
		g.switch("play")
	h.assert_true(g.indoor < 0, "S2: commuter exits interior safely")
	pol.clear_wanted()

func _scenario_3_campaign_w_hero_arc():
	# Scenario 3: Campaign W hero arc (with real non-lethal action97 baseline verification + M5 W contract).
	g.action97(false)
	h.assert_true(g.player.hero.punch > 0.0, "S3: baseline non-graphic melee action97 triggers punch pose")

	var mgr = h.load_optional_script("res://scripts/campaign_w_manager.gd")
	var enc = h.load_optional_script("res://scripts/encounter_arcade_w.gd")
	if mgr == null or enc == null:
		h.not_yet_wired("S3: Full Campaign W Hero Arc (M5)", "campaign_w_manager.gd / encounter_arcade_w.gd not yet created")
		return

	if mgr.has_method("bind"):
		mgr.bind(g.services11, g.economy_j)
	if mgr.has_method("load_data"):
		mgr.load_data()
	if enc.has_method("bind"):
		enc.bind(g, mgr, g.services11)

	h.assert_true(mgr.start_mission("w01_01"), "S3: starts Campaign W mission w01_01")
	g.services11.set_flag("player_armor", 80.0)
	g.hud.command("skill_quick_h")
	h.assert_true(enc.start_encounter("boss_mahir", [1, 2], g.player.position), "S3: starts boss_mahir fight with allies")
	enc.tick(0.2, g.player.position, true) # crouch-dodge tick
	enc.player_attack(false, Vector3.FORWARD, g.player.position)
	enc.end_encounter(true)

	var tk_before: int = g.coins
	var lb_before: int = g.economy_j.lb_balance()
	mgr.complete_mission("w01_01")
	var tk_after: int = g.coins
	var lb_after: int = g.economy_j.lb_balance()
	h.assert_true(tk_after >= tk_before and lb_after >= lb_before, "S3: first mission clear grants rewards")
	mgr.complete_mission("w01_01")
	h.assert_eq(g.economy_j.lb_balance(), lb_after, "S3: replay does NOT double-pay LB reward")
	g.save()

func _scenario_4_bangladesh_tour_and_storm_recovery():
	# Scenario 4: Tour rail Cox's Bazar -> Saint Martin ferry -> intro replay -> return -> storm recovery.
	g.services11.earn(10000)
	var tr = g.tour_rail_o
	var tp = g.tourism_p
	h.assert_true(tr.book_rail_ticket("coxs_bazar", 2, true), "S4: books group rail to Cox's Bazar")
	tr.tick_trip(16.0)
	h.assert_eq(tr.exit_at_destination(), "coxs_bazar", "S4: exits at Cox's Bazar")
	h.assert_true(tr.book_ship_ticket(2, true), "S4: books separate Saint Martin ferry ticket")
	tr.skip_scenic_video()
	h.assert_eq(tr.exit_at_destination(), "saint_martin_island", "S4: arrives at Saint Martin Island")
	h.assert_true(not tp.on_station_exit("saint_martin_island").is_empty(), "S4: Saint Martin unique intro plays once")
	h.assert_true(tp.on_station_exit("saint_martin_island").is_empty(), "S4: repeat exit does not auto-replay")
	h.assert_true(not tp.replay_intro("saint_martin_island").is_empty(), "S4: manual replay succeeds")
	h.assert_true(tr.book_rail_ticket("dhaka_central", 2, true), "S4: books return rail to Dhaka Central")
	tr.skip_scenic_video()
	h.assert_eq(tr.exit_at_destination(), "dhaka_central", "S4: returns to Dhaka Central")

	# Storm & recovery cycle (step sequentially per state transition)
	var wq = g.weather_recovery_q
	wq.start_storm()
	h.assert_eq(wq.state_name(), "STORM", "S4: storm begins")
	h.assert_true(wq.complete_recovery_mission("e2e_s4_drain"), "S4: completes optional storm recovery mission")
	wq.step(26.0)
	h.assert_eq(wq.state_name(), "FLOOD", "S4: storm advances to FLOOD")
	wq.step(31.0)
	h.assert_eq(wq.state_name(), "RECOVERING", "S4: flood enters RECOVERING")
	wq.step(25.0)
	h.assert_eq(wq.state_name(), "CLEAR", "S4: city recovers to CLEAR")

func _scenario_5_lifestyle_economy_salon_social():
	# Scenario 5: Jobs, bank, property negotiation & upgrade, salon, and Sohan social video reel + comments.
	g.services11.earn(150000)
	h.assert_true(g.economy_j.complete_job("delivery", 0, 5, true), "S5: completes delivery job day 5")
	h.assert_true(g.economy_j.deposit(10000, true), "S5: deposits 10,000 TK in bank")
	h.assert_true(g.economy_j.withdraw(2000, true), "S5: withdraws 2,000 TK from bank")

	# Negotiate, view, buy, and upgrade property
	var lm = g.assets_lm
	h.assert_true(lm.negotiate_home("hill_villa", 90, true), "S5: negotiates hill_villa at 90%")
	lm.mark_home_viewed("hill_villa")
	h.assert_true(lm.buy_home("hill_villa", true), "S5: purchases negotiated viewed hill_villa")
	h.assert_true(lm.upgrade_home("hill_villa", true), "S5: upgrades hill_villa to level 1")

	# Salon visit & growth
	h.assert_true(g.salon_j.apply_style(0, "slick", true), "S5: visits salon for slick cut")
	g.salon_j.advance_day(0, 1)
	h.assert_near(g.salon_j.hair_length(0), 44.5, 0.01, "S5: hair grows +4.5 next day")

	# Sohan social reel record -> post -> like -> comment -> share
	var sf = g.social_feed_v
	h.assert_true(sf.start_framing("comedy_skit"), "S5: starts comedy_skit framing")
	h.assert_true(sf.start_recording(), "S5: starts recording reel")
	sf.tick_recording(3.2)
	var reel: Dictionary = sf.finish_and_post("মিরপুর কমেডি রিল • Sohan")
	h.assert_true(not reel.is_empty() and str(reel.get("anim", "")) == "comedy_skit", "S5: publishes Sohan reel")
	var rid := str(reel.get("id", ""))
	h.assert_true(sf.like_post(rid), "S5: likes published reel")
	h.assert_true(sf.comment_post(rid, "ALIF", "দারুণ হয়েছে!"), "S5: comments on reel in Bengali")
	h.assert_true(sf.share_post(rid), "S5: shares reel")

	g.save()
	var s = SessionScript.new()
	var cfg: ConfigFile = s.restore(g.STORE)
	h.assert_true(cfg != null and s.writable, "S5: final lifestyle state saved with valid checksum")
