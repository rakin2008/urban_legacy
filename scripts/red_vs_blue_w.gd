extends RefCounted
## URBAN LEGACY — RED VS BLUE: ORIGIN STORY Campaign Manager.
## Integrates res://urban_cast/CastDatabase.gd (ULC_01..ULC_17),
## res://story/rvb_cast_profiles.json (29 chars: 12 original Blue [9 boys + 3 girls] + 17 Red Pack),
## and res://story/campaign_rvb_runtime.json (8 chapters x 12 = 96 action missions, zero puzzles).
## Special roles: ULC_12 (Pixel) RAN hostel roommate ally; ULC_16 (Anchor) undercover detective for Blue; ULC_17 (Chota) joins Blue in Chapter 8.
## Uses separate save flag "rvb_campaign_v1" so legacy story09 & w_campaign_v1 remain intact.
## Strictly fictional, non-graphic arcade storytelling.

const CastDatabase = preload("res://urban_cast/CastDatabase.gd")
const PROFILES_PATH := "res://story/rvb_cast_profiles.json"
const CAMPAIGN_PATH := "res://story/campaign_rvb_runtime.json"
const SIDE_MISSIONS_PATH := "res://story/side_missions_map.json"
const SAVE_KEY := "rvb_campaign_v1"

var cast_db := CastDatabase.new()
var profiles: Dictionary = {}
var campaign: Dictionary = {}
var side_data: Dictionary = {}
var services
var economy
var cleared_missions: Dictionary = {}
var cleared_side_missions: Dictionary = {}
var active_mission_id: String = ""

func bind(services_adapter, economy_adapter = null) -> void:
	services = services_adapter
	economy = economy_adapter
	load_state()

func load_data() -> bool:
	if cast_db.load_database() != OK:
		return false
	if not FileAccess.file_exists(PROFILES_PATH) or not FileAccess.file_exists(CAMPAIGN_PATH):
		return false
	var p_parsed = JSON.parse_string(FileAccess.get_file_as_string(PROFILES_PATH))
	var c_parsed = JSON.parse_string(FileAccess.get_file_as_string(CAMPAIGN_PATH))
	if not (p_parsed is Dictionary) or not (c_parsed is Dictionary):
		return false
	profiles = p_parsed
	campaign = c_parsed
	if FileAccess.file_exists(SIDE_MISSIONS_PATH):
		var s_parsed = JSON.parse_string(FileAccess.get_file_as_string(SIDE_MISSIONS_PATH))
		if s_parsed is Dictionary:
			side_data = s_parsed
	return true

func load_state() -> void:
	cleared_missions.clear()
	cleared_side_missions.clear()
	active_mission_id = ""
	if services == null:
		return
	var raw = services.read_flag(SAVE_KEY, {})
	if raw is Dictionary:
		var clr = raw.get("cleared", {})
		if clr is Dictionary:
			cleared_missions = clr.duplicate(true)
		var sclr = raw.get("cleared_side", {})
		if sclr is Dictionary:
			cleared_side_missions = sclr.duplicate(true)
		active_mission_id = str(raw.get("active", ""))
		if bool(cleared_missions.get(active_mission_id, false)) or (not campaign.is_empty() and get_mission(active_mission_id).is_empty()):
			active_mission_id = ""

func save_state() -> void:
	if services == null:
		return
	services.set_flag(SAVE_KEY, {
		"version": 2,
		"cleared": cleared_missions.duplicate(true),
		"cleared_side": cleared_side_missions.duplicate(true),
		"active": active_mission_id,
	})

func roster_for_team(team: String) -> Array:
	var out: Array = []
	for row in profiles.get("characters", []):
		if row is Dictionary and str(row.get("team", "")) == team:
			out.append(row.duplicate(true))
	return out

func roster_for_final_team(team: String) -> Array:
	var out: Array = []
	for row in profiles.get("characters", []):
		if not (row is Dictionary):
			continue
		var ft := str(row.get("final_team", row.get("team", "")))
		if ft == team:
			out.append(row.duplicate(true))
	return out

func get_profile(char_id: String) -> Dictionary:
	for row in profiles.get("characters", []):
		if row is Dictionary and str(row.get("id", "")) == char_id:
			return row.duplicate(true)
	return {}

func chapters() -> Array:
	return campaign.get("chapters", []).duplicate(true)

