extends RefCounted
## Club -> Starting XI -> Captain -> National Team Career Progression System
## for URBAN LEGACY (Phases T & U — Football & Cricket).
## Works standalone OR syncs cleanly with an existing host club system via to_dict()/from_dict().

const Teams := preload("res://scripts/ul_sports/sports_teams.gd")

signal career_updated(sport: String, stage: String)
signal promoted(sport: String, new_stage: String, message_bn: String)

enum Stage {
	TRIAL = 0,       # ট্রায়াল / একাডেমি
	RESERVE = 1,     # রিজার্ভ দল
	SQUAD = 2,       # মূল দলের স্কোয়াড
	STARTER = 3,     # স্টার্টিং ইলেভেন
	CAPTAIN = 4,     # ক্লাব অধিনায়ক
	NATIONAL = 5,    # জাতীয় দল (Bengal Tigers!)
}

const STAGE_NAMES_EN := ["Trial", "Reserve", "First Team Squad", "Starting XI", "Club Captain", "National Team"]
const STAGE_NAMES_BN := [
	"ট্রায়াল / একাডেমি",
	"রিজার্ভ দল",
	"মূল ক্লাব স্কোয়াড",
	"স্টার্টিং ইলেভেন",
	"ক্লাব অধিনায়ক",
	"জাতীয় দল (বেঙ্গল টাইগার্স)",
]

const THRESHOLDS := {
	"reserve": {"rating": 58, "sessions": 2},
	"squad": {"rating": 66, "sessions": 4, "matches": 1},
	"starter": {"rating": 74, "sessions": 6, "matches": 3},
	"captain": {"rating": 82, "sessions": 9, "matches": 5, "wins": 3},
	"national": {"rating": 88, "sessions": 12, "matches": 8, "wins": 5},
}

const TRAINING_DRILLS := {
	"football": [
		{"id": "sprint", "name_bn": "স্প্রিন্ট ও স্ট্যামিনা", "stat": "pace", "gain": 3, "rating_gain": 2.4},
		{"id": "shooting", "name_bn": "কার্ল ও ফিনিশিং শট", "stat": "shooting", "gain": 4, "rating_gain": 3.0},
		{"id": "passing", "name_bn": "পাসিং ও ভিশন", "stat": "passing", "gain": 3, "rating_gain": 2.5},
		{"id": "tackle", "name_bn": "ডিফেন্স ও ট্যাকল", "stat": "defense", "gain": 3, "rating_gain": 2.2},
	],
	"cricket": [
		{"id": "batting_nets", "name_bn": "নেট ব্যাটিং ও টাইমিং", "stat": "batting", "gain": 4, "rating_gain": 3.0},
		{"id": "power_hit", "name_bn": "পাওয়ার হিটিং (৬ ও ৪)", "stat": "power", "gain": 3, "rating_gain": 2.6},
		{"id": "bowling_nets", "name_bn": "ইয়র্কার ও সুইং বোলিং", "stat": "bowling", "gain": 4, "rating_gain": 2.8},
		{"id": "fielding", "name_bn": "ফিল্ডিং ও ক্যাচিং", "stat": "fielding", "gain": 3, "rating_gain": 2.2},
	],
}

var careers: Dictionary = {}

func _init() -> void:
	reset_all()

func reset_all() -> void:
	careers = {
		"football": {
			"club_id": "mirpur_royals",
			"national_id": "bd_national_football",
			"home_stadium": "gulistan_national_football",
			"stage": Stage.TRIAL,
			"rating": 52.0,
			"form": 60.0,
			"sessions": 0,
			"matches": 0,
			"wins": 0,
			"goals_or_runs": 0,
			"wickets_or_assists": 0,
			"national_caps": 0,
			"stats": {"pace": 54, "shooting": 52, "passing": 53, "defense": 50},
		},
		"cricket": {
			"club_id": "mirpur_kings_xi",
			"national_id": "bd_national_cricket",
			"home_stadium": "mirpur_shere_bangla",
			"stage": Stage.TRIAL,
			"rating": 52.0,
			"form": 60.0,
			"sessions": 0,
			"matches": 0,
			"wins": 0,
			"goals_or_runs": 0,
			"wickets_or_assists": 0,
			"national_caps": 0,
			"stats": {"batting": 53, "power": 51, "bowling": 52, "fielding": 54},
		},
	}

func join_club(sport: String, club_id: String) -> bool:
	if not careers.has(sport):
		return false
	var c: Dictionary = careers[sport]
	c.club_id = club_id
	career_updated.emit(sport, stage_name_en(sport))
	return true

func do_training(sport: String, drill_id: String, quality: float = 0.85) -> Dictionary:
	if not careers.has(sport):
		return {"ok": false, "reason": "unknown_sport"}
	var q := clampf(quality, 0.25, 1.25)
	var drill := {}
	for d in TRAINING_DRILLS[sport]:
		if d.id == drill_id:
			drill = d
			break
	if drill.is_empty():
		return {"ok": false, "reason": "unknown_drill"}

	var c: Dictionary = careers[sport]
	c.sessions = int(c.sessions) + 1
	var stat_key := str(drill.stat)
	var stat_gain := int(round(float(drill.gain) * q))
	c.stats[stat_key] = mini(99, int(c.stats.get(stat_key, 50)) + maxi(1, stat_gain))
	c.rating = minf(99.0, float(c.rating) + float(drill.rating_gain) * q)
	c.form = minf(100.0, float(c.form) + 6.0 * q)

	var promo := _evaluate_promotion(sport)
	career_updated.emit(sport, stage_name_en(sport))
	return {
		"ok": true,
		"sport": sport,
		"drill": drill_id,
		"rating": snappedf(float(c.rating), 0.1),
		"sessions": int(c.sessions),
		"promoted": promo.promoted,
		"new_stage": promo.stage_bn,
	}

