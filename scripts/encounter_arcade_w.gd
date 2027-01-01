extends RefCounted
## Reusable non-graphic arcade combat & team-fight arena engine for Phase W missions
## and standalone Area Boss challenges.
## Energy-shield, rhythm-counter, and score-knockout style — zero gore or lethal violence.

signal encounter_started(boss_id: String)
signal phase_changed(boss_id: String, new_phase: int)
signal telegraph_started(ability_name_bn: String, telegraph_s: float)
signal counter_triggered(bonus_damage: float)
signal wave_cleared(wave_index: int, total_waves: int)
signal encounter_ended(result: Dictionary)

const MAX_ATTACK_TOKENS := 2
const ARENA_RADIUS := 28.0
const MELEE_RANGE := 4.0
const BEAM_RANGE := 23.0
const COMBO_WINDOW_S := 4.2
const ALLY_STATES := ["assist", "guard", "focus", "revive"]
const MAX_ARMOR := 100.0

var world: Node = null
var manager = null
var services = null
var abilities = null

var active := false
var victory := false
var defeated := false
var _ended := false
var origin_pos := Vector3.ZERO
var elapsed_s := 0.0
var out_of_bounds_s := 0.0

# Boss runtime state
var boss_def: Dictionary = {}
var boss_id := ""
var boss_name_bn := ""
var boss_hp := 0.0
var boss_max_hp := 0.0
var boss_shield := 0.0
var boss_max_shield := 0.0
var boss_phase := 1
var boss_phase_thresholds: Array = []
var boss_pos := Vector3.ZERO
var boss_stun_s := 0.0
var boss_ability_cd := 2.6
var boss_ability_idx := 0
var boss_abilities: Array = []
var telegraph_active := false
var telegraph_remaining := 0.0
var telegraph_ability: Dictionary = {}
var counter_window_s := 0.0

# Waves & Slot-Token Aggro Coordinator
var waves: Array = []
var wave_index := 0
var enemies: Array = []
var attack_tokens_held: Array = [] # unit ids currently holding a token (max MAX_ATTACK_TOKENS)

# Combo & Player Combat Stats
var combo := 0
var max_combo := 0
var combo_timer := 0.0
var beam_cooldown := 0.0
var melee_cooldown := 0.0
var counters_landed := 0
var damage_dealt := 0.0
var damage_taken := 0.0
var armor_absorbed := 0.0
var last_hit_summary := ""

# AI Ally Squad
var allies: Array = []
var ally_command := "assist"
var perk_pulse_timer := 3.5

# Optional live 3D actor bindings (keyed by "boss", "ally_0", "enemy_0", ...)
var actor_nodes: Dictionary = {}

signal banter_line(speaker_id: String, speaker_name: String, is_enemy: bool, text_bn: String)

# Fallback armor storage if services11 is unbound in isolated tests
var _local_armor := 0.0

# Boss Fight Auto-Banter state (character <-> boss/villain/gang back-and-forth)
const _BOSS_TO_ULC := {
	"boss_mahir": "ULC_01",
	"boss_rifat": "ULC_03",
	"boss_nabil": "ULC_08",
	"boss_tanvir": "ULC_06",
	"boss_sayem": "ULC_13",
	"boss_nil": "ULC_09",
}
const _BANTER_BOSS_START := [
	"এই এলাকায় ঢুকে বড় ভুল করেছিস! আজ তোদের খেলা শেষ!",
	"ব্লু টিমের বাচ্চারা এসেছে আমাকে থামাতে? হাসালি!",
	"আমার গ্যাংয়ের সামনে দাঁড়ানোর সাহস হলো কীভাবে?",
]
const _BANTER_HERO_REPLY := [
	"কথা কম বলো, মাঠেই ফয়সালা হবে! ব্লু টিম কখনো পিছু হটে না!",
	"তোমার দাদাগিরি আজ এখানেই শেষ করব!",
	"বন্ধুরা, সবাই রেডি থাকো—ওর শিল্ড ভেঙে দাও!",
]
const _BANTER_BOSS_HP := {
	75: ["ভালোই মারলি দেখছি... কিন্তু আমি এখনো শুরুই করিনি!", "গ্যাং! ওদের ঘিরে ফেল, এক ইঞ্চিও ছাড়বি না!"],
	50: ["এতটুকুতেই খুশি হয়ে গেলি? এবার আসল শক্তি দেখ!", "তোদের এই জোট আজ ভেঙে গুঁড়িয়ে দেব!"],
	25: ["অসম্ভব! তুই এখনো দাঁড়িয়ে আছিস কীভাবে?!", "শেষ চাল বাকি আছে—দেখি এবার কীভাবে টিকিস!"],
}
const _BANTER_HERO_HP := {
	75: ["ওর গার্ড নড়ে গেছে! চাপ ধরে রাখো!", "শুরুটা দারুণ হয়েছে, এখন থামা যাবে না!"],
	50: ["অর্ধেক শক্তি শেষ! আর একটু হলেই ও হার মানবে!", "চোখ খোলা রাখো—ওর বড় অ্যাটাক আসছে!"],
	25: ["আর মাত্র একটু! শেষ ধাক্কা দাও!", "এই শহর আর তোমার দখলে থাকবে না!"],
}
const _BANTER_BOSS_HIT := [
	"হাহা! লাগল তো? এটা তো সবে ট্রেলার!",
	"মাথা নিচু করে থাক, না হলে আরেকটা খাবি!",
	"আমার স্পিড ধরতে পারবি না!",
]
const _BANTER_PERIODIC_BOSS := [
	"তোরা যতই চেষ্টা কর, এই শহরের নিয়ন্ত্রণ আমারই থাকবে!",
	"দেখ, আমার দল চারপাশ থেকে ঘিরে ফেলেছে!",
	"দম শেষ হয়ে আসছে নাকি? এখনো সময় আছে, ফিরে যা!",
]
const _BANTER_PERIODIC_HERO := [
	"স্বপ্ন দেখা বন্ধ করো! মানুষ এখন আমাদের পাশে!",
	"আমরা একসাথে আছি—ভয় দেখিয়ে লাভ নেই!",
	"দম তো তোমার শেষ হচ্ছে, বস্‌! হেরে যাওয়ার জন্য রেডি হও!",
]
const _BANTER_VICTORY := [
	"বস পরাজিত! ব্লু টিম জিতেছে—এলাকা এখন নিরাপদ!",
	"খেলা শেষ! অন্যায়ের দিন ফুরিয়েছে!",
]
const _BANTER_DEFEAT := [
	"হাহা! বলেছিলাম না, আমার সাথে পারবি না!",
	"আবার শক্তি সঞ্চয় করে এসো, ব্লু টিম!",
]

