extends RefCounted
## Stadium, Match Schedule, Ticketed Spectator & Club-to-National Career System.
## Features two iconic Bangladesh-inspired stadiums:
##   1) sbn_cricket             — Sher-e-Bangla National Cricket Stadium (Mirpur, Dhaka)
##   2) dhaka_national_football — National Stadium, Dhaka (Gulistan / Paltan)
##
## Features:
## - Periodic Bangladesh National Team & club fixtures at both stadiums (driven by game day).
## - Buy Gallery / Club House / VIP Box tickets with TAKA to enter & watch live simulated matches.
## - Join Cricket Clubs (3) & Football Clubs (3), train daily drills, climb tiers:
##     ACADEMY -> YOUTH_XI -> CLUB_RESERVE -> CLUB_FIRST_XI -> CLUB_CAPTAIN -> NATIONAL_SQUAD -> NATIONAL_XI
## - Strong club form & stats trigger an official National Team call-up with playable international matches!
## - Isolated save key "stadium_sports_t_v1" via services11.
## - Strictly fictional, respectful, sportsmanlike gameplay.

const SAVE_KEY := "stadium_sports_t_v1"

const STADIUMS := {
	"sbn_cricket": {
		"id": "sbn_cricket",
		"sport": "cricket",
		"name": "Sher-e-Bangla National Cricket Stadium",
		"name_bn": "শের-ই-বাংলা জাতীয় ক্রিকেট স্টেডিয়াম (মিরপুর)",
		"short_name": "SBNCS Mirpur",
		"location": "Mirpur, Dhaka",
		"capacity": 26000,
		"pos": Vector3(-680.0, 0.0, -120.0),
		"gate_offset": Vector3(0.0, 0.0, 72.0),
		"inside_offset": Vector3(0.0, 0.35, 34.0),
		"accent": "16a34a",
	},
	"dhaka_national_football": {
		"id": "dhaka_national_football",
		"sport": "football",
		"name": "National Stadium, Dhaka",
		"name_bn": "জাতীয় স্টেডিয়াম, ঢাকা (গুলিস্তান)",
		"short_name": "National Stadium",
		"location": "Gulistan / Paltan, Dhaka",
		"capacity": 36000,
		"pos": Vector3(760.0, 0.0, 560.0),
		"gate_offset": Vector3(0.0, 0.0, 68.0),
		"inside_offset": Vector3(0.0, 0.35, 28.0),
		"accent": "0284c7",
	},
}

const TICKET_TIERS := {
	"gallery":    {"name": "Gallery",    "name_bn": "গ্যালারি",   "price": 120, "xp_bonus": 5},
	"club_house": {"name": "Club House", "name_bn": "ক্লাব হাউস", "price": 380, "xp_bonus": 10},
	"vip_box":    {"name": "VIP Box",    "name_bn": "ভিআইপি বক্স","price": 950, "xp_bonus": 18},
}

const CLUBS := {
	"cricket": [
		{"id": "cc_mirpur",   "name": "Mirpur Cricket Club",   "name_bn": "মিরপুর ক্রিকেট ক্লাব",   "fee": 800,  "home": "sbn_cricket", "boost": 1.0},
		{"id": "cc_dhaka",    "name": "Dhaka Sporting CC",     "name_bn": "ঢাকা স্পোর্টিং সিসি",     "fee": 1400, "home": "sbn_cricket", "boost": 1.15},
		{"id": "cc_uttara",   "name": "Uttara Strikers CC",    "name_bn": "উত্তরা স্ট্রাইকার্স সিসি", "fee": 1800, "home": "sbn_cricket", "boost": 1.25},
	],
	"football": [
		{"id": "fc_gulistan", "name": "Gulistan Football Club","name_bn": "গুলিস্তান ফুটবল ক্লাব", "fee": 750,  "home": "dhaka_national_football", "boost": 1.0},
		{"id": "fc_paltan",   "name": "Paltan Brothers FC",    "name_bn": "পল্টন ব্রাদার্স এফসি",    "fee": 1300, "home": "dhaka_national_football", "boost": 1.15},
		{"id": "fc_mirpur11", "name": "Mirpur Eleven FC",      "name_bn": "মিরপুর ইলেভেন এফসি",      "fee": 1650, "home": "dhaka_national_football", "boost": 1.25},
	],
}

