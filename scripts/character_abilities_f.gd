extends RefCounted
signal activated(id: int, ability: String)
# These are fictional gameplay reward channels, not physical performance changes.
const CHANNELS = ["focus", "teamwork", "knowledge", "driving", "cycling", "creativity", "repair", "sports", "gaming", "music", "study", "social"]
const DURATION := 20
const EXTRA := 0.15
var world: Node
var roster: RefCounted
var skills: RefCounted
var active_id := -1
var expires_at := 0
var last_clock := -1
func bind(node: Node, roster_module: RefCounted, skill_module: RefCounted) -> void:
	world = node
	roster = roster_module
	skills = skill_module
func tick(game_seconds: int) -> void:
	if game_seconds < last_clock or game_seconds >= expires_at or world.player.identity != active_id:
		active_id = -1
	last_clock = game_seconds
func activate(game_seconds: int) -> bool:
	tick(game_seconds)
	var id: int = world.player.identity
	if id < 0 or id >= CHANNELS.size() or game_seconds < 0 or active_id >= 0:
		return false
	if world.mode != "play" or not world.character_f.eligible():
		return false
	if not roster.record_ability_use(id, game_seconds):
		return false
	active_id = id
	expires_at = game_seconds + DURATION
	activated.emit(id, CHANNELS[id])
	return true
func reward_multiplier(channel: String, game_seconds: int) -> float:
	tick(game_seconds)
	var id: int = world.player.identity
	if id < 0 or id >= CHANNELS.size() or CHANNELS[id] != channel:
		return 1.0
	return minf(1.35, skills.bonus(id, channel) + (EXTRA if active_id == id else 0.0))
# Only call on successful authoritative activity completion. XP is capped by skills module.
func finish_activity(channel: String, event_key: String, base_xp: int, game_seconds: int) -> bool:
	if base_xp < 1 or base_xp > 100:
		return false
	var reward := clampi(roundi(base_xp * reward_multiplier(channel, game_seconds)), 1, 100)
	return skills.complete_activity(channel, event_key, reward)