var banter_speaker := ""
var banter_text := ""
var banter_is_enemy := false
var banter_timer := 0.0
var banter_cd := 0.0
var banter_turn_enemy := false
var banter_pending_reply := false
var banter_pending_timer := 0.0
var banter_pending_tag := ""
var banter_hp_fired: Dictionary = {}
var banter_hit_cd := 0.0
var banter_history: Array = []

# Gameplay templates control stats. Cast IDs independently control voice, name and actor.
const CAST_NAMES := ["Fuad","Jihad","Mahfuj","Mahmud","Talha","Rakib","Maruf","Akash","Muntasir","Abid","Tanvir","Abdulla A H","Irfan","Tanjil","Elfan","Rahat","Chota Rakib"]
var cast_leader := ""
var cast_guards: Array = []

static func cast_name(key: String) -> String:
	var index := key.trim_prefix("ULC_").to_int()
	return CAST_NAMES[index-1] if index >= 1 and index <= CAST_NAMES.size() and key == "ULC_%02d" % index else ""

func _boss_ulc_id() -> String:
	if not cast_leader.is_empty(): return cast_leader
	return str(_BOSS_TO_ULC.get(boss_id, "ULC_01"))

func _hero_cast_id() -> String:
	var pid := _player_identity()
	var codes := ["CORE_RAN", "CORE_ALIF", "CORE_TAMIM", "CORE_FARABI", "CORE_HYPER", "CORE_ARNOB", "CORE_JARIF", "CORE_HANIF", "CORE_SINHA", "CORE_BRISHTY", "CORE_RASHMILA", "CORE_UMMAMMA"]
	return codes[clampi(pid, 0, codes.size() - 1)]

func _hero_display_name() -> String:
	var pid := _player_identity()
	if pid >= 0 and pid < CharacterProfiles.NAMES.size():
		return str(CharacterProfiles.NAMES[pid])
	return "RAN"

func _emit_banter(is_enemy: bool, text_bn: String, prefer_ally: bool = false) -> void:
	if text_bn.is_empty():
		return
	var sp_id := _boss_ulc_id()
	var sp_name := boss_name_bn if not boss_name_bn.is_empty() else "বস"
	if not is_enemy:
		if prefer_ally and not allies.is_empty():
			var alive_allies: Array = []
			for a in allies:
				if not bool(a.get("ko", false)):
					alive_allies.append(a)
			if not alive_allies.is_empty():
				var pick: Dictionary = alive_allies[banter_history.size() % alive_allies.size()]
				var cid := clampi(int(pick.get("char_id", 0)), 0, 11)
				var codes := ["CORE_RAN", "CORE_ALIF", "CORE_TAMIM", "CORE_FARABI", "CORE_HYPER", "CORE_ARNOB", "CORE_JARIF", "CORE_HANIF", "CORE_SINHA", "CORE_BRISHTY", "CORE_RASHMILA", "CORE_UMMAMMA"]
				sp_id = str(pick.cast_id) if pick.get("cast_id", "") != "" else codes[cid]
				sp_name = str(pick.get("name", _hero_display_name()))
			else:
				sp_id = _hero_cast_id()
				sp_name = _hero_display_name()
		else:
			sp_id = _hero_cast_id()
			sp_name = _hero_display_name()
	banter_speaker = sp_name
	banter_text = text_bn
	banter_is_enemy = is_enemy
	banter_timer = 4.6
	banter_history.append({"speaker_id": sp_id, "speaker": sp_name, "is_enemy": is_enemy, "text": text_bn, "t": elapsed_s})
	if banter_history.size() > 24:
		banter_history.pop_front()
	if world != null and "sound" in world and world.sound != null and world.sound.has_method("say_cast"):
		world.sound.say_cast(sp_id, "", text_bn)
	banter_line.emit(sp_id, sp_name, is_enemy, text_bn)

func bind(world_node: Node, manager_node, services_adapter = null) -> void:
	world = world_node
	manager = manager_node
	services = services_adapter
	if services == null and world != null and "services11" in world:
		services = world.services11
	if world != null and "character_f" in world and world.character_f != null:
		abilities = world.character_f.abilities

func bind_actor_node(slot_key: String, actor: Node3D) -> void:
	if actor == null:
		actor_nodes.erase(slot_key)
	else:
		actor_nodes[slot_key] = actor