const DRILLS := {
	"cricket": [
		{"id": "batting_timing",   "name": "Batting Timing",   "name_bn": "ব্যাটিং টাইমিং",   "stat": "batting",  "cost": 60, "gain": 4, "xp": 22},
		{"id": "bowling_accuracy", "name": "Bowling Accuracy", "name_bn": "বোলিং অ্যাকুরেসি", "stat": "bowling",  "cost": 60, "gain": 4, "xp": 22},
		{"id": "fielding_agility", "name": "Fielding Agility", "name_bn": "ফিল্ডিং ড্রিল",   "stat": "fielding", "cost": 45, "gain": 3, "xp": 18},
		{"id": "net_practice",     "name": "Net Practice",     "name_bn": "নেট প্র্যাকটিস",   "stat": "fitness",  "cost": 50, "gain": 4, "xp": 20},
	],
	"football": [
		{"id": "passing_vision", "name": "Passing & Vision",  "name_bn": "পাসিং ও ভিশন",    "stat": "passing",  "cost": 60, "gain": 4, "xp": 22},
		{"id": "finishing_shot", "name": "Finishing & Shots", "name_bn": "ফিনিশিং ও শট",    "stat": "shooting", "cost": 60, "gain": 4, "xp": 22},
		{"id": "sprint_stamina", "name": "Sprint & Stamina",  "name_bn": "স্প্রিন্ট ও স্ট্যামিনা", "stat": "pace",     "cost": 45, "gain": 4, "xp": 20},
		{"id": "tactical_press", "name": "Tactical Defense",  "name_bn": "ট্যাকটিক্যাল ডিফেন্স", "stat": "defense",  "cost": 50, "gain": 3, "xp": 18},
	],
}

const CAREER_TIERS := [
	"NONE",
	"ACADEMY",
	"YOUTH_XI",
	"CLUB_RESERVE",
	"CLUB_FIRST_XI",
	"CLUB_CAPTAIN",
	"NATIONAL_SQUAD",
	"NATIONAL_XI",
]

const TIER_LABELS_BN := {
	"NONE": "ক্লাবে ভর্তি হয়নি",
	"ACADEMY": "অ্যাকাডেমি ট্রেইনি",
	"YOUTH_XI": "ইয়ুথ একাদশ",
	"CLUB_RESERVE": "ক্লাব রিজার্ভ",
	"CLUB_FIRST_XI": "ক্লাব মূল একাদশ",
	"CLUB_CAPTAIN": "ক্লাব ক্যাপ্টেন",
	"NATIONAL_SQUAD": "জাতীয় দলের স্কোয়াড",
	"NATIONAL_XI": "জাতীয় দল (মূল একাদশ)",
}

const VISITORS_CRICKET := [
	"Green Crescent XI", "Lions United", "Island Strikers",
	"Lotus XI", "Desert Falcons", "Southern Stars",
]
const VISITORS_FOOTBALL := [
	"Himalayan FC", "Pearl Island XI", "Delta Eagles",
	"Harbor Kings", "Monsoon United", "Cedar XI",
]

var services
var economy
var sports_pack = null
var social_feed
var state: Dictionary = {}
var spectator: Dictionary = {} # Transient live match watching session

func bind(services_adapter, economy_adapter = null, social_adapter = null) -> void:
	services = services_adapter
	economy = economy_adapter
	social_feed = social_adapter
	load_state()

func _default_career(sport: String) -> Dictionary:
	var stats := {"batting": 28, "bowling": 24, "fielding": 26, "fitness": 32} if sport == "cricket" else {"passing": 27, "shooting": 25, "pace": 32, "defense": 26}
	return {
		"club_id": "",
		"tier": "NONE",
		"xp": 0,
		"form": 50,
		"stats": stats,
		"drills_today": 0,
		"last_drill_day": -1,
		"club_matches": 0,
		"club_wins": 0,
		"national_caps": 0,
		"national_wins": 0,
		"runs": 0,
		"wickets": 0,
		"goals": 0,
		"assists": 0,
		"national_called_up": false,
		"last_match_day": -1,
	}

func _default_state() -> Dictionary:
	return {
		"version": 1,
		"tickets": {}, # "stadium_id@day" -> {"tier":..., "price":..., "used":bool}
		"watched_count": 0,
		"national_watched": 0,
		"lucky_lb_total": 0,
		"cricket": _default_career("cricket"),
		"football": _default_career("football"),
	}

func load_state() -> void:
	state = _default_state()
	if services == null:
		return
	var raw = services.read_flag(SAVE_KEY, {})
	if raw is Dictionary and not raw.is_empty():
		var def := _default_state()
		for k in def.keys():
			if raw.has(k):
				state[k] = raw[k].duplicate(true) if (raw[k] is Dictionary or raw[k] is Array) else raw[k]

func save_state() -> void:
	if services == null:
		return
	services.set_flag(SAVE_KEY, state.duplicate(true))

func stadium_info(stadium_id: String) -> Dictionary:
	return (STADIUMS.get(stadium_id, {}) as Dictionary).duplicate(true)

func stadium_gate_pos(stadium_id: String) -> Vector3:
	if not STADIUMS.has(stadium_id):
		return Vector3.ZERO
	var st: Dictionary = STADIUMS[stadium_id]
	return st.pos + st.gate_offset

func stadium_inside_pos(stadium_id: String) -> Vector3:
	if not STADIUMS.has(stadium_id):
		return Vector3.ZERO
	var st: Dictionary = STADIUMS[stadium_id]
	return st.pos + st.get("inside_offset", Vector3(0.0, 0.35, 30.0))

