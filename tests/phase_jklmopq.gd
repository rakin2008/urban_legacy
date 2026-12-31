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
	g.services11.earn(250000)

	# --- Phase J: Salon & Hair Growth ---
	var sal = g.salon_j
	check(sal != null and sal.STYLES.size() == 6, "salon_j has 6 hairstyles")
	var h0: float = sal.hair_length(0)
	sal.advance_day(0, 2)
	check(sal.hair_length(0) > h0, "hair grows over game days")
	check(not sal.apply_style(0, "fade", false), "remote salon cut rejected")
	check(sal.apply_style(0, "fade", true), "salon applies fade hairstyle")
	check(sal.hair_style(0) == "fade" and is_equal_approx(sal.hair_length(0), 10.0), "style and trimmed length updated")

	# --- Phase K: 24 Vehicle Fleet (20-30 target) ---
	check(g.Fleet.STOCK.size() == 24, "Fleet.STOCK expanded to 24 vehicles (meets 20-30 target)")
	check(g.Fleet.STOCK[18][10] == "SUPERCAR", "supercar class added to Fleet")

	# --- Phase L & M: Test Drive, 12 Properties, Bargaining & Upgrades ---
	var lm = g.assets_lm
	check(lm.HOMES.size() == 12, "12 properties defined (meets 10-15 target)")
	check(not lm.start_test_drive(18, false), "remote test drive rejected")
	check(lm.start_test_drive(18, true, 10.0), "showroom test drive starts")
	lm.tick_test_drive(11.0)
	check(lm.test_drive_model == -1, "test drive ends automatically when timer expires")
	check(not lm.negotiate_home("hill_villa", 70, true), "lowball 70% bargain rejected")
	check(lm.negotiate_home("hill_villa", 90, true), "realistic 90% bargain accepted")
	check(lm.agreed_home_price("hill_villa") == 76500, "agreed bargain price calculated accurately")
	lm.mark_home_viewed("hill_villa")
	check(lm.buy_home("hill_villa", true), "buy bargained viewed villa succeeds")
	check(lm.upgrade_home("hill_villa", true) and lm.home_upgrade_level("hill_villa") == 1, "property upgrade level 1 succeeds")

	# --- Phase O: 22-Stop Tour Railway & Saint Martin Ship + Scenic Video Playback ---
	var tr = g.tour_rail_o
	check(tr.stop_count() == 22, "22-stop Bangladesh tour railway ready (meets 20+ target)")
	var all_clips_ok := true
	for st in tr.STOPS:
		var cp: String = g.film.video_path(str(st.get("clip", "")))
		if cp.is_empty() or not ResourceLoader.exists(cp, "VideoStream"):
			all_clips_ok = false
			print("MISSING CLIP: ", st.id, " -> ", cp)
	check(all_clips_ok, "all 22 tour rail stops map to real on-disk .ogv VideoStreams")
	var ship_cp: String = g.film.video_path(str(tr.SHIP_ROUTE.clip))
	check(not ship_cp.is_empty() and ResourceLoader.exists(ship_cp, "VideoStream"), "Saint Martin ship maps to real area_intro_22.ogv")
	check(not tr.book_rail_ticket("coxs_bazar", 2, false), "remote rail booking rejected")
	check(tr.book_rail_ticket("coxs_bazar", 2, true), "group rail ticket booked")
	check(g.film.video_key == "area_intro_3" and is_instance_valid(g.film.video), "director plays Cox's Bazar scenic video on trip start")
	tr.tick_trip(16.0)
	check(not is_instance_valid(g.film.video), "scenic video stops automatically after 15s arrival")
	var exited: String = tr.exit_at_destination()
	check(exited == "coxs_bazar", "player exits at Cox's Bazar after journey finishes")
	check(tr.book_ship_ticket(1, true), "Saint Martin island ship ticket booked")
	check(g.film.video_key == "area_intro_22", "director plays Saint Martin coral island scenic video")
	tr.skip_scenic_video()
	check(not is_instance_valid(g.film.video) and bool(tr.active_trip.get("arrived", false)), "skip stops scenic video and completes arrival")
	check(tr.exit_at_destination() == "saint_martin_island", "player arrives and exits at Saint Martin Island")

	# --- Phase P: Station-Exit Unique Intro Cinematic ---
	var tp = g.tourism_p
	var intro1: Dictionary = tp.on_station_exit("saint_martin_island")
	check(not intro1.is_empty() and str(intro1.get("biome", "")) == "island", "first station exit triggers unique destination intro")
	check(tp.on_station_exit("saint_martin_island").is_empty(), "repeat exit does not auto-replay seen intro")
	check(not tp.replay_intro("saint_martin_island").is_empty(), "manual replay returns intro metadata")

	# --- Phase Q: Storm, Flood, Power Outage, NPC Shelter, Optional & Automatic Recovery ---
	var wq = g.weather_recovery_q
	check(wq.state_name() == "CLEAR", "weather starts CLEAR")
	wq.start_storm()
	check(wq.state_name() == "STORM" and wq.power_out and wq.npc_sheltering, "storm triggers power outage and NPC shelter")
	var pre_tk: int = g.coins
	check(wq.complete_recovery_mission("drain_pump_1"), "optional recovery mission succeeds")
	check(not wq.complete_recovery_mission("drain_pump_1"), "duplicate recovery mission blocked")
	check(g.coins == pre_tk + 350, "recovery mission pays TAKA")
	wq.step(20.0)
	check(wq.state_name() == "FLOOD", "storm progresses to FLOOD")
	wq.step(35.0)
	check(wq.state_name() == "RECOVERING", "automatic recovery starts without player action")
	wq.step(25.0)
	check(wq.state_name() == "CLEAR" and not wq.power_out and not wq.npc_sheltering and wq.flood_level == 0.0, "automatic recovery restores CLEAR, power, and NPCs")

	# Disk persistence check
	g.save()
	var cfg := ConfigFile.new()
	check(cfg.load(g.STORE) == OK, "save file readable")
	var inv: Dictionary = cfg.get_value("game", "inventory9", {})
	check(str(inv.get("ul10_salon_j_0_style", "")) == "fade", "salon style persisted on disk")
	check(bool(inv.get("ul10_tourism_p_seen_saint_martin_island", false)), "seen destination intro persisted on disk")
	check(int(inv.get("ul10_weather_q_missions", 0)) >= 1, "recovery mission count persisted on disk")
	check(int(inv.get("ul10_jklm_upg_hill_villa", 0)) == 1, "property upgrade persisted on disk")

	print("PHASE_JKLMOPQ failures=", fails)
	g.sound.finish_audio()
	get_tree().quit(fails)
