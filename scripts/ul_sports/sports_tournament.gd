extends RefCounted
## Persistent Football & Cricket Tournaments + 12 Playable Bengali Sports Missions
## for URBAN LEGACY (Phases T & U). Duplicate-safe TAKA + Legacy Bond (LB) rewards.

const Teams := preload("res://scripts/ul_sports/sports_teams.gd")

signal updated

const TOURNAMENTS: Array[Dictionary] = [
	{
		"id": "fb_dhaka_cup",
		"sport": "football",
		"format": "knockout",
		"size": 8,
		"night": true,
		"title_en": "Dhaka Premier Cup",
		"title_bn": "ঢাকা প্রিমিয়ার কাপ (নকআউট)",
		"reward_tk": 25000,
		"reward_lb": 4,
	},
	{
		"id": "fb_mirpur_night_league",
		"sport": "football",
		"format": "league",
		"size": 4,
		"night": true,
		"title_en": "Mirpur Floodlight League",
		"title_bn": "মিরপুর ফ্লাডলাইট লিগ",
		"reward_tk": 18000,
		"reward_lb": 3,
	},
	{
		"id": "fb_penalty_masters",
		"sport": "football",
		"format": "penalty_challenge",
		"size": 4,
		"night": false,
		"title_en": "Penalty Shootout Masters",
		"title_bn": "পেনাল্টি শুটআউট মাস্টার্স",
		"reward_tk": 10000,
		"reward_lb": 2,
	},
	{
		"id": "cr_bengal_t20",
		"sport": "cricket",
		"format": "knockout",
		"size": 8,
		"night": true,
		"title_en": "Bengal T20 Trophy",
		"title_bn": "বেঙ্গল টি-টোয়েন্টি ট্রফি",
		"reward_tk": 30000,
		"reward_lb": 5,
	},
	{
		"id": "cr_campus_floodlight",
		"sport": "cricket",
		"format": "league",
		"size": 4,
		"night": true,
		"title_en": "Campus Floodlight Cup",
		"title_bn": "ক্যাম্পাস ফ্লাডলাইট কাপ",
		"reward_tk": 20000,
		"reward_lb": 3,
	},
	{
		"id": "cr_super_over",
		"sport": "cricket",
		"format": "super_over",
		"size": 4,
		"night": false,
		"title_en": "Super Over Chase Challenge",
		"title_bn": "সুপার ওভার চেজ চ্যালেঞ্জ",
		"reward_tk": 12000,
		"reward_lb": 2,
	},
]

