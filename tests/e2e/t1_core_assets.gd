extends Node
## Tier 1 — Feature Coverage (Non-Save, run WITH -- --test in isolated XDG_DATA_HOME).
## Covers isolated happy-path contracts for every major feature in PROJECT.md.

const Harness = preload("res://tests/e2e/e2e_harness.gd")
const DB = preload("res://scripts/story_manager.gd")

var h = Harness.new()
var g

func _ready():
	g = preload("res://scenes/Main.tscn").instantiate()
	add_child(g)
	await h.wait_frames(get_tree(), 2)
	h.assert_true(not g.save_enabled, "t1_core_assets runs with save_enabled=false under --test")
	g.free_play()
	g.caller = -1
	g.set_physics_process(false)

	_test_characters_and_lods()
	_test_vehicles_and_fleet_contracts()
	_test_shop200_and_workers()
	await _test_access_fix_contract()
	_test_map_hud_and_dark_overlay()
	_test_cinematics_and_currency()
	_test_rail_crossing_and_3d_view()
	_test_police_contracts()
	_test_jklmopq_v_backends()
	_test_sports_esports_stu()
	_test_phase_w_and_factions()

	h.finish("t1_core_assets", g)

func _test_characters_and_lods():
	# 12 personas x 3 LODs = 36 files
	var lod_found := 0
	var lod_loaded := 0
	for p in 12:
		for lod in 3:
			var path := "res://assets/cast/personas/persona%d_%d.res" % [p, lod]
			if FileAccess.file_exists(path):
				lod_found += 1
				var res = load(path)
				if res is Mesh:
					lod_loaded += 1
	h.assert_eq(lod_found, 36, "all 36 persona LOD .res files exist")
	h.assert_eq(lod_loaded, 36, "all 36 persona LOD .res files load as Mesh")

	# 12 character profiles & roster
	h.assert_eq(CharacterProfiles.NAMES.size(), 12, "CharacterProfiles exposes 12 playable characters")
	h.assert_true(g.character_f != null, "character_f controller initialized")

	# Rig & joints contract
	var rig = g.player.hero.rig
	h.assert_eq(rig.JOINTS.size(), 17, "articulated rig preserves 17-bone JOINTS")
	h.assert_eq(str(rig.JOINTS[13]), "Hand.R", "bone index 13 is Hand.R")
	h.assert_true(rig.wrist is BoneAttachment3D, "rig exposes wrist BoneAttachment3D")

	# Human public API contract
	for m in ["setup", "pose", "hair_length", "provide_phone", "begin_interaction"]:
		h.assert_true(h.has_method_safe(g.player.hero, m), "human.gd preserves API method " + m)

	# M1 additive combat animation hooks
	if h.has_method_safe(g.player.hero, "set_combat_state") and h.has_method_safe(g.player.hero, "trigger_combat_move"):
		g.player.hero.set_combat_state("guard", 0.5)
		g.player.hero.trigger_combat_move("jab")
		g.player.hero.pose(0.05, 0.0, false, false, false)
		h.assert_true(true, "human.gd M1 combat pose API executes cleanly")
	else:
		h.not_yet_wired("human.gd set_combat_state/trigger_combat_move (M1)", "methods not yet implemented")

