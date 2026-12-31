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

	# --- Phase O: Functional Railway Crossing ---
	var rc = g.rail_crossing_o
	check(rc != null and rc.crossings.size() == 4, "4 railway crossings initialized")
	check(rc.state_name("mirpur_north") == "OPEN", "crossing starts OPEN")
	check(not rc.should_stop_vehicle(Vector3(0, 0, -315)), "open crossing lets vehicles pass")
	rc.update_train_distance("mirpur_north", 80.0)
	rc.step(0.1)
	check(rc.state_name("mirpur_north") == "CLOSING", "approaching train triggers CLOSING")
	check(rc.should_stop_vehicle(Vector3(0, 0, -315)), "closing crossing stops nearby vehicles")
	rc.step(1.0)
	check(rc.state_name("mirpur_north") == "CLOSED", "crossing gate closes completely")
	rc.update_train_distance("mirpur_north", 10.0)
	rc.step(0.1)
	check(rc.state_name("mirpur_north") == "TRAIN_PASSING", "train inside margin sets TRAIN_PASSING")
	rc.update_train_distance("mirpur_north", 180.0)
	rc.step(0.1)
	check(rc.state_name("mirpur_north") == "OPENING", "departed train triggers OPENING")
	rc.step(1.2)
	check(rc.state_name("mirpur_north") == "OPEN", "crossing returns cleanly to OPEN")

	# --- Phase V: Sohan Video Recording & Persistent Social Feed ---
	var sv = g.social_feed_v
	check(sv != null and sv.ready(), "social_feed_v bound to services11")
	check(not sv.start_framing("invalid_anim"), "invalid Sohan anim preset rejected")
	check(sv.start_framing("dance_wave"), "Sohan framing started")
	check(sv.start_recording(), "Sohan recording started")
	sv.tick_recording(2.5)
	check(sv.rec_elapsed >= 2.4, "recording timer advances")
	var post: Dictionary = sv.finish_and_post("Mirpur evening dance reel!")
	check(not post.is_empty() and post.get("kind", "") == "video", "video post saved to feed")
	var pid: String = str(post.get("id", ""))
	check(sv.like_post(pid), "like increments post likes")
	check(sv.comment_post(pid, "Alif", "Awesome clip!"), "comment attaches to post")
	check(sv.share_post(pid), "share increments post shares")

	# --- Phase L & M: Showrooms/Workshops + Businesses & Properties ---
	var lm = g.assets_lm
	check(lm != null and lm.ready(), "assets_lm bound to services11")
	g.services11.earn(150000)
	check(not lm.purchase_vehicle(0, 5000, false), "remote vehicle purchase rejected")
	check(lm.purchase_vehicle(0, 5000, true), "showroom vehicle purchase succeeds")
	check(not lm.purchase_vehicle(0, 5000, true), "duplicate vehicle purchase rejected")
	lm.record_vehicle_condition(0, 60.0)
	check(lm.vehicle_condition(0) == 60, "vehicle condition saved")
	check(lm.repair_vehicle(0, true), "workshop repairs vehicle")
	check(lm.vehicle_condition(0) == 100, "repaired vehicle condition is 100")
	check(lm.paint_vehicle(0, 3, true), "workshop paints vehicle")

	check(not lm.buy_business("cafe", false, 1), "remote business buy rejected")
	check(lm.buy_business("cafe", true, 1), "business purchase succeeds")
	check(not lm.collect_business_income("cafe", 1, true), "same-day income rejected")
	var pre_inc: int = g.coins
	check(lm.collect_business_income("cafe", 12, true), "multi-day income collects")
	check(g.coins == pre_inc + 7 * 240, "income capped at 7 days max")

	check(not lm.buy_home("flat", true), "buying unviewed home rejected")
	lm.mark_home_viewed("flat")
	check(lm.buy_home("flat", true), "buying viewed home succeeds")
	check(lm.can_enter_home("flat", true), "owned home door allows entry")
	check(not lm.can_enter_home("flat", false), "remote home entry rejected")

	# Real UI command verification (Properties & Sohan Social pages)
	g.plus.open("properties")
	check(g.plus.page == "properties", "UI opens properties page")
	g.plus.command("u_view_studio")
	check(lm.is_home_viewed("studio"), "UI u_view_studio marks studio viewed")
	g.plus.command("u_buy_studio")
	check(lm.owns_asset("home", "studio"), "UI u_buy_studio buys studio")
	g.plus.open("social")
	check(g.plus.page == "social", "UI opens social page")
	g.plus.command("u_sohan_frame")
	check(sv.rec_state == "FRAMING", "UI u_sohan_frame starts framing")
	g.plus.command("u_sohan_rec")
	check(sv.rec_state == "RECORDING", "UI u_sohan_rec starts recording")
	var before_posts: int = sv.posts().size()
	g.plus.command("u_sohan_post")
	check(sv.posts().size() == before_posts + 1, "UI u_sohan_post publishes video post")
	g.plus.command("u_social_like")
	g.plus.command("u_social_share")
	var newest: Dictionary = sv.posts().back()
	check(int(newest.get("likes", 0)) >= 1 and int(newest.get("shares", 0)) >= 1, "UI like & share update latest post")

	# Real disk save persistence check
	g.save()
	var cfg := ConfigFile.new()
	check(cfg.load(g.STORE) == OK, "save file readable")
	var inv: Dictionary = cfg.get_value("game", "inventory9", {})
	check(inv.get("ul10_social_v_posts", []) is Array and inv.get("ul10_social_v_posts", []).size() >= 2, "social feed persisted on disk")
	check(bool(inv.get("ul10_jklm_home_flat", false)) and bool(inv.get("ul10_jklm_home_studio", false)), "owned properties persisted on disk")
	check(bool(inv.get("ul10_jkl_vehicle_0_owned", false)), "owned vehicle persisted on disk")

	print("PHASE_OLV failures=", fails)
	g.sound.finish_audio()
	get_tree().quit(fails)
