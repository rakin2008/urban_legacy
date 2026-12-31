extends Node
## Dedicated save-verifying headless test suite for all newly integrated systems:
## - Villain Pack V3 CastDatabase (ULC_01..ULC_17, 8 groups, 2 factions, 9 relationships)
## - Red vs Blue Main Campaign (29 cast profiles, 96 Main missions, 0 puzzles, 54 Side missions across 27 venues)
## - World live encounter trigger (start_rvb_mission -> encounter_w.get_hud_state() -> complete_active_rvb_mission)
## - Commercial Empire (120 venues, buy/upgrade/collect, factory crates, 7-day weekly supply, shop21 sold-out link)
## - HR & Payroll (12 roles, 120 candidates, salary negotiation, blueprint teams, cash vs mobile bank payroll)
## - Wholesome NPC Relationships (12 NPCs, chat, gift, date, car ride, dating/partner proposal, amicable reset)
## - S/T/U Sports & Esports modules (esports_league, arcade_runner, cricket_match, football_match, sports_input)
## - Procedural 3D views (rvb_cast_view 17 avatars, empire_venues_view 120 venue facades)
## - city10.gd UI pages (missions, sports, empire, supply, hr, relations)
##
## Run WITHOUT -- --test inside an isolated XDG_DATA_HOME with timeout 45:
##   XDG_DATA_HOME=/tmp/ul_new_test godot --headless --path . res://tests/new_systems_test.tscn

const CastDatabase = preload("res://urban_cast/CastDatabase.gd")
const SportsInput = preload("res://scripts/sports_input.gd")
const EsportsLeague = preload("res://scripts/esports_league.gd")
const ArcadeRunner = preload("res://scripts/arcade_runner.gd")
const CricketMatch = preload("res://scripts/cricket_match.gd")
const FootballMatch = preload("res://scripts/football_match.gd")
const RvB = preload("res://scripts/red_vs_blue_w.gd")
const WorldMatchesMedia = preload("res://scripts/world_matches_media.gd")

var g
var passes := 0
var fails := 0

func check(cond: bool, label: String) -> void:
	if cond:
		passes += 1
		print("PASS ", label)
	else:
		fails += 1
		print("FAIL ", label)