func _test_vehicles_and_fleet_contracts():
	var stock: Array = g.Fleet.STOCK
	h.assert_eq(stock.size(), 24, "Fleet.STOCK defines exactly 24 vehicles")
	var valid_cols := true
	var supercars := 0
	var mesh_missing := 0
	for i in stock.size():
		var row = stock[i]
		if not (row is Array) or row.size() != 11:
			valid_cols = false
			continue
		if str(row[10]) == "SUPERCAR":
			supercars += 1
		var mpath := "res://models/%s.res" % str(row[1])
		var bpath := "res://models/%s_g_body.res" % str(row[1])
		if not FileAccess.file_exists(mpath) and not FileAccess.file_exists(bpath):
			mesh_missing += 1
	h.assert_true(valid_cols, "Fleet.STOCK preserves 11-column contract across all 24 rows")
	h.assert_true(supercars >= 3, "Fleet.STOCK includes at least 3 K-tier SUPERCAR entries")
	h.assert_eq(mesh_missing, 0, "all 24 Fleet.STOCK entries reference existing baked vehicle meshes")

	# Check vehicle_g split mesh contract on primary car
	var door_split_ok: bool = FileAccess.file_exists("res://models/car0_g_body.res") and FileAccess.file_exists("res://models/car0_g_door.res")
	h.assert_true(door_split_ok, "car0 preserves _g_body/_g_door split mesh contract")

	# Check color.gdshader contract (UV/UV2 wheel & optional COLOR.a PBR tag)
	var shader_text := FileAccess.get_file_as_string("res://scripts/color.gdshader") if FileAccess.file_exists("res://scripts/color.gdshader") else ""
	h.assert_true(shader_text.contains("UV2"), "color.gdshader preserves UV2 wheel axle/radius contract")
	if shader_text.contains("COLOR.a"):
		h.assert_true(true, "color.gdshader implements M2 COLOR.a PBR material switch")
	else:
		h.not_yet_wired("color.gdshader COLOR.a PBR switch (M2)", "shader does not yet branch on COLOR.a")

	# Check showroom exposure of all 24 vehicles (M6 city10.gd expansion)
	var shown_count: int = g.plus.STOCK.size() if g.plus != null and "STOCK" in g.plus else 0
	if shown_count == 24:
		h.assert_eq(shown_count, 24, "city10 showroom exposes all 24 Fleet vehicles (M6)")
	else:
		h.not_yet_wired("city10 showroom exposes all 24 vehicles (M6)", "currently exposes %d/24" % shown_count)

func _test_shop200_and_workers():
	var reg = load("res://scripts/shop_lifestyle_registry.gd").new()
	reg.build(g.city.layout)
	h.assert_eq(reg.shops.size(), 200, "Shop200 registry preserves exactly 200 ordinary shops")
	var reg_counts := {"dhaka": 0, "madhabdi": 0, "village": 0, "hill": 0, "coast": 0}
	var workers := {}
	for sid in reg.shops:
		var s: Dictionary = reg.shops[sid]
		var r := str(s.get("region", ""))
		if reg_counts.has(r):
			reg_counts[r] = int(reg_counts[r]) + 1
		for w in s.get("workers", []):
			workers[str(w)] = true
	h.assert_eq(reg_counts["dhaka"], 80, "Shop200 Dhaka count = 80")
	h.assert_eq(reg_counts["madhabdi"], 40, "Shop200 Madhabdi count = 40")
	h.assert_eq(reg_counts["village"], 30, "Shop200 Village count = 30")
	h.assert_eq(reg_counts["hill"], 20, "Shop200 Hill count = 20")
	h.assert_eq(reg_counts["coast"], 30, "Shop200 Coast count = 30")
	h.assert_eq(workers.size(), 600, "Shop200 preserves 600 unique deterministic worker IDs")

func _test_access_fix_contract():
	h.assert_true(h.has_method_safe(g, "physical_access"), "world.gd preserves Access Fix physical_access()")
	h.assert_true(h.has_method_safe(g.player, "parked_access"), "player.gd preserves Access Fix parked_access()")
	h.assert_true(h.has_method_safe(g.player, "boarding_path"), "player.gd preserves Access Fix boarding_path()")
	# Happy-path enter & exit room #1 (Commerce College) during daytime
	g.clock = 12.0
	g.travel(1)
	await h.wait_frames(get_tree(), 2)
	var ext_pos: Vector3 = g.player.position
	h.assert_eq(g.action_label(), "ENTER", "Access Fix shows ENTER prompt at Commerce College")
	g.interact()
	if g.mode == "loading":
		g.complete_load()
	await h.wait_frames(get_tree(), 1)
	h.assert_eq(g.indoor, 1, "Access Fix enters Commerce College interior (indoor=1)")
	if g.indoor == 1:
		g.player.position = g.ROOM + Vector3(0, 0, 8.3)
		h.assert_eq(g.action_label(), "EXIT", "Access Fix shows EXIT prompt at interior door")
		g.interact()
		if g.mode == "loading":
			g.complete_load()
		if g.mode == "cinema98":
			g.film.cleanup()
			g.switch("play")
		await h.wait_frames(get_tree(), 1)
		h.assert_true(g.indoor < 0, "Access Fix exits interior back to outdoor world")
		h.assert_true(g.player.position.distance_to(ext_pos) < 1.0, "Access Fix returns player near exterior door")