const ARENA_PERKS := [
	{"id": "focus_telegraph", "name_bn": "ফোকাস টেলিগ্রাফ", "telegraph_bonus_s": 0.35, "damage_mult": 1.10, "shield_break_mult": 1.05, "counter_mult": 1.25, "armor_pulse": 0.0, "heal_pulse": 0.0, "ally_damage_mult": 1.0, "beam_mult": 1.0, "stamina_gain": 2.0, "enemy_cd_add_s": 0.0, "combo_bonus": 0.05},
	{"id": "team_shield_pulse", "name_bn": "দলীয় শিল্ড পালস", "telegraph_bonus_s": 0.0, "damage_mult": 1.0, "shield_break_mult": 1.0, "counter_mult": 1.0, "armor_pulse": 8.0, "heal_pulse": 2.0, "ally_damage_mult": 1.05, "beam_mult": 1.0, "stamina_gain": 2.0, "enemy_cd_add_s": 0.0, "combo_bonus": 0.0},
	{"id": "weakpoint_insight", "name_bn": "উইকপয়েন্ট ইনসাইট", "telegraph_bonus_s": 0.10, "damage_mult": 1.05, "shield_break_mult": 1.22, "counter_mult": 1.15, "armor_pulse": 0.0, "heal_pulse": 0.0, "ally_damage_mult": 1.0, "beam_mult": 1.12, "stamina_gain": 2.0, "enemy_cd_add_s": 0.0, "combo_bonus": 0.05},
	{"id": "dash_boost", "name_bn": "ড্যাশ বুস্ট", "telegraph_bonus_s": 0.20, "damage_mult": 1.12, "shield_break_mult": 1.05, "counter_mult": 1.15, "armor_pulse": 0.0, "heal_pulse": 0.0, "ally_damage_mult": 1.0, "beam_mult": 1.0, "stamina_gain": 4.0, "enemy_cd_add_s": 0.0, "combo_bonus": 0.08},
	{"id": "stamina_surge", "name_bn": "স্ট্যামিনা সার্জ", "telegraph_bonus_s": 0.05, "damage_mult": 1.08, "shield_break_mult": 1.0, "counter_mult": 1.05, "armor_pulse": 0.0, "heal_pulse": 1.0, "ally_damage_mult": 1.05, "beam_mult": 1.0, "stamina_gain": 6.5, "enemy_cd_add_s": 0.0, "combo_bonus": 0.10},
	{"id": "flash_distract", "name_bn": "ফ্ল্যাশ ডিস্ট্রাক্ট", "telegraph_bonus_s": 0.15, "damage_mult": 1.05, "shield_break_mult": 1.10, "counter_mult": 1.10, "armor_pulse": 0.0, "heal_pulse": 0.0, "ally_damage_mult": 1.05, "beam_mult": 1.10, "stamina_gain": 2.0, "enemy_cd_add_s": 0.40, "combo_bonus": 0.0},
	{"id": "armor_patch", "name_bn": "আর্মার প্যাচ", "telegraph_bonus_s": 0.0, "damage_mult": 1.0, "shield_break_mult": 1.08, "counter_mult": 1.0, "armor_pulse": 12.0, "heal_pulse": 0.0, "ally_damage_mult": 1.0, "beam_mult": 1.05, "stamina_gain": 2.0, "enemy_cd_add_s": 0.0, "combo_bonus": 0.0},
	{"id": "combo_boost", "name_bn": "কম্বো বুস্ট", "telegraph_bonus_s": 0.0, "damage_mult": 1.15, "shield_break_mult": 1.10, "counter_mult": 1.15, "armor_pulse": 0.0, "heal_pulse": 0.0, "ally_damage_mult": 1.0, "beam_mult": 1.0, "stamina_gain": 3.0, "enemy_cd_add_s": 0.0, "combo_bonus": 0.25},
	{"id": "tactical_scan", "name_bn": "ট্যাকটিক্যাল স্ক্যান", "telegraph_bonus_s": 0.25, "damage_mult": 1.05, "shield_break_mult": 1.15, "counter_mult": 1.10, "armor_pulse": 0.0, "heal_pulse": 0.0, "ally_damage_mult": 1.10, "beam_mult": 1.20, "stamina_gain": 2.0, "enemy_cd_add_s": 0.15, "combo_bonus": 0.05},
	{"id": "rhythm_parry", "name_bn": "রিদম প্যারি", "telegraph_bonus_s": 0.40, "damage_mult": 1.08, "shield_break_mult": 1.05, "counter_mult": 1.30, "armor_pulse": 2.0, "heal_pulse": 0.0, "ally_damage_mult": 1.0, "beam_mult": 1.0, "stamina_gain": 3.0, "enemy_cd_add_s": 0.10, "combo_bonus": 0.12},
	{"id": "team_calm_heal", "name_bn": "টিম কাম হিল", "telegraph_bonus_s": 0.05, "damage_mult": 1.0, "shield_break_mult": 1.0, "counter_mult": 1.0, "armor_pulse": 4.0, "heal_pulse": 6.0, "ally_damage_mult": 1.08, "beam_mult": 1.0, "stamina_gain": 3.0, "enemy_cd_add_s": 0.0, "combo_bonus": 0.0},
	{"id": "morale_bond", "name_bn": "মোরাল বন্ড", "telegraph_bonus_s": 0.05, "damage_mult": 1.06, "shield_break_mult": 1.05, "counter_mult": 1.08, "armor_pulse": 3.0, "heal_pulse": 2.0, "ally_damage_mult": 1.18, "beam_mult": 1.05, "stamina_gain": 3.5, "enemy_cd_add_s": 0.0, "combo_bonus": 0.08},
]

func seconds_left(game_seconds: int) -> int:
	tick(game_seconds)
	return maxi(0, expires_at - game_seconds) if active_id >= 0 else 0

## Bounded non-graphic arcade-arena perk for Campaign W & standalone Area Boss encounters.
## Does not modify civilian XP multipliers or cooldown rules.
func get_arena_perk(char_id: int) -> Dictionary:
	if char_id < 0 or char_id >= ARENA_PERKS.size():
		return {
			"id": "none", "name_bn": "সাধারণ", "channel": "", "active": false,
			"telegraph_bonus_s": 0.0, "damage_mult": 1.0, "shield_break_mult": 1.0,
			"counter_mult": 1.0, "armor_pulse": 0.0, "heal_pulse": 0.0,
			"ally_damage_mult": 1.0, "beam_mult": 1.0, "stamina_gain": 2.0,
			"enemy_cd_add_s": 0.0, "combo_bonus": 0.0,
		}
	var out: Dictionary = ARENA_PERKS[char_id].duplicate()
	var is_active: bool = active_id == char_id and (last_clock < 0 or last_clock < expires_at)
	out["channel"] = CHANNELS[char_id]
	out["active"] = is_active
	# Active F-ability gives a bounded +15% surge on multipliers/pulses without breaking balance caps.
	if is_active:
		out["damage_mult"] = minf(1.35, float(out["damage_mult"]) + 0.12)
		out["shield_break_mult"] = minf(1.45, float(out["shield_break_mult"]) + 0.12)
		out["counter_mult"] = minf(1.50, float(out["counter_mult"]) + 0.15)
		out["ally_damage_mult"] = minf(1.35, float(out["ally_damage_mult"]) + 0.10)
		out["beam_mult"] = minf(1.40, float(out["beam_mult"]) + 0.12)
		out["armor_pulse"] = float(out["armor_pulse"]) * 1.25
		out["heal_pulse"] = float(out["heal_pulse"]) * 1.25
	return out