func all_stadiums() -> Array:
	return [stadium_info("sbn_cricket"), stadium_info("dhaka_national_football")]

func _ticket_key(stadium_id: String, day: int) -> String:
	return "%s@%d" % [stadium_id, maxi(0, day)]

const StadiumMatchMedia = preload("res://scripts/stadium_match_media.gd")
const WorldMatchesMedia = preload("res://scripts/world_matches_media.gd")
const VENUE_ALIASES := {
	"sbn_cricket": "mirpur_sher_e_bangla",
	"dhaka_national_football": "gulistan_national_football",
}
const BD_OPP_NAMES := {
	"IND": "India", "SRI": "Sri Lanka", "PAK": "Pakistan",
	"NEP": "Nepal", "MDV": "Maldives", "BHU": "Bhutan",
}

func venue_alias_for(stadium_id: String) -> String:
	return str(VENUE_ALIASES.get(stadium_id, ""))

const WORLD_FB_JSON := "res://story/world_football_anime_clips.json"
var _intl_fixtures_cache: Array = []

func international_fixtures() -> Array:
	var avail := WorldMatchesMedia.available_entries()
	if not avail.is_empty():
		return avail
	if _intl_fixtures_cache.is_empty() and FileAccess.file_exists(WORLD_FB_JSON):
		var parsed = JSON.parse_string(FileAccess.get_file_as_string(WORLD_FB_JSON))
		if parsed is Dictionary:
			_intl_fixtures_cache = parsed.get("international_fixtures", [])
	return _intl_fixtures_cache.duplicate(true)

# Deterministic match schedule — Bangladesh National Team (with verified 72s highlights) + Marquee International Exhibition Matches at Gulistan!
func schedule_for_day(stadium_id: String, day: int) -> Dictionary:
	if not STADIUMS.has(stadium_id):
		return {}
	var d := maxi(1, day)
	var is_cricket := (stadium_id == "sbn_cricket")
	var v_alias := venue_alias_for(stadium_id)
	if not is_cricket and d % 3 == 0:
		var intl := international_fixtures()
		if not intl.is_empty():
			var fx: Dictionary = intl[(d / 3) % intl.size()]
			var h_name := str(fx.get("home_name", fx.get("home", "Home")))
			var a_name := str(fx.get("away_name", fx.get("away", "Away")))
			var w_key := str(fx.get("key", ""))
			return {
				"stadium_id": stadium_id,
				"venue_alias": v_alias,
				"day": d,
				"sport": "football",
				"is_national": true,
				"is_international": true,
				"title": "%s vs %s" % [h_name, a_name],
				"title_bn": "%s বনাম %s — ইন্টারন্যাশনাল এক্সিবিশন" % [h_name, a_name],
				"home": h_name,
				"away": a_name,
				"home_code": str(fx.get("home_code", "")),
				"away_code": str(fx.get("away_code", "")),
				"format": str(fx.get("cup", "International Exhibition")),
				"kickoff_hour": 19,
				"badge": "WORLD MATCH",
				"world_match_key": w_key,
				"national_match_key": "",
				"intl_clip_slot": str(fx.get("slot", "")),
			}
	var is_national := ((d % 2 == 1) if is_cricket else (d % 2 == 0))
	var fmt := "T20" if (is_cricket and d % 3 != 0) else ("ODI" if is_cricket else "90' Friendly")
	if is_national:
		var sp_name := "cricket" if is_cricket else "football"
		var rot_idx := (d - 1) / 2 if is_cricket else ((d / 6) * 2 + (0 if d % 6 == 2 else 1))
		var rot := StadiumMatchMedia.rotation_choice(v_alias, sp_name, rot_idx)
		var opp_code := str(rot.get("away_code", ""))
		var opp: String = str(BD_OPP_NAMES.get(opp_code, VISITORS_CRICKET[d % VISITORS_CRICKET.size()] if is_cricket else VISITORS_FOOTBALL[d % VISITORS_FOOTBALL.size()]))
		return {
			"stadium_id": stadium_id,
			"venue_alias": v_alias,
			"day": d,
			"sport": sp_name,
			"is_national": true,
			"is_international": false,
			"title": "Bangladesh XI vs %s" % opp,
			"title_bn": "বাংলাদেশ জাতীয় দল বনাম %s" % opp,
			"home": "Bangladesh XI",
			"away": opp,
			"home_code": "BAN",
			"away_code": opp_code,
			"format": fmt,
			"kickoff_hour": 15 if is_cricket else 18,
			"badge": "NATIONAL MATCH",
			"world_match_key": "",
			"national_match_key": str(rot.get("key", "")),
			"intl_clip_slot": "",
		}
	var clubs: Array = CLUBS["cricket"] if is_cricket else CLUBS["football"]
	var c1: String = str(clubs[d % clubs.size()].name)
	var c2: String = str(clubs[(d + 1) % clubs.size()].name)
	return {
		"stadium_id": stadium_id,
		"venue_alias": v_alias,
		"day": d,
		"sport": "cricket" if is_cricket else "football",
		"is_national": false,
		"is_international": false,
		"title": "%s vs %s" % [c1, c2],
		"title_bn": "%s বনাম %s" % [c1, c2],
		"home": c1,
		"away": c2,
		"home_code": "",
		"away_code": "",
		"format": "Club T20" if is_cricket else "Premier League",
		"kickoff_hour": 14 if is_cricket else 17,
		"badge": "CLUB MATCH",
		"world_match_key": "",
		"national_match_key": "",
		"intl_clip_slot": "",
	}

