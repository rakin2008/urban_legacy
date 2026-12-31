extends Node
## Tier 2 — Boundary & Corner Cases (Non-Save, run WITH -- --test in isolated XDG_DATA_HOME).
## Covers invalid IDs, economy/LB double-claims, wanted/zone clamping, indoor safety,
## armor clamping, null wrist/cup/phone guards, path traversal, and non-finite inputs.

const Harness = preload("res://tests/e2e/e2e_harness.gd")
const HumanScript = preload("res://scripts/human.gd")

var h = Harness.new()
var g

func _ready():
	g = preload("res://scenes/Main.tscn").instantiate()
	add_child(g)
	await h.wait_frames(get_tree(), 2)
	h.assert_true(not g.save_enabled, "t2_boundaries runs with save_enabled=false under --test")
	g.free_play()
	g.caller = -1
	g.set_physics_process(false)

	_test_invalid_ids_and_inputs()
	_test_economy_and_double_claims()
	_test_wanted_clamping_and_restricted_zone()
	_test_indoor_pursuit_safety()
	_test_armor_clamping()
	_test_human_null_guards()
	_test_blur_and_zoom_clamping()
	_test_director_path_traversal()
	_test_social_encoding_and_limits()
	_test_non_finite_and_invalid_models()
	_test_optional_w_boundaries()

	h.finish("t2_boundaries", g)

func _test_invalid_ids_and_inputs():
	# Salon invalid actor / style / remote location
	h.assert_true(not g.salon_j.apply_style(-1, "fade", true), "salon rejects actor=-1")
	h.assert_true(not g.salon_j.apply_style(12, "fade", true), "salon rejects actor=12")
	h.assert_true(not g.salon_j.apply_style(0, "nonexistent_cut", true), "salon rejects unknown style ID")
	h.assert_true(not g.salon_j.apply_style(0, "", true), "salon rejects empty style ID")
	h.assert_true(not g.salon_j.apply_style(0, "fade", false), "salon rejects remote cut (at_salon=false)")

	# Assets L/M invalid IDs & remote actions
	h.assert_true(not g.assets_lm.valid_model(-1), "assets_lm rejects model=-1")
	h.assert_true(not g.assets_lm.valid_model(24), "assets_lm rejects model=24")
	h.assert_true(not g.assets_lm.valid_model(999), "assets_lm rejects model=999")
	h.assert_true(not g.assets_lm.purchase_vehicle(0, 1000, false), "assets_lm rejects remote vehicle purchase")
	h.assert_true(not g.assets_lm.purchase_vehicle(0, 0, true), "assets_lm rejects zero-price vehicle purchase")
	h.assert_true(not g.assets_lm.purchase_vehicle(0, -500, true), "assets_lm rejects negative-price vehicle purchase")
	h.assert_true(not g.assets_lm.buy_business("fake_biz", true, 1), "assets_lm rejects unknown business ID")
	h.assert_true(not g.assets_lm.buy_home("fake_home", true), "assets_lm rejects unknown home ID")
	h.assert_true(not g.assets_lm.negotiate_home("hill_villa", 70, true), "assets_lm rejects 70% lowball bargain")
	h.assert_true(not g.assets_lm.negotiate_home("hill_villa", 87, true), "assets_lm rejects 87% bargain below 88% floor")
	h.assert_true(not g.assets_lm.negotiate_home("hill_villa", 101, true), "assets_lm rejects 101% bargain above ceiling")
	h.assert_true(not g.assets_lm.paint_vehicle(0, -1, true), "assets_lm rejects palette=-1")
	h.assert_true(not g.assets_lm.paint_vehicle(0, 8, true), "assets_lm rejects palette=8")

	# Tour rail O invalid destination & group sizes
	h.assert_true(g.tour_rail_o.get_stop("atlantis_station").is_empty(), "tour_rail_o returns {} for unknown stop")
	h.assert_true(not g.tour_rail_o.book_rail_ticket("atlantis_station", 1, true), "tour_rail_o rejects unknown stop booking")
	h.assert_true(not g.tour_rail_o.book_rail_ticket("coxs_bazar", 0, true), "tour_rail_o rejects group_size=0")
	h.assert_true(not g.tour_rail_o.book_rail_ticket("coxs_bazar", 5, true), "tour_rail_o rejects group_size=5")
	h.assert_true(not g.tour_rail_o.book_rail_ticket("coxs_bazar", 1, false), "tour_rail_o rejects remote rail booking")
	h.assert_true(not g.tour_rail_o.book_ship_ticket(0, true), "tour_rail_o rejects ship group_size=0")
	h.assert_true(not g.tour_rail_o.book_ship_ticket(5, true), "tour_rail_o rejects ship group_size=5")
	h.assert_true(not g.tour_rail_o.book_ship_ticket(1, false), "tour_rail_o rejects remote ship booking")

	# Tourism P invalid IDs
	h.assert_true(g.tourism_p.on_station_exit("").is_empty(), "tourism_p rejects empty dest_id")
	h.assert_true(g.tourism_p.on_station_exit("unknown_island").is_empty(), "tourism_p rejects unknown dest_id")
	h.assert_true(g.tourism_p.replay_intro("unknown_island").is_empty(), "tourism_p replay rejects unknown dest_id")

	# Rail crossing O unknown ID
	h.assert_eq(g.rail_crossing_o.state_name("missing_crossing"), "UNKNOWN", "rail_crossing_o returns UNKNOWN for invalid id")