func _sync_actor_combat(slot_key: String, state_name: String, weight: float = 1.0, move_name: String = "") -> void:
	if not actor_nodes.has(slot_key):
		return
	var node = actor_nodes[slot_key]
	if not is_instance_valid(node):
		actor_nodes.erase(slot_key)
		return
	# Additive M1 combat API with safe fallback to legacy punch/strain fields
	if node.has_method("set_combat_state"):
		node.set_combat_state(state_name, weight)
	if not move_name.is_empty():
		if node.has_method("trigger_combat_move"):
			node.trigger_combat_move(move_name)
		elif move_name in ["jab", "cross", "hook", "kick"] and "punch" in node:
			node.punch = 0.34
		elif move_name in ["hit_react", "knockdown"] and "strain" in node:
			node.strain = 0.65

func _read_armor() -> float:
	if services != null and services.has_method("read_flag"):
		return clampf(float(services.read_flag("player_armor", 0.0)), 0.0, MAX_ARMOR)
	return clampf(_local_armor, 0.0, MAX_ARMOR)

func _write_armor(val: float) -> float:
	var clamped := clampf(val, 0.0, MAX_ARMOR)
	if services != null and services.has_method("set_flag"):
		services.set_flag("player_armor", clamped)
	_local_armor = clamped
	return clamped

func apply_armor(amount: float) -> float:
	return _write_armor(_read_armor() + amount)

func _player_identity() -> int:
	if world != null and "player" in world and world.player != null and "identity" in world.player:
		return int(world.player.identity)
	return 0

func _get_perk(char_id: int) -> Dictionary:
	if abilities != null and abilities.has_method("get_arena_perk"):
		return abilities.get_arena_perk(char_id)
	# Standalone fallback if unbound
	var tmp := preload("res://scripts/character_abilities_f.gd").new()
	return tmp.get_arena_perk(char_id)

func _resolve_char_id(entry) -> int:
	if entry is int:
		return entry if entry >= 0 and entry < CharacterProfiles.NAMES.size() else -1
	if entry is String:
		var key: String = entry.strip_edges().to_upper().trim_prefix("CORE_")
		if key.length() == 1: return CharacterProfiles.CODES.find(key)
		if key == "SOHAN": key = "HYPER"
		if key == "MUMIN": key = "ALIF"
		for i in CharacterProfiles.NAMES.size():
			if CharacterProfiles.NAMES[i].to_upper() == key: return i
	return -1

func _spawn_wave(idx: int) -> void:
	enemies.clear()
	attack_tokens_held.clear()
	if idx < 0 or idx >= waves.size():
		return
	var wave_list: Array = waves[idx]
	var total := maxi(1, wave_list.size())
	for i in wave_list.size():
		var tid := str(wave_list[i])
		var tpl: Dictionary = manager.get_squad_template(tid) if manager != null else {
			"id": tid, "name_bn": "প্রতিদ্বন্দ্বী", "max_hp": 45, "max_shield": 10,
			"attack_power": 7, "attack_cooldown_s": 2.4, "move_speed": 4.0, "behavior": "rusher"
		}
		var angle := (TAU * float(i)) / float(total) + 0.5
		var pos := origin_pos + Vector3(cos(angle) * 6.5, 0.0, sin(angle) * 6.5)
		var guard: String = cast_guards[i] if idx == 0 and i < cast_guards.size() else ""
		enemies.append({
			"cast_id": guard,
			"id": "e_%d_%d" % [idx, i],
			"template_id": tid,
			"name_bn": cast_name(guard) if guard != "" else str(tpl.get("name_bn", "প্রতিদ্বন্দ্বী")),
			"behavior": str(tpl.get("behavior", "rusher")),
			"hp": float(tpl.get("max_hp", 45)),
			"max_hp": float(tpl.get("max_hp", 45)),
			"shield": float(tpl.get("max_shield", 10)),
			"max_shield": float(tpl.get("max_shield", 10)),
			"attack_power": float(tpl.get("attack_power", 7)),
			"attack_cd": 1.2 + float(i) * 0.45,
			"base_cd": float(tpl.get("attack_cooldown_s", 2.4)),
			"move_speed": float(tpl.get("move_speed", 4.0)),
			"pos": pos,
			"state": "circle",
			"ko": false,
			"stun_s": 0.0,
		})