func has_ticket(stadium_id: String, day: int) -> bool:
	var tks: Dictionary = state.get("tickets", {})
	return tks.has(_ticket_key(stadium_id, day))

func buy_ticket(stadium_id: String, tier_id: String, day: int) -> Dictionary:
	if not STADIUMS.has(stadium_id) or not TICKET_TIERS.has(tier_id):
		return {"ok": false, "reason": "invalid"}
	if has_ticket(stadium_id, day):
		return {"ok": false, "reason": "already_has_ticket"}
	var tier: Dictionary = TICKET_TIERS[tier_id]
	var price := int(tier.price)
	if services != null and not services.spend(price):
		return {"ok": false, "reason": "insufficient_funds", "price": price}
	if economy != null and economy.has_method("log_transaction"):
		economy.log_transaction("ticket:" + stadium_id + ":" + tier_id, price, "tk")
	var tks: Dictionary = state["tickets"]
	tks[_ticket_key(stadium_id, day)] = {"tier": tier_id, "price": price, "used": false}
	# Prune stale tickets older than 14 days
	for k in tks.keys():
		var parts := str(k).split("@")
		if parts.size() == 2 and parts[1].is_valid_int() and int(parts[1]) < day - 14:
			tks.erase(k)
	state["tickets"] = tks
	save_state()
	return {
		"ok": true,
		"stadium_id": stadium_id,
		"tier": tier_id,
		"price": price,
		"match": schedule_for_day(stadium_id, day),
	}

func is_bangladesh_match(match_info: Dictionary) -> bool:
	return str(match_info.get("home", "")) == "Bangladesh XI" or str(match_info.get("away", "")) == "Bangladesh XI"

func _roll_lucky_lb(stadium_id: String, day: int, tier_id: String, is_bd: bool) -> int:
	# Free fan-raffle bonus (zero real money, zero gambling) — deterministic per matchday.
	var hash_v: int = abs((day * 73) + stadium_id.length() * 19 + tier_id.length() * 7 + (11 if is_bd else 0)) % 10
	var threshold: int = 4 if tier_id == "vip_box" else (3 if tier_id == "club_house" else 2)
	if hash_v < threshold:
		var bonus: int = 2 + (hash_v % 4) + (2 if tier_id == "vip_box" else (1 if is_bd else 0))
		if economy != null:
			var claim_key := "lucky_stadium_%s_%d" % [stadium_id, maxi(0, day)]
			if economy.award_lb(bonus, claim_key, "sports_lucky"):
				state["lucky_lb_total"] = int(state.get("lucky_lb_total", 0)) + bonus
				return bonus
		else:
			state["lucky_lb_total"] = int(state.get("lucky_lb_total", 0)) + bonus
			return bonus
	return 0