func _test_map_hud_and_dark_overlay():
	var ov = g.hud.map_overlay_h
	h.assert_true(ov != null, "map_overlay_h initialized")
	h.assert_true(not ov.show_side_list, "dark map hides permanent side list by default")
	h.assert_eq(g.SPOTS.size(), 28, "map covers all 28 landmarks")
	var all_styles := true
	for i in g.SPOTS.size():
		var st: Dictionary = ov.spot_style(i)
		if str(st.get("glyph", "")).is_empty() or str(st.get("label", "")).is_empty():
			all_styles = false
	h.assert_true(all_styles, "all 28 map POIs have categorized glyphs & labels")
	h.assert_true(ov.TERRITORIES.size() >= 4, "map overlay exposes >=4 gang territories")
	g.switch("play")
	g.hud.command("skill_quick_h")
	h.assert_true(g.character_f.abilities.seconds_left(g.character_f.seconds()) > 0, "skill_quick_h activates character F-ability")

func _test_cinematics_and_currency():
	var ogv_count := 0
	var dir := DirAccess.open("res://assets/cinematics")
	if dir != null:
		dir.list_dir_begin()
		var fname := dir.get_next()
		while not fname.is_empty():
			if fname.ends_with(".ogv"):
				ogv_count += 1
			fname = dir.get_next()
		dir.list_dir_end()
	h.assert_eq(ogv_count, 40, "assets/cinematics contains all 40 .ogv clips")

	# Check w_ch01..06 authorization in director.gd (M6)
	var w_ok := true
	for ch in range(1, 7):
		var key := "w_ch%02d" % ch
		var p: String = g.film.video_path(key)
		if p.is_empty() or not FileAccess.file_exists(p):
			w_ok = false
	if w_ok:
		h.assert_true(true, "director.gd resolves w_ch01..w_ch06.ogv (M6)")
	else:
		h.not_yet_wired("director.gd video_path() for w_ch01..w_ch06 (M6)", "w_ch01..06 not yet authorized in director.gd")

	# Check 4 fictional SVG currency notes
	for note_file in ["ul_note_100.svg", "ul_note_500.svg", "ul_note_1000.svg", "ul_legacy_bond.svg"]:
		var fname: String = str(note_file)
		var npath: String = "res://assets/currency/" + fname
		h.assert_true(FileAccess.file_exists(npath), "currency SVG exists: " + fname)
		var tex = load(npath)
		h.assert_true(tex is Texture2D, "currency SVG loads as Texture2D: " + fname)

func _test_rail_crossing_and_3d_view():
	var rc = g.rail_crossing_o
	h.assert_true(rc != null, "rail_crossing_o initialized")
	h.assert_eq(rc.crossings.size(), 4, "4 railway crossings registered across 15x15 km world")
	h.assert_true(g.get("rail_crossing_view_o") != null or g.find_child("RailCrossingViewO", true, false) != null, "3D RailCrossingViewO attached to world")
	# State machine smoke
	rc.update_train_distance("mirpur_north", 80.0)
	rc.step(0.1)
	h.assert_eq(rc.state_name("mirpur_north"), "CLOSING", "approaching train transitions crossing OPEN -> CLOSING")
	rc.update_train_distance("mirpur_north", 500.0)
	rc.step(1.0) # CLOSING -> CLOSED
	rc.step(0.1) # CLOSED -> OPENING
	rc.step(1.0) # OPENING -> OPEN
	h.assert_eq(rc.state_name("mirpur_north"), "OPEN", "departed train restores crossing to OPEN")
	# M4 virtual train ticker contract
	if h.has_ref_method(rc, "tick_virtual_trains"):
		var info = rc.tick_virtual_trains(0.2, Vector3.ZERO)
		h.assert_true(info is Dictionary, "rail_crossing_o.tick_virtual_trains() returns Dictionary (M4)")
	else:
		h.not_yet_wired("rail_crossing_o.tick_virtual_trains() (M4)", "live virtual train ticker not yet added")