const MISSIONS: Array[Dictionary] = [
	# 6 Football Missions
	{"id": "sp_fb_01", "sport": "football", "lead": "RAN", "title_bn": "প্রথম গোল ও জয়", "goal_kind": "win_match", "target": 1, "night": false, "reward_tk": 2500, "reward_lb": 1},
	{"id": "sp_fb_02", "sport": "football", "lead": "ALIF", "title_bn": "কার্ল শটে হ্যাটট্রিক", "goal_kind": "score_goals", "target": 3, "night": false, "reward_tk": 4000, "reward_lb": 1},
	{"id": "sp_fb_03", "sport": "football", "lead": "RAN", "title_bn": "রাতের স্টেডিয়াম ডার্বি", "goal_kind": "win_night", "target": 1, "night": true, "reward_tk": 5500, "reward_lb": 1},
	{"id": "sp_fb_04", "sport": "football", "lead": "ALIF", "title_bn": "পেনাল্টি শুটআউট চ্যাম্পিয়ন", "goal_kind": "win_penalty", "target": 1, "night": true, "reward_tk": 6500, "reward_lb": 2},
	{"id": "sp_fb_05", "sport": "football", "lead": "RAN", "title_bn": "গোলকিপার ক্লিন-শিট", "goal_kind": "clean_sheet", "target": 1, "night": false, "reward_tk": 7000, "reward_lb": 2},
	{"id": "sp_fb_06", "sport": "football", "lead": "ALIF", "title_bn": "ঢাকা প্রিমিয়ার কাপ ফাইনাল", "goal_kind": "win_tournament", "target": 1, "night": true, "reward_tk": 15000, "reward_lb": 3},
	# 6 Cricket Missions
	{"id": "sp_cr_01", "sport": "cricket", "lead": "RAN", "title_bn": "প্রথম বাউন্ডারি চ্যালেঞ্জ", "goal_kind": "score_runs", "target": 12, "night": false, "reward_tk": 2500, "reward_lb": 1},
	{"id": "sp_cr_02", "sport": "cricket", "lead": "ALIF", "title_bn": "টানা দুই ছক্কা!", "goal_kind": "hit_sixes", "target": 2, "night": false, "reward_tk": 4200, "reward_lb": 1},
	{"id": "sp_cr_03", "sport": "cricket", "lead": "RAN", "title_bn": "ইয়র্কার বোলিং স্পেল", "goal_kind": "take_wickets", "target": 2, "night": true, "reward_tk": 5000, "reward_lb": 1},
	{"id": "sp_cr_04", "sport": "cricket", "lead": "ALIF", "title_bn": "সুপার ওভার থ্রিলার", "goal_kind": "win_super_over", "target": 1, "night": true, "reward_tk": 7500, "reward_lb": 2},
	{"id": "sp_cr_05", "sport": "cricket", "lead": "RAN", "title_bn": "শেষ ওভারের রান চেজ", "goal_kind": "win_chase", "target": 1, "night": true, "reward_tk": 8000, "reward_lb": 2},
	{"id": "sp_cr_06", "sport": "cricket", "lead": "ALIF", "title_bn": "বেঙ্গল টি-টোয়েন্টি ট্রফি জয়", "goal_kind": "win_tournament", "target": 1, "night": true, "reward_tk": 18000, "reward_lb": 4},
]

var active_tournament: Dictionary = {}
var completed_missions: Dictionary = {}
var claimed_rewards: Dictionary = {}
var trophies: Array[String] = []
var match_history: Array[Dictionary] = []

func get_tournament_def(id: String) -> Dictionary:
	for t in TOURNAMENTS:
		if t.id == id:
			return t.duplicate(true)
	return {}

func get_mission_def(id: String) -> Dictionary:
	for m in MISSIONS:
		if m.id == id:
			return m.duplicate(true)
	return {}

func list_missions(sport: String = "") -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for m in MISSIONS:
		if sport == "" or m.sport == sport:
			var row := m.duplicate(true)
			row["completed"] = completed_missions.has(m.id)
			row["claimed"] = claimed_rewards.has("mission:" + str(m.id))
			out.append(row)
	return out

func start_tournament(tournament_id: String, player_team_id: String = "") -> Dictionary:
	var def := get_tournament_def(tournament_id)
	if def.is_empty():
		return {}
	var sport := str(def.sport)
	var pool := Teams.all_team_ids(sport)
	var p_team := player_team_id if (not player_team_id.is_empty() and player_team_id in pool) else pool[0]
	var selected: Array[String] = [p_team]
	for tid in pool:
		if selected.size() >= int(def.size):
			break
		if tid != p_team:
			selected.append(tid)

	var fixtures: Array[Dictionary] = []
	if def.format == "league":
		var round_no := 1
		for i in selected.size():
			for j in range(i + 1, selected.size()):
				fixtures.append({
					"round": round_no,
					"home": selected[i],
					"away": selected[j],
					"played": false,
					"home_score": 0,
					"away_score": 0,
					"winner": "",
				})
				round_no += 1
	else:
		# Knockout / penalty_challenge / super_over bracket round 1
		var pairs := int(selected.size() / 2)
		for i in pairs:
			fixtures.append({
				"round": 1,
				"home": selected[i * 2],
				"away": selected[i * 2 + 1],
				"played": false,
				"home_score": 0,
				"away_score": 0,
				"winner": "",
			})

	var standings: Dictionary = {}
	for tid in selected:
		standings[tid] = {"played": 0, "won": 0, "drawn": 0, "lost": 0, "points": 0, "gf": 0, "ga": 0}

	active_tournament = {
		"id": def.id,
		"sport": sport,
		"format": def.format,
		"title_en": def.title_en,
		"title_bn": def.title_bn,
		"night": bool(def.night),
		"player_team": p_team,
		"teams": selected,
		"round": 1,
		"fixtures": fixtures,
		"standings": standings,
		"champion": "",
		"eliminated": false,
		"reward_tk": int(def.reward_tk),
		"reward_lb": int(def.reward_lb),
	}
	updated.emit()
	return active_tournament.duplicate(true)