func enter_watch_match(stadium_id: String, day: int, support_side: String = "auto") -> Dictionary:
	if not STADIUMS.has(stadium_id):
		return {"ok": false, "reason": "invalid_stadium"}
	if not has_ticket(stadium_id, day):
		return {"ok": false, "reason": "ticket_required"}
	var tks: Dictionary = state["tickets"]
	var tk: Dictionary = tks[_ticket_key(stadium_id, day)]
	var match_info := schedule_for_day(stadium_id, day)
	var first_use := not bool(tk.get("used", false))
	tk["used"] = true
	tks[_ticket_key(stadium_id, day)] = tk
	if first_use:
		state["watched_count"] = int(state.get("watched_count", 0)) + 1
		if bool(match_info.get("is_national", false)):
			state["national_watched"] = int(state.get("national_watched", 0)) + 1
			if economy != null and int(state["national_watched"]) == 1:
				economy.award_lb(5, "first_national_match_watch", "sports")
	var is_cricket := (str(match_info.sport) == "cricket")
	var bd_match := is_bangladesh_match(match_info)
	var chosen_side := "home"
	if bd_match:
		chosen_side = "home" if str(match_info.get("home", "")) == "Bangladesh XI" else "away"
	elif support_side in ["home", "away"]:
		chosen_side = support_side
	var chosen_name := str(match_info.get(chosen_side, match_info.get("home", "Bangladesh XI")))
	spectator = {
		"active": true,
		"stadium_id": stadium_id,
		"day": maxi(1, day),
		"sport": str(match_info.sport),
		"tier": str(tk.get("tier", "gallery")),
		"title": str(match_info.title),
		"title_bn": str(match_info.title_bn),
		"home": str(match_info.get("home", "Home")),
		"away": str(match_info.get("away", "Away")),
		"is_national": bool(match_info.is_national),
		"is_bd_match": bd_match,
		"supported_side": chosen_side,
		"supported_team_name": chosen_name,
		"progress": 0, # cricket overs (0..20) or football minutes (0..90)
		"max_progress": 20 if is_cricket else 90,
		"home_score": 0,
		"home_wkts": 0,
		"away_score": 0,
		"commentary": "ম্যাচ শুরু! সমর্থিত দল: %s — গ্যালারিতে দারুণ উচ্ছ্বাস!" % chosen_name,
		"finished": false,
		"winner_side": "",
		"exit_mood": "",
		"exit_clip_slot": "",
		"lucky_lb": 0,
		"seed": day * 97 + (11 if is_cricket else 23),
	}
	var intro_slot := ""
	var wm_key := str(match_info.get("world_match_key", ""))
	var nm_key := str(match_info.get("national_match_key", ""))
	var intl_slot := str(match_info.get("intl_clip_slot", ""))
	if not wm_key.is_empty():
		intro_slot = "wmatch:" + wm_key
	elif not nm_key.is_empty():
		intro_slot = "smatch:" + nm_key
	elif not intl_slot.is_empty():
		intro_slot = "fb_world:" + intl_slot
	else:
		intro_slot = ("cricket_national_intro" if bool(match_info.is_national) else "cricket_match_intro") if is_cricket else ("football_national_intro" if bool(match_info.is_national) else "football_match_intro")
	spectator["clip_slot"] = intro_slot
	spectator["entry_clip_slot"] = "stadium_enter_gate"
	spectator["venue_alias"] = str(match_info.get("venue_alias", ""))
	spectator["home_code"] = str(match_info.get("home_code", ""))
	spectator["away_code"] = str(match_info.get("away_code", ""))
	save_state()
	return {
		"ok": true,
		"spectator": spectator.duplicate(true),
		"clip_slot": intro_slot,
		"entry_clip_slot": "stadium_enter_gate",
	}

func tick_spectator(step_units: int = 1) -> Dictionary:
	if spectator.is_empty() or not bool(spectator.get("active", false)):
		return {"ok": false, "reason": "not_watching"}
	if bool(spectator.get("finished", false)):
		return {"ok": true, "spectator": spectator.duplicate(true), "clip_slot": "", "exit_clip_slot": str(spectator.get("exit_clip_slot", ""))}
	var units := maxi(1, step_units)
	var is_cricket := (str(spectator.sport) == "cricket")
	var p := mini(int(spectator.max_progress), int(spectator.progress) + units)
	var seed_v := int(spectator.seed) + p * 17
	var clip_slot := ""
	var sound_event := ""
	if is_cricket:
		var added_runs := (seed_v % 9) + 5
		spectator["home_score"] = int(spectator.home_score) + added_runs
		if seed_v % 5 == 0 and int(spectator.home_wkts) < 9:
			spectator["home_wkts"] = int(spectator.home_wkts) + 1
			spectator["commentary"] = "উইকেট! মিরপুরের গ্যালারিতে গর্জন!"
			clip_slot = "cricket_wicket"
			sound_event = "out"
		elif added_runs >= 12:
			spectator["commentary"] = "বিশাল ছক্কা! বল গ্যালারির বাইরে!"
			clip_slot = "cricket_boundary"
			sound_event = "six"
		elif added_runs >= 9:
			spectator["commentary"] = "দুর্দান্ত চার! অসাধারণ ব্যাটিং!"
			clip_slot = "cricket_boundary"
			sound_event = "four"
		else:
			spectator["commentary"] = "সুন্দর ড্রাইভ, ওভারে %d রান!" % added_runs
			clip_slot = "cricket_boundary"
			sound_event = "four" if added_runs >= 7 else ""
		if p >= int(spectator.max_progress):
			spectator["away_score"] = int(spectator.home_score) + (-14 if (seed_v % 3 != 0) else 6)
			spectator["finished"] = true
			clip_slot = "cricket_match_end"
	else:
		var prev_bucket := int(spectator.progress) / 15
		var cur_bucket := p / 15
		if cur_bucket > prev_bucket:
			if seed_v % 3 == 0:
				spectator["home_score"] = int(spectator.home_score) + 1
				spectator["commentary"] = "গোল! গুলিস্তান জাতীয় স্টেডিয়ামে উল্লাস!"
				clip_slot = "football_goal"
				sound_event = "goal"
			elif seed_v % 5 == 0:
				spectator["away_score"] = int(spectator.away_score) + 1
				spectator["commentary"] = "প্রতিপক্ষের কাউন্টার-অ্যাটাক থেকে গোল!"
				clip_slot = "football_goal"
				sound_event = "goal"
			else:
				spectator["commentary"] = "দুর্দান্ত পাসিং ও গোলকিপারের দারুণ সেভ!"
				clip_slot = "football_save"
				sound_event = "save"
		if p >= int(spectator.max_progress):
			spectator["finished"] = true
			clip_slot = "football_match_end"

	if bool(spectator.get("finished", false)):
		var hs := int(spectator.home_score)
		var as_ := int(spectator.away_score)
		var w_side := "draw" if hs == as_ else ("home" if hs > as_ else "away")
		var sup_side := str(spectator.get("supported_side", "home"))
		var sup_name := str(spectator.get("supported_team_name", spectator.get("home", "Bangladesh XI")))
		var mood := "neutral"
		var exit_slot := "stadium_exit_draw"
		sound_event = "draw"
		var end_msg := "ম্যাচ ড্র (%d-%d)! সবাই দুই দলকে করতালি দিয়ে বের হচ্ছে।" % [hs, as_]
		if w_side == sup_side:
			mood = "happy"
			exit_slot = "stadium_exit_happy"
			sound_event = "win"
			end_msg = "%s জিতেছে (%d-%d)! সবাই খুশি মনে উল্লাস করতে করতে বের হচ্ছে!" % [sup_name, hs, as_]
		elif w_side != "draw":
			mood = "sad"
			exit_slot = "stadium_exit_sad"
			sound_event = "lose"
			end_msg = "%s হেরে গেছে (%d-%d)... সবাই মন খারাপ করে বের হচ্ছে।" % [sup_name, hs, as_]
		var lucky := _roll_lucky_lb(str(spectator.stadium_id), int(spectator.get("day", 1)), str(spectator.get("tier", "gallery")), bool(spectator.get("is_bd_match", false)))
		if lucky > 0:
			end_msg += "  🍀 Lucky Fan Bonus: +%d LB!" % lucky
		spectator["winner_side"] = w_side
		spectator["exit_mood"] = mood
		spectator["exit_clip_slot"] = exit_slot
		spectator["lucky_lb"] = lucky
		spectator["commentary"] = end_msg
		save_state()

	spectator["progress"] = p
	spectator["clip_slot"] = clip_slot
	return {
		"ok": true,
		"spectator": spectator.duplicate(true),
		"clip_slot": clip_slot,
		"sound_event": sound_event,
		"exit_clip_slot": str(spectator.get("exit_clip_slot", "")),
		"exit_mood": str(spectator.get("exit_mood", "")),
		"lucky_lb": int(spectator.get("lucky_lb", 0)),
	}