func start_encounter(boss_or_ref_id: String, party_ids: Array = [], origin: Vector3 = Vector3.ZERO, waves_override: Array = [], rivals: Array = [], contacts: Array = []) -> bool:
	if active or manager == null or not manager.loaded:
		return false
	boss_def = manager.get_boss(boss_or_ref_id)
	if boss_def.is_empty():
		return false

	active = true
	victory = false
	defeated = false
	_ended = false
	origin_pos = origin
	elapsed_s = 0.0
	out_of_bounds_s = 0.0
	combo = 0
	max_combo = 0
	combo_timer = 0.0
	beam_cooldown = 0.0
	melee_cooldown = 0.0
	counters_landed = 0
	damage_dealt = 0.0
	damage_taken = 0.0
	armor_absorbed = 0.0
	last_hit_summary = ""
	perk_pulse_timer = 3.5

	boss_id = str(boss_def.get("id", boss_or_ref_id))
	cast_leader = ""
	cast_guards.clear()
	for key in rivals:
		if cast_name(str(key)).is_empty() or key == cast_leader or key in cast_guards: continue
		if cast_leader.is_empty(): cast_leader = key
		else: cast_guards.append(key)
	cast_leader = _boss_ulc_id()
	boss_name_bn = cast_name(cast_leader)
	if boss_name_bn.is_empty(): boss_name_bn = str(boss_def.get("name_bn", boss_id))
	boss_max_hp = maxf(60.0, float(boss_def.get("max_hp", 200)))
	boss_hp = boss_max_hp
	boss_max_shield = maxf(0.0, float(boss_def.get("max_shield", 60)))
	boss_shield = boss_max_shield
	boss_phase = 1
	boss_phase_thresholds = boss_def.get("phase_thresholds", [0.66, 0.33]).duplicate()
	boss_abilities = boss_def.get("abilities", []).duplicate(true)
	boss_ability_idx = 0
	boss_ability_cd = 2.8
	boss_stun_s = 0.0
	boss_pos = origin_pos + Vector3(0.0, 0.0, -7.5)
	telegraph_active = false
	telegraph_remaining = 0.0
	telegraph_ability = {}
	counter_window_s = 0.0

	# Build waves
	if not waves_override.is_empty():
		waves = waves_override.duplicate(true)
	else:
		var tpl: Array = boss_def.get("squad_template", ["rival_striker"])
		waves = [tpl.duplicate()]
	wave_index = 0
	_spawn_wave(0)

	# Build AI Ally Squad (max 3 teammates) with real F-ability arena perks
	allies.clear()
	ally_command = "assist"
	var p_id := _player_identity()
	var added := 0
	var seen := {}
	for entry in contacts + party_ids:
		if added >= 3:
			break
		var cid := _resolve_char_id(entry)
		var contact: String = str(entry) if entry in contacts else ""
		if contact != "":
			if cast_name(contact).is_empty() or contact == cast_leader or contact in cast_guards: continue
		elif cid < 0 or cid == p_id: continue
		var unique := contact if contact != "" else str(cid)
		if seen.has(unique): continue
		seen[unique] = true
		var perk: Dictionary = {} if contact != "" else _get_perk(cid)
		var angle := -PI * 0.5 + (float(added) - 1.0) * 0.65
		allies.append({
			"char_id": cid,
			"cast_id": contact,
			"name": cast_name(contact) if contact != "" else CharacterProfiles.NAMES[cid],
			"code": contact if contact != "" else CharacterProfiles.CODES[cid],
			"hp": 100.0,
			"max_hp": 100.0,
			"ko": false,
			"state": "assist",
			"attack_cd": 1.6 + float(added) * 0.3,
			"pos": origin_pos + Vector3(cos(angle) * 2.8, 0.0, sin(angle) * 2.8 + 2.0),
			"perk_id": str(perk.get("id", "none")),
			"perk_bn": str(perk.get("name_bn", "")),
			"perk": perk,
			"anim_move": "guard",
		})
		added += 1

	# Apply immediate armor patch perk from player or squad (Jarif / ALIF)
	var player_perk := _get_perk(p_id)
	var start_patch := float(player_perk.get("armor_pulse", 0.0))
	for ally in allies:
		start_patch += float(ally.perk.get("armor_pulse", 0.0)) * 0.5
	if start_patch > 0.0:
		apply_armor(minf(start_patch, 25.0))

	if manager.has_method("enter_encounter") and manager.active_mission_id != "":
		manager.enter_encounter()

	_sync_actor_combat("boss", "guard", 0.8)
	banter_speaker = ""
	banter_text = ""
	banter_timer = 0.0
	banter_cd = 8.5
	banter_turn_enemy = true
	banter_hp_fired.clear()
	banter_hit_cd = 0.0
	banter_history.clear()
	_emit_banter(true, _BANTER_BOSS_START[absi(boss_id.hash()) % _BANTER_BOSS_START.size()])
	banter_pending_reply = true
	banter_pending_timer = 3.0
	banter_pending_tag = "start"
	encounter_started.emit(boss_id)
	return true

func set_ally_command(cmd: String) -> bool:
	if not (cmd in ALLY_STATES):
		return false
	ally_command = cmd
	for i in allies.size():
		if not bool(allies[i].ko):
			allies[i]["state"] = cmd
	return true

func _release_token(unit_id: String) -> void:
	var idx := attack_tokens_held.find(unit_id)
	if idx >= 0:
		attack_tokens_held.remove_at(idx)

func _try_acquire_token(unit_id: String) -> bool:
	if unit_id in attack_tokens_held:
		return true
	if attack_tokens_held.size() < MAX_ATTACK_TOKENS:
		attack_tokens_held.append(unit_id)
		return true
	return false

func _apply_player_damage(raw_amount: float, player_crouching: bool) -> float:
	if not active or raw_amount <= 0.0:
		return 0.0
	var amt := raw_amount
	if player_crouching:
		amt *= 0.45 # Crouching guards/reduces impact!
	# Armor absorbs 70% of incoming non-lethal arcade impact first (lights up HUD blue arc)
	var cur_armor := _read_armor()
	if cur_armor > 0.0:
		var absorb := minf(cur_armor, amt * 0.70)
		_write_armor(cur_armor - absorb)
		armor_absorbed += absorb
		amt -= absorb
	damage_taken += amt
	if amt >= 5.0 and banter_hit_cd <= 0.0 and active:
		banter_hit_cd = 7.5
		_emit_banter(true, _BANTER_BOSS_HIT[banter_history.size() % _BANTER_BOSS_HIT.size()])
	if world != null and "player" in world and world.player != null and "health" in world.player:
		world.player.health = maxf(0.0, float(world.player.health) - amt)
		if world.player.health <= 0.0:
			end_encounter(false)
	return amt