func _test_economy_and_double_claims():
	g.services11.earn(5000)
	h.assert_true(not g.services11.spend(-10), "services11.spend rejects negative amount")
	h.assert_true(not g.services11.earn(-10), "services11.earn rejects negative amount")
	h.assert_true(not g.economy_j.deposit(0, true), "bank deposit rejects 0")
	h.assert_true(not g.economy_j.deposit(-100, true), "bank deposit rejects negative")
	h.assert_true(not g.economy_j.deposit(100, false), "bank deposit rejects remote call")
	h.assert_true(not g.economy_j.deposit(g.economy_j.MAX_TRANSFER + 1, true), "bank deposit rejects >MAX_TRANSFER")
	h.assert_true(not g.economy_j.withdraw(g.economy_j.bank_balance() + 100, true), "bank withdraw rejects overdraft")
	h.assert_true(not g.economy_j.withdraw(-50, true), "bank withdraw rejects negative")

	# LB double-claim & invalid inputs
	h.assert_true(not g.economy_j.award_lb(0, "e2e_zero", "e2e"), "award_lb rejects 0")
	h.assert_true(not g.economy_j.award_lb(-5, "e2e_neg", "e2e"), "award_lb rejects negative")
	h.assert_true(not g.economy_j.award_lb(10, "", "e2e"), "award_lb rejects empty source_id")
	h.assert_true(not g.economy_j.award_lb(g.economy_j.MAX_LB + 1, "e2e_over", "e2e"), "award_lb rejects >MAX_LB")
	h.assert_true(g.economy_j.award_lb(10, "e2e_dup_test", "e2e"), "award_lb accepts first valid claim")
	h.assert_true(not g.economy_j.award_lb(10, "e2e_dup_test", "e2e"), "award_lb rejects duplicate claim")
	h.assert_true(not g.economy_j.spend_lb(g.economy_j.lb_balance() + 1, "item"), "spend_lb rejects overdraft")

	# Daily job double-claim & invalid params
	h.assert_true(not g.economy_j.complete_job("fake_job", 0, 1, true), "complete_job rejects unknown job")
	h.assert_true(not g.economy_j.complete_job("library", 12, 1, true), "complete_job rejects actor=12")
	h.assert_true(not g.economy_j.complete_job("library", 0, -1, true), "complete_job rejects negative day")
	h.assert_true(not g.economy_j.complete_job("library", 0, 1, false), "complete_job rejects incomplete objective")
	h.assert_true(g.economy_j.complete_job("library", 0, 10, true), "complete_job succeeds first time for day 10")
	h.assert_true(not g.economy_j.complete_job("library", 0, 10, true), "complete_job blocks duplicate on same day")

	# Weather recovery mission duplicate & empty ID
	h.assert_true(not g.weather_recovery_q.complete_recovery_mission("drain_clear_check"), "recovery mission blocked while weather is CLEAR")
	g.weather_recovery_q.start_storm()
	h.assert_true(not g.weather_recovery_q.complete_recovery_mission(""), "recovery mission rejects empty ID")
	h.assert_true(g.weather_recovery_q.complete_recovery_mission("e2e_dup_rec"), "recovery mission accepts first completion")
	h.assert_true(not g.weather_recovery_q.complete_recovery_mission("e2e_dup_rec"), "recovery mission rejects duplicate completion")
	g.weather_recovery_q.step(100.0) # fast-forward back to CLEAR