func _ready() -> void:
	var main_scene := preload("res://scenes/Main.tscn")
	g = main_scene.instantiate()
	add_child(g)
	await get_tree().physics_frame
	g.free_play()
	g.caller = -1
	g.set_physics_process(false)

	# 1. Villain Pack V3 CastDatabase
	var db := CastDatabase.new()
	check(db.load_database() == OK, "CastDatabase loads res://urban_cast/data/factions.json")
	check(db.all_characters().size() == 17, "CastDatabase has exactly 17 characters (ULC_01..ULC_17)")
	check(db.get_groups().size() == 8, "CastDatabase has 8 groups")
	check(not db.get_faction("blue").is_empty() and not db.get_faction("red").is_empty(), "CastDatabase has blue & red factions")
	check(db.get_character("ULC_06").get("display_alias", "") != db.get_character("ULC_17").get("display_alias", ""), "ULC_06 and ULC_17 remain distinct")
	check(db.relationships_for("ULC_12").size() >= 1 or db.relationships_for("ULC_01").size() >= 1, "CastDatabase relationships resolve")

	# 2. Red vs Blue 96 Main + 54 Side Campaign
	var rvb = g.red_vs_blue_w
	check(rvb != null, "world.red_vs_blue_w initialized")
	check(rvb.profiles.get("characters", []).size() == 29, "RvB cast profiles total 29 (12 original + 17 pack)")
	check(rvb.roster_for_team("blue").size() == 13, "Initial Blue roster has 13 (12 core + ULC_12 roommate ally)")
	check(rvb.roster_for_team("red").size() == 16, "Initial Red roster has 16")
	check(rvb.roster_for_final_team("blue").size() == 15, "Final Blue roster has 15 (incl. ULC_16 & ULC_17)")
	var p12: Dictionary = rvb.get_profile("ULC_12")
	var p16: Dictionary = rvb.get_profile("ULC_16")
	var p17: Dictionary = rvb.get_profile("ULC_17")
	check(str(p12.get("team", "")) == "blue", "ULC_12 (Pixel) is on Blue team as RAN hostel roommate ally")
	check(str(p16.get("team", "")) == "red" and str(p16.get("final_team", "")) == "blue", "ULC_16 (Anchor) is undercover Red->Blue")
	check(str(p17.get("team", "")) == "red" and str(p17.get("final_team", "")) == "blue", "ULC_17 (Chota) defects Red->Blue")

	var chs: Array = rvb.chapters()
	check(chs.size() == 8, "RvB campaign has 8 chapters")
	var m_count := 0
	var puzzle_hits := 0
	for ch in chs:
		for m in ch.get("missions", []):
			m_count += 1
			var mtype := str(m.get("type", "")).to_lower()
			var title := str(m.get("title", "")).to_lower()
			if mtype.find("puzzle") >= 0 or title.find("puzzle") >= 0:
				puzzle_hits += 1
	check(m_count == 96, "RvB main campaign has exactly 96 action missions")
	check(puzzle_hits == 0, "RvB main campaign has zero puzzle missions")
	check(rvb.side_missions().size() == 54, "Side missions registry has 54 relocated Phase W missions")
	var side_venues := {}
	for sm in rvb.side_missions():
		side_venues[str(sm.get("venue_id", ""))] = true
	check(side_venues.size() == 27, "54 side missions span 27 unique map venues")

	# Duplicate-safe reward checks
	g.coins = 5000
	var coins_before: int = g.coins
	var lb_before: int = g.economy_j.lb_balance()
	var m1_start: Dictionary = g.start_rvb_mission("rvb01_01")
	check(bool(m1_start.get("ok", false)) and bool(m1_start.get("encounter_started", false)), "world.start_rvb_mission('rvb01_01') launches live encounter")
	check(g.encounter_w.active, "encounter_w is active after start_rvb_mission")
	var hud_snap: Dictionary = g.encounter_w.get_hud_state()
	check(hud_snap.has("combo") and hud_snap.has("boss_hp") and hud_snap.has("boss_shield") and hud_snap.has("wave_index"), "encounter_w.get_hud_state() exposes combo/boss/wave keys")
	var comp1: Dictionary = g.complete_active_rvb_mission()
	check(bool(comp1.get("ok", false)) and not bool(comp1.get("duplicate", true)), "world.complete_active_rvb_mission() completes rvb01_01")
	check(not g.encounter_w.active, "encounter_w closes cleanly on complete_active_rvb_mission")
	check(g.coins > coins_before and g.economy_j.lb_balance() >= lb_before, "Completing rvb01_01 awards TK and LB")
	var coins_after_first: int = g.coins
	var comp_dup: Dictionary = rvb.complete_mission("rvb01_01")
	check(bool(comp_dup.get("duplicate", false)) and g.coins == coins_after_first, "Duplicate rvb01_01 completion awards zero extra TK")

	# Reload persistence check for rvb_campaign_v1
	var rvb_reload := RvB.new()
	check(rvb_reload.load_data(), "Fresh RvB instance loads JSON data")
	rvb_reload.bind(g.services11, g.economy_j)
	check(bool(rvb_reload.cleared_missions.get("rvb01_01", false)), "rvb_campaign_v1 persists cleared mission via services11")

	# 3. Commercial Empire (120 venues) + Weekly Supply + Shop21 sold-out hook
	var emp = g.commerce_empire_m
	check(emp != null, "world.commerce_empire_m initialized")
	check(emp.venue_count() == 120, "Commercial Empire has exactly 120 ownable venues")
	g.coins = 500000
	var b_gf: Dictionary = emp.buy_venue("gf_mirpur_knit", 1)
	check(bool(b_gf.get("ok", false)) and emp.owns("gf_mirpur_knit"), "Player can buy garment factory gf_mirpur_knit")
	var b_sh: Dictionary = emp.buy_venue("sh_mirpur_mart", 1)
	check(bool(b_sh.get("ok", false)) and emp.owns("sh_mirpur_mart"), "Player can buy shop hub sh_mirpur_mart")
	var up_gf: Dictionary = emp.upgrade_venue("gf_mirpur_knit")
	check(bool(up_gf.get("ok", false)) and emp.venue_level("gf_mirpur_knit") == 2, "Factory upgrade increases level to 2")
	var day2: Dictionary = emp.advance_day(2)
	check(int(day2.get("produced_crates", 0)) > 0, "Owned factory produces wholesale crates daily")
	var rev_gf: Dictionary = emp.collect_revenue("gf_mirpur_knit", 2)
	check(bool(rev_gf.get("ok", false)) and int(rev_gf.get("payout", 0)) > 0, "Owned factory collects daily revenue")
	emp.record_shop_purchase("Clothing", 50)
	check("Clothing" in emp.sold_out_categories(), "Purchasing all Clothing marks category SOLD OUT")
	var wk: Dictionary = emp.advance_day(8)
	check(bool(wk.get("weekly_supply", {}).get("triggered", false)), "7-day cycle triggers automatic weekly supply delivery")
	check(not ("Clothing" in emp.sold_out_categories()), "Weekly supply restocks SOLD OUT Clothing category")

	# 4. HR & Payroll (12 roles, 120 candidates, blueprint teams, dual payroll)
	var hr = g.hr_payroll_m
	check(hr != null, "world.hr_payroll_m initialized")
	check(hr.ROLES.size() == 12, "HR system defines 12 roles")
	check(hr.CANDIDATES.size() == 120, "HR system has 120 deterministic candidates")
	var low_offer: Dictionary = hr.negotiate_and_hire("cand_001", "gf_mirpur_knit", 1000, 1)
	check(not bool(low_offer.get("ok", true)) and int(low_offer.get("counter_salary", 0)) > 0, "Low salary offer triggers counter-offer")
	var ok_offer: Dictionary = hr.negotiate_and_hire("cand_001", "gf_mirpur_knit", 12500, 1)
	check(bool(ok_offer.get("ok", false)) and hr.is_hired("cand_001"), "Fair salary offer hires named candidate")
	var bp_gf: Dictionary = hr.hire_blueprint_team("gf_mirpur_knit", 90)
	check(bool(bp_gf.get("ok", false)) and hr.blueprint_headcount("garment_factory") == 52, "Garment factory blueprint targets 52 staff")
	var bp_sh: Dictionary = hr.hire_blueprint_team("sh_mirpur_mart", 90)
	check(bool(bp_sh.get("ok", false)) and hr.blueprint_headcount("shop_hub") == 6, "Shop hub blueprint targets 6 staff (1 Mgr + 5 Staff)")
	var bulk_res: Dictionary = hr.hire_bulk_role("gf_mirpur_knit", "staff", 4, 90)
	check(bool(bulk_res.get("ok", false)) and int(bulk_res.get("added", 0)) == 4, "hire_bulk_role adds requested workers")
	g.coins = 2000000
	var p_cash: Dictionary = hr.pay_payroll_cash(30, true)
	check(bool(p_cash.get("ok", false)) and int(p_cash.get("morale_bonus", 0)) == 8, "Office cash payroll succeeds with +8 morale")
	g.services11.set_flag("jkl_bank", 2000000)
	var p_bank: Dictionary = hr.pay_payroll_bank(60, true)
	check(bool(p_bank.get("ok", false)) and int(p_bank.get("morale_bonus", 0)) == 4, "Mobile bank payroll succeeds with +4 morale")

	# 5. Wholesome NPC Relationships (12 NPCs, chat/gift/date/car-ride/proposal/reset)
	var rel = g.npc_relationship_s
	check(rel != null and rel.NPCS.size() == 12, "Relationship system has 12 fictional adult NPCs")
	g.coins = 50000
	var ch_r: Dictionary = rel.chat("npc_nadia", 1)
	check(bool(ch_r.get("ok", false)), "NPC chat succeeds")
	var gf_r: Dictionary = rel.give_gift("npc_nadia", "book", 1)
	check(bool(gf_r.get("ok", false)) and bool(gf_r.get("favorite", false)), "Favorite gift bonus triggers for Nadia")
	var dt_r: Dictionary = rel.go_on_date("npc_nadia", "cafe", 2)
	check(bool(dt_r.get("ok", false)), "Cafe date succeeds after friendship starts")
	var rd_s: Dictionary = rel.start_car_ride("npc_nadia", true)
	check(bool(rd_s.get("ok", false)), "Scenic car ride starts cleanly")
	rel.tick_car_ride(36.0, 60.0) # 0.6 km safe drive
	var rd_e: Dictionary = rel.finish_car_ride("Riverfront", 3)
	check(bool(rd_e.get("ok", false)) and bool(rd_e.get("safe_drive", false)), "Scenic car ride awards safe-drive bonus")
	# Build enough affinity/trust for DATING -> PARTNER across game days
	for d in range(4, 10):
		rel.chat("npc_nadia", d)
		rel.give_gift("npc_nadia", "watch", d)
		rel.go_on_date("npc_nadia", "cafe", d)
	var pr_d: Dictionary = rel.propose_relationship("npc_nadia", "DATING")
	check(bool(pr_d.get("ok", false)) and rel.stage_for("npc_nadia") == "DATING", "Consensual proposal advances stage to DATING")
	for d in range(10, 14):
		rel.chat("npc_nadia", d)
		rel.go_on_date("npc_nadia", "beach", d)
	var pr_p: Dictionary = rel.propose_relationship("npc_nadia", "PARTNER")
	check(bool(pr_p.get("ok", false)) and rel.stage_for("npc_nadia") == "PARTNER", "Consensual proposal advances stage to PARTNER")
	var end_r: Dictionary = rel.end_relationship("npc_nadia")
	check(bool(end_r.get("ok", false)) and rel.stage_for("npc_nadia") in ["FRIEND", "ACQUAINTANCE"], "Amicable breakup resets stage cleanly")

	# 6. S/T/U Sports & Esports Modules
	var esp := EsportsLeague.new()
	add_child(esp)
	check(esp.register_team("Blue") and esp.register_team("Red") and esp.start_league(), "EsportsLeague registers teams and starts fixtures")
	check(esp.record_result(0, 3, 1) and esp.finished() and esp.ranking()[0] == "Blue", "EsportsLeague resolves standings accurately")
	esp.queue_free()

	var run := ArcadeRunner.new()
	run.start(42)
	check(run.running and run.move_lane(-1) and run.lane == 0, "ArcadeRunner starts and switches lane")
	run.advance(0.2)
	check(run.tick_count > 0, "ArcadeRunner advances fixed ticks")

	var crk := CricketMatch.new()
	check(crk.start(1, 0) and crk.delivery(4, "legal") and int(crk.totals[0].runs) == 4, "CricketMatch scores legal boundary")
	var fb := FootballMatch.new()
	check(fb.start(30.0) and fb.goal(0, "g1") and not fb.goal(0, "g1") and fb.score[0] == 1, "FootballMatch prevents duplicate goal event")
	var pass_v: Vector3 = SportsInput.football_pass(Vector3.ZERO, Vector3(0, 0, 10), 1.0)
	check(pass_v.length() > 17.0, "SportsInput.football_pass computes impulse vector")

	# 7. Iconic National Stadiums (Mirpur SBNCS & Gulistan NFS), Tickets & Club->National Career
	var sts = g.stadium_sports_t
	check(sts != null and sts.all_stadiums().size() == 2, "stadium_sports_t registers Sher-e-Bangla & Gulistan National Stadium")
	check(g.stadium_view_t != null and g.stadium_view_t.stadium_count() == 2, "stadium_view_t builds both 3D stadiums")
	check(g.visit_stadium("sbn_cricket"), "world.visit_stadium moves player to Sher-e-Bangla Mirpur gate")
	check(g.visit_stadium("dhaka_national_football"), "world.visit_stadium moves player to Gulistan National Stadium gate")
	g.coins = 50000
	var fix_cr: Dictionary = sts.schedule_for_day("sbn_cricket", 1)
	var fix_fb: Dictionary = sts.schedule_for_day("dhaka_national_football", 2)
	check(bool(fix_cr.get("is_national", false)) and bool(fix_fb.get("is_national", false)), "Both stadiums schedule periodic Bangladesh National Team matches")
	var tk_no: Dictionary = sts.enter_watch_match("sbn_cricket", 1)
	check(not bool(tk_no.get("ok", true)) and str(tk_no.get("reason", "")) == "ticket_required", "Watching match requires valid ticket")
	var tk_buy: Dictionary = sts.buy_ticket("sbn_cricket", "club_house", 1)
	check(bool(tk_buy.get("ok", false)) and sts.has_ticket("sbn_cricket", 1), "Buying Club House ticket succeeds")
	var w_start: Dictionary = sts.enter_watch_match("sbn_cricket", 1)
	check(bool(w_start.get("ok", false)) and bool(w_start.get("spectator", {}).get("active", false)), "Entering stadium starts live match spectator mode")
	var c_slot: String = str(w_start.get("clip_slot", ""))
	check(c_slot == "cricket_national_intro" or (c_slot.begins_with("smatch:stadium_cricket_") and not g.film.video_path(c_slot).is_empty()), "National cricket match emits verified smatch or cricket_national_intro anime clip slot")
	check(str(w_start.get("entry_clip_slot", "")) == "stadium_enter_gate" and str(w_start.get("spectator", {}).get("supported_team_name", "")) == "Bangladesh XI", "Bangladesh match auto-supports Bangladesh XI with gate entry slot")
	var w_end: Dictionary = sts.tick_spectator(20)
	check(bool(w_end.get("spectator", {}).get("finished", false)), "Spectator match simulation finishes cleanly at 20 overs")
	check(str(w_end.get("clip_slot", "")) == "cricket_match_end", "Finishing cricket match emits cricket_match_end anime clip slot")
	check(str(w_end.get("exit_mood", "")) in ["happy", "sad", "neutral"] and str(w_end.get("exit_clip_slot", "")).begins_with("stadium_exit_"), "Finished match computes happy/sad/draw exit mood & clip slot")
	sts.leave_spectator()
	# Walkable stadium interior + non-Bangladesh team support selection check
	check(g.enter_stadium_ground("sbn_cricket") and g.enter_stadium_ground("dhaka_national_football"), "enter_stadium_ground moves player inside both stadiums to walk around")
	sts.buy_ticket("dhaka_national_football", "vip_box", 3)
	var intl_watch: Dictionary = sts.enter_watch_match("dhaka_national_football", 3, "away")
	check(str(intl_watch.get("spectator", {}).get("supported_side", "")) == "away" and not bool(intl_watch.get("spectator", {}).get("is_bd_match", true)), "Non-Bangladesh international match supports player-selected away team")
	var intl_end: Dictionary = sts.tick_spectator(90)
	check(bool(intl_end.get("spectator", {}).get("finished", false)) and intl_end.has("lucky_lb"), "International match finishes with exit mood and lucky LB check")
	sts.leave_spectator()
	# Plug-and-play director allowlist & registry checks
	check(g.film.sports_slot_keys().size() == 22, "director.gd loads 22 plug-and-play sports/club/mood anime slots")
	check(g.film.sports_clip_path("../../etc/passwd") == "", "director.gd rejects path traversal for sports clip keys")
	check(g.film.video_path("sports:invalid_slot") == "", "director.gd video_path rejects unknown sports slot")
	# Club -> Training -> Matches -> National Team Call-Up -> International Match
	var jc: Dictionary = sts.join_club("cricket", "cc_uttara", 1)
	var jf: Dictionary = sts.join_club("football", "fc_gulistan", 1)
	check(bool(jc.get("ok", false)) and bool(jf.get("ok", false)), "Player enrolls in both Cricket Club and Football Club")
	check(str(jc.get("clip_slot", "")) == "club_cricket_join" and str(jf.get("clip_slot", "")) == "club_football_join", "Club joins emit cricket/football club_join anime clip slots")
	var drills_cr := ["batting_timing", "bowling_accuracy", "fielding_agility", "net_practice"]
	for d in range(1, 22):
		sts.train("cricket", drills_cr[(d * 2) % 4], d)
		sts.train("cricket", drills_cr[(d * 2 + 1) % 4], d)
	var saw_callup_slot := false
	for md in range(22, 27):
		var mr_d: Dictionary = sts.play_club_match("cricket", md)
		if str(mr_d.get("clip_slot", "")) == "national_team_callup":
			saw_callup_slot = true
	check(sts.overall_rating("cricket") >= 72 and bool(sts.career("cricket").get("national_called_up", false)), "Training & strong club matches earn Bangladesh National Team call-up")
	check(saw_callup_slot, "Promotion to NATIONAL_SQUAD emits national_team_callup anime clip slot")
	var nat_res: Dictionary = sts.play_national_match("cricket", 28)
	check(bool(nat_res.get("ok", false)) and int(nat_res.get("caps", 0)) == 1 and str(nat_res.get("clip_slot", "")) == "national_match_debut", "National Team debut succeeds and emits national_match_debut clip slot")

	# 8. Procedural 3D Views & city10 UI pages
	check(g.rvb_cast_view != null and g.rvb_cast_view.avatar_count() == 17, "rvb_cast_view builds all 17 Villain Pack avatars")
	check(g.empire_venues_view != null and g.empire_venues_view.venue_node_count() == 120, "empire_venues_view builds all 120 venue facades")
	check(g.plus != null, "city10 UI controller attached")
	check(g.plus.STOCK.size() == 24, "Showroom STOCK expanded to 24 vehicles")

	# 8b. 15s Tour Rail (21 edges) & Saint Martin Ferry (1 edge) Scenic Video Pack
	var tr = g.tour_rail_o
	var ts_fwd: Dictionary = tr.resolve_segment_clip("rail", "dhaka_central", "airport_rail")
	var ts_rev: Dictionary = tr.resolve_segment_clip("rail", "airport_rail", "dhaka_central")
	check(str(ts_fwd.get("key", "")) == "travel_rail_01_dhaka_central_to_airport_rail" and str(ts_rev.get("key", "")) == str(ts_fwd.get("key", "")), "travel_scenic_pack maps rail edge forward & reverse identically")
	var ts_ship: Dictionary = tr.resolve_segment_clip("ship", "teknaf_pier", "saint_martin_island")
	check(str(ts_ship.get("key", "")) == "travel_ship_22_teknaf_pier_to_saint_martin_island", "travel_scenic_pack maps Saint Martin ferry to dedicated ship clip")
	check(g.film.video_path("travel_ship_22_teknaf_pier_to_saint_martin_island").ends_with("travel_ship_22_teknaf_pier_to_saint_martin_island.ogv"), "director.video_path resolves travel_* scenic keys")
	check(tr.resolve_segment_clip("rail", "dhaka_central", "saint_martin_island").is_empty(), "travel_scenic_pack rejects cross-mode non-adjacent edges")

	# 8c. World Football Anime System (132 slots: 3x10 legends + 24x3 stars + 12 intl matches + 18 IG/FB reels)
	check(g.film.world_fb_slot_keys().size() == 132, "director.gd loads 132 world football anime clip slots")
	check(g.film.world_fb_clip_path("../../secret") == "", "director.gd rejects path traversal for fb_world keys")
	check(g.film.video_path("fb_world:match_bra_arg").ends_with("match_bra_arg.ogv"), "director.video_path resolves international match clip slot")
	var intl_fx: Dictionary = sts.schedule_for_day("dhaka_national_football", 3)
	check(bool(intl_fx.get("is_international", false)) and str(intl_fx.get("badge", "")) == "WORLD MATCH", "Gulistan National Stadium schedules marquee international matches")
	var seeded_reels: int = g.social_feed_v.seed_football_reels()
	var reels_arr: Array = g.social_feed_v.football_reels()
	check(seeded_reels == 18 and reels_arr.size() == 18, "social_feed_v seeds 18 IG/FB-style football anime reels")
	var r0: Dictionary = reels_arr[0]
	var likes_before: int = int(r0.get("likes", 0))
	check(g.social_feed_v.like_post(str(r0.id)) and g.social_feed_v.comment_post(str(r0.id), "RAN", "দারুণ গোল!"), "Football reels support like and comment actions")
	var r0_after: Dictionary = g.social_feed_v.football_reels()[0]
	check(int(r0_after.get("likes", 0)) == likes_before + 1 and (r0_after.get("comments", []) as Array).size() >= 2, "Reel like count and comment list update persistently")

	# 8d. Integrated 5 Media Packs (130 verified OGV clips) & Legacy Feed/Reels App
	check(g.social_feed_v.football_stars_catalog().size() == 90, "football_stars_media exposes 90 verified clips")
	check(g.social_feed_v.legacy_reels().size() == 24, "football_social_media exposes 24 verified reel clips")
	check(WorldMatchesMedia.available_entries().size() == 6, "world_matches_media exposes all 6 verified international match clips")
	check(g.film.video_path("smatch:stadium_cricket_01_ban_ind").ends_with("stadium_cricket_01_ban_ind.ogv"), "director resolves Mirpur BAN vs IND 72s clip")
	check(g.film.video_path("smatch:stadium_football_01_ban_nep").ends_with("stadium_football_01_ban_nep.ogv"), "director resolves Gulistan BAN vs NEP 72s clip")
	check(g.film.video_path("wmatch:world_match_01_arg_bra").ends_with("world_match_01_arg_bra.ogv"), "director resolves verified ARG vs BRA 72s clip")
	check(g.film.video_path("wmatch:world_match_04_eng_ned").ends_with("world_match_04_eng_ned.ogv"), "director resolves verified ENG vs NED 72s clip")
	check(g.film.video_path("wmatch:world_match_05_bra_fra").ends_with("world_match_05_bra_fra.ogv"), "director resolves verified BRA vs FRA 72s clip")
	check(g.film.video_path("wmatch:world_match_06_arg_esp").ends_with("world_match_06_arg_esp.ogv"), "director resolves verified ARG vs ESP 72s clip")
	check(g.film.video_path("wmatch:world_match_99_none") == "", "Unsupported world match key returns empty cleanly")
	check(g.film.video_path("clubcin:cricket_practice").ends_with("club_cricket_practice.ogv") and g.film.video_path("clubcin:football_match").ends_with("club_football_match.ogv"), "director resolves club practice & match 16s clips")
	check(sts.venue_alias_for("sbn_cricket") == "mirpur_sher_e_bangla" and sts.venue_alias_for("dhaka_national_football") == "gulistan_national_football", "Explicit stadium venue alias crosswalk matches packs")
	# Legacy Reels save-backed state (toggle like, save, add/delete comment, share, follow NPC)
	var test_pid := "social_01_lionel_messi_dribble"
	check(g.social_feed_v.toggle_reel_like(test_pid) and g.social_feed_v.is_reel_liked(test_pid) and not g.social_feed_v.toggle_reel_like(test_pid), "Legacy Reel like toggles without duplicate counting")
	check(g.social_feed_v.toggle_reel_save(test_pid) and test_pid in g.social_feed_v.saved_reel_ids(), "Legacy Reel save/bookmark persists")
	check(g.social_feed_v.add_reel_comment(test_pid, "RAN", "দারুণ ড্রিবলিং!") and not g.social_feed_v.add_reel_comment(test_pid, "RAN", "http://spam.test"), "Legacy Reel comment validates & blocks spam links")
	check(g.social_feed_v.delete_reel_comment(test_pid, 0) and g.social_feed_v.reel_comments(test_pid).is_empty(), "Legacy Reel comment deletion works cleanly")
	check(g.social_feed_v.share_reel(test_pid) == 1 and g.social_feed_v.toggle_follow_npc("legacy_sports"), "Legacy Reel share counter & NPC follow toggle work")

	# 8e. Smartphone OS (phone_ui_v: 32 apps, 4 pages incl. Events/Jobs/Travel/Cases/Skills, offline App Store) & Map Pinch-Zoom
	var ph = g.hud.phone_ui_v
	check(ph != null and ph.APPS.size() == 32 and ph.total_pages() == 4, "phone_ui_v exposes 32 apps across 4 clean 3x3 pages")
	check(ph.is_installed(g, "events_app") and ph.is_installed(g, "jobs_app") and ph.is_installed(g, "travel_app") and ph.is_installed(g, "cases_app") and ph.is_installed(g, "skills_app"), "Phone pre-installs Events, Jobs, Travel, Cases & Skills apps")
	check(ph.is_installed(g, "fb") and ph.is_installed(g, "ig") and ph.is_installed(g, "store"), "Phone pre-installs fb, ig, and core App Store")
	check(not ph.is_installed(g, "bank") and not ph.is_installed(g, "salary"), "Bank & Salary apps start downloadable from App Store")
	check(ph.start_download(g, "bank"), "Downloading Bank app starts cleanly")
	ph.tick(1.2, g)
	check(ph.is_installed(g, "bank"), "Bank app installs after download completes")
	check(ph.uninstall_app(g, "bank") and not ph.is_installed(g, "bank"), "Optional app uninstalls cleanly")
	check(not ph.uninstall_app(g, "store") and ph.is_installed(g, "store"), "Core App Store cannot be uninstalled")
	check(ph.notifications(g).size() >= 3, "Phone Reminders surfaces live notifications")
	g.open_phone()
	await get_tree().process_frame
	check(g.hud.pieces.has("fb") and g.hud.pieces.has("ig") and g.hud.pieces.has("ph_store"), "Phone Home Page 1 exposes fb, ig, and App Store touch targets")
	# Verify 2-finger pinch zoom handles second finger near toolbar edge cleanly
	g.switch("map")
	await get_tree().process_frame
	var area: Rect2 = g.hud.map_area_h
	if area.size.x < 100.0:
		area = Rect2(130, 166, 1018, 460)
		g.hud.map_area_h = area
		g.hud.pieces["map_canvas_h"] = area
	g.hud.map_overlay_h.set_zoom(1.0)
	var mc := area.get_center()
	g.hud.press(0, mc + Vector2(-50, 0))
	g.hud.press(1, Vector2(mc.x + 50, area.end.y - 10))
	check(g.hud.map_pinch_active_h and g.hud.map_touches_h.size() == 2, "Map pinch activates even if 2nd finger lands over bottom toolbar")
	g.hud.drag(1, Vector2(mc.x + 250, area.end.y - 10), Vector2(200, 0))
	check(g.hud.map_overlay_h.zoom_factor > 1.3, "Two-finger spread zooms map smoothly")
	g.hud.release(0)
	check(not g.hud.map_pinch_active_h and g.hud.map_touches_h.size() == 1, "Lifting 1st finger promotes 2nd finger cleanly without crashing")
	g.hud.release(1)
	check(g.hud.map_touches_h.is_empty(), "Lifting both fingers clears map touch state")

	# 8f. Looping Call Ringtone & Funny Notification Sound System
	var sfx = g.sound
	check(sfx != null and sfx.ringtone != null and sfx.notif != null, "sfx exposes dedicated ringtone and notif AudioStreamPlayers")
	check(sfx.ringtone_source().begins_with("builtin:") or sfx.ringtone_source().begins_with("custom:"), "Ringtone reports valid audio source")
	check(sfx.notif_source().begins_with("builtin:") or sfx.notif_source().begins_with("custom:"), "Notification reports valid audio source")
	sfx.start_ringtone()
	check(sfx.ringtone_active, "start_ringtone activates looping incoming call state")
	sfx.stop_ringtone()
	check(not sfx.ringtone_active, "stop_ringtone clears active ringtone state immediately")
	sfx.notif_cooldown = 0.0
	sfx.play_notif()
	check(sfx.notif_cooldown > 0.5, "play_notif sets anti-spam cooldown")

	# 8g. Happy New Year Event (50k TK + 500 LB), 30-Day Daily Login & Healing System
	var ev = g.events_login_v
	check(ev != null and ev.can_claim_new_year(), "Happy New Year Event starts ready on first login")
	var ny_tk_before: int = g.coins
	var ny_lb_before: int = g.economy_j.lb_balance()
	var ny_ok: Dictionary = ev.claim_new_year()
	check(bool(ny_ok.get("ok", false)) and g.coins == ny_tk_before + 50000 and g.economy_j.lb_balance() == ny_lb_before + 500, "Happy New Year claims exact 50,000 TK + 500 LB free gift")
	check(not bool(ev.claim_new_year().get("ok", true)), "Happy New Year gift cannot be claimed twice")
	check(ev.tier_for_day(1) == "COMMON" and ev.tier_for_day(3) == "NORMAL" and ev.tier_for_day(7) == "RARE" and ev.tier_for_day(30) == "GREAT", "30-day Daily Login maps COMMON/NORMAL/RARE/GREAT tiers accurately")
	var dl1: Dictionary = ev.claim_daily("2027-01-01")
	check(bool(dl1.get("ok", false)) and str(dl1.get("reward", {}).get("tier", "")) == "COMMON", "Day 1 Daily Login awards COMMON reward")
	check(not bool(ev.claim_daily("2027-01-01").get("ok", true)), "Daily Login blocks duplicate same-day claim")
	var dl2: Dictionary = ev.claim_daily("2027-01-02")
	check(bool(dl2.get("ok", false)) and int(dl2.get("reward", {}).get("day", 0)) == 2, "Next calendar day advances to Day 2 reward")
	# Healing system (Medicine & Vaccine)
	check(ev.item_count("medicine") >= 2 and ev.item_count("vaccine") >= 1, "Player starts with Medicine & Vaccine starter kit")
	g.player.health = 40.0
	var um: Dictionary = ev.use_item("medicine", g.player)
	check(bool(um.get("ok", false)) and g.player.health >= 84.0, "Medicine restores +45 HP")
	g.player.health = 25.0
	g.services11.set_flag("player_armor", 20)
	var uv: Dictionary = ev.use_item("vaccine", g.player)
	check(bool(uv.get("ok", false)) and g.player.health >= 99.0 and float(uv.get("armor", 0.0)) >= 44.0, "Vaccine restores full HP + +25 Armor")
	var bm: Dictionary = ev.buy_item("medicine", 1)
	check(bool(bm.get("ok", false)), "Buying Medicine from Pharmacy succeeds")

	# 8h. 29-Character Distinct Voice System (9 Blue Boys, 3 Female Voices, 17 Villains/Bosses)
	var vc = g.sound.VoiceCast
	check(vc.all_ids().size() == 29, "voice_cast_f defines distinct profiles for all 29 characters")
	var p_b: Dictionary = vc.profile_for_index(9)
	var p_r: Dictionary = vc.profile_for_index(10)
	var p_u: Dictionary = vc.profile_for_index(11)
	check(p_b.gender == "female" and p_r.gender == "female" and p_u.gender == "female", "Brishty, Rashmila, and Ummamma use explicit female voice profiles")
	check(float(p_b.pitch) != float(p_r.pitch) and float(p_r.pitch) != float(p_u.pitch), "All 3 female voices have distinct pitches")
	var p_seven: Dictionary = vc.profile_for_id("ULC_06")
	var p_chota: Dictionary = vc.profile_for_id("ULC_17")
	check(absf(float(p_seven.pitch) - float(p_chota.pitch)) > 0.2, "Seven (ULC_06) and Chota (ULC_17) have completely distinct voices")
	check(float(vc.profile_for_id("ULC_01").pitch) <= 0.72 and float(vc.profile_for_id("ULC_08").pitch) <= 0.72 and float(vc.profile_for_id("ULC_09").pitch) <= 0.72, "Major bosses use deep commanding boss pitches")
	var mock_voices := [{"id": "bn_male_1", "name": "Pradeep Male", "language": "bn-BD"}, {"id": "bn_female_1", "name": "Nabanita Female", "language": "bn-BD"}]
	check(vc.pick_tts_voice_id(mock_voices, p_b) == "bn_female_1", "TTS picker selects female Bengali voice for Brishty")
	check(vc.pick_tts_voice_id(mock_voices, vc.profile_for_id("ULC_01")) == "bn_male_1", "TTS picker selects male Bengali voice for Boss ULC_01")

	# 8i. Dual Narrators, 8 Separate NPC Voices & Full World/Stadium/Factory SFX
	check(vc.NARRATORS.size() == 2 and vc.narrator_profile(false).gender == "male" and vc.narrator_profile(true).gender == "female", "Dual narrator voices (male + female) configured separately from story cast")
	check(vc.NPC_VOICES.size() == 8 and not vc.auto_narration_bn("travel_ship_22").is_empty(), "8 distinct NPC archetypes and auto Bengali narration fallback ready")
	var npc_ids_unique := true
	for nk in vc.NPC_VOICES.keys():
		if vc.PROFILES.has(nk) or vc.NARRATORS.has(nk):
			npc_ids_unique = false
	check(npc_ids_unique, "Ordinary NPC voices are strictly separated from Blue/Red story cast and narrators")
	for clip_k in ["pulse", "punch", "bike_horn", "whistle", "crowd_cheer", "crowd_gasp", "crowd_shout", "cricket_four", "cricket_six", "cricket_out", "fanfare_win", "sad_horn", "factory_hum", "stadium_roar"]:
		check(g.sound.clips.has(clip_k), "SFX clip present: " + clip_k)
	var st_snd_d: Dictionary = g.stadium_sports_t.enter_watch_match("sbn_cricket", 1)
	if bool(st_snd_d.get("ok", false)):
		var tk_snd: Dictionary = g.stadium_sports_t.tick_spectator(20)
		check(str(tk_snd.get("sound_event", "")) in ["win", "lose", "draw"], "Finished stadium match emits win/lose/draw sound_event")
		g.stadium_sports_t.leave_spectator()

	# 8j. City Services (Ambulance/Fire/Waste), Factory Ops, Legacy TV & Influencers/Fans
	var ctv = g.civic_tv_v
	check(ctv != null, "civic_tv_v initialized on world")
	var amb: Dictionary = ctv.dispatch_ambulance("Mirpur Test Road")
	check(str(amb.get("kind", "")) == "ambulance" and str(amb.get("clip_slot", "")) == "service_ambulance_rescue", "Ambulance dispatch activates rescue incident and anime slot")
	var fir: Dictionary = ctv.dispatch_fire_service("Madhabdi Test Lane")
	check(str(fir.get("kind", "")) == "fire" and str(fir.get("clip_slot", "")) == "service_fire_extinguish", "Fire Service dispatch activates extinguishing incident and anime slot")
	var wst: Dictionary = ctv.run_waste_collection(7)
	check(bool(wst.get("ok", false)) and int(wst.get("bonus_tk", 0)) == 50, "Weekly Waste Truck awards eco-civic bonus")
	var fops: Dictionary = ctv.watch_factory_ops("garment_factory", "Mirpur Knitwear")
	check(str(fops.get("slot", "")) == "factory_garments_work", "Garment factory emits factory_garments_work anime slot")
	var posts_before: int = g.social_feed_v.posts().size()
	var tv_r: Dictionary = ctv.publish_tv_report("clash", "Old Dhaka", "টেস্ট ব্রেকিং নিউজ", true)
	check(not tv_r.is_empty() and g.social_feed_v.posts().size() > posts_before, "Legacy TV reporter auto-posts news to FB/IG social feed")
	# Exact requested influencer follower counts
	var p_sohan: Dictionary = ctv.influencer_profile("sohan")
	var p_jarif: Dictionary = ctv.influencer_profile("jarif")
	var p_farabi: Dictionary = ctv.influencer_profile("farabi")
	check(int(p_sohan.tiktok) == 20000000 and int(p_sohan.ig) == 15000000 and int(p_sohan.fb) == 10000000, "Sohan has exact 20M TikTok / 15M IG / 10M FB followers")
	check(int(p_jarif.tiktok) == 7000000 and int(p_jarif.ig) == 2500000 and int(p_jarif.fb) == 4000000, "Jarif has exact 7M TikTok / 2.5M IG / 4M FB followers")
	check(int(p_farabi.tiktok) == 7500000 and int(p_farabi.ig) == 3000000 and int(p_farabi.fb) == 2000000, "Farabi has exact 7.5M TikTok / 3M IG / 2M FB followers")
	var freq: Dictionary = ctv.spawn_fan_request(0, "selfie")
	check(bool(freq.get("is_shy", false)) and str(freq.get("anim_state", "")) == "shy_peek" and not str(freq.get("voice_line", "")).is_empty(), "RAN shy fan uses shy_peek animation and pleading voice line")
	var f_done: Dictionary = ctv.fulfill_fan_request()
	check(bool(f_done.get("ok", false)) and str(f_done.get("anim_state", "")) == "selfie_pose" and ctv.selfie_flash > 0.5, "Fulfilling selfie enters selfie_pose with camera flash & thank-you voice")
	ctv._update_fan_animation(1.6)
	check(ctv.fan_anim_state == "fan_celebrate", "Selfie pose transitions smoothly into fan_celebrate bounce")
	var freq_auto: Dictionary = ctv.spawn_fan_request(4, "autograph")
	check(str(freq_auto.get("anim_state", "")) == "pleading_wave" and not str(freq_auto.get("voice_line", "")).is_empty(), "Excited Sohan/Hyper fan uses pleading_wave animation and pleading autograph voice")
	check(bool(ctv.fulfill_fan_request().get("ok", false)), "Autograph request fulfills cleanly")
	var vlog_r: Dictionary = ctv.trigger_sohan_vlog()
	check(bool(vlog_r.get("ok", false)), "Sohan auto-uploads viral location vlog")
	check(ctv.npc_creators().size() == 10, "10 fictional NPC TikTokers/YouTubers/IG creators registered")
	var idol_post: Dictionary = ctv.trigger_npc_creator_post()
	check(bool(idol_post.get("ok", false)) and str(idol_post.get("creator", {}).get("idol", "")) in ["Sohan (Hyper)", "Jarif", "Farabi"], "NPC creators post shoutouts admiring Sohan (Hyper), Jarif & Farabi")
	for sc in ["siren", "water_spray", "camera_shutter"]:
		check(g.sound.clips.has(sc), "Emergency/selfie SFX clip present: " + sc)

	# 8k. App Icon v2, Non-Skippable 3D Loading, 3D Lobby, Arsenal/Scope, Hotlines & 10-Tab Game Guide
	check(FileAccess.file_exists("res://assets/art/app_icon_v2.png"), "New app_icon_v2.png exists")
	check(FileAccess.file_exists("res://assets/art/app.webp"), "Original app.webp preserved for RAN portrait crop")
	check(FileAccess.file_exists("res://assets/art/loading_bg_3d.jpg"), "Clean 3D loading_bg_3d.jpg backdrop exists")
	check(FileAccess.file_exists("res://assets/art/lobby_bg_3d.jpg"), "Clean 3D lobby_bg_3d.jpg backdrop exists")
	check(FileAccess.file_exists("res://story/game_guide_catalog.json"), "Game Guide Encyclopedia catalog JSON exists")
	check(FileAccess.file_exists("res://story/guide_video_slots.json"), "Game Guide video slot manifest JSON exists")
	var lui = g.hud.lobby_ui_v
	check(lui != null, "mobile_hud wires lobby_ui_v module")
	check(lui.bg_mode == "3d", "Lobby defaults to live 3D world background")
	check(lui.handle_command(g.hud, "lobby_dress") and lui.drawer == "dress", "DRESS UP button opens Dress Up drawer")
	check(lui.handle_command(g.hud, "lobby_rot_r") and lui.hero_yaw_offset > 0.0, "Lobby hero rotation adjusts hero_yaw_offset")
	check(lui.handle_command(g.hud, "lobby_inv") and lui.drawer == "inventory", "INVENTORY button switches to Inventory drawer")
	check(lui.handle_command(g.hud, "lobby_weapons") and lui.drawer == "weapons", "WEAPONS button opens Arsenal drawer")
	var aw = g.arsenal_w
	check(aw != null and aw.CATEGORIES.size() == 7 and aw.WEAPONS.size() == 34, "Arsenal covers 34 weapons across 7 categories incl. MARKSMAN")
	check(aw.by_category("SHOTGUN").size() == 5 and aw.by_category("MARKSMAN").size() == 5, "Shotgun & Marksman DMR categories each have 5 models")
	check(aw.toggle_scope(true) and aw.scope_active and aw.scope_zoom_level >= 4.0, "Optical Scope toggles on with zoom for Sniper & Marksman")
	check(aw.cycle_scope_zoom() >= 2.0, "Optical Scope cycles zoom levels")
	aw.toggle_scope(false)
	var fl_r: Dictionary = aw.use_throwable("flashbang_arc")
	check(bool(fl_r.get("ok", false)) and aw.flash_stun_timer > 0.0, "Flashbang Pulse triggers arcade stun timer")
	check(lui.handle_command(g.hud, "lobby_guide") and lui.drawer == "guide", "GAME GUIDE button opens Encyclopedia drawer")
	check(lui.guide.TABS.size() == 10, "Game Guide Encyclopedia has all 10 tabs")
	check(lui.handle_command(g.hud, "guide_tab_bosses") and lui.guide.count_for("bosses", g) == 17, "Game Guide lists all 17 Red Team / villain cast profiles")
	check(lui.guide.count_for("chars", g) == 12, "Game Guide lists all 12 Blue Team characters")
	check(lui.guide.count_for("services", g) == 7, "Game Guide lists all 7 emergency hotlines")
	var d199: Dictionary = g.civic_tv_v.dial_emergency("199")
	check(bool(d199.get("ok", false)) and str(d199.get("action", "")) == "ambulance", "Dialing 199 dispatches Ambulance Rescue")
	var d102: Dictionary = g.civic_tv_v.dial_emergency("102")
	check(bool(d102.get("ok", false)) and str(d102.get("action", "")) == "fire", "Dialing 102 dispatches Fire Service")
	var d999: Dictionary = g.civic_tv_v.dial_emergency("999")
	check(bool(d999.get("ok", false)) and str(d999.get("action", "")) == "hub", "Dialing 999 reaches National Emergency Control")
	# 8l. Modular Character/Vehicle Rigs, Lobby-Only Replay Archive, & 15x15km2 Map
	check(g.modular_rig_v != null and g.modular_rig_v.all_items().size() == 210, "Modular Character Rig has 210 items (30 per tier x 7 tiers)")
	check(g.modular_rig_v.count_for_tier("MYTHIC") == 30 and g.modular_rig_v.SLOTS.size() == 5, "Each tier has exactly 30 items across 5 independent slots")
	check(g.vehicle_rig_v != null and g.vehicle_rig_v.all_models().size() == 126, "Modular Vehicle Rig has 126 models (7 areas x 18)")
	check(g.vehicle_rig_v.by_zone("OFFROAD").size() == 18 and g.vehicle_rig_v.UPGRADE_PARTS.size() == 8, "Every area has 18 vehicles & 8 part-by-part upgrades")
	g.vehicle_rig_v.apply_damage("city_00", "tires", 85.0)
	check(bool(g.vehicle_rig_v.parts_of("city_00").get("tire_punctured", false)), "Tire damage triggers puncture state")
	check(bool(g.vehicle_rig_v.repair_part("city_00", "tires").get("ok", false)), "Workshop repairs punctured tire")
	check(not g.vehicle_rig_v.has_boost("city_00"), "COMMON vehicle has no Nitro Boost button")
	check(g.vehicle_rig_v.has_boost("city_02") and g.vehicle_rig_v.has_boost("city_09"), "Higher-tier Rare+ cars and bikes unlock Nitro Boost")
	g.vehicle_rig_v.selected_vehicle_id = "city_02"
	check(g.vehicle_rig_v.trigger_boost() and g.vehicle_rig_v.boost_timer > 0.0, "Nitro boost activates cleanly on higher-tier vehicle")
	g.vehicle_rig_v.selected_vehicle_id = "city_00"
	# 8m. Physical Travel, Bus/Train Ticketing, 28-Buyer Market, Radio & Device Media
	check(g.physical_travel_only == true, "Mission/free-roam auto-teleport disabled (physical_travel_only = true)")
	check(g.transport_bus_o != null and g.transport_bus_o.BUS_ROUTES.size() == 10, "Physical bus system has LOCAL/TOWN/SECTOR/AREA routes")
	check(g.transport_bus_o.TRAIN_SCHEDULE.size() == 5, "Live Tour Train schedule has 5 routes")
	check(bool(g.transport_bus_o.board_bus("bus_loc_01").get("ok", false)), "Player can board Local bus")
	check(bool(g.transport_bus_o.get_off_bus().get("ok", false)), "Player can get off bus voluntarily (no force-drop)")
	check(g.underground_market_x != null and g.underground_market_x.all_buyers().size() == 28, "Underground market has 28 specialized buyers")
	check(g.underground_market_x.buyers_for_cat("GOLD").size() == 7 and g.underground_market_x.buyers_for_cat("ANTIQUE").size() == 7, "7 Gold/Diamond + 7 Antique buyers registered")
	var lt: Dictionary = g.underground_market_x.loot_fictional_stash("Test Vault", 0)
	check(bool(lt.get("ok", false)), "Fictional heist loot drops stash item")
	check(g.car_radio_v != null and g.car_radio_v.CHANNELS.size() == 5, "In-car radio has OFF, DESHI, BIDESHI, HINDI & MY PHONE MUSIC")
	check(g.device_media_v != null and g.device_media_v.set_wallpaper_path("test_wp.png"), "Device media picker stores custom wallpaper path")
	check(g.hud.map_overlay_h.METRO_STATIONS.size() == 7 and g.hud.map_overlay_h.TRAIN_STATIONS.size() == 7, "Map renders physical Metro & Tour Train route lines")
	check(g.hud.map_overlay_h.SPOT_CATEGORIES.size() == 28, "map_overlay_h preserves 28 SPOT_CATEGORIES contract")
	check(g.hud.map_overlay_h.ZONE_REGIONS.size() == 12, "15x15km2 map has 12 hierarchical zone regions")
	g.hud.map_overlay_h.set_zoom(0.8); check(g.hud.map_overlay_h.zoom_tier_name() == "AREA", "Map zoom < 1.15 shows AREA")
	g.hud.map_overlay_h.set_zoom(2.2); check(g.hud.map_overlay_h.zoom_tier_name() == "SECTOR", "Map zoom 1.85-2.85 shows SECTOR")
	g.hud.map_overlay_h.set_zoom(4.5); check(g.hud.map_overlay_h.zoom_tier_name() == "ABASHON", "Map zoom >= 4.0 shows ABASHON")
	check(lui.handle_command(g.hud, "lobby_replay") and lui.drawer == "replay", "Lobby-only REPLAY button opens Replay Archive drawer")
	g.record_replay_clip("test_seen_clip", "Test Watched Clip", "cinematic")
	check(g.watched_replays().size() >= 1, "Watched/skipped clip recorded into Lobby Replay Archive")
	check(lui.handle_command(g.hud, "lobby_drawer_close") and lui.drawer == "", "Drawer close button resets drawer state")
	check(lui.handle_command(g.hud, "lobby_bg") and lui.bg_mode == "art", "BG toggle cycles cleanly between 3D live and 3D art")
	lui.bg_mode = "3d"
	lui.hero_yaw_offset = 0.0

	# 8n. Graphics Overhaul (Shaders, Poisson Scatter, Rider IK, Color Grading & Wind Grass)
	for g_path in [
		"res://scripts/poisson_scatter_v.gd",
		"res://scripts/rider_ik_v.gd",
		"res://scripts/graphics_env_v.gd",
		"res://scripts/volumetric_shaft.gdshader",
		"res://scripts/grass_wind.gdshader",
	]:
		check(ResourceLoader.exists(g_path), "Graphics overhaul resource exists: " + g_path)
	var ps_script = preload("res://scripts/poisson_scatter_v.gd")
	var ps_pts: Array[Vector2] = ps_script.sample_rect(Rect2(0.0, 0.0, 60.0, 60.0), 10.0, 42, 12)
	var ps_min_ok := ps_pts.size() >= 2
	for a_i in ps_pts.size():
		for b_i in range(a_i + 1, ps_pts.size()):
			if ps_pts[a_i].distance_to(ps_pts[b_i]) < 9.99:
				ps_min_ok = false
	check(ps_min_ok, "PoissonScatter.sample_rect guarantees min separation >= 10.0m")
	var ik_script = preload("res://scripts/rider_ik_v.gd")
	var bk_ik: Dictionary = ik_script.solve_bike_hands(0.85, 0.25)
	var cr_ik: Dictionary = ik_script.solve_car_hands(-0.65)
	var ft_ik: Dictionary = ik_script.solve_rider_feet(true, true, 1.2, 0.18)
	var ik_finite := true
	for dict_ik in [bk_ik, cr_ik, ft_ik]:
		for k_ik in dict_ik.keys():
			if not is_finite(float(dict_ik[k_ik])):
				ik_finite = false
	check(ik_finite, "RiderIK bike, car & foot outputs are strictly finite")
	check(absf(float(bk_ik.left_pitch) - float(bk_ik.right_pitch)) > 0.01 or absf(float(bk_ik.left_elbow) - float(bk_ik.right_elbow)) > 0.01, "RiderIK bike hands respond asymmetrically to steering")
	check(absf(float(cr_ik.left_pitch) - float(cr_ik.right_pitch)) > 0.01 or absf(float(cr_ik.left_elbow) - float(cr_ik.right_elbow)) > 0.01, "RiderIK car hands respond asymmetrically to steering")
	check(g.graphics_env_v != null and g.env.adjustment_color_correction != null, "graphics_env_v attaches dynamic color grading LUT to Environment")
	check(bool(g.graphics_env_v.get_status().get("lut_loaded", false)), "graphics_env_v reports lut_loaded == true")
	check(g.city.grass.instance_count == 160, "city.grass preserves exact 160 MultiMesh instance_count")
	check(g.city.grass_mat.shader != null, "city.grass_mat binds grass_wind.gdshader")
	check(g.city.terrain11.surface_mat.shader == g.city.terrain11.water_mat.shader, "terrain11 surface_mat and water_mat share terrain_visual12.gdshader")
	check(g.player.hero.rig.get_bone_count() == 17, "cast_rig preserves exact 17 bones with RiderIK wired")

	# 8o. M2-M9 Features (RVB OGVs, Neural Voices, Auto-Banter, Bounty, FF Lobby, Throwables, Journal Guide)
	check(FileAccess.file_exists("res://assets/cinematics/rvb/rvb_opening_intro.ogv"), "M2 rvb_opening_intro.ogv exists")
	check(FileAccess.file_exists("res://assets/cinematics/rvb/rvb_mission1_intro.ogv"), "M2 rvb_mission1_intro.ogv exists")
	check(FileAccess.file_exists("res://assets/lines/cast/CORE_RAN/intro.ogg") and FileAccess.file_exists("res://assets/lines/cast/ULC_09/intro.ogg"), "M3 neural cast voice OGGs exist")
	check(FileAccess.file_exists("res://assets/lines/narrators/NARRATOR_A.ogg") and FileAccess.file_exists("res://assets/lines/narrators/NARRATOR_B.ogg"), "M3 dual narrator OGGs exist")
	check(FileAccess.file_exists("res://story/cinematics_narration_bn.json"), "M3 cinematics_narration_bn.json exists")
	check(g.film.mission_clip_path("rvb01_02", "mission", "intro") == "res://assets/cinematics/rvb/rvb01_02_intro.ogv", "M3 main mission OGV resolves from rvb/")
	check(g.film.mission_clip_path("w01_01", "side", "intro") == "res://assets/cinematics/side/side_w01_01_intro.ogv", "M3 side mission OGV resolves from side/")
	check(g.film.mission_clip_path("club_cricket_join", "task") == "res://assets/cinematics/sports/club_cricket_join.ogv", "M3 task/sports OGV resolves cleanly")
	check(not g.film.narration_for_stem("rvb01_02_intro").is_empty(), "M3 enriched Bengali narration loaded for rvb01_02_intro")
	check(FileAccess.file_exists("res://assets/lines/cinematics/rvb01_02_intro.ogg") and FileAccess.file_exists("res://assets/lines/cinematics/side_w01_01_intro.ogg"), "M3 generated neural Bengali cinematic voice OGGs exist")
	check(g.film.has_method("play_mission_clip") and not g.film.play_mission_clip("rvb_nonexistent_clip", "টেস্ট ন্যারেশন", "side"), "M3 play_mission_clip falls back gracefully when clip missing")
	# M4 Boss Fight Auto-Banter
	var enc_b = g.encounter_w
	enc_b.start_encounter("boss_mahir", ["ALIF"], Vector3.ZERO, [["rival_striker"]])
	check(enc_b.banter_history.size() >= 1 and enc_b.banter_is_enemy == true, "M4 Boss fight emits opening boss taunt")
	enc_b.tick(3.2, Vector3.ZERO, false)
	check(enc_b.banter_history.size() >= 2 and enc_b.banter_is_enemy == false, "M4 Hero/ally auto-replies to boss taunt")
	enc_b.end_encounter(true)
	check(enc_b.banter_history.size() >= 3, "M4 Victory closing banter emitted")
	# M5 Free-Roam Boss Bounty
	var bsys = g.bounty_system_v
	check(bsys != null and bsys.TARGETS.size() >= 8, "M5 bounty_system_v bound with >= 8 roaming targets")
	var b_spawn: Dictionary = bsys.spawn_bounty(0)
	var b_pos0: Vector3 = b_spawn.get("pos", Vector3.ZERO)
	bsys.tick(2.0)
	var b_pos1: Vector3 = bsys.active_bounty.get("pos", Vector3.ZERO)
	check(b_pos1.distance_to(b_pos0) > 1.0, "M5 roaming bounty moves along patrol route")
	var b_tk0: int = int(g.coins)
	var b_uid: String = str(b_spawn.get("uid", ""))
	var b_cl1: Dictionary = bsys.claim_bounty(b_uid)
	var b_cl2: Dictionary = bsys.claim_bounty(b_uid)
	check(bool(b_cl1.get("ok", false)) and int(g.coins) > b_tk0 and not bool(b_cl2.get("ok", false)), "M5 bounty pays TK+LB once and blocks duplicate claim")
	var b_ser: Dictionary = bsys.serialize()
	check(int(b_ser.get("total_claimed", 0)) >= 1, "M5 bounty_v1 serializes claim totals")
	# M6 & M7 Lobby Icon Bottom Bar & Locked/Unlocked Views
	var lui2 = g.hud.lobby_ui_v
	check(lui2.handle_command(g.hud, "lobby_weapons_bot") and lui2.drawer == "weapons", "M6 FF bottom bar WEAPON opens weapons drawer")
	check(lui2.handle_command(g.hud, "lobby_vehicles_bot") and lui2.drawer == "vehicles", "M6 FF bottom bar GARAGE opens vehicles drawer")
	check(lui2.handle_command(g.hud, "lobby_drawer_close") and lui2.drawer == "", "M6 lobby drawer closes cleanly")
	# M8 Usable Throwables
	var aw2 = g.arsenal_w
	var t0: String = aw2.selected_throwable_id()
	var t1: String = aw2.cycle_throwable()
	check(t0 != t1, "M8 throwable selector cycles between grenade/flashbang/smoke")
	var u_gr: Dictionary = aw2.use_throwable("grenade_arc")
	var u_fl: Dictionary = aw2.use_throwable("flashbang_arc")
	var u_sm: Dictionary = aw2.use_throwable("smoke_decoy")
	check(bool(u_gr.get("ok", false)) and aw2.grenade_blast_timer > 0.0, "M8 Pulse Grenade triggers blast effect")
	check(bool(u_fl.get("ok", false)) and aw2.flash_stun_timer > 0.0, "M8 Flashbang triggers flash stun timer")
	check(bool(u_sm.get("ok", false)) and aw2.smoke_cloud_timer > 0.0, "M8 Smoke Decoy triggers smoke cloud timer")
	aw2.tick(0.5)
	check(aw2.smoke_cloud_timer < 6.0, "M8 arsenal_w.tick decays throwable timers")
	# M9 FF Journal Book Guide
	check(lui2.guide.TABS.size() == 10 and lui2.guide.count_for("empire", g) >= 13, "M9 Journal Guide Book preserves 10 tabs and expands SYSTEMS to >= 13 entries")
	# Ambient Free-Roam Spontaneous Character / Villain / Boss / Gang Dialogue
	var amb_sys = g.ambient_dialogue_v
	check(amb_sys != null and amb_sys.HERO_LINES.size() == 12 and amb_sys.VILLAIN_CHATTER.size() >= 8, "Ambient dialogue covers all 12 heroes and >= 8 villain/boss/gang voices")
	var amb_h: Dictionary = amb_sys.trigger_next(0)
	check(not bool(amb_h.get("is_enemy", true)) and not str(amb_h.get("text", "")).is_empty(), "Ambient dialogue emits spontaneous hero line")
	var amb_v: Dictionary = amb_sys.trigger_next(1)
	check(bool(amb_v.get("is_enemy", false)) and bool(amb_sys.get_hud_state().get("active", false)), "Ambient dialogue emits spontaneous villain/boss/gang line")
	g.switch("play")
	amb_sys.tick(3.8)
	check(not amb_sys.is_enemy and amb_sys.history.size() >= 3, "Ambient dialogue auto-replies from hero after villain chatter")
	# City Services, Factory (10), Legacy TV (14), Fans (12 + decline) & Hyper Vlog (5) = 44 OGVs + 44 Voices
	var ctv2 = g.civic_tv_v
	check(FileAccess.file_exists("res://assets/cinematics/civic/service_ambulance_rescue.ogv") and FileAccess.file_exists("res://assets/cinematics/civic/service_fire_extinguish.ogv") and FileAccess.file_exists("res://assets/cinematics/civic/service_waste_truck.ogv"), "44-pack: all 3 City Service OGVs exist")
	check(FileAccess.file_exists("res://assets/cinematics/civic/factory_garments_work_02.ogv") and FileAccess.file_exists("res://assets/cinematics/civic/factory_office_work_02.ogv"), "44-pack: 10 workplace OGV variants exist")
	check(FileAccess.file_exists("res://assets/cinematics/civic/legacy_tv_riya_chowdhury.ogv") and FileAccess.file_exists("res://assets/cinematics/civic/legacy_tv_field_event.ogv"), "44-pack: Legacy TV anchor & field OGVs exist")
	check(FileAccess.file_exists("res://assets/cinematics/civic/influencer_sohan_hyper_record_edit_upload.ogv") and FileAccess.file_exists("res://assets/cinematics/civic/fan_metro_request.ogv"), "44-pack: Hyper vlog & fan interaction OGVs exist")
	check(FileAccess.file_exists("res://assets/lines/cinematics/legacy_tv_riya_chowdhury.ogg") and FileAccess.file_exists("res://assets/lines/cinematics/influencer_sohan_hyper_record_edit_upload.ogg"), "44-pack: generated Bengali neural voice OGGs exist")
	var fw1: Dictionary = ctv2.watch_factory_ops("garment_factory", "Dhaka Garments")
	var fw2: Dictionary = ctv2.watch_factory_ops("garment_factory", "Dhaka Garments")
	check(str(fw1.get("slot", "")) != str(fw2.get("slot", "")), "44-pack: factory ops alternates variants without repeating")
	var tv_r44: Dictionary = ctv2.generate_random_tv_report()
	check(str(tv_r44.get("clip", "")).begins_with("legacy_tv_"), "44-pack: Legacy TV selects dynamic reporter/event clip")
	var sv_r: Dictionary = ctv2.trigger_sohan_vlog()
	check(str(sv_r.get("clip", "")).begins_with("influencer_sohan"), "44-pack: Hyper auto-vlog plays dedicated vlog clip")
	ctv2.spawn_fan_request(0, "selfie")
	var dec_r: Dictionary = ctv2.decline_fan_request()
	check(bool(dec_r.get("ok", false)) and ctv2.pending_fan_req.is_empty(), "44-pack: player can politely decline fan request")
	ctv2.spawn_fan_request(4, "autograph")
	var acc_r: Dictionary = ctv2.fulfill_fan_request()
	check(bool(acc_r.get("ok", false)) and str(acc_r.get("clip", "")).begins_with("fan_"), "44-pack: accepting fan request plays dynamic location/type fan clip")
	# Sports Stadium Pack v4 (Duck-Typed Adapter, Broadcast Env, Career & Tournament Sync, spawn_player_cb)
	check(g.sports_pack != null and g.sports_pack.stadium != null and g.sports_pack.hud != null, "Sports Pack v4 attached to world and HUD cleanly")
	check(g.launch_ul_football("mirpur_royals", "dhaka_mariners", 180.0, true, "gulistan_national_football"), "Sports Pack v4 launches Gulistan National Football night match")
	check(g.sports_pack.stadium.stadium_id == "gulistan_national_football" and g.sports_pack.stadium.spawn_player_cb.is_valid(), "Sports Pack v4 binds Gulistan stadium and articulated spawn_player_cb")
	check(g.env.tonemap_mode == Environment.TONE_MAPPER_ACES, "Sports Pack v4 configure_broadcast_environment applies ACES Filmic")
	check(g.launch_ul_cricket("mirpur_kings_xi", "dhaka_thunder_xi", 2, false, "mirpur_shere_bangla"), "Sports Pack v4 launches Mirpur Sher-e-Bangla Cricket match")
	check(g.sports_pack.stadium.stadium_id == "mirpur_shere_bangla", "Sports Pack v4 binds Mirpur Sher-e-Bangla stadium preset")
	g.sports_pack.tournament.start_tournament("fb_dhaka_cup", "mirpur_royals")
	g.close_ul_sports_match()
	check(g.sports_pack.active_sport == "" and g.services11.read_flag("ul_sports_pack_v1", {}) is Dictionary and g.services11.read_flag("ul_sports_career_v1", {}) is Dictionary, "Sports Pack v4 closes cleanly and saves ul_sports_pack_v1 + ul_sports_career_v1")
	# Graphics Step 1: Separate Skinned Garment Meshes & Head BoneAttachment3D (No BoxMesh cap/glasses)
	var hrig = g.player.hero.rig
	check(hrig.get_bone_count() == 17 and is_instance_valid(hrig.head_attach) and hrig.head_attach.bone_idx == 4, "Step 1: Head BoneAttachment3D mounted on bone_idx=4 (Head) with 17 bones intact")
	g.modular_rig_v.apply_all_to_hero()
	check(hrig.garment_shirt.visible and hrig.garment_shirt.skin == hrig.binding and hrig.garment_pants.visible and hrig.garment_shoes.visible, "Step 1: Shirt, pants & shoes are separate skinned MeshInstance3D nodes bound to skeleton")
	var m_tee = hrig.ModularMeshes.get_shirt_mesh("tee")
	var m_panjabi = hrig.ModularMeshes.get_shirt_mesh("panjabi")
	var m_jeans = hrig.ModularMeshes.get_pants_mesh("jeans")
	var m_cargo = hrig.ModularMeshes.get_pants_mesh("cargo")
	var m_sneak = hrig.ModularMeshes.get_shoes_mesh("sneaker")
	var m_boot = hrig.ModularMeshes.get_shoes_mesh("boot")
	check(m_tee != m_panjabi and m_jeans != m_cargo and m_sneak != m_boot, "Step 1: Distinct 3D skinned meshes for tee/panjabi, jeans/cargo, sneaker/boot")
	check(hrig.head_attach.get_child_count() >= 2 and not (hrig._cap_node is MeshInstance3D and hrig._cap_node.mesh is BoxMesh), "Step 1: Proper multi-part cap & glasses mounted on Head BoneAttachment3D (no BoxMesh)")
	# Graphics Step 2: BUG-05 Fix (clamped bloom/shadow_blur), ACES Filmic & gl_compatibility safety (no volumetric fog/SSR)
	g.quality_mode(3)
	check(g.env.glow_intensity <= 0.29 and g.env.glow_hdr_threshold >= 1.15, "Step 2: BUG-05 High/Ultra glow_intensity clamped <= 0.28 and hdr_threshold >= 1.15")
	check(g.sun.shadow_blur <= 1.70 and g.env.tonemap_mode == Environment.TONE_MAPPER_ACES, "Step 2: BUG-05 shadow_blur clamped <= 1.70 with ACES Filmic tonemapping")
	check(g.forward_effects or (not g.env.volumetric_fog_enabled and not g.env.ssr_enabled), "Step 2: Volumetric fog & SSR strictly disabled in gl_compatibility")
	g.quality_mode(0)

	# 9. Preserved Baseline Contracts
	check(g.assets_lm.HOMES.size() == 12 and g.assets_lm.BUSINESSES.size() == 4, "assets_lm preserves exact 12 homes & 4 businesses contract")

	print("NEW_SYSTEMS_TEST SUMMARY: %d PASS, %d FAIL" % [passes, fails])
	get_tree().quit(0 if fails == 0 else 1)