func _damage_boss(raw_dmg: float, is_beam: bool, is_counter: bool = false) -> Dictionary:
	var perk := _get_perk(_player_identity())
	var mult := float(perk.get("damage_mult", 1.0))
	if is_beam:
		mult *= float(perk.get("beam_mult", 1.0))
	if is_counter:
		mult *= float(perk.get("counter_mult", 1.25))
	var combo_mult := 1.0 + minf(0.65, float(combo) * (0.04 + float(perk.get("combo_bonus", 0.0)) * 0.12))
	var dmg := raw_dmg * mult * combo_mult

	var shield_hit := 0.0
	var hp_hit := 0.0
	if boss_shield > 0.0:
		var sh_mult := float(perk.get("shield_break_mult", 1.0)) * (1.35 if is_beam else 1.0)
		shield_hit = minf(boss_shield, dmg * sh_mult)
		boss_shield -= shield_hit
		var overflow := maxf(0.0, dmg - shield_hit / maxf(0.1, sh_mult))
		hp_hit = minf(boss_hp, overflow * 0.65)
		boss_hp -= hp_hit
	else:
		hp_hit = minf(boss_hp, dmg)
		boss_hp -= hp_hit

	damage_dealt += shield_hit + hp_hit
	_sync_actor_combat("boss", "hit_react", 0.9, "hit_react")

	# Check boss phase transitions & 75/50/25% HP banter triggers
	var ratio := boss_hp / maxf(1.0, boss_max_hp)
	for pct in [75, 50, 25]:
		if ratio <= float(pct) / 100.0 and boss_hp > 0.0 and not banter_hp_fired.has(pct):
			banter_hp_fired[pct] = true
			var b_lines: Array = _BANTER_BOSS_HP.get(pct, [])
			if not b_lines.is_empty():
				_emit_banter(true, str(b_lines[banter_history.size() % b_lines.size()]))
				banter_pending_reply = true
				banter_pending_timer = 2.8
				banter_pending_tag = "hp_" + str(pct)
			break
	var expected_phase := 1
	for th in boss_phase_thresholds:
		if ratio <= float(th):
			expected_phase += 1
	if expected_phase > boss_phase and boss_hp > 0.0:
		boss_phase = expected_phase
		# Phase shift triggers brief energy shield surge (non-lethal escalation!)
		boss_shield = minf(boss_max_shield, boss_shield + boss_max_shield * 0.35)
		boss_ability_cd = 1.6
		phase_changed.emit(boss_id, boss_phase)

	return {"shield_hit": shield_hit, "hp_hit": hp_hit, "total": shield_hit + hp_hit}

func _damage_enemy(idx: int, raw_dmg: float, is_beam: bool) -> Dictionary:
	var e: Dictionary = enemies[idx]
	if bool(e.ko):
		return {"hit": false}
	var shield_hit := 0.0
	var hp_hit := 0.0
	if float(e.shield) > 0.0:
		var sh_mult := 1.35 if is_beam else 1.0
		shield_hit = minf(float(e.shield), raw_dmg * sh_mult)
		e["shield"] = float(e.shield) - shield_hit
		hp_hit = minf(float(e.hp), maxf(0.0, raw_dmg - shield_hit * 0.7))
		e["hp"] = float(e.hp) - hp_hit
	else:
		hp_hit = minf(float(e.hp), raw_dmg)
		e["hp"] = float(e.hp) - hp_hit
	damage_dealt += shield_hit + hp_hit
	if float(e.hp) <= 0.0:
		e["hp"] = 0.0
		e["ko"] = true
		e["state"] = "ko"
		_release_token(str(e.id))
		_sync_actor_combat("enemy_%d" % idx, "knockdown", 1.0, "knockdown")
	else:
		_sync_actor_combat("enemy_%d" % idx, "hit_react", 0.75, "hit_react")
	enemies[idx] = e
	return {"hit": true, "ko": bool(e.ko), "total": shield_hit + hp_hit}

func _enemies_alive() -> int:
	var c := 0
	for e in enemies:
		if not bool(e.ko):
			c += 1
	return c

func _check_wave_or_victory() -> void:
	if _enemies_alive() == 0:
		if wave_index + 1 < waves.size():
			wave_cleared.emit(wave_index, waves.size())
			wave_index += 1
			_spawn_wave(wave_index)
		elif boss_hp <= 0.0:
			end_encounter(true)