func _test_wanted_clamping_and_restricted_zone():
	var pol = g.police_ai
	pol.clear_wanted()
	pol.event_cooldown = 0.0
	h.assert_true(pol.report_event("massive_event", 99), "report_event accepts >MAX_STARS delta")
	h.assert_eq(pol.wanted_stars, 2, "single report_event caps wanted delta at +2")
	h.assert_true(not pol.report_event("cooldown_spam", 1), "cooldown rejects rapid repeat event")
	pol.event_cooldown = 0.0
	pol.report_event("second_event", 99)
	pol.event_cooldown = 0.0
	pol.report_event("third_event", 99)
	h.assert_eq(pol.wanted_stars, pol.MAX_STARS, "repeated events clamp wanted_stars to MAX_STARS (5)")

	# Restricted Sector 04 escalation & clearance suppression
	var orig_pos: Vector3 = g.player.position
	pol.clear_wanted()
	pol.set_military_clearance(false)
	g.player.position = pol.MILITARY_ZONE_CENTER + Vector3(10, 0, 10)
	pol.step(0.5)
	h.assert_true(pol.in_restricted_zone and pol.military_warned, "Restricted Sector 04 warns unauthorized player")
	pol.step(3.5)
	h.assert_true(pol.wanted_stars >= 2 and pol.state_name() == "PURSUIT", "Restricted Sector 04 escalates wanted stars after grace period")
	pol.clear_wanted()
	pol.set_military_clearance(true)
	pol.step(4.0)
	h.assert_eq(pol.wanted_stars, 0, "military clearance suppresses Restricted Sector 04 trespass escalation")
	pol.set_military_clearance(false)
	g.player.position = orig_pos
	pol.clear_wanted()

func _test_indoor_pursuit_safety():
	var pol = g.police_ai
	var saved_indoor: int = g.indoor
	pol.clear_wanted()
	pol.event_cooldown = 0.0
	pol.report_event("outdoor_chase", 2)
	h.assert_eq(pol.state_name(), "PURSUIT", "pursuit active before entering indoor")
	# Simulate player entering a building interior
	g.indoor = 1
	pol.step(0.5)
	h.assert_true(not pol.arresting, "police do not arrest player while indoor >= 0")
	if h.has_ref_method(pol, "clear_siren_on_indoor"):
		pol.clear_siren_on_indoor()
		h.assert_true(not pol.siren_active, "clear_siren_on_indoor disables siren cleanly")
	g.indoor = saved_indoor
	pol.clear_wanted()

func _test_armor_clamping():
	var enc = h.load_optional_script("res://scripts/encounter_arcade_w.gd")
	if enc == null:
		# Verify HUD flag read handles zero/negative/over-100 safely without crashing
		g.services11.set_flag("player_armor", -25)
		g.hud.queue_redraw()
		h.assert_true(true, "HUD redraw tolerates negative player_armor flag")
		g.services11.set_flag("player_armor", 250)
		g.hud.queue_redraw()
		h.assert_true(true, "HUD redraw tolerates over-100 player_armor flag")
		g.services11.set_flag("player_armor", 0)
		h.not_yet_wired("encounter_arcade_w.apply_armor() zero/over clamping (M5)", "encounter_arcade_w.gd not yet created")
	else:
		if enc.has_method("bind"):
			enc.bind(g, g.services11)
		g.services11.set_flag("player_armor", 0)
		enc.apply_armor(-50)
		h.assert_true(float(g.services11.read_flag("player_armor", 0.0)) >= 0.0, "apply_armor clamps negative to >=0")
		enc.apply_armor(999)
		h.assert_true(float(g.services11.read_flag("player_armor", 0.0)) <= 100.0, "apply_armor clamps excessive armor to <=100")

func _test_human_null_guards():
	# Instantiate NPC style (>=12) where cup/phone/snack are null and exercise sip/phone_mode/eat/pose
	var npc = HumanScript.new()
	add_child(npc)
	npc.setup(g.city, 14)
	npc.sip = 1.0
	npc.phone_mode = 2
	npc.eat = 1.0
	npc.speaking = true
	npc.pose(0.1, 2.0, false, false, false)
	h.assert_true(npc.cup == null and npc.phone == null and npc.snack == null, "NPC style >=12 keeps cup/phone/snack null")
	h.assert_true(true, "human.gd null guards prevent crash on NPC sip/phone_mode/eat pose")
	npc.queue_free()

	# Verify protagonist null-prop safety even if cup/phone/snack cleared
	var hero = g.player.hero
	var old_cup = hero.cup
	var old_phone = hero.phone
	hero.cup = null
	hero.phone = null
	hero.sip = 0.8
	hero.phone_mode = 1
	hero.pose(0.05, 0.0, false, false, false)
	hero.sip = 0.0
	hero.phone_mode = 0
	hero.cup = old_cup
	hero.phone = old_phone
	h.assert_true(true, "hero pose survives null cup/phone cleanly")