func next_player_fixture() -> Dictionary:
	if active_tournament.is_empty() or not str(active_tournament.champion).is_empty() or bool(active_tournament.eliminated):
		return {}
	var pt := str(active_tournament.player_team)
	for f in active_tournament.fixtures:
		if not bool(f.played) and (f.home == pt or f.away == pt):
			return f.duplicate(true)
	return {}

func record_fixture_result(home_id: String, away_id: String, home_score: int, away_score: int, winner_id: String = "") -> Dictionary:
	if active_tournament.is_empty():
		return {"ok": false, "reason": "no_active_tournament"}
	var target_idx := -1
	for i in active_tournament.fixtures.size():
		var f: Dictionary = active_tournament.fixtures[i]
		if not bool(f.played) and f.home == home_id and f.away == away_id:
			target_idx = i
			break
	if target_idx < 0:
		return {"ok": false, "reason": "fixture_not_found"}

	var fx: Dictionary = active_tournament.fixtures[target_idx]
	fx.played = true
	fx.home_score = maxi(0, home_score)
	fx.away_score = maxi(0, away_score)
	var win := winner_id
	if win.is_empty():
		if fx.home_score > fx.away_score:
			win = home_id
		elif fx.away_score > fx.home_score:
			win = away_id
		else:
			win = "draw" if active_tournament.format == "league" else home_id
	fx.winner = win

	# Update standings for league tables / tracking
	var sh: Dictionary = active_tournament.standings.get(home_id, {})
	var sa: Dictionary = active_tournament.standings.get(away_id, {})
	if not sh.is_empty() and not sa.is_empty():
		sh.played += 1; sa.played += 1
		sh.gf += fx.home_score; sh.ga += fx.away_score
		sa.gf += fx.away_score; sa.ga += fx.home_score
		if win == "draw":
			sh.drawn += 1; sa.drawn += 1
			sh.points += 1; sa.points += 1
		elif win == home_id:
			sh.won += 1; sh.points += 3
			sa.lost += 1
		else:
			sa.won += 1; sa.points += 3
			sh.lost += 1

	match_history.append({
		"tournament": active_tournament.id,
		"sport": active_tournament.sport,
		"home": home_id,
		"away": away_id,
		"home_score": fx.home_score,
		"away_score": fx.away_score,
		"winner": win,
	})
	if match_history.size() > 60:
		match_history.pop_front()

	# Auto-simulate remaining AI-vs-AI fixtures in the same round
	var cur_round := int(fx.round)
	var pt := str(active_tournament.player_team)
	for f2 in active_tournament.fixtures:
		if not bool(f2.played) and int(f2.round) == cur_round and f2.home != pt and f2.away != pt:
			var hs := 1 + (hash(str(f2.home) + str(cur_round)) & 3)
			var as_ := 1 + (hash(str(f2.away) + str(cur_round)) & 2)
			var w2: String = str(f2.home) if hs >= as_ else str(f2.away)
			f2.played = true
			f2.home_score = hs
			f2.away_score = as_
			f2.winner = w2
			var st1: Dictionary = active_tournament.standings.get(f2.home, {})
			var st2: Dictionary = active_tournament.standings.get(f2.away, {})
			if not st1.is_empty() and not st2.is_empty():
				st1.played += 1; st2.played += 1
				if w2 == f2.home:
					st1.won += 1; st1.points += 3; st2.lost += 1
				else:
					st2.won += 1; st2.points += 3; st1.lost += 1

	var reward_granted := {"tk": 0, "lb": 0}
	if active_tournament.format == "league":
		var all_done := true
		for f3 in active_tournament.fixtures:
			if not bool(f3.played):
				all_done = false
				break
		if all_done:
			var best_id := ""
			var best_pts := -1
			var best_gd := -9999
			for tid in active_tournament.standings:
				var st: Dictionary = active_tournament.standings[tid]
				var gd := int(st.gf) - int(st.ga)
				if int(st.points) > best_pts or (int(st.points) == best_pts and gd > best_gd):
					best_pts = int(st.points); best_gd = gd; best_id = tid
			active_tournament.champion = best_id
			if best_id == pt:
				reward_granted = _claim_reward("tournament:" + str(active_tournament.id), int(active_tournament.reward_tk), int(active_tournament.reward_lb))
				if not active_tournament.id in trophies:
					trophies.append(str(active_tournament.id))
	else:
		# Advance knockout bracket
		var round_winners: Array[String] = []
		var round_complete := true
		for f4 in active_tournament.fixtures:
			if int(f4.round) == cur_round:
				if not bool(f4.played):
					round_complete = false
					break
				round_winners.append(str(f4.winner))
		if round_complete:
			if not pt in round_winners:
				active_tournament.eliminated = true
			if round_winners.size() == 1:
				active_tournament.champion = round_winners[0]
				if active_tournament.champion == pt:
					reward_granted = _claim_reward("tournament:" + str(active_tournament.id), int(active_tournament.reward_tk), int(active_tournament.reward_lb))
					if not active_tournament.id in trophies:
						trophies.append(str(active_tournament.id))
			elif round_winners.size() >= 2:
				var next_round := cur_round + 1
				active_tournament.round = next_round
				var next_pairs := int(round_winners.size() / 2)
				for k in next_pairs:
					active_tournament.fixtures.append({
						"round": next_round,
						"home": round_winners[k * 2],
						"away": round_winners[k * 2 + 1],
						"played": false,
						"home_score": 0,
						"away_score": 0,
						"winner": "",
					})

	updated.emit()
	return {
		"ok": true,
		"winner": win,
		"champion": active_tournament.champion,
		"eliminated": bool(active_tournament.eliminated),
		"reward": reward_granted,
	}