func player_attack(is_beam: bool, dir: Vector3 = Vector3.FORWARD, origin: Vector3 = Vector3.INF, clear_range: float = INF) -> Dictionary:
	if not active:
		return {"hit": false, "reason": "inactive"}
	if is_beam and beam_cooldown > 0.0:
		return {"hit": false, "reason": "beam_cooldown"}
	if not is_beam and melee_cooldown > 0.0:
		return {"hit": false, "reason": "melee_cooldown"}

	var attack_origin := origin
	if not origin.is_finite():
		if world != null and "player" in world and is_instance_valid(world.player) and "position" in world.player:
			attack_origin = world.player.position
		else:
			attack_origin = origin_pos
	elif origin == Vector3.ZERO and world == null:
		attack_origin = origin_pos
	var forward := dir.normalized() if dir.length_squared() > 0.001 else Vector3.FORWARD
	var max_range := minf(clear_range, BEAM_RANGE if is_beam else MELEE_RANGE)
	var base_dmg := 18.0 if is_beam else 14.0
	var is_counter := counter_window_s > 0.0
	if is_beam:
		beam_cooldown = 0.75
	else:
		melee_cooldown = 0.28

	# Check boss first, then nearest alive enemy in cone/range
	var best_type := ""
	var best_idx := -1
	var best_dist := max_range + 0.01

	var boss_vec := boss_pos - attack_origin
	boss_vec.y = 0.0
	var boss_d := boss_vec.length()
	if boss_hp > 0.0 and boss_d <= max_range:
		var dot := forward.dot(boss_vec.normalized()) if boss_d > 0.2 else 1.0
		if dot >= (0.96 if is_beam else 0.2):
			best_type = "boss"
			best_dist = boss_d

	for i in enemies.size():
		var e: Dictionary = enemies[i]
		if bool(e.ko):
			continue
		var ev: Vector3 = e.pos - attack_origin
		ev.y = 0.0
		var ed := ev.length()
		if ed <= max_range and ed < best_dist:
			var edot := forward.dot(ev.normalized()) if ed > 0.2 else 1.0
			if edot >= (0.96 if is_beam else 0.2):
				best_type = "enemy"
				best_idx = i
				best_dist = ed

	if best_type.is_empty():
		return {"hit": false, "reason": "out_of_range", "is_beam": is_beam}

	combo += 1
	max_combo = maxi(max_combo, combo)
	combo_timer = COMBO_WINDOW_S
	if is_counter:
		counters_landed += 1
		counter_window_s = 0.0
		boss_stun_s = maxf(boss_stun_s, 1.35)
		counter_triggered.emit(base_dmg * 0.5)

	# Restore stamina via F-ability perk
	var perk := _get_perk(_player_identity())
	if world != null and "player" in world and world.player != null and "stamina" in world.player:
		world.player.stamina = minf(100.0, float(world.player.stamina) + float(perk.get("stamina_gain", 2.0)))

	var result: Dictionary = {"hit": true, "target": best_type, "is_beam": is_beam, "counter": is_counter, "combo": combo}
	if best_type == "boss":
		var bd := _damage_boss(base_dmg, is_beam, is_counter)
		result["damage"] = float(bd.total)
		result["shield_hit"] = float(bd.shield_hit)
		result["hp_hit"] = float(bd.hp_hit)
		last_hit_summary = "%s: -%d (কম্বো %d)" % [boss_name_bn, roundi(float(bd.total)), combo]
	else:
		var ed := _damage_enemy(best_idx, base_dmg * (1.25 if is_counter else 1.0), is_beam)
		result["damage"] = float(ed.total)
		result["ko"] = bool(ed.ko)
		last_hit_summary = "প্রতিদ্বন্দ্বী: -%d" % roundi(float(ed.total))

	_check_wave_or_victory()
	return result

func _tick_allies(dt: float, player_pos: Vector3) -> void:
	var morale_mult := 1.0
	for a in allies:
		if not bool(a.ko):
			morale_mult = maxf(morale_mult, float(a.perk.get("ally_damage_mult", 1.0)))

	for i in allies.size():
		var a: Dictionary = allies[i]
		if bool(a.ko):
			if ally_command == "revive":
				a["hp"] = minf(float(a.max_hp), float(a.hp) + dt * 28.0)
				if float(a.hp) >= 35.0:
					a["ko"] = false
					a["state"] = "assist"
			allies[i] = a
			continue

		a["state"] = ally_command
		a["attack_cd"] = maxf(0.0, float(a.attack_cd) - dt)
		var slot_angle := float(i) * 2.1 + elapsed_s * 0.4
		var desired := player_pos + Vector3(cos(slot_angle) * 2.6, 0.0, sin(slot_angle) * 2.6)
		# Choose one live target for movement, facing and the actual hit.
		var target_index := -1
		var target := boss_pos
		var attacking := ally_command in ["assist", "focus"]
		if attacking and (ally_command == "assist" or boss_hp <= 0.0):
			var best := INF
			for j in enemies.size():
				if enemies[j].ko: continue
				var distance: float = a.pos.distance_squared_to(enemies[j].pos)
				if distance < best:
					best = distance
					target_index = j
					target = enemies[j].pos
		if attacking:
			desired = target + Vector3(cos(slot_angle),0.0,sin(slot_angle))*1.15
		elif ally_command == "guard":
			desired = player_pos + Vector3(cos(slot_angle)*1.7,0.0,sin(slot_angle)*1.7)
		elif ally_command == "revive":
			desired = player_pos + Vector3(1.5, 0.0, 1.5)
		a["look_target"] = target
		a["pos"] = Vector3(a.pos).move_toward(desired, dt * 5.2)
		if attacking and float(a.attack_cd) <= 0.0 and a.pos.distance_to(target) <= 1.8:
			var dmg := (9.5 if ally_command == "focus" else 6.5) * morale_mult
			if target_index >= 0:
				_damage_enemy(target_index, dmg, false)
				a["anim_move"] = "jab"
				a["attack_cd"] = 2.3
			elif boss_hp > 0.0:
				_damage_boss(dmg, false, false)
				a["anim_move"] = "cross"
				a["attack_cd"] = 2.0 if ally_command == "focus" else 2.6
			else:
				continue
			_sync_actor_combat("ally_%d" % i, "guard", 0.7, a.anim_move)
		elif ally_command == "guard":
			a["anim_move"] = "guard"
			_sync_actor_combat("ally_%d" % i, "guard", 0.9)

		allies[i] = a