func record_match_performance(sport: String, won: bool, primary_stat: int = 0, secondary_stat: int = 0, is_national_match: bool = false) -> Dictionary:
	if not careers.has(sport):
		return {"ok": false, "reason": "unknown_sport"}
	var c: Dictionary = careers[sport]
	c.matches = int(c.matches) + 1
	if won:
		c.wins = int(c.wins) + 1
	c.goals_or_runs = int(c.goals_or_runs) + maxi(0, primary_stat)
	c.wickets_or_assists = int(c.wickets_or_assists) + maxi(0, secondary_stat)
	if is_national_match:
		c.national_caps = int(c.national_caps) + 1

	var boost := (2.6 if won else 0.9) + minf(3.0, float(maxi(0, primary_stat)) * (0.8 if sport == "football" else 0.08)) + float(maxi(0, secondary_stat)) * 0.45
	c.rating = minf(99.0, float(c.rating) + boost)
	c.form = clampf(float(c.form) + (8.0 if won else -3.0), 30.0, 100.0)

	var promo := _evaluate_promotion(sport)
	career_updated.emit(sport, stage_name_en(sport))
	return {
		"ok": true,
		"sport": sport,
		"won": won,
		"rating": snappedf(float(c.rating), 0.1),
		"stage": int(c.stage),
		"stage_bn": stage_name_bn(sport),
		"promoted": promo.promoted,
		"reward_tk": promo.reward_tk,
		"reward_lb": promo.reward_lb,
	}

func _evaluate_promotion(sport: String) -> Dictionary:
	var c: Dictionary = careers[sport]
	var cur := int(c.stage)
	var r := float(c.rating)
	var s := int(c.sessions)
	var m := int(c.matches)
	var w := int(c.wins)

	var target_stage := cur
	if cur < Stage.NATIONAL and r >= THRESHOLDS.national.rating and s >= THRESHOLDS.national.sessions and m >= THRESHOLDS.national.matches and w >= THRESHOLDS.national.wins:
		target_stage = Stage.NATIONAL
	elif cur < Stage.CAPTAIN and r >= THRESHOLDS.captain.rating and s >= THRESHOLDS.captain.sessions and m >= THRESHOLDS.captain.matches and w >= THRESHOLDS.captain.wins:
		target_stage = Stage.CAPTAIN
	elif cur < Stage.STARTER and r >= THRESHOLDS.starter.rating and s >= THRESHOLDS.starter.sessions and m >= THRESHOLDS.starter.matches:
		target_stage = Stage.STARTER
	elif cur < Stage.SQUAD and r >= THRESHOLDS.squad.rating and s >= THRESHOLDS.squad.sessions and m >= THRESHOLDS.squad.matches:
		target_stage = Stage.SQUAD
	elif cur < Stage.RESERVE and r >= THRESHOLDS.reserve.rating and s >= THRESHOLDS.reserve.sessions:
		target_stage = Stage.RESERVE

	if target_stage > cur:
		c.stage = target_stage
		var msg := "অভিনন্দন! %s-এ উন্নীত: %s" % [("ফুটবল" if sport == "football" else "ক্রিকেট"), STAGE_NAMES_BN[target_stage]]
		var r_tk := 15000 if target_stage == Stage.NATIONAL else (5000 if target_stage == Stage.CAPTAIN else 2000)
		var r_lb := 5 if target_stage == Stage.NATIONAL else (2 if target_stage == Stage.CAPTAIN else 1)
		promoted.emit(sport, STAGE_NAMES_EN[target_stage], msg)
		return {"promoted": true, "stage": target_stage, "stage_bn": STAGE_NAMES_BN[target_stage], "message_bn": msg, "reward_tk": r_tk, "reward_lb": r_lb}
	return {"promoted": false, "stage": cur, "stage_bn": STAGE_NAMES_BN[cur], "message_bn": "", "reward_tk": 0, "reward_lb": 0}

func is_national_selected(sport: String) -> bool:
	return careers.has(sport) and int(careers[sport].stage) >= Stage.NATIONAL

func stage_name_en(sport: String) -> String:
	if not careers.has(sport):
		return "Unknown"
	return STAGE_NAMES_EN[clampi(int(careers[sport].stage), 0, STAGE_NAMES_EN.size() - 1)]

func stage_name_bn(sport: String) -> String:
	if not careers.has(sport):
		return "অজানা"
	return STAGE_NAMES_BN[clampi(int(careers[sport].stage), 0, STAGE_NAMES_BN.size() - 1)]

func summary(sport: String) -> Dictionary:
	if not careers.has(sport):
		return {}
	var c: Dictionary = careers[sport].duplicate(true)
	c["stage_en"] = stage_name_en(sport)
	c["stage_bn"] = stage_name_bn(sport)
	c["national_selected"] = is_national_selected(sport)
	return c

func to_dict() -> Dictionary:
	return {"version": 1, "careers": careers.duplicate(true)}

func from_dict(data: Dictionary) -> void:
	if data.is_empty():
		return
	var raw = data.get("careers", {})
	if raw is Dictionary:
		for k in ["football", "cricket"]:
			if raw.has(k) and raw[k] is Dictionary:
				careers[k] = raw[k].duplicate(true)