func complete_mission(mission_id: String, value: int = 1) -> Dictionary:
	var def := get_mission_def(mission_id)
	if def.is_empty():
		return {"ok": false, "reason": "unknown_mission"}
	if value < int(def.target):
		return {"ok": false, "reason": "target_not_met", "need": int(def.target)}
	completed_missions[mission_id] = true
	var r := _claim_reward("mission:" + mission_id, int(def.reward_tk), int(def.reward_lb))
	updated.emit()
	return {"ok": true, "mission_id": mission_id, "reward": r, "duplicate": r.tk == 0 and r.lb == 0}

func _claim_reward(claim_key: String, tk: int, lb: int) -> Dictionary:
	if claimed_rewards.has(claim_key):
		return {"tk": 0, "lb": 0}
	claimed_rewards[claim_key] = true
	return {"tk": maxi(0, tk), "lb": maxi(0, lb)}

func to_dict() -> Dictionary:
	return {
		"version": 1,
		"active_tournament": active_tournament.duplicate(true),
		"completed_missions": completed_missions.duplicate(true),
		"claimed_rewards": claimed_rewards.duplicate(true),
		"trophies": trophies.duplicate(),
		"match_history": match_history.duplicate(true),
	}

func from_dict(data: Dictionary) -> void:
	if data.is_empty():
		return
	var at = data.get("active_tournament", {})
	active_tournament = at.duplicate(true) if at is Dictionary else {}
	var cm = data.get("completed_missions", {})
	completed_missions = cm.duplicate(true) if cm is Dictionary else {}
	var cr = data.get("claimed_rewards", {})
	claimed_rewards = cr.duplicate(true) if cr is Dictionary else {}
	trophies.clear()
	for t in data.get("trophies", []):
		trophies.append(str(t))
	match_history.clear()
	for mh in data.get("match_history", []):
		if mh is Dictionary:
			match_history.append(mh.duplicate(true))
	updated.emit()
