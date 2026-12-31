extends RefCounted
## Phase W Campaign Manager — loads the 54 playable Bengali missions and canonical
## Factions/Bosses/Captains/Area Rivals registry without touching legacy story09.
## Persists under separate versioned namespace "w_campaign_v1" via services11.

signal state_changed(mission_id: String, new_state: String)
signal objective_updated(mission_id: String, index: int, progress: int, required: int)
signal reward_granted(mission_id: String, reward: Dictionary)

const SAVE_KEY := "w_campaign_v1"
const SAVE_VERSION := 1
const RUNTIME_PATH := "res://story/campaign_w_runtime.json"
const FACTIONS_PATH := "res://story/factions_bosses_w.json"

const STATE_LOCKED := "LOCKED"
const STATE_AVAILABLE := "AVAILABLE"
const STATE_INTRO := "INTRO"
const STATE_ACTIVE := "ACTIVE"
const STATE_ENCOUNTER := "ENCOUNTER"
const STATE_OUTRO := "OUTRO"
const STATE_CLEARED := "CLEARED"

var services = null
var economy = null

var loaded := false
var runtime_data: Dictionary = {}
var factions_data: Dictionary = {}
var chapters: Array = []
var missions_by_id: Dictionary = {}
var missions_by_chapter: Dictionary = {}
var mission_order: Array = []
var factions_by_id: Dictionary = {}
var captains_by_id: Dictionary = {}
var area_rivals_by_key: Dictionary = {}
var bosses_by_id: Dictionary = {}
var boss_aliases: Dictionary = {}
var squad_templates: Dictionary = {}

# Persistent state (mirrored into services11 flag SAVE_KEY)
var active_mission_id := ""
var active_state := STATE_AVAILABLE
var objective_progress: Array = []
var cleared_missions: Dictionary = {}
var rewards_claimed: Dictionary = {}
var area_boss_cleared: Dictionary = {}
var area_rewards_claimed: Dictionary = {}
var factions_rep: Dictionary = {}
var branch_choices: Dictionary = {}
var unlocked_gadgets: Array = []
var rail_arrived_coxs := false
var ship_ticket_outbound := false
var ship_ticket_return := false
var last_error := ""
var _failed_requires_retry: Dictionary = {}

func bind(services_adapter, economy_module = null) -> void:
	services = services_adapter
	economy = economy_module
	if economy == null and services != null and is_instance_valid(services.world):
		if "economy_j" in services.world:
			economy = services.world.economy_j
	if not loaded:
		load_data()
	load_state()