func _test_police_contracts():
	var pol = g.police_ai
	h.assert_true(pol != null, "police_ai initialized")
	h.assert_true(is_instance_valid(pol.patrol_car), "pooled police patrol vehicle created")
	h.assert_true(is_instance_valid(pol.siren_red) and is_instance_valid(pol.siren_blue), "police roof beacons attached")
	pol.clear_wanted()
	pol.event_cooldown = 0.0
	h.assert_true(pol.report_event("test_trigger", 1), "wanted event activates pursuit")
	h.assert_eq(pol.state_name(), "PURSUIT", "police enters PURSUIT state")
	# Check shader parameter bugfix ("body" -> "respray"+"custom_coat") from M4
	var pol_src := FileAccess.get_file_as_string("res://scripts/police_ai_r.gd")
	if pol_src.contains("respray") and pol_src.contains("custom_coat"):
		h.assert_true(true, "police_ai_r.gd uses respray+custom_coat shader params (M4)")
	else:
		h.not_yet_wired("police_ai_r.gd respray+custom_coat fix (M4)", "still references legacy shader param")
	# Check indoor clear API (M4)
	if h.has_ref_method(pol, "clear_siren_on_indoor"):
		pol.clear_siren_on_indoor()
		h.assert_true(true, "police_ai_r.clear_siren_on_indoor() executes cleanly (M4)")
	else:
		h.not_yet_wired("police_ai_r.clear_siren_on_indoor() (M4)", "method not yet added")
	pol.clear_wanted()

func _test_jklmopq_v_backends():
	# Salon J
	h.assert_true(g.salon_j != null and g.salon_j.STYLES.size() == 6, "salon_j exposes 6 hairstyles")
	# Assets L/M
	h.assert_true(g.assets_lm != null and g.assets_lm.HOMES.size() == 12, "assets_lm defines 12 homes")
	h.assert_eq(g.assets_lm.BUSINESSES.size(), 4, "assets_lm defines 4 businesses")
	# Tour rail O (22 stops + Saint Martin ship)
	h.assert_true(g.tour_rail_o != null and g.tour_rail_o.stop_count() == 22, "tour_rail_o defines 22 stops")
	h.assert_eq(str(g.tour_rail_o.SHIP_ROUTE.destination), "saint_martin_island", "tour_rail_o ship targets saint_martin_island")
	# Verify tour rail clips match assets/cinematics/catalog.json (M6 fix)
	var cat: Array = h.load_json_array("res://assets/cinematics/catalog.json")
	var dhaka_stop: Dictionary = g.tour_rail_o.get_stop("dhaka_central")
	var dhaka_clip := str(dhaka_stop.get("clip", ""))
	if not h.assert_eq(cat.size(), 40, "assets/cinematics/catalog.json contains 40 entries"):
		pass
	else:
		# catalog area_intro_1 is CHATTOGRAM; dhaka_central should be fixed away from Chattogram in M6
		if dhaka_clip != "area_intro_1":
			h.assert_true(true, "tour_rail_o dhaka_central clip no longer mismatched to Chattogram (M6)")
		else:
			h.not_yet_wired("tour_rail_o clip-to-catalog alignment (M6)", "dhaka_central still maps to area_intro_1 (Chattogram)")
	# Tourism P (baseline 5, M6 target 23)
	h.assert_true(g.tourism_p != null and g.tourism_p.DESTINATIONS.size() >= 5, "tourism_p defines at least 5 core destinations")
	if g.tourism_p.DESTINATIONS.size() == 23:
		h.assert_eq(g.tourism_p.DESTINATIONS.size(), 23, "tourism_p expanded to all 23 destinations (M6)")
	else:
		h.not_yet_wired("tourism_p 23 destinations (M6)", "currently defines %d/23" % g.tourism_p.DESTINATIONS.size())
	# Weather Recovery Q
	h.assert_true(g.weather_recovery_q != null and g.weather_recovery_q.state_name() == "CLEAR", "weather_recovery_q starts CLEAR")
	# Social Feed V
	h.assert_true(g.social_feed_v != null and g.social_feed_v.ANIM_PRESETS.size() == 4, "social_feed_v defines 4 animation presets")