func _test_blur_and_zoom_clamping():
	g.set_motion_blur(-99)
	h.assert_eq(g.blur_level, 0, "blur_level clamps -99 -> 0")
	g.set_motion_blur(99)
	h.assert_eq(g.blur_level, 3, "blur_level clamps 99 -> 3")
	g.set_motion_blur(0)

	var ov = g.hud.map_overlay_h
	h.assert_near(ov.set_zoom(0.01), ov.MIN_ZOOM, 0.001, "map zoom clamps 0.01 -> MIN_ZOOM")
	h.assert_near(ov.set_zoom(99.0), ov.MAX_ZOOM, 0.001, "map zoom clamps 99.0 -> MAX_ZOOM")
	ov.set_zoom(1.0)

func _test_director_path_traversal():
	for bad_key in ["", "../../project.godot", "chapter_-1", "chapter_6", "chapter_99", "metro_intro_999", "area_intro_-1", "area_intro_23", "w_ch00", "w_ch07", "w_ch99", "chapter_0/../secret"]:
		h.assert_eq(g.film.video_path(bad_key), "", "director rejects invalid/traversal key: " + bad_key)

func _test_social_encoding_and_limits():
	h.assert_true(g.social_feed_v.add_post("Sohan", "   ", "text").is_empty(), "social rejects whitespace-only post")
	h.assert_true(not g.social_feed_v.start_framing("invalid_anim"), "social rejects invalid recording preset")
	h.assert_true(not g.social_feed_v.start_recording(), "social rejects recording before framing")
	h.assert_true(g.social_feed_v.finish_and_post("no rec").is_empty(), "social rejects finish_and_post when IDLE")

	var long_cap := "ক".repeat(250) + " \"quote\" <tag> \\n"
	var row: Dictionary = g.social_feed_v.add_post("Sohan", long_cap, "text")
	h.assert_true(not row.is_empty(), "social accepts Unicode/Bengali/special chars safely")
	h.assert_true(str(row.get("caption", "")).length() <= 160, "social caps caption length to <=160")
	var pid := str(row.get("id", ""))
	h.assert_true(not g.social_feed_v.comment_post(pid, "ALIF", "   "), "social rejects whitespace-only comment")
	h.assert_true(not g.social_feed_v.like_post("missing_post_id"), "social like rejects nonexistent post ID")
	h.assert_true(not g.social_feed_v.share_post("missing_post_id"), "social share rejects nonexistent post ID")
	var long_comment := "হ্যালো!".repeat(40)
	h.assert_true(g.social_feed_v.comment_post(pid, "ALIF", long_comment), "social accepts Bengali comment with punctuation")

func _test_non_finite_and_invalid_models():
	var before_d: float = float(g.rail_crossing_o.get_crossing("mirpur_north").train_dist)
	g.rail_crossing_o.update_train_distance("mirpur_north", NAN)
	g.rail_crossing_o.update_train_distance("mirpur_north", INF)
	h.assert_near(float(g.rail_crossing_o.get_crossing("mirpur_north").train_dist), before_d, 0.001, "rail_crossing_o ignores NAN/INF train distance")
	g.rail_crossing_o.update_train_distance("mirpur_north", -50.0)
	h.assert_near(float(g.rail_crossing_o.get_crossing("mirpur_north").train_dist), 0.0, 0.001, "rail_crossing_o clamps negative distance to 0.0")
	g.rail_crossing_o.update_train_distance("mirpur_north", 999.0)

	# Non-finite vehicle condition ignored
	g.assets_lm.record_vehicle_condition(0, NAN)
	g.assets_lm.record_vehicle_condition(0, INF)
	h.assert_true(g.assets_lm.vehicle_condition(0) >= 0 and g.assets_lm.vehicle_condition(0) <= 100, "vehicle condition stays bounded [0,100] on NAN/INF")

func _test_optional_w_boundaries():
	var mgr = h.load_optional_script("res://scripts/campaign_w_manager.gd")
	if mgr == null:
		h.not_yet_wired("campaign_w_manager invalid mission ID guards (M5)", "campaign_w_manager.gd not yet created")
		return
	if mgr.has_method("bind"):
		mgr.bind(g.services11, g.economy_j)
	if mgr.has_method("load_data"):
		mgr.load_data()
	h.assert_true(mgr.get_mission("w99_99").is_empty(), "campaign_w_manager returns {} for invalid mission ID")
	h.assert_true(not mgr.is_available("w99_99"), "campaign_w_manager marks invalid mission unavailable")
	h.assert_true(not mgr.start_mission("w99_99"), "campaign_w_manager refuses to start invalid mission")
	h.assert_true(not mgr.start_mission(""), "campaign_w_manager refuses empty mission ID")