func _read_json(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		last_error = "Missing file: " + path
		return {}
	var raw := FileAccess.get_file_as_string(path)
	if raw.is_empty():
		last_error = "Empty file: " + path
		return {}
	var parsed = JSON.parse_string(raw)
	if not (parsed is Dictionary):
		last_error = "Invalid JSON object in: " + path
		return {}
	return parsed

func load_data() -> bool:
	last_error = ""
	runtime_data = _read_json(RUNTIME_PATH)
	factions_data = _read_json(FACTIONS_PATH)
	chapters.clear()
	missions_by_id.clear()
	missions_by_chapter.clear()
	mission_order.clear()
	factions_by_id.clear()
	captains_by_id.clear()
	area_rivals_by_key.clear()
	bosses_by_id.clear()
	boss_aliases.clear()
	squad_templates.clear()

	if runtime_data.is_empty() or factions_data.is_empty():
		loaded = false
		return false

	# Index factions & bosses
	var raw_aliases = factions_data.get("boss_aliases", {})
	if raw_aliases is Dictionary:
		boss_aliases = raw_aliases.duplicate(true)
	var raw_templates = factions_data.get("squad_templates", {})
	if raw_templates is Dictionary:
		squad_templates = raw_templates.duplicate(true)
	var raw_bosses = factions_data.get("bosses", {})
	if raw_bosses is Dictionary:
		for bid in raw_bosses.keys():
			bosses_by_id[str(bid)] = raw_bosses[bid].duplicate(true)
	for fac in factions_data.get("chapter_factions", []):
		if fac is Dictionary and fac.has("id"):
			var fid := str(fac.id)
			factions_by_id[fid] = fac.duplicate(true)
			if not factions_rep.has(fid):
				factions_rep[fid] = 0
	for cap in factions_data.get("regional_captains", []):
		if cap is Dictionary and cap.has("id"):
			captains_by_id[str(cap.id)] = cap.duplicate(true)
	for rival in factions_data.get("area_rivals", []):
		if rival is Dictionary and rival.has("id"):
			var rival_copy: Dictionary = rival.duplicate(true)
			area_rivals_by_key[str(rival.id)] = rival_copy
			if rival.has("seen_key"):
				area_rivals_by_key[str(rival.seen_key)] = rival_copy.duplicate(true)
			if rival.has("boss_id") and not str(rival.boss_id).is_empty():
				area_rivals_by_key[str(rival.boss_id)] = rival_copy.duplicate(true)

	# Index chapters & 54 missions
	for ch in runtime_data.get("chapters", []):
		if not (ch is Dictionary):
			continue
		var ch_idx := int(ch.get("index", 1))
		chapters.append(ch.duplicate(true))
		var ch_list: Array = []
		for m in ch.get("missions", []):
			if not (m is Dictionary) or not m.has("id"):
				continue
			var mid := str(m.id)
			var copy: Dictionary = m.duplicate(true)
			missions_by_id[mid] = copy
			ch_list.append(copy)
			mission_order.append(mid)
		missions_by_chapter[ch_idx] = ch_list

	loaded = missions_by_id.size() > 0 and bosses_by_id.size() > 0
	return loaded

func _ready_services() -> bool:
	return services != null and is_instance_valid(services.world)

func get_mission(id: String) -> Dictionary:
	return missions_by_id.get(id, {}).duplicate(true)

func get_chapter_missions(ch: int) -> Array:
	var src: Array = missions_by_chapter.get(ch, [])
	var out: Array = []
	for m in src:
		out.append(m.duplicate(true))
	return out

func get_boss(boss_id: String) -> Dictionary:
	var key := str(boss_aliases.get(boss_id, boss_id))
	if bosses_by_id.has(key):
		return bosses_by_id[key].duplicate(true)
	# Also resolve by area rival key or captain id
	var rival := get_area_rival(boss_id)
	if not rival.is_empty():
		var rbid := str(rival.get("boss_id", ""))
		var rkey := str(boss_aliases.get(rbid, rbid))
		if bosses_by_id.has(rkey):
			return bosses_by_id[rkey].duplicate(true)
	if captains_by_id.has(boss_id):
		var cbid := str(captains_by_id[boss_id].get("boss_id", ""))
		var ckey := str(boss_aliases.get(cbid, cbid))
		if bosses_by_id.has(ckey):
			return bosses_by_id[ckey].duplicate(true)
	return {}

func get_faction(faction_id: String) -> Dictionary:
	return factions_by_id.get(faction_id, {}).duplicate(true)

func get_area_rival(area_key: String) -> Dictionary:
	return area_rivals_by_key.get(area_key, {}).duplicate(true)

func get_regional_captains() -> Array:
	var out: Array = []
	for row in factions_data.get("regional_captains", []):
		if row is Dictionary:
			var item: Dictionary = row.duplicate(true)
			var fid := str(item.get("faction_id", ""))
			item["rep"] = int(factions_rep.get(fid, 0))
			out.append(item)
	return out

func get_area_rivals() -> Array:
	var out: Array = []
	for row in factions_data.get("area_rivals", []):
		if row is Dictionary:
			var item: Dictionary = row.duplicate(true)
			item["cleared"] = bool(area_boss_cleared.get(str(item.get("id", "")), false))
			out.append(item)
	return out

func get_squad_template(template_id: String) -> Dictionary:
	return squad_templates.get(template_id, {
		"id": template_id, "name_bn": "প্রতিদ্বন্দ্বী", "role_bn": "সাধারণ প্রতিদ্বন্দ্বী",
		"max_hp": 45, "max_shield": 10, "attack_power": 7, "attack_cooldown_s": 2.5,
		"move_speed": 4.0, "behavior": "rusher",
	}).duplicate(true)

func is_available(id: String) -> bool:
	if not missions_by_id.has(id):
		return false
	if cleared_missions.get(id, false):
		return true # Replays remain available
	var idx := mission_order.find(id)
	if idx <= 0:
		return true # First mission w01_01 always open
	var prev_id := str(mission_order[idx - 1])
	return bool(cleared_missions.get(prev_id, false))

func get_state(id: String) -> String:
	if not missions_by_id.has(id):
		return STATE_LOCKED
	if active_mission_id == id:
		return active_state
	if bool(cleared_missions.get(id, false)):
		return STATE_CLEARED
	return STATE_AVAILABLE if is_available(id) else STATE_LOCKED

func _reset_objectives(m: Dictionary) -> void:
	objective_progress.clear()
	for obj in m.get("objectives", []):
		objective_progress.append({
			"kind": str(obj.get("kind", "")),
			"target": str(obj.get("target", "")),
			"count": maxi(1, int(obj.get("count", 1))),
			"progress": 0,
			"label_bn": str(obj.get("label_bn", "")),
			"done": false,
		})

func start_mission(id: String) -> bool:
	if not is_available(id):
		return false
	var m: Dictionary = missions_by_id[id]
	_failed_requires_retry.erase(id)
	active_mission_id = id
	active_state = STATE_INTRO
	_reset_objectives(m)
	state_changed.emit(id, active_state)
	save_state()
	return true

func begin_objectives(id: String = "") -> bool:
	var target_id := active_mission_id if id.is_empty() else id
	if target_id.is_empty() or target_id != active_mission_id:
		return false
	if active_state == STATE_INTRO:
		active_state = STATE_ACTIVE
		state_changed.emit(active_mission_id, active_state)
		save_state()
		return true
	return active_state in [STATE_ACTIVE, STATE_ENCOUNTER]

func _all_non_encounter_done() -> bool:
	for obj in objective_progress:
		if not bool(obj.done) and not (str(obj.kind) in ["win_encounter", "defeat_boss"]):
			return false
	return true

func _all_objectives_done() -> bool:
	for obj in objective_progress:
		if not bool(obj.done):
			return false
	return true

func advance_objective(kind: String, target: String = "", amount: int = 1) -> bool:
	if active_mission_id.is_empty() or amount <= 0:
		return false
	if active_state == STATE_INTRO:
		active_state = STATE_ACTIVE
	if not (active_state in [STATE_ACTIVE, STATE_ENCOUNTER]):
		return false

	# Track Saint Martin boat-only flags accurately
	if kind == "rail_travel" and target == "coxs_bazar":
		rail_arrived_coxs = true
	elif kind == "buy_ship_ticket":
		if target == "return_saint_martin":
			ship_ticket_return = true
		else:
			ship_ticket_outbound = true

	var progressed := false
	for i in objective_progress.size():
		var obj: Dictionary = objective_progress[i]
		if bool(obj.done):
			continue
		var kind_match: bool = str(obj.kind) == kind
		var target_match: bool = target.is_empty() or str(obj.target).is_empty() or str(obj.target) == target
		if kind_match and target_match:
			obj["progress"] = mini(int(obj.count), int(obj.progress) + amount)
			obj["done"] = int(obj["progress"]) >= int(obj.count)
			objective_progress[i] = obj
			objective_updated.emit(active_mission_id, i, int(obj.progress), int(obj.count))
			progressed = true
			break

	if progressed:
		if _all_objectives_done():
			active_state = STATE_OUTRO
			state_changed.emit(active_mission_id, active_state)
		elif _all_non_encounter_done() and active_state == STATE_ACTIVE:
			active_state = STATE_ENCOUNTER
			state_changed.emit(active_mission_id, active_state)
		save_state()
	return progressed

func enter_encounter() -> bool:
	if active_mission_id.is_empty():
		return false
	if active_state in [STATE_INTRO, STATE_ACTIVE]:
		active_state = STATE_ENCOUNTER
		state_changed.emit(active_mission_id, active_state)
		save_state()
		return true
	return active_state == STATE_ENCOUNTER

func complete_encounter(result: Dictionary) -> bool:
	if active_mission_id.is_empty():
		return false
	var victory: bool = bool(result.get("victory", false))
	if not victory:
		fail_mission(str(result.get("reason", "encounter_lost")))
		return false

	var m: Dictionary = missions_by_id.get(active_mission_id, {})
	var enc_ref := str(result.get("boss_id", m.get("encounter_ref", "")))
	var changed := false
	for i in objective_progress.size():
		var obj: Dictionary = objective_progress[i]
		if not bool(obj.done) and str(obj.kind) in ["win_encounter", "defeat_boss", "clear_wave"]:
			if enc_ref.is_empty() or str(obj.target) == enc_ref or str(obj.kind) != "clear_wave":
				obj["progress"] = int(obj.count)
				obj["done"] = true
				objective_progress[i] = obj
				objective_updated.emit(active_mission_id, i, int(obj.progress), int(obj.count))
				changed = true
	if active_state in [STATE_INTRO, STATE_ACTIVE, STATE_ENCOUNTER]:
		active_state = STATE_OUTRO
		state_changed.emit(active_mission_id, active_state)
		changed = true
	if changed:
		save_state()
	return changed

func choose_branch(branch_id: String, id: String = "") -> bool:
	var target_id := active_mission_id if id.is_empty() else id
	if target_id.is_empty() or not missions_by_id.has(target_id):
		return false
	var m: Dictionary = missions_by_id[target_id]
	var branches: Array = m.get("choice_branch", [])
	for b in branches:
		if str(b.get("id", "")) == branch_id:
			var had_choice := branch_choices.has(target_id)
			var prev_branch_id := str(branch_choices.get(target_id, ""))
			if had_choice and prev_branch_id == branch_id:
				return true
			branch_choices[target_id] = branch_id
			var ref_boss := get_boss(str(m.get("encounter_ref", "")))
			var fid := str(ref_boss.get("faction_id", ""))
			if not fid.is_empty():
				var prev_delta := 0
				if had_choice:
					for pb in branches:
						if str(pb.get("id", "")) == prev_branch_id:
							prev_delta = int(pb.get("rep_delta", 0))
							break
				factions_rep[fid] = int(factions_rep.get(fid, 0)) - prev_delta + int(b.get("rep_delta", 0))
			save_state()
			return true
	return false

func _grant_reward_once(claim_key: String, lb_source: String, reward: Dictionary, claim_map: Dictionary) -> Dictionary:
	var granted := {"tk": 0, "lb": 0, "xp": 0, "armor_restore": 0, "duplicate": false, "unlock_gadget": ""}
	if bool(claim_map.get(claim_key, false)):
		granted["duplicate"] = true
		return granted
	var tk := maxi(0, int(reward.get("tk", 0)))
	var lb := maxi(0, int(reward.get("lb", 0)))
	var xp := maxi(0, int(reward.get("xp", 0)))
	var armor_restore := maxf(0.0, float(reward.get("armor_restore", 0.0)))
	var gadget := str(reward.get("unlock_gadget", ""))

	if _ready_services():
		if tk > 0:
			services.earn(tk)
		if lb > 0:
			if economy != null and economy.has_method("award_lb"):
				if economy.award_lb(lb, lb_source, "campaign_w"):
					granted["lb"] = lb
			elif not bool(services.read_flag("w_lb_" + lb_source, false)):
				services.set_flag("w_lb_" + lb_source, true)
				granted["lb"] = lb
		else:
			granted["lb"] = 0
		if armor_restore > 0.0:
			var cur_armor := float(services.read_flag("player_armor", 0.0))
			services.set_flag("player_armor", clampf(cur_armor + armor_restore, 0.0, 100.0))
	else:
		granted["lb"] = lb

	if not gadget.is_empty() and not (gadget in unlocked_gadgets):
		unlocked_gadgets.append(gadget)

	claim_map[claim_key] = true
	granted["tk"] = tk
	granted["xp"] = xp
	granted["armor_restore"] = int(round(armor_restore))
	granted["unlock_gadget"] = gadget
	return granted

func complete_mission(id: String = "") -> Dictionary:
	var target_id := active_mission_id if id.is_empty() else id
	if target_id.is_empty() or not missions_by_id.has(target_id):
		return {"ok": false, "reason": "unknown_mission"}
	if _failed_requires_retry.has(target_id):
		return {"ok": false, "reason": "failed_retry_required"}
	if target_id == active_mission_id and active_state == STATE_LOCKED:
		return {"ok": false, "reason": "locked"}
	if target_id != active_mission_id and not is_available(target_id):
		return {"ok": false, "reason": "locked"}

	var m: Dictionary = missions_by_id[target_id]
	var was_cleared := bool(cleared_missions.get(target_id, false))
	cleared_missions[target_id] = true

	var reward_spec: Dictionary = m.get("reward", {}).duplicate(true)
	var ref_boss := get_boss(str(m.get("encounter_ref", "")))
	if str(m.get("mission_type", "")) in ["boss_duel", "finale"] and not ref_boss.is_empty():
		var breward: Dictionary = ref_boss.get("reward", {})
		if reward_spec.get("unlock_gadget", "") == "" and str(breward.get("unlock_gadget", "")) != "":
			reward_spec["unlock_gadget"] = str(breward.get("unlock_gadget", ""))

	var granted := _grant_reward_once(target_id, "w_" + target_id, reward_spec, rewards_claimed)
	if not was_cleared:
		var fid := str(ref_boss.get("faction_id", ""))
		if not fid.is_empty():
			factions_rep[fid] = int(factions_rep.get(fid, 0)) + 5
		if _ready_services() and int(granted.xp) > 0 and "character_f" in services.world:
			var lead_code := str(m.get("lead_code", "R"))
			var ch_id: int = CharacterProfiles.CODES.find(lead_code)
			if ch_id >= 0 and services.world.session11.people.has(ch_id):
				var cur_xp := int(services.world.session11.people[ch_id].get("f_xp", 0))
				services.world.session11.people[ch_id]["f_xp"] = mini(10000, cur_xp + int(granted.xp))

	if active_mission_id == target_id:
		active_state = STATE_CLEARED
		state_changed.emit(target_id, active_state)
		active_mission_id = ""
		objective_progress.clear()

	reward_granted.emit(target_id, granted)
	save_state()
	return {"ok": true, "mission_id": target_id, "replay": was_cleared, "reward": granted}

func fail_mission(reason: String = "") -> bool:
	if active_mission_id.is_empty():
		return false
	var id := active_mission_id
	_failed_requires_retry[id] = true
	active_mission_id = ""
	active_state = STATE_AVAILABLE
	objective_progress.clear()
	state_changed.emit(id, active_state)
	last_error = reason
	save_state()
	return true

func replay_mission(id: String) -> bool:
	if not missions_by_id.has(id):
		return false
	if not bool(cleared_missions.get(id, false)):
		return start_mission(id)
	var m: Dictionary = missions_by_id[id]
	_failed_requires_retry.erase(id)
	active_mission_id = id
	active_state = STATE_INTRO
	_reset_objectives(m)
	state_changed.emit(id, active_state)
	save_state()
	return true

func record_area_boss_cleared(area_key: String, result: Dictionary = {}) -> Dictionary:
	var rival := get_area_rival(area_key)
	if rival.is_empty():
		var alias_key := str(boss_aliases.get(area_key, area_key))
		if alias_key != area_key:
			rival = get_area_rival(alias_key)
	var boss := get_boss(area_key if rival.is_empty() else str(rival.get("boss_id", area_key)))
	if boss.is_empty():
		return {"ok": false, "reason": "unknown_area_boss"}
	if not bool(result.get("victory", true)):
		return {"ok": false, "reason": "defeated"}
	var key := str(rival.get("id", boss.get("id", area_key)))
	var was_cleared := bool(area_boss_cleared.get(key, false))
	area_boss_cleared[key] = true
	var granted := _grant_reward_once(key, "w_area_" + key, boss.get("reward", {}), area_rewards_claimed)
	if not was_cleared:
		var fid := str(boss.get("faction_id", ""))
		if not fid.is_empty():
			factions_rep[fid] = int(factions_rep.get(fid, 0)) + 8
	save_state()
	return {"ok": true, "area_key": key, "boss_id": str(boss.id), "reward": granted}

func get_active_summary() -> Dictionary:
	if active_mission_id.is_empty():
		var next_id := ""
		for mid in mission_order:
			if not bool(cleared_missions.get(mid, false)):
				next_id = str(mid)
				break
		return {
			"active": false,
			"mission_id": "",
			"next_mission_id": next_id,
			"state": STATE_AVAILABLE if not next_id.is_empty() else STATE_CLEARED,
			"cleared_count": cleared_missions.size(),
			"total_count": mission_order.size(),
		}
	var m: Dictionary = missions_by_id.get(active_mission_id, {})
	var next_obj_bn := ""
	for obj in objective_progress:
		if typeof(obj) != TYPE_DICTIONARY:
			continue
		if not bool(obj.get("done", false)):
			next_obj_bn = str(obj.get("label_bn", ""))
			break
	return {
		"active": true,
		"mission_id": active_mission_id,
		"chapter": int(m.get("chapter", 1)),
		"title_bn": str(m.get("title_bn", "")),
		"mission_type": str(m.get("mission_type", "")),
		"difficulty": int(m.get("difficulty", 1)),
		"state": active_state,
		"venue_bn": str(m.get("venue_bn", "")),
		"venue_id": m.get("venue_id", 0),
		"spawn_pos": m.get("spawn_pos", [0, 0, 0]),
		"encounter_ref": str(m.get("encounter_ref", "")),
		"party_slots": m.get("party_slots", []),
		"objectives": objective_progress.duplicate(true),
		"next_objective_bn": next_obj_bn,
		"cleared_count": cleared_missions.size(),
		"total_count": mission_order.size(),
	}

func serialize_state() -> Dictionary:
	return {
		"w_ver": SAVE_VERSION,
		"w_active": active_mission_id,
		"w_state": active_state,
		"w_step": objective_progress.duplicate(true),
		"w_cleared": cleared_missions.duplicate(true),
		"w_rewards_claimed": rewards_claimed.duplicate(true),
		"w_area_boss_cleared": area_boss_cleared.duplicate(true),
		"w_area_rewards_claimed": area_rewards_claimed.duplicate(true),
		"w_factions_rep": factions_rep.duplicate(true),
		"w_branches": branch_choices.duplicate(true),
		"w_gadgets": unlocked_gadgets.duplicate(),
		"w_rail_coxs": rail_arrived_coxs,
		"w_ship_out": ship_ticket_outbound,
		"w_ship_ret": ship_ticket_return,
		"w_failed_retry": _failed_requires_retry.duplicate(true),
	}

func _safe_int(val, fallback: int = 0) -> int:
	if val is int:
		return val
	if val is float:
		return int(val) if is_finite(val) else fallback
	if val is String and val.is_valid_int():
		return int(val)
	return fallback

func _sanitize_objectives(raw_step) -> Array:
	var clean: Array = []
	if not (raw_step is Array):
		return clean
	for entry in raw_step:
		if typeof(entry) != TYPE_DICTIONARY:
			continue
		var cnt := maxi(1, _safe_int(entry.get("count", 1), 1))
		var prog := clampi(_safe_int(entry.get("progress", 0), 0), 0, cnt)
		var done := bool(entry.get("done", prog >= cnt))
		clean.append({
			"kind": str(entry.get("kind", "")),
			"target": str(entry.get("target", "")),
			"count": cnt,
			"progress": prog,
			"label_bn": str(entry.get("label_bn", "")),
			"done": done,
		})
	return clean

func save_state() -> bool:
	if not _ready_services():
		return false
	services.set_flag(SAVE_KEY, serialize_state())
	return true

func load_state() -> bool:
	if not _ready_services():
		return false
	var raw = services.read_flag(SAVE_KEY, {})
	if not (raw is Dictionary) or raw.is_empty():
		return false
	var ver_val = raw.get("w_ver", 0)
	if not (ver_val is int or ver_val is float) or int(ver_val) != SAVE_VERSION:
		return false
	var raw_active := str(raw.get("w_active", ""))
	if not raw_active.is_empty() and not missions_by_id.is_empty() and not missions_by_id.has(raw_active):
		active_mission_id = ""
		active_state = STATE_AVAILABLE
		objective_progress = []
	else:
		active_mission_id = raw_active
		var raw_state := str(raw.get("w_state", STATE_AVAILABLE))
		active_state = raw_state if raw_state in [STATE_LOCKED, STATE_AVAILABLE, STATE_INTRO, STATE_ACTIVE, STATE_ENCOUNTER, STATE_OUTRO, STATE_CLEARED] else STATE_AVAILABLE
		objective_progress = _sanitize_objectives(raw.get("w_step", []))
	var clr = raw.get("w_cleared", {})
	cleared_missions = clr.duplicate(true) if clr is Dictionary else {}
	var clm = raw.get("w_rewards_claimed", {})
	rewards_claimed = clm.duplicate(true) if clm is Dictionary else {}
	var abc = raw.get("w_area_boss_cleared", {})
	area_boss_cleared = abc.duplicate(true) if abc is Dictionary else {}
	var arc = raw.get("w_area_rewards_claimed", {})
	area_rewards_claimed = arc.duplicate(true) if arc is Dictionary else {}
	var rep = raw.get("w_factions_rep", {})
	if rep is Dictionary:
		for k in rep.keys():
			var rv = rep[k]
			if rv is int or (rv is float and is_finite(rv)) or (rv is String and rv.is_valid_int()):
				factions_rep[str(k)] = _safe_int(rv, 0)
	var br = raw.get("w_branches", {})
	branch_choices = br.duplicate(true) if br is Dictionary else {}
	var gd = raw.get("w_gadgets", [])
	unlocked_gadgets = gd.duplicate() if gd is Array else []
	rail_arrived_coxs = bool(raw.get("w_rail_coxs", false))
	ship_ticket_outbound = bool(raw.get("w_ship_out", false))
	ship_ticket_return = bool(raw.get("w_ship_ret", false))
	var frr = raw.get("w_failed_retry", {})
	_failed_requires_retry.clear()
	if frr is Dictionary:
		for fk in frr.keys():
			if bool(frr[fk]):
				_failed_requires_retry[str(fk)] = true
	return true