func get_mission(mission_id: String) -> Dictionary:
	for ch in campaign.get("chapters", []):
		if not (ch is Dictionary):
			continue
		for m in ch.get("missions", []):
			if m is Dictionary and str(m.get("id", "")) == mission_id:
				return m.duplicate(true)
	return {}

# Resume an unfinished selection, otherwise use the first gap in catalog order.
func current_main_mission() -> Dictionary:
	var first: Dictionary = {}
	for chapter in campaign.get("chapters", []):
		for m in chapter.get("missions", []):
			var key := str(m.get("id", ""))
			if key.is_empty() or bool(cleared_missions.get(key, false)):
				continue
			if key == active_mission_id:
				return m.duplicate(true)
			if first.is_empty():
				first = m
	return first.duplicate(true)

func start_mission(mission_id: String) -> Dictionary:
	var m := get_mission(mission_id)
	if m.is_empty():
		return {"ok": false, "reason": "not_found"}
	if bool(cleared_missions.get(mission_id, false)):
		return {"ok": false, "reason": "already_cleared"}
	active_mission_id = mission_id
	save_state()
	return {"ok": true, "mission": m}

func complete_mission(mission_id: String) -> Dictionary:
	var m := get_mission(mission_id)
	if m.is_empty():
		return {"ok": false, "reason": "not_found"}
	var already_cleared := bool(cleared_missions.get(mission_id, false))
	cleared_missions[mission_id] = true
	if active_mission_id == mission_id:
		active_mission_id = ""
	var rw: Dictionary = m.get("reward", {})
	var paid_tk := 0
	var paid_lb := 0
	if not already_cleared:
		paid_tk = maxi(0, int(rw.get("tk", 0)))
		paid_lb = maxi(0, int(rw.get("lb", 0)))
		if services != null and paid_tk > 0:
			services.earn(paid_tk)
		if economy != null and paid_lb > 0:
			economy.award_lb(paid_lb, "rvb_" + mission_id, "rvb_campaign")
	save_state()
	return {
		"ok": true,
		"mission_id": mission_id,
		"duplicate": already_cleared,
		"tk_awarded": paid_tk,
		"lb_awarded": paid_lb,
	}

func side_point(sm:Dictionary)->Vector2:
	# Shared entrances for the pier/island stages, including the off-map finale.
	# The rail concourse sits apart from venue 20 at the same station.
	match str(sm.get("venue_id","")):
		"teknaf_pier":return Vector2(-2300,6900)
		"saint_martin_island":return Vector2(-2460,7410)
		"dhaka_central":return Vector2(-350,-250)
	var pos:Array=sm["spawn_pos"]
	return Vector2(pos[0],pos[2])

func side_missions() -> Array:
	return side_data.get("missions", []).duplicate(true)

func side_missions_at_venue(venue_id: int) -> Array:
	var out: Array = []
	for sm in side_data.get("missions", []):
		if sm is Dictionary:
			var vid = sm.get("venue_id", null)
			if (vid is int or vid is float) and int(vid) == venue_id:
				out.append(sm.duplicate(true))
	return out

func complete_side_mission(side_id: String) -> Dictionary:
	for sm in side_data.get("missions", []):
		if sm is Dictionary and str(sm.get("id", "")) == side_id:
			var already := bool(cleared_side_missions.get(side_id, false))
			cleared_side_missions[side_id] = true
			var rw: Dictionary = sm.get("reward", {})
			var paid_tk := 0
			var paid_lb := 0
			if not already:
				paid_tk = maxi(0, int(rw.get("tk", 0)))
				paid_lb = maxi(0, int(rw.get("lb", 0)))
				if services != null and paid_tk > 0:
					services.earn(paid_tk)
				if economy != null and paid_lb > 0:
					economy.award_lb(paid_lb, "side_" + side_id, "side_mission")
			save_state()
			return {"ok": true, "side_id": side_id, "duplicate": already, "tk_awarded": paid_tk, "lb_awarded": paid_lb}
	return {"ok": false, "reason": "not_found"}

func progress_summary() -> Dictionary:
	var total := int(campaign.get("total_missions", 0))
	var side_total := int(side_data.get("total_side_missions", 0))
	return {
		"main_cleared": cleared_missions.size(),
		"main_total": total,
		"side_cleared": cleared_side_missions.size(),
		"side_total": side_total,
		"active": active_mission_id,
		"blue_count": roster_for_team("blue").size(),
		"red_count": roster_for_team("red").size(),
	}
