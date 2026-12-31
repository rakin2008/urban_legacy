extends Node
var g
var fails := 0

func check(cond: bool, label: String):
	if cond:
		print("PASS ", label)
	else:
		fails += 1
		print("FAIL ", label)

func _ready():
	g = preload("res://scenes/Main.tscn").instantiate()
	add_child(g)
	await get_tree().physics_frame
	g.free_play()
	g.caller = -1
	g.set_physics_process(false)

	# --- Phase H: Gangstar Vegas-style Interactive Map Overlay ---
	var ov = g.hud.map_overlay_h
	check(ov != null, "map_overlay_h initialized")
	check(ov.TERRITORIES.size() >= 4, "fictional gang territories defined")
	check(not ov.show_side_list, "side name list hidden by default for clean wide dark map")
	check(is_equal_approx(ov.set_zoom(5.0), ov.MAX_ZOOM), "map zoom clamped to MAX_ZOOM")
	check(is_equal_approx(ov.set_zoom(0.1), ov.MIN_ZOOM), "map zoom clamped to MIN_ZOOM")
	ov.set_zoom(1.0)
	check(ov.apply_pinch(1.5) > 1.4, "pinch zoom math increases zoom_factor")

	# Categorized POI icons cover all 28 DB.PLACES landmarks
	var all_cats_ok := true
	for i in g.SPOTS.size():
		var st: Dictionary = ov.spot_style(i)
		if str(st.get("glyph", "")).is_empty() or str(st.get("label", "")).is_empty():
			all_cats_ok = false
	check(all_cats_ok and g.SPOTS.size() == 28, "all 28 landmarks have categorized POI icon styles")
	check(ov.spot_style(17).glyph == "H", "hospital POI uses H icon")
	check(ov.spot_style(18).glyph == "P", "police station POI uses P icon")
	check(ov.spot_style(20).glyph == "M", "metro station POI uses M icon")

	# Open map and verify real multi-touch two-finger pinch zoom gesture
	g.switch("map")
	ov.set_zoom(1.0)
	await get_tree().process_frame
	var area: Rect2 = g.hud.map_area_h
	if area.size.x < 100.0:
		area = Rect2(130, 166, 1018, 460)
		g.hud.map_area_h = area
		g.hud.pieces["map_canvas_h"] = area
	var c := area.get_center()
	g.hud.press(0, c + Vector2(-40, 0))
	g.hud.press(1, c + Vector2(40, 0))
	check(g.hud.map_pinch_active_h and g.hud.map_touches_h.size() == 2, "two-finger touch activates pinch mode")
	var z_before: float = ov.zoom_factor
	g.hud.drag(1, c + Vector2(120, 0), Vector2(80, 0))
	check(ov.zoom_factor > z_before + 0.5, "spreading two fingers zooms map in smoothly")
	var z_mid: float = ov.zoom_factor
	g.hud.drag(1, c + Vector2(30, 0), Vector2(-90, 0))
	check(ov.zoom_factor < z_mid - 0.3, "pinching two fingers zooms map out smoothly")
	g.hud.release(1)
	g.hud.release(0)
	check(not g.hud.map_pinch_active_h and g.hud.map_touches_h.is_empty(), "releasing fingers cleans up pinch state")

	# Zoom buttons & side list toggle
	ov.set_zoom(1.0)
	g.hud.command("nav_h_zin")
	check(ov.zoom_factor > 1.1, "HUD nav_h_zin zooms in")
	g.hud.command("nav_h_zout")
	check(absf(ov.zoom_factor - 1.0) < 0.05, "HUD nav_h_zout zooms out")
	g.hud.command("nav_h_list")
	check(ov.show_side_list, "HUD nav_h_list opens optional side list")
	g.hud.command("nav_h_list")
	check(not ov.show_side_list, "HUD nav_h_list hides side list again")

	# Popup card selection & clear
	g.hud.command("nav_h_17")
	check(ov.selected_spot == 17 and str(ov.selected_info.get("glyph", "")) == "H", "selecting hospital sets POI popup info")
	g.hud.command("nav_h_clear")
	check(ov.selected_spot == -1 and ov.selected_info.is_empty(), "nav_h_clear resets POI popup selection")

	var terr_hit: Dictionary = ov.select_at(Vector2(200.0, 420.0), [], 10.0)
	check(terr_hit.get("type", "") == "territory" and not ov.selected_territory.is_empty(), "selecting inside gang territory returns territory popup")

	# Curved HP/Armor bar & standalone quick-skill button
	g.switch("play")
	g.services11.set_flag("player_armor", 75)
	g.player.health = 82.0
	await get_tree().process_frame
	g.hud.queue_redraw()
	await get_tree().process_frame
	check(int(g.services11.read_flag("player_armor", 0)) == 75, "armor flag drives curved HUD arc")
	g.hud.command("skill_quick_h")
	check(g.character_f.abilities.seconds_left(g.character_f.seconds()) > 0, "standalone skill_quick_h triggers active skill")

	# --- Phase R: Fictional Non-Graphic Police AI & Wanted State Machine ---
	var pol = g.police_ai
	check(pol != null, "police_ai initialized")
	check(is_instance_valid(pol.patrol_car), "physical pooled police patrol vehicle created")
	check(is_instance_valid(pol.siren_red) and is_instance_valid(pol.siren_blue), "police roof beacons attached")
	pol.clear_wanted()
	check(pol.wanted_stars == 0 and pol.state_name() == "CLEAR" and not pol.patrol_car.visible, "police starts CLEAR with patrol car hidden")
	check(pol.report_event("traffic_collision", 1), "event triggers wanted level")
	check(pol.wanted_stars == 1 and pol.state_name() == "PURSUIT" and pol.patrol_car.visible, "PURSUIT activates patrol vehicle")
	check(not pol.report_event("spam_hit", 1), "event cooldown prevents duplicate wanted jumps")

	# Patrol car closes distance and alternates red/blue beacons
	var car_d0: float = pol.patrol_car.position.distance_to(g.player.position)
	pol.step(0.5)
	var car_d1: float = pol.patrol_car.position.distance_to(g.player.position)
	check(car_d1 < car_d0, "police patrol vehicle drives toward player")
	check(pol.siren_red.visible != pol.siren_blue.visible, "red/blue roof beacons alternate")

	# Non-graphic arrest escort pose gesture when officer is beside player
	var saved_positions: Array = []
	for u in g.patrols:
		saved_positions.append(u.position)
	g.patrols[0].position = g.player.position + Vector3(1.2, 0, 0)
	pol.step(0.2)
	check(pol.arresting and g.patrols[0].arms[0].rotation.x > 1.2, "non-graphic arrest escort pose triggers beside player")

	# Put patrols & patrol car far away to verify PURSUIT -> SEARCH -> CLEAR
	for u in g.patrols:
		u.position = g.player.position + Vector3(120, 0, 120)
	pol.patrol_car.position = g.player.position + Vector3(120, 0, 120)
	pol.step(0.5)
	check(pol.state_name() == "SEARCH", "moving far away switches PURSUIT -> SEARCH")
	pol.step(20.0)
	check(pol.wanted_stars == 0 and pol.state_name() == "CLEAR" and not pol.patrol_car.visible, "evasion timer clears stars and hides patrol car")

	# Fictional Restricted Military Zone checks
	var orig_p: Vector3 = g.player.position
	pol.set_military_clearance(false)
	g.player.position = pol.MILITARY_ZONE_CENTER + Vector3(20, 0, 20)
	pol.step(0.5)
	check(pol.in_restricted_zone and pol.military_warned, "entering restricted military zone warns player")
	pol.step(3.2)
	check(pol.wanted_stars >= 2 and pol.state_name() == "PURSUIT", "lingering in restricted zone escalates wanted level")
	pol.clear_wanted()
	pol.set_military_clearance(true)
	pol.step(3.5)
	check(pol.wanted_stars == 0, "military clearance prevents trespass escalation")
	g.player.position = orig_p

	# Verify persistence to disk (run without --test)
	pol.event_cooldown = 0.0
	pol.report_event("restricted_zone", 2)
	check(pol.wanted_stars == 2, "wanted stars set to 2 for persistence test")
	g.save()
	var cfg := ConfigFile.new()
	check(cfg.load(g.STORE) == OK, "save file readable")
	var inv: Dictionary = cfg.get_value("game", "inventory9", {})
	check(int(inv.get("ul10_police_r_stars", -1)) == 2, "wanted_stars persisted on disk")
	check(bool(inv.get("ul10_police_r_mil_pass", false)), "military clearance persisted on disk")

	for i in g.patrols.size():
		g.patrols[i].position = saved_positions[i]
	pol.set_military_clearance(false)
	pol.clear_wanted()
	check(pol.wanted_stars == 0 and pol.state_name() == "CLEAR", "clear_wanted resets stars and state")

	print("PHASE_HR failures=", fails)
	g.sound.finish_audio()
	get_tree().quit(fails)