func _test_sports_esports_stu():
	var stu_files := [
		"res://scripts/esports_league.gd",
		"res://scripts/arcade_runner.gd",
		"res://scripts/cricket_match.gd",
		"res://scripts/football_match.gd",
		"res://scripts/sports_input.gd",
	]
	var missing: Array[String] = []
	for p in stu_files:
		if not FileAccess.file_exists(p):
			missing.append(p.get_file())
	if missing.is_empty():
		for p in stu_files:
			var inst = h.load_optional_script(p)
			h.assert_true(inst != null, "S/T/U module instantiates cleanly: " + p.get_file())
	else:
		h.not_yet_wired("Phases S/T/U modules (M6)", "missing: " + ", ".join(missing))

func _test_phase_w_and_factions():
	var fb_path := "res://story/factions_bosses_w.json"
	if not FileAccess.file_exists(fb_path):
		h.not_yet_wired("story/factions_bosses_w.json (M5)", "file not yet created")
	else:
		var fb := h.load_json_dict(fb_path)
		h.assert_true(fb.has("version"), "factions_bosses_w.json has version")
		h.assert_eq((fb.get("chapter_factions", []) as Array).size(), 6, "factions_bosses_w.json defines 6 chapter_factions")
		h.assert_eq((fb.get("regional_captains", []) as Array).size(), 4, "factions_bosses_w.json defines 4 regional_captains")
		h.assert_eq((fb.get("area_rivals", []) as Array).size(), 23, "factions_bosses_w.json defines 23 area_rivals")
		var bosses = fb.get("bosses", {})
		h.assert_true(bosses is Dictionary and bosses.size() >= 6, "factions_bosses_w.json defines bosses dictionary (>=6)")

	var rt_path := "res://story/campaign_w_runtime.json"
	if not FileAccess.file_exists(rt_path):
		h.not_yet_wired("story/campaign_w_runtime.json (M5)", "file not yet created")
	else:
		var rt := h.load_json_dict(rt_path)
		var chapters: Array = rt.get("chapters", [])
		h.assert_eq(chapters.size(), 6, "campaign_w_runtime.json has 6 chapters")
		var total_missions := 0
		var team_glow_count := 0
		for ch in chapters:
			var ms: Array = ch.get("missions", []) if ch is Dictionary else []
			total_missions += ms.size()
			for m in ms:
				if str(m).contains("Team Glow"):
					team_glow_count += 1
		h.assert_eq(total_missions, 54, "campaign_w_runtime.json has 54 playable missions")
		h.assert_eq(team_glow_count, 0, "campaign_w_runtime.json removes copy-pasted 'Team Glow' placeholders")

	var mgr = h.load_optional_script("res://scripts/campaign_w_manager.gd")
	if mgr == null:
		h.not_yet_wired("scripts/campaign_w_manager.gd (M5)", "script not yet created")
	else:
		for m in ["load_data", "is_available", "start_mission", "advance_objective", "complete_encounter", "complete_mission", "get_mission", "get_chapter_missions", "get_active_summary", "save_state", "load_state"]:
			h.assert_true(h.has_ref_method(mgr, m), "campaign_w_manager exposes " + m)

	var enc = h.load_optional_script("res://scripts/encounter_arcade_w.gd")
	if enc == null:
		h.not_yet_wired("scripts/encounter_arcade_w.gd (M5)", "script not yet created")
	else:
		for m in ["start_encounter", "tick", "player_attack", "apply_armor", "get_hud_state", "end_encounter"]:
			h.assert_true(h.has_ref_method(enc, m), "encounter_arcade_w exposes " + m)