func tick(dt: float, player_pos: Vector3, player_crouching: bool = false) -> Dictionary:
	if not active or not is_finite(dt) or dt <= 0.0:
		return get_hud_state()

	elapsed_s += dt
	beam_cooldown = maxf(0.0, beam_cooldown - dt)
	melee_cooldown = maxf(0.0, melee_cooldown - dt)
	counter_window_s = maxf(0.0, counter_window_s - dt)
	banter_timer = maxf(0.0, banter_timer - dt)
	banter_hit_cd = maxf(0.0, banter_hit_cd - dt)
	if banter_pending_reply:
		banter_pending_timer -= dt
		if banter_pending_timer <= 0.0:
			banter_pending_reply = false
			if banter_pending_tag == "start":
				_emit_banter(false, _BANTER_HERO_REPLY[banter_history.size() % _BANTER_HERO_REPLY.size()], false)
			elif banter_pending_tag.begins_with("hp_"):
				var pct_key := int(banter_pending_tag.substr(3))
				var h_lines: Array = _BANTER_HERO_HP.get(pct_key, _BANTER_HERO_REPLY)
				_emit_banter(false, str(h_lines[banter_history.size() % h_lines.size()]), true)
			banter_pending_tag = ""
	else:
		banter_cd -= dt
		if banter_cd <= 0.0:
			banter_cd = 8.5
			if banter_turn_enemy:
				_emit_banter(true, _BANTER_PERIODIC_BOSS[banter_history.size() % _BANTER_PERIODIC_BOSS.size()])
			else:
				_emit_banter(false, _BANTER_PERIODIC_HERO[banter_history.size() % _BANTER_PERIODIC_HERO.size()], (banter_history.size() % 2 == 1))
			banter_turn_enemy = not banter_turn_enemy
	if combo_timer > 0.0:
		combo_timer = maxf(0.0, combo_timer - dt)
		if combo_timer <= 0.0:
			combo = 0

	# Arena boundary check (20s out-of-bounds fail rule)
	var off := player_pos - origin_pos
	off.y = 0.0
	if off.length() > ARENA_RADIUS:
		out_of_bounds_s += dt
		if out_of_bounds_s >= 20.0:
			end_encounter(false)
			return get_hud_state()
	else:
		out_of_bounds_s = maxf(0.0, out_of_bounds_s - dt * 2.0)

	# Periodic F-ability support pulses (ALIF shield / Jarif armor / Rashmila heal / Ummamma morale)
	var p_perk := _get_perk(_player_identity())
	perk_pulse_timer -= dt
	if perk_pulse_timer <= 0.0:
		perk_pulse_timer = 5.0
		var a_pulse := float(p_perk.get("armor_pulse", 0.0)) * 0.5
		var h_pulse := float(p_perk.get("heal_pulse", 0.0)) * 0.5
		for a in allies:
			if not bool(a.ko):
				a_pulse += float(a.perk.get("armor_pulse", 0.0)) * 0.35
				h_pulse += float(a.perk.get("heal_pulse", 0.0)) * 0.35
		if a_pulse > 0.0:
			apply_armor(minf(a_pulse, 10.0))
		if h_pulse > 0.0 and world != null and "player" in world and world.player != null and "health" in world.player:
			world.player.health = minf(100.0, float(world.player.health) + minf(h_pulse, 8.0))

	# --- Boss AI with Telegraph & Crouch-Counter Window ---
	if boss_hp > 0.0:
		if boss_stun_s > 0.0:
			boss_stun_s = maxf(0.0, boss_stun_s - dt)
		elif telegraph_active:
			telegraph_remaining -= dt
			# If player crouches during the telegraph window, unlock counter bonus!
			if player_crouching:
				counter_window_s = maxf(counter_window_s, 0.75 + float(p_perk.get("telegraph_bonus_s", 0.0)))
			if telegraph_remaining <= 0.0:
				telegraph_active = false
				var ab_type := str(telegraph_ability.get("type", "lunge_beam"))
				var ab_power := float(telegraph_ability.get("power", 14.0))
				if ab_type == "shield_pulse":
					boss_shield = minf(boss_max_shield, boss_shield + ab_power * 1.4)
				elif ab_type == "squad_buff":
					for ei in enemies.size():
						if not bool(enemies[ei].ko):
							enemies[ei]["shield"] = minf(float(enemies[ei].max_shield), float(enemies[ei].shield) + 10.0)
				else:
					var dist_b := player_pos.distance_to(boss_pos)
					if dist_b <= 14.0:
						if player_crouching:
							# Clean dodge! Bonus counter window opened without heavy damage.
							counter_window_s = maxf(counter_window_s, 0.9 + float(p_perk.get("telegraph_bonus_s", 0.0)))
							_apply_player_damage(ab_power * 0.15, true)
						else:
							_apply_player_damage(ab_power, false)
						if not active:
							return get_hud_state()
				_sync_actor_combat("boss", "guard", 0.9, "hook")
				boss_ability_cd = maxf(2.5, float(telegraph_ability.get("cooldown_s", 7.0)) - float(boss_phase - 1) * 0.6 + float(p_perk.get("enemy_cd_add_s", 0.0)))
				telegraph_ability = {}
		else:
			var b_vec := player_pos - boss_pos
			b_vec.y = 0.0
			if b_vec.length() > 3.6:
				boss_pos = boss_pos.move_toward(player_pos, dt * (2.5 + float(boss_phase) * 0.45))
			boss_ability_cd -= dt
			if boss_ability_cd <= 0.0 and not boss_abilities.is_empty():
				telegraph_ability = boss_abilities[boss_ability_idx % boss_abilities.size()].duplicate(true)
				boss_ability_idx += 1
				var bonus_t := float(p_perk.get("telegraph_bonus_s", 0.0))
				telegraph_remaining = maxf(0.65, float(telegraph_ability.get("telegraph_s", 1.1)) + bonus_t)
				telegraph_active = true
				_sync_actor_combat("boss", "guard", 1.0, "kick")
				telegraph_started.emit(str(telegraph_ability.get("name_bn", "")), telegraph_remaining)

	# --- Multi-Enemy Wave AI with Slot-Token Aggro Coordinator (MAX_ATTACK_TOKENS = 2) ---
	for i in enemies.size():
		var e: Dictionary = enemies[i]
		if bool(e.ko):
			continue
		if float(e.stun_s) > 0.0:
			e["stun_s"] = maxf(0.0, float(e.stun_s) - dt)
			if str(e.get("state", "")) == "attack":
				_release_token(str(e.id))
				e["state"] = "circle"
			enemies[i] = e
			continue

		var eid := str(e.id)
		var to_p: Vector3 = player_pos - e.pos
		to_p.y = 0.0
		var dist := to_p.length()

		if _try_acquire_token(eid):
			e["state"] = "attack"
			if dist > 2.4:
				e["pos"] = Vector3(e.pos).move_toward(player_pos, dt * float(e.move_speed))
			e["attack_cd"] = float(e.attack_cd) - dt
			if float(e.attack_cd) <= 0.0 and dist <= 3.6:
				_apply_player_damage(float(e.attack_power), player_crouching)
				e["attack_cd"] = float(e.base_cd) + float(p_perk.get("enemy_cd_add_s", 0.0))
				_release_token(eid) # Rotate token fairly so max 2 enemies ever rush simultaneously!
				e["state"] = "recover"
				enemies[i] = e
				if not active:
					return get_hud_state()
				_sync_actor_combat("enemy_%d" % i, "guard", 0.85, "jab")
		else:
			# Circle / guard / taunt while waiting for an aggro slot token
			e["state"] = "circle"
			var orbit_angle := elapsed_s * 0.9 + float(i) * 1.9
			var ring_pt := player_pos + Vector3(cos(orbit_angle) * 5.8, 0.0, sin(orbit_angle) * 5.8)
			e["pos"] = Vector3(e.pos).move_toward(ring_pt, dt * float(e.move_speed) * 0.72)
			e["attack_cd"] = maxf(0.3, float(e.attack_cd) - dt * 0.5)
		enemies[i] = e

	if active:
		_tick_allies(dt, player_pos)
	if active:
		_check_wave_or_victory()
	return get_hud_state()