func exit_match_result() -> Dictionary:
	if spectator.is_empty():
		return {}
	return {
		"winner_side": str(spectator.get("winner_side", "")),
		"supported_team_name": str(spectator.get("supported_team_name", "")),
		"exit_mood": str(spectator.get("exit_mood", "")),
		"exit_clip_slot": str(spectator.get("exit_clip_slot", "")),
		"lucky_lb": int(spectator.get("lucky_lb", 0)),
	}

func leave_spectator() -> void:
	spectator.clear()

# --- Club Enrollment, Daily Training & National Team Selection Ladder ---
func clubs_for_sport(sport: String) -> Array:
	return (CLUBS.get(sport, []) as Array).duplicate(true)

func get_club(sport: String, club_id: String) -> Dictionary:
	for c in CLUBS.get(sport, []):
		if str(c.id) == club_id:
			return c.duplicate(true)
	return {}

func career(sport: String) -> Dictionary:
	if sport not in ["cricket", "football"]:
		return {}
	return (state.get(sport, _default_career(sport)) as Dictionary).duplicate(true)

func overall_rating(sport: String) -> int:
	var c := career(sport)
	if c.is_empty():
		return 0
	var st: Dictionary = c.get("stats", {})
	if st.is_empty():
		return 0
	var sum := 0
	for v in st.values():
		sum += int(v)
	return roundi(float(sum) / float(st.size()))

func tier_label_bn(sport: String) -> String:
	var c := career(sport)
	return str(TIER_LABELS_BN.get(str(c.get("tier", "NONE")), ""))

func join_club(sport: String, club_id: String, day: int) -> Dictionary:
	if sport not in ["cricket", "football"]:
		return {"ok": false, "reason": "invalid_sport"}
	var club := get_club(sport, club_id)
	if club.is_empty():
		return {"ok": false, "reason": "club_not_found"}
	var rec: Dictionary = state[sport]
	if str(rec.get("club_id", "")) == club_id:
		return {"ok": false, "reason": "already_member"}
	var fee := int(club.fee)
	if services != null and not services.spend(fee):
		return {"ok": false, "reason": "insufficient_funds", "fee": fee}
	if economy != null and economy.has_method("log_transaction"):
		economy.log_transaction("club_join:" + club_id, fee, "tk")
	rec["club_id"] = club_id
	if str(rec.get("tier", "NONE")) == "NONE":
		rec["tier"] = "ACADEMY"
	rec["last_drill_day"] = day - 1
	rec["drills_today"] = 0
	state[sport] = rec
	if economy != null:
		economy.award_lb(3, "joined_" + sport + "_club", "sports")
	save_state()
	_sync_ul_sports_pack("join", sport, club_id)
	var join_slot := "club_cricket_join" if sport == "cricket" else "club_football_join"
	return {"ok": true, "sport": sport, "club": club, "tier": str(rec.tier), "clip_slot": join_slot}

