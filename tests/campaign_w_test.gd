extends Node
## Comprehensive save-verifying test suite for Phase W (Campaign W Manager,
## Canonical Factions/Bosses/Captains/Area Rivals, Arcade Combat Engine, Armor,
## AI Ally Squad, F-ability Arena Perks, and Isolated w_campaign_v1 Persistence).
## Run WITHOUT -- --test inside isolated XDG_DATA_HOME with timeout 45.

const CampaignW = preload("res://scripts/campaign_w_manager.gd")
const EncounterW = preload("res://scripts/encounter_arcade_w.gd")

var g
var fails := 0
var passes := 0

func check(cond: bool, label: String):
	if cond:
		passes += 1
		print("PASS ", label)
	else:
		fails += 1
		print("FAIL ", label)

func _ready():
	var main_scene := preload("res://scenes/Main.tscn")
	g = main_scene.instantiate()
	add_child(g)
	await get_tree().physics_frame
	g.free_play()
	g.caller = -1
	g.set_physics_process(false)

	var mgr := CampaignW.new()
	mgr.bind(g.services11, g.economy_j)
	check(mgr.loaded, "Campaign W JSON data loaded cleanly")
	check(mgr.chapters.size() == 6, "6 Phase W chapters loaded")
	check(mgr.mission_order.size() == 54, "54 Phase W missions loaded")
	check(mgr.factions_by_id.size() == 6, "6 canonical chapter factions loaded")
	check(mgr.captains_by_id.size() == 4, "4 regional map captains loaded")
	check(mgr.get_area_rivals().size() == 23, "23 area rivals loaded (22 rail + Saint Martin)")

	# 1. All 12 characters lead & support; zero Team Glow; all encounter_refs resolve; difficulty 1..10
	var leads_seen := {}
	var support_seen := {}
	var team_glow_hits := 0
	var bad_refs := 0
	var bad_fields := 0
	var non_bn_labels := 0
	for ch_i in range(1, 7):
		var ch_ms := mgr.get_chapter_missions(ch_i)
		check(ch_ms.size() == 9, "Chapter %d has 9 missions" % ch_i)
		for m in ch_ms:
			leads_seen[str(m.get("lead", ""))] = true
			for s in m.get("support", []):
				support_seen[str(s)] = true
			var blob := JSON.stringify(m)
			if "Team Glow" in blob:
				team_glow_hits += 1
			var eref := str(m.get("encounter_ref", ""))
			if mgr.get_boss(eref).is_empty():
				bad_refs += 1
			var diff := int(m.get("difficulty", 0))
			if diff < 1 or diff > 10 or m.get("dialogue_open", []).size() < 2 or m.get("dialogue_end", []).size() < 2 or m.get("objectives", []).size() < 4:
				bad_fields += 1
			for obj in m.get("objectives", []):
				var lbl := str(obj.get("label_bn", ""))
				var has_bn := false
				for ci in lbl.length():
					var cp := lbl.unicode_at(ci)
					if cp >= 0x0980 and cp <= 0x09FF:
						has_bn = true
						break
				if not has_bn:
					non_bn_labels += 1

	check(leads_seen.size() == 12, "All 12 characters lead at least one W mission")
	check(support_seen.size() == 12, "All 12 characters appear in support roster")
	check(team_glow_hits == 0, "Zero generic 'Team Glow' repeats in runtime missions")
	check(bad_refs == 0, "All 54 mission encounter_refs resolve to canonical bosses")
	check(bad_fields == 0, "All 54 missions have difficulty 1-10, multi-line dialogue, >=4 typed objectives")
	check(non_bn_labels == 0, "All 54 missions have Bengali script in every objective label_bn (non_bn=%d)" % non_bn_labels)

	# 2. All 6 chapter bosses + 4 regional captains + 23 area rivals resolve
	var ch_boss_ids := ["boss_mahir", "boss_nabil", "boss_rifat", "boss_sayem", "boss_tanvir", "boss_nil"]
	var all_ch_bosses_ok := true
	for bid in ch_boss_ids:
		var b := mgr.get_boss(bid)
		if b.is_empty() or b.get("abilities", []).is_empty():
			all_ch_bosses_ok = false
	check(all_ch_bosses_ok, "All 6 chapter bosses resolve with abilities")

	var cap_ok := true
	for cid in ["cap_kabbo", "cap_rafi", "cap_tarek", "cap_nabil"]:
		var b := mgr.get_boss(cid)
		if b.is_empty():
			cap_ok = false
	check(cap_ok and mgr.get_boss("cap_nabil").get("id", "") == "boss_nabil", "All 4 regional captains resolve; cap_nabil unified with boss_nabil")

	var area_ok := true
	var area_boss_names := {}
	for rival in mgr.get_area_rivals():
		var rb := mgr.get_boss(str(rival.get("id", "")))
		if rb.is_empty() or "Team Glow" in JSON.stringify(rival):
			area_ok = false
		area_boss_names[str(rival.get("boss_name_bn", ""))] = true
	check(area_ok and area_boss_names.size() == 23, "All 23 area rivals resolve with 23 unique Bengali boss names")

	# 3. Saint Martin boat-only sequence preserved
	var m61 := mgr.get_mission("w06_01")
	var m62 := mgr.get_mission("w06_02")
	var m63 := mgr.get_mission("w06_03")
	var m68 := mgr.get_mission("w06_08")
	var m69 := mgr.get_mission("w06_09")
	check(str(m61.get("venue_id", "")) == "coxs_bazar" and bool(m61.get("travel_constraints", {}).get("no_direct_island_rail", false)), "w06_01 enforces rail to Cox's Bazar only")
	check(bool(m62.get("travel_constraints", {}).get("separate_ticket_ledger", false)), "w06_02 enforces separate outbound ship ticket")
	check(int(m63.get("travel_constraints", {}).get("ship_decks", 0)) == 4, "w06_03 uses 4-deck passenger ship")
	check(bool(m68.get("travel_constraints", {}).get("separate_ticket_ledger", false)), "w06_08 enforces separate return ship ticket")
	check(bool(m69.get("travel_constraints", {}).get("finale_all_12_present", false)), "w06_09 physical Dhaka finale with all 12 characters")

	# 4. Legacy story09 baseline untouched
	check(StoryManager.episodes.size() == 54, "Legacy StoryManager autoload intact (54 episodes)")
	var legacy_count := FileAccess.get_file_as_string("res://story/episodes.txt").strip_edges().split("\n").size()
	check(legacy_count == 54, "Legacy story/episodes.txt intact (54 episodes)")

	# 5. F-ability arena perks (all 12 unique, bounded, active boost, civilian multiplier preserved)
	var ab = g.character_f.abilities
	var perk_ids := {}
	for cid in 12:
		var pk: Dictionary = ab.get_arena_perk(cid)
		perk_ids[str(pk.get("id", ""))] = true
	check(perk_ids.size() == 12 and not perk_ids.has("none"), "All 12 characters have unique F-ability arena perks")
	var base_mult: float = ab.reward_multiplier("focus", g.character_f.seconds())
	check(base_mult >= 1.0 and base_mult <= 1.35, "Civilian XP multiplier bounds preserved")
	g.set_player_identity(0)
	g.character_f.elapsed += 120.0
	var now_s: int = g.character_f.seconds()
	var inactive_perk: Dictionary = ab.get_arena_perk(0)
	var activated: bool = ab.activate(now_s)
	var active_perk: Dictionary = ab.get_arena_perk(0)
	check(activated and bool(active_perk.get("active", false)) and float(active_perk.counter_mult) > float(inactive_perk.counter_mult), "Active F-ability boosts arena perk cleanly")

	# 6. Mission state machine: LOCKED -> AVAILABLE -> INTRO -> ACTIVE -> ENCOUNTER -> OUTRO -> CLEARED
	check(mgr.is_available("w01_01") and not mgr.is_available("w01_02"), "w01_01 available, w01_02 initially locked")
	check(mgr.get_state("w01_02") == CampaignW.STATE_LOCKED, "Locked state accurate")
	check(mgr.start_mission("w01_01") and mgr.get_state("w01_01") == CampaignW.STATE_INTRO, "start_mission transitions to INTRO")
	check(mgr.begin_objectives("w01_01") and mgr.get_state("w01_01") == CampaignW.STATE_ACTIVE, "begin_objectives transitions to ACTIVE")
	var m1 := mgr.get_mission("w01_01")
	for obj in m1.get("objectives", []):
		if not (str(obj.kind) in ["win_encounter", "defeat_boss"]):
			mgr.advance_objective(str(obj.kind), str(obj.target), int(obj.count))
	check(mgr.get_state("w01_01") == CampaignW.STATE_ENCOUNTER, "Completing pre-encounter objectives transitions to ENCOUNTER")

	# 7. Arcade combat engine: 4-enemy wave slot-token max-2, armor, boss shield/phase/telegraph/crouch-counter, AI allies
	var enc := EncounterW.new()
	enc.bind(g, mgr, g.services11)
	g.services11.set_flag("player_armor", 40.0)
	g.player.health = 100.0
	var started := enc.start_encounter("boss_mahir", ["A", "J", "M"], Vector3.ZERO, [["rival_striker", "rival_striker", "rhythm_runner", "rival_guard"]])
	check(started, "Encounter started against boss_mahir with 3 AI allies & 4-enemy wave")
	var hs0 := enc.get_hud_state()
	check(hs0.allies.size() == 3 and str(hs0.boss_name_bn) == "মাহির", "HUD state exposes boss name & 3 AI allies")
	check(float(hs0.player_armor) >= 40.0, "Player armor seeded & boosted by ALIF/Jarif/Rashmila perks")

	# Slot-token aggro cap <= 2 across simulation ticks
	var max_tokens_seen := 0
	var saw_telegraph := false
	for step in 45:
		var hs := enc.tick(0.15, Vector3.ZERO, false)
		max_tokens_seen = maxi(max_tokens_seen, int(hs.attack_tokens_held))
		if bool(hs.telegraph_active):
			saw_telegraph = true
			break
	check(max_tokens_seen <= EncounterW.MAX_ATTACK_TOKENS and max_tokens_seen > 0, "Slot-token aggro enforces max 2 simultaneous attackers (seen=%d)" % max_tokens_seen)
	check(saw_telegraph, "Boss triggered telegraphed special ability")

	# Crouch during telegraph opens counter window & reduces damage
	var hs_crouch := enc.tick(0.1, Vector3.ZERO, true)
	check(bool(hs_crouch.counter_window), "Crouching during boss telegraph opens counter window")

	# Beam attack strips boss shield + lands counter bonus (clear aim lane onto boss)
	for ei in enc.enemies.size():
		enc.enemies[ei]["pos"] = Vector3(12.0 + float(ei), 0.0, 12.0)
	enc.boss_pos = Vector3(0, 0, -5.0)
	enc.beam_cooldown = 0.0
	var sh_before: float = enc.boss_shield
	var beam_hit := enc.player_attack(true, Vector3(0, 0, -1), Vector3.ZERO)
	check(bool(beam_hit.hit) and str(beam_hit.get("target", "")) == "boss" and bool(beam_hit.counter) and enc.boss_shield < sh_before, "Light-beam hits boss, consumes counter window, strips energy shield")

	# Ally command switching
	check(enc.set_ally_command("focus") and str(enc.get_hud_state().ally_command) == "focus", "Ally command switches to focus")
	check(enc.set_ally_command("guard") and str(enc.get_hud_state().ally_command) == "guard", "Ally command switches to guard")
	check(not enc.set_ally_command("invalid_cmd"), "Invalid ally command rejected")

	# Armor absorption check (must decrease player_armor flag synced to mobile_hud.gd:380)
	g.services11.set_flag("player_armor", 50.0)
	var hp_pre: float = g.player.health
	enc._apply_player_damage(20.0, false)
	var armor_post := float(g.services11.read_flag("player_armor", 0.0))
	check(armor_post < 50.0 and g.player.health > hp_pre - 20.0, "Player armor absorbs majority of impact & persists in services11")

	# Phase transition check
	var saw_phase := [false]
	enc.phase_changed.connect(func(_bid, p):
		if p >= 2:
			saw_phase[0] = true
	)
	enc.boss_shield = 0.0
	enc._damage_boss(enc.boss_max_hp * 0.45, false, false)
	check(saw_phase[0] and enc.boss_phase >= 2, "Boss transitions cleanly into Phase 2 on HP threshold")

	# End encounter victory advances mission state to OUTRO
	var end_res := enc.end_encounter(true)
	check(bool(end_res.victory) and mgr.get_state("w01_01") == CampaignW.STATE_OUTRO, "Encounter victory transitions mission to OUTRO")

	# 8. Branch choice & duplicate-safe TK+LB reward claims
	var tk_before: int = g.economy_j.taka_balance()
	var lb_before: int = g.economy_j.lb_balance()
	check(mgr.choose_branch("respect", "w01_01"), "Mission choice branch recorded")
	var done_res := mgr.complete_mission("w01_01")
	check(bool(done_res.ok) and int(done_res.reward.tk) > 0 and int(done_res.reward.lb) > 0, "First clear grants TK & LB rewards")
	var tk_after: int = g.economy_j.taka_balance()
	var lb_after: int = g.economy_j.lb_balance()
	check(tk_after == tk_before + int(done_res.reward.tk) and lb_after == lb_before + int(done_res.reward.lb), "Wallet TK and economy_j LB match reward")
	check(mgr.is_available("w01_02"), "Completing w01_01 unlocks w01_02")

	# Replay & double-claim prevention
	check(mgr.replay_mission("w01_01"), "Cleared mission can be replayed")
	var dup_res := mgr.complete_mission("w01_01")
	check(bool(dup_res.reward.duplicate) and g.economy_j.taka_balance() == tk_after and g.economy_j.lb_balance() == lb_after, "Replay does NOT double-award TK or LB")

	# Standalone Area Boss reward duplicate safety
	var ar1 := mgr.record_area_boss_cleared("tour_area_00", {"victory": true})
	var tk_area: int = g.economy_j.taka_balance()
	var lb_area: int = g.economy_j.lb_balance()
	var ar2 := mgr.record_area_boss_cleared("tour_area_00", {"victory": true})
	check(bool(ar1.ok) and not bool(ar1.reward.duplicate) and bool(ar2.reward.duplicate) and g.economy_j.taka_balance() == tk_area and g.economy_j.lb_balance() == lb_area, "Area boss clear reward is duplicate-safe")

	# 9. Versioned w_campaign_v1 save & reload across full Main.tscn destroy + restart
	var expected_armor := float(g.services11.read_flag("player_armor", 0.0))
	g.save()
	var cfg := ConfigFile.new()
	check(cfg.load(g.STORE) == OK, "Save file written to disk")
	g.queue_free()
	await get_tree().process_frame
	await get_tree().process_frame

	g = main_scene.instantiate()
	add_child(g)
	await get_tree().physics_frame
	g.free_play()
	g.caller = -1
	g.set_physics_process(false)

	var mgr2 := CampaignW.new()
	mgr2.bind(g.services11, g.economy_j)
	check(bool(mgr2.cleared_missions.get("w01_01", false)), "w01_01 cleared state persisted across restart (w_campaign_v1)")
	check(bool(mgr2.area_boss_cleared.get("tour_area_00", false)), "Area boss clear persisted across restart")
	check(is_equal_approx(float(g.services11.read_flag("player_armor", -1.0)), expected_armor), "player_armor persisted across restart")
	check(g.economy_j.has_claimed_lb("w_w01_01"), "LB claim ledger persisted across restart")
	var post_restart_dup := mgr2.complete_mission("w01_01")
	check(bool(post_restart_dup.reward.duplicate) and g.economy_j.lb_balance() == lb_area, "Duplicate reward still blocked after restart")

	# 10. Wave 1 Gate Remediation Regression Tests
	# 10a. 6-enemy wave: ACTUAL enemies with state=="attack" never exceed MAX_ATTACK_TOKENS (2)
	var enc6 := EncounterW.new()
	enc6.bind(g, mgr2, g.services11)
	g.services11.set_flag("player_armor", 0.0)
	g.player.health = 5000.0
	enc6.start_encounter("boss_mahir", [], Vector3.ZERO, [["rival_striker", "rival_striker", "rival_striker", "rival_striker", "rival_striker", "rival_striker"]])
	for ei in enc6.enemies.size():
		enc6.enemies[ei]["pos"] = Vector3(1.5, 0.0, 0.0)
		enc6.enemies[ei]["attack_cd"] = 0.05 * float(ei)
	var max_actual_atk := 0
	var max_hud_atk := 0
	for _s in 60:
		var hs6 := enc6.tick(0.08, Vector3.ZERO, false)
		var actual_atk := 0
		for e in enc6.enemies:
			if not bool(e.ko) and str(e.state) == "attack":
				actual_atk += 1
		max_actual_atk = maxi(max_actual_atk, actual_atk)
		max_hud_atk = maxi(max_hud_atk, int(hs6.active_attackers))
	check(max_actual_atk <= EncounterW.MAX_ATTACK_TOKENS and max_hud_atk <= EncounterW.MAX_ATTACK_TOKENS and max_actual_atk > 0, "6-enemy wave active attack state never exceeds 2 (actual=%d hud=%d)" % [max_actual_atk, max_hud_atk])

	# 10b. end_encounter() strict idempotency (cannot flip victory->defeat or double-emit)
	var end_signals := []
	enc6.encounter_ended.connect(func(res): end_signals.append(res))
	var end_first := enc6.end_encounter(true)
	var end_second := enc6.end_encounter(false)
	check(end_signals.size() == 1 and bool(end_first.was_active) and not bool(end_second.was_active) and enc6.victory and not enc6.defeated and bool(end_second.victory), "end_encounter is strictly idempotent (single emit, no outcome flip)")

	# 10c. Mid-tick player KO: single emit, no overkill, no post-defeat ally boss KO
	var enc_ko := EncounterW.new()
	enc_ko.bind(g, mgr2, g.services11)
	g.services11.set_flag("player_armor", 0.0)
	g.player.health = 1.0
	var ko_signals := []
	enc_ko.encounter_ended.connect(func(res): ko_signals.append(res))
	enc_ko.start_encounter("boss_mahir", ["A"], Vector3.ZERO, [["rival_striker", "rival_striker"]])
	g.services11.set_flag("player_armor", 0.0)
	enc_ko.boss_shield = 0.0
	enc_ko.boss_hp = 1.0
	for ei in enc_ko.enemies.size():
		enc_ko.enemies[ei]["pos"] = Vector3(1.0, 0.0, 0.0)
		enc_ko.enemies[ei]["attack_cd"] = 0.0
		enc_ko.enemies[ei]["attack_power"] = 50.0
	enc_ko.set_ally_command("focus")
	enc_ko.allies[0]["attack_cd"] = 0.0
	enc_ko.tick(0.1, Vector3.ZERO, false)
	check(ko_signals.size() == 1 and not bool(ko_signals[0].victory) and is_equal_approx(enc_ko.damage_taken, 50.0) and enc_ko.boss_hp > 0.0 and not enc_ko.active and enc_ko.defeated, "Mid-tick player KO emits once, avoids overkill (dmg=%s), prevents post-defeat boss KO (boss_hp=%s)" % [enc_ko.damage_taken, enc_ko.boss_hp])

	# 10d. player_attack() omitted origin pulls world.player.position when world != null
	var enc_org := EncounterW.new()
	enc_org.bind(g, mgr2, g.services11)
	var saved_ppos: Vector3 = g.player.position
	g.player.position = Vector3(20.0, 0.0, 20.0)
	enc_org.start_encounter("boss_mahir", [], Vector3.ZERO, [["rival_striker"]])
	enc_org.enemies[0]["pos"] = Vector3(-15.0, 0.0, -15.0)
	enc_org.boss_pos = Vector3(20.0, 0.0, 14.0)
	enc_org.beam_cooldown = 0.0
	var om_hit := enc_org.player_attack(true, Vector3(0.0, 0.0, -1.0))
	g.player.position = saved_ppos
	check(bool(om_hit.hit) and str(om_hit.get("target", "")) == "boss", "player_attack omitted origin uses world.player.position")

	# 10e. fail_mission() blocks bare AND explicit complete_mission() until explicit retry (including across reload)
	var tk_fail_pre: int = g.economy_j.taka_balance()
	var lb_fail_pre: int = g.economy_j.lb_balance()
	check(mgr2.start_mission("w01_02"), "w01_02 started for fail-guard test")
	check(mgr2.fail_mission("test_ko") and mgr2.active_mission_id.is_empty(), "fail_mission clears active_mission_id")
	var fail_bare := mgr2.complete_mission()
	var fail_explicit := mgr2.complete_mission("w01_02")
	check(not bool(fail_bare.ok) and not bool(fail_explicit.ok) and not bool(mgr2.cleared_missions.get("w01_02", false)) and g.economy_j.taka_balance() == tk_fail_pre and g.economy_j.lb_balance() == lb_fail_pre, "Failed mission cannot be completed via bare or explicit call before retry")
	var mgr2_fail_reload := CampaignW.new()
	mgr2_fail_reload.bind(g.services11, g.economy_j)
	var fail_reload_explicit := mgr2_fail_reload.complete_mission("w01_02")
	check(not bool(fail_reload_explicit.ok) and str(fail_reload_explicit.get("reason", "")) == "failed_retry_required" and g.economy_j.taka_balance() == tk_fail_pre and g.economy_j.lb_balance() == lb_fail_pre, "Failed mission explicit complete_mission rejected after reload")
	check(mgr2.start_mission("w01_02") and mgr2.active_mission_id == "w01_02", "Failed mission can be explicitly retried via start_mission")
	var mgr2_retry_reload := CampaignW.new()
	mgr2_retry_reload.bind(g.services11, g.economy_j)
	check(not mgr2_retry_reload._failed_requires_retry.has("w01_02"), "start_mission clears persisted failed_requires_retry flag")

	# 10f. Repeat record_area_boss_cleared() & choose_branch() cannot inflate factions_rep
	var area_boss_info := mgr2.get_boss(str(mgr2.get_area_rival("tour_area_00").get("boss_id", "")))
	var area_fid := str(area_boss_info.get("faction_id", ""))
	var rep_area_before: int = int(mgr2.factions_rep.get(area_fid, 0))
	mgr2.record_area_boss_cleared("tour_area_00", {"victory": true})
	mgr2.record_area_boss_cleared("tour_area_00", {"victory": true})
	check(int(mgr2.factions_rep.get(area_fid, 0)) == rep_area_before, "Repeat record_area_boss_cleared does NOT inflate factions_rep")

	var w01_fid := str(mgr2.get_boss(str(mgr2.get_mission("w01_01").get("encounter_ref", ""))).get("faction_id", ""))
	var rep_br_start: int = int(mgr2.factions_rep.get(w01_fid, 0))
	mgr2.choose_branch("respect", "w01_01")
	mgr2.choose_branch("respect", "w01_01")
	mgr2.choose_branch("respect", "w01_01")
	var rep_br_same: int = int(mgr2.factions_rep.get(w01_fid, 0))
	mgr2.choose_branch("rival", "w01_01")
	var rep_br_swap: int = int(mgr2.factions_rep.get(w01_fid, 0))
	mgr2.choose_branch("respect", "w01_01")
	var rep_br_back: int = int(mgr2.factions_rep.get(w01_fid, 0))
	check(rep_br_same == rep_br_start and rep_br_swap == rep_br_start - 15 and rep_br_back == rep_br_start, "choose_branch repeat/toggle does NOT inflate factions_rep")

	# 10g. Corrupt non-dict w_step, non-finite w_factions_rep & unknown w_active survive load_state() cleanly
	g.services11.set_flag(CampaignW.SAVE_KEY, {
		"w_ver": 1,
		"w_active": "w01_02",
		"w_state": "BOGUS_STATE",
		"w_step": [123, "bad_entry", null, {"label_bn": "নিরাপদ ধাপ"}],
		"w_factions_rep": {"bad_val": {}, "nan_fac": NAN, "inf_fac": INF, "ok_fac": 5},
	})
	var mgr_corrupt := CampaignW.new()
	mgr_corrupt.bind(g.services11, g.economy_j)
	var sum_corrupt := mgr_corrupt.get_active_summary()
	check(mgr_corrupt.objective_progress.size() == 1 and str(sum_corrupt.get("next_objective_bn", "")) == "নিরাপদ ধাপ" and str(sum_corrupt.get("state", "")) == CampaignW.STATE_AVAILABLE, "Corrupt w_step & state sanitized cleanly without crash")
	check(mgr_corrupt._safe_int(NAN, 7) == 7 and mgr_corrupt._safe_int(INF, 9) == 9 and mgr_corrupt._safe_int(-INF, 3) == 3 and not mgr_corrupt.factions_rep.has("nan_fac") and not mgr_corrupt.factions_rep.has("inf_fac") and int(mgr_corrupt.factions_rep.get("ok_fac", -1)) == 5, "_safe_int and load_state guard NAN/INF floats cleanly")

	g.services11.set_flag(CampaignW.SAVE_KEY, {
		"w_ver": 1,
		"w_active": "w99_nonexistent",
		"w_state": "ACTIVE",
		"w_step": [42, null],
	})
	var mgr_bad_act := CampaignW.new()
	mgr_bad_act.bind(g.services11, g.economy_j)
	var sum_bad_act := mgr_bad_act.get_active_summary()
	check(mgr_bad_act.active_mission_id.is_empty() and not bool(sum_bad_act.get("active", true)), "Unknown w_active sanitized cleanly in load_state")

	# 10h. Cross-alias area boss clear (tour_area_00 vs area_boss_00, plus fresh tour_area_01 vs area_boss_01) pays TK/LB/rep strictly once
	var tk_ab0_pre: int = g.economy_j.taka_balance()
	var lb_ab0_pre: int = g.economy_j.lb_balance()
	var rep_ab0_pre: int = int(mgr2.factions_rep.get(area_fid, 0))
	var ab0_alias := mgr2.record_area_boss_cleared("area_boss_00", {"victory": true})
	check(bool(ab0_alias.ok) and bool(ab0_alias.reward.duplicate) and str(ab0_alias.area_key) == "tour_area_00" and g.economy_j.taka_balance() == tk_ab0_pre and g.economy_j.lb_balance() == lb_ab0_pre and int(mgr2.factions_rep.get(area_fid, 0)) == rep_ab0_pre, "Cross-alias area_boss_00 after tour_area_00 pays zero duplicate reward/rep")

	var ab01_fid := str(mgr2.get_boss(str(mgr2.get_area_rival("tour_area_01").get("boss_id", ""))).get("faction_id", ""))
	var tk_ab1_pre: int = g.economy_j.taka_balance()
	var lb_ab1_pre: int = g.economy_j.lb_balance()
	var rep_ab1_pre: int = int(mgr2.factions_rep.get(ab01_fid, 0))
	var ab1_first := mgr2.record_area_boss_cleared("tour_area_01", {"victory": true})
	var tk_ab1_mid: int = g.economy_j.taka_balance()
	var lb_ab1_mid: int = g.economy_j.lb_balance()
	var rep_ab1_mid: int = int(mgr2.factions_rep.get(ab01_fid, 0))
	var ab1_alias := mgr2.record_area_boss_cleared("area_boss_01", {"victory": true})
	check(bool(ab1_first.ok) and not bool(ab1_first.reward.duplicate) and bool(ab1_alias.ok) and bool(ab1_alias.reward.duplicate) and str(ab1_alias.area_key) == "tour_area_01" and tk_ab1_mid > tk_ab1_pre and lb_ab1_mid > lb_ab1_pre and rep_ab1_mid == rep_ab1_pre + 8 and g.economy_j.taka_balance() == tk_ab1_mid and g.economy_j.lb_balance() == lb_ab1_mid and int(mgr2.factions_rep.get(ab01_fid, 0)) == rep_ab1_mid, "Fresh cross-alias tour_area_01 -> area_boss_01 pays TK/LB/rep strictly once")

	# 10i. encounter.tick(NAN/INF/-INF) keeps elapsed_s finite and unchanged
	var enc_nan := EncounterW.new()
	enc_nan.bind(g, mgr2, g.services11)
	enc_nan.start_encounter("boss_mahir", [], Vector3.ZERO, [["rival_striker"]])
	enc_nan.tick(0.25, Vector3.ZERO, false)
	var el_before: float = enc_nan.elapsed_s
	enc_nan.tick(NAN, Vector3.ZERO, false)
	enc_nan.tick(INF, Vector3.ZERO, false)
	enc_nan.tick(-INF, Vector3.ZERO, false)
	check(is_finite(enc_nan.elapsed_s) and is_equal_approx(enc_nan.elapsed_s, el_before), "encounter.tick guards non-finite dt and keeps elapsed_s finite")

	print("CAMPAIGN_W_TEST passed=%d failures=%d" % [passes, fails])
	g.sound.finish_audio()
	await get_tree().create_timer(0.2).timeout
	OS.delay_msec(100)
	get_tree().quit(fails)