func get_hud_state() -> Dictionary:
	var ally_summary: Array = []
	for a in allies:
		ally_summary.append({
			"char_id": int(a.char_id),
			"code": str(a.code),
			"name": str(a.name),
			"state": str(a.state),
			"hp": roundi(float(a.hp)),
			"max_hp": roundi(float(a.max_hp)),
			"ko": bool(a.ko),
			"perk_id": str(a.perk_id),
			"perk_bn": str(a.perk_bn),
			"pos": a.pos,
			"anim_move": str(a.anim_move),
		})
	var active_atk := 0
	for e in enemies:
		if not bool(e.ko) and str(e.state) == "attack":
			active_atk += 1
	return {
		"active": active,
		"victory": victory,
		"defeated": defeated,
		"boss_id": boss_id,
		"boss_name_bn": boss_name_bn,
		"boss_hp": roundf(boss_hp),
		"boss_max_hp": roundf(boss_max_hp),
		"boss_shield": roundf(boss_shield),
		"boss_max_shield": roundf(boss_max_shield),
		"boss_phase": boss_phase,
		"boss_pos": boss_pos,
		"combo": combo,
		"max_combo": max_combo,
		"combo_timer": combo_timer,
		"telegraph_active": telegraph_active,
		"telegraph_ability_bn": str(telegraph_ability.get("name_bn", "")),
		"telegraph_hint_bn": str(telegraph_ability.get("counter_hint_bn", "")),
		"telegraph_remaining": maxf(0.0, telegraph_remaining),
		"counter_window": counter_window_s > 0.0,
		"player_armor": _read_armor(),
		"allies": ally_summary,
		"ally_command": ally_command,
		"enemies_left": _enemies_alive(),
		"active_attackers": active_atk,
		"attack_tokens_held": attack_tokens_held.size(),
		"max_attack_tokens": MAX_ATTACK_TOKENS,
		"wave_index": wave_index,
		"wave_total": waves.size(),
		"counters_landed": counters_landed,
		"damage_dealt": roundf(damage_dealt),
		"armor_absorbed": roundf(armor_absorbed),
		"last_hit_summary": last_hit_summary,
		"banter_speaker": banter_speaker,
		"banter_text": banter_text,
		"banter_is_enemy": banter_is_enemy,
		"banter_timer": banter_timer,
		"banter_count": banter_history.size(),
	}

func end_encounter(did_win: bool) -> Dictionary:
	if not active or _ended:
		return {
			"was_active": false,
			"victory": victory,
			"defeated": defeated,
			"boss_id": boss_id,
			"max_combo": max_combo,
			"counters_landed": counters_landed,
			"damage_dealt": roundf(damage_dealt),
			"damage_taken": roundf(damage_taken),
			"armor_absorbed": roundf(armor_absorbed),
			"elapsed_s": elapsed_s,
			"player_armor": _read_armor(),
		}
	active = false
	_ended = true
	victory = did_win
	defeated = not did_win
	telegraph_active = false
	attack_tokens_held.clear()
	if did_win:
		_emit_banter(false, _BANTER_VICTORY[banter_history.size() % _BANTER_VICTORY.size()], false)
	else:
		_emit_banter(true, _BANTER_DEFEAT[banter_history.size() % _BANTER_DEFEAT.size()])
	for i in enemies.size():
		if not bool(enemies[i].ko) and str(enemies[i].state) == "attack":
			enemies[i]["state"] = "circle"
	var result := {
		"was_active": true,
		"victory": victory,
		"defeated": defeated,
		"boss_id": boss_id,
		"max_combo": max_combo,
		"counters_landed": counters_landed,
		"damage_dealt": roundf(damage_dealt),
		"damage_taken": roundf(damage_taken),
		"armor_absorbed": roundf(armor_absorbed),
		"elapsed_s": elapsed_s,
		"player_armor": _read_armor(),
	}
	if manager != null and manager.has_method("complete_encounter"):
		if not str(manager.active_mission_id).is_empty():
			manager.complete_encounter(result)
	encounter_ended.emit(result)
	return result