func _sync_ul_sports_pack(action: String, sport: String, arg1 = "", _arg2 = false) -> void:
	if sports_pack == null:
		return
	var sp = sports_pack
	if sp.career == null:
		return
	match action:
		"join":
			sp.career.join_club(sport, str(arg1))
		"train":
			sp.career.do_training(sport, str(arg1), 0.90)
		"club_match":
			sp.career.record_match_performance(sport, bool(arg1), 2 if bool(arg1) else 1, 1, false)
		"national_match":
			sp.career.record_match_performance(sport, bool(arg1), 3 if bool(arg1) else 1, 1, true)
	sp.save_to_services(services)

func train(sport: String, drill_id: String, day: int) -> Dictionary:
	if sport not in ["cricket", "football"]:
		return {"ok": false, "reason": "invalid_sport"}
	var rec: Dictionary = state[sport]
	if str(rec.get("club_id", "")).is_empty():
		return {"ok": false, "reason": "join_club_first"}
	var drill: Dictionary = {}
	for d in DRILLS[sport]:
		if str(d.id) == drill_id:
			drill = d
			break
	if drill.is_empty():
		return {"ok": false, "reason": "drill_not_found"}
	if int(rec.get("last_drill_day", -1)) != day:
		rec["last_drill_day"] = day
		rec["drills_today"] = 0
	if int(rec.get("drills_today", 0)) >= 2:
		return {"ok": false, "reason": "daily_limit_reached"}
	var cost := int(drill.cost)
	if services != null and not services.spend(cost):
		return {"ok": false, "reason": "insufficient_funds", "cost": cost}
	var club := get_club(sport, str(rec.club_id))
	var boost := float(club.get("boost", 1.0))
	var stat_key := str(drill.stat)
	var st: Dictionary = rec["stats"]
	st[stat_key] = mini(99, int(st.get(stat_key, 25)) + maxi(1, roundi(float(drill.gain) * boost)))
	rec["stats"] = st
	rec["xp"] = int(rec.get("xp", 0)) + int(drill.xp)
	rec["form"] = mini(100, int(rec.get("form", 50)) + 6)
	rec["drills_today"] = int(rec.get("drills_today", 0)) + 1
	var promo := _evaluate_promotion(sport, rec)
	state[sport] = rec
	save_state()
	_sync_ul_sports_pack("train", sport, drill_id)
	var train_slot := "national_team_callup" if promo == "NATIONAL_SQUAD" else ("club_cricket_train" if sport == "cricket" else "club_football_train")
	return {
		"ok": true,
		"sport": sport,
		"drill": drill_id,
		"stat": stat_key,
		"new_stat": int(st[stat_key]),
		"overall": overall_rating(sport),
		"tier": str(rec.tier),
		"promotion": promo,
		"clip_slot": train_slot,
	}

func _evaluate_promotion(sport: String, rec: Dictionary) -> String:
	var ovr := overall_rating(sport)
	var xp := int(rec.get("xp", 0))
	var matches := int(rec.get("club_matches", 0))
	var form := int(rec.get("form", 50))
	var cur := str(rec.get("tier", "NONE"))
	var next := cur

	if cur == "ACADEMY" and (ovr >= 36 or xp >= 45):
		next = "YOUTH_XI"
	if next == "YOUTH_XI" and (ovr >= 46 or matches >= 1) and xp >= 75:
		next = "CLUB_RESERVE"
	if next == "CLUB_RESERVE" and ovr >= 55 and matches >= 2:
		next = "CLUB_FIRST_XI"
	if next == "CLUB_FIRST_XI" and ovr >= 64 and matches >= 3:
		next = "CLUB_CAPTAIN"
	if next == "CLUB_CAPTAIN" and ovr >= 72 and form >= 60 and matches >= 4:
		next = "NATIONAL_SQUAD"
		rec["national_called_up"] = true
		if economy != null:
			economy.award_lb(20, "national_callup_" + sport, "sports_milestone")
		if social_feed != null and social_feed.has_method("post"):
			social_feed.post(0, "অবিশ্বাস্য খবর! বাংলাদেশ জাতীয় %s দলে ডাক পেয়েছি!" % ("ক্রিকেট" if sport == "cricket" else "ফুটবল"), "public")
	if next == "NATIONAL_SQUAD" and ovr >= 82 and int(rec.get("national_caps", 0)) >= 2:
		next = "NATIONAL_XI"
		if economy != null:
			economy.award_lb(30, "national_xi_" + sport, "sports_milestone")
	if next != cur:
		rec["tier"] = next
		return next
	return ""

func play_club_match(sport: String, day: int) -> Dictionary:
	if sport not in ["cricket", "football"]:
		return {"ok": false, "reason": "invalid_sport"}
	var rec: Dictionary = state[sport]
	if str(rec.get("club_id", "")).is_empty():
		return {"ok": false, "reason": "join_club_first"}
	var ovr := overall_rating(sport)
	var form := int(rec.get("form", 50))
	var score_roll := (ovr + form + (day * 13) % 25)
	var won := (score_roll >= 90)
	rec["club_matches"] = int(rec.get("club_matches", 0)) + 1
	if won:
		rec["club_wins"] = int(rec.get("club_wins", 0)) + 1
	rec["last_match_day"] = day
	rec["xp"] = int(rec.get("xp", 0)) + (42 if won else 24)
	rec["form"] = clampi(form + (8 if won else -2), 20, 100)
	var st: Dictionary = rec["stats"]
	var perf := ""
	if sport == "cricket":
		var runs_scored := 18 + (score_roll % 58) + (15 if won else 0)
		var wkts := 1 if score_roll % 3 == 0 else (2 if won else 0)
		rec["runs"] = int(rec.get("runs", 0)) + runs_scored
		rec["wickets"] = int(rec.get("wickets", 0)) + wkts
		st["batting"] = mini(99, int(st["batting"]) + (2 if won else 1))
		st["bowling"] = mini(99, int(st["bowling"]) + (1 if wkts > 0 else 0))
		perf = "%d runs, %d wkt" % [runs_scored, wkts]
	else:
		var goals_scored := 1 + (1 if score_roll >= 115 else 0) if won else (1 if score_roll % 2 == 0 else 0)
		var ast := 1 if score_roll % 3 != 1 else 0
		rec["goals"] = int(rec.get("goals", 0)) + goals_scored
		rec["assists"] = int(rec.get("assists", 0)) + ast
		st["shooting"] = mini(99, int(st["shooting"]) + (2 if goals_scored > 0 else 1))
		st["passing"] = mini(99, int(st["passing"]) + (1 if ast > 0 else 0))
		perf = "%d goal, %d assist" % [goals_scored, ast]
	rec["stats"] = st
	var reward_tk := 650 if won else 300
	if services != null:
		services.earn(reward_tk)
	var promo := _evaluate_promotion(sport, rec)
	state[sport] = rec
	save_state()
	_sync_ul_sports_pack("club_match", sport, won)
	var club_slot := "national_team_callup" if promo == "NATIONAL_SQUAD" else ("club_cricket_match" if sport == "cricket" else "club_football_match")
	return {
		"ok": true,
		"sport": sport,
		"won": won,
		"performance": perf,
		"reward_tk": reward_tk,
		"overall": overall_rating(sport),
		"tier": str(rec.tier),
		"promotion": promo,
		"national_called_up": bool(rec.get("national_called_up", false)),
		"clip_slot": club_slot,
	}

func play_national_match(sport: String, day: int) -> Dictionary:
	if sport not in ["cricket", "football"]:
		return {"ok": false, "reason": "invalid_sport"}
	var rec: Dictionary = state[sport]
	if not bool(rec.get("national_called_up", false)):
		return {"ok": false, "reason": "not_selected_yet"}
	var ovr := overall_rating(sport)
	var form := int(rec.get("form", 50))
	var won := ((ovr + form + (day * 7) % 20) >= 132)
	rec["national_caps"] = int(rec.get("national_caps", 0)) + 1
	if won:
		rec["national_wins"] = int(rec.get("national_wins", 0)) + 1
	rec["xp"] = int(rec.get("xp", 0)) + (65 if won else 35)
	rec["form"] = clampi(form + (7 if won else -1), 30, 100)
	var fee_tk := 3500 if won else 1800
	if services != null:
		services.earn(fee_tk)
	var promo := _evaluate_promotion(sport, rec)
	if economy != null and int(rec["national_caps"]) == 1:
		economy.award_lb(15, "national_debut_" + sport, "sports_milestone")
	state[sport] = rec
	save_state()
	_sync_ul_sports_pack("national_match", sport, won)
	var nat_slot := "national_match_debut" if int(rec["national_caps"]) == 1 else ("cricket_national_intro" if sport == "cricket" else "football_national_intro")
	return {
		"ok": true,
		"sport": sport,
		"won": won,
		"fee_tk": fee_tk,
		"caps": int(rec["national_caps"]),
		"tier": str(rec.tier),
		"promotion": promo,
		"clip_slot": nat_slot,
	}

func advance_day(current_day: int) -> void:
	for sp in ["cricket", "football"]:
		var rec: Dictionary = state[sp]
		if int(rec.get("last_drill_day", -1)) != current_day:
			rec["drills_today"] = 0
		if not str(rec.get("club_id", "")).is_empty() and current_day - int(rec.get("last_match_day", current_day)) >= 6:
			rec["form"] = maxi(25, int(rec.get("form", 50)) - 2)
		state[sp] = rec
	save_state()
