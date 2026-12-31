extends RefCounted
## Part-by-Part Modular Character Rig & 210-Item Tiered Wardrobe Shop (30 ITEMS PER TIER x 7 TIERS = 210).
## Independent Slots: CAP, GLASSES, BODY, PANTS, SHOES (plus HAIR via salon_j).
## Area-specific local shops across 7 terrains: CITY, VILLAGE, HILL, FOREST, RIVER, OFFROAD, SEA.
## Realistic Bangladesh-scale BDT pricing (TK) for standard tiers & Legacy Bond (LB) for Legendary/Mythic exclusives.

const SAVE_KEY := "modular_rig_v1"
const SLOTS := ["CAP", "GLASSES", "BODY", "PANTS", "SHOES"]
const ZONES := ["CITY", "VILLAGE", "HILL", "FOREST", "RIVER", "OFFROAD", "SEA"]
const TIERS := ["COMMON", "NORMAL", "RARE", "GREAT", "EPIC", "LEGENDARY", "MYTHIC"]
const ITEMS_PER_TIER := 30

const TIER_COLORS := {
	"COMMON": Color("94a3b8"),
	"NORMAL": Color("e2e8f0"),
	"RARE": Color("38bdf8"),
	"GREAT": Color("4ade80"),
	"EPIC": Color("a78bfa"),
	"LEGENDARY": Color("fbbf24"),
	"MYTHIC": Color("f43f5e"),
}

const _SLOT_ITEMS := {
	"CAP":     ["Street Cap", "Sun Hat", "Field Cap", "Trek Hat", "Sport Helm", "Visor"],
	"GLASSES": ["Aviator", "Round Shades", "Sport Lens", "Dust Goggles", "Mirror Frame", "AR Visor"],
	"BODY":    ["Cotton Tee", "Khadi Panjabi", "Field Shirt", "Denim Jacket", "Windbreaker", "Tactical Coat"],
	"PANTS":   ["Denim Jeans", "Cargo Pant", "Soft Trouser", "Dry-Fit Pant", "Kevlar Pant", "Joggers"],
	"SHOES":   ["Canvas Sneaker", "Leather Sandal", "Runner Shoe", "Mud Boot", "Climb Boot", "Pro Kick"],
}
const _ZONE_PREFIX := {
	"CITY": "Mirpur", "VILLAGE": "Gram", "HILL": "Bandarban", "FOREST": "Sundarban",
	"RIVER": "Padma", "OFFROAD": "Rally", "SEA": "Coastal"
}
const _TIER_PALETTES := {
	"COMMON":    ["64748b", "475569", "334155", "1e293b", "78716c"],
	"NORMAL":    ["0284c7", "16a34a", "b45309", "4f46e5", "0f766e"],
	"RARE":      ["38bdf8", "22d3ee", "2dd4bf", "60a5fa", "34d399"],
	"GREAT":     ["4ade80", "a3e635", "fb923c", "10b981", "14b8a6"],
	"EPIC":      ["a78bfa", "8b5cf6", "c084fc", "e879f9", "6366f1"],
	"LEGENDARY": ["fbbf24", "f59e0b", "eab308", "d97706", "facc15"],
	"MYTHIC":    ["f43f5e", "e11d48", "ec4899", "06b6d4", "be123c"],
}
const _TIER_BASE_TK := {
	"COMMON": 450, "NORMAL": 1200, "RARE": 3200, "GREAT": 6800, "EPIC": 14500, "LEGENDARY": 28000, "MYTHIC": 65000
}
const _TIER_BASE_LB := {
	"LEGENDARY": 120, "MYTHIC": 260
}
const _TIER_AURAS := {
	"COMMON": "", "NORMAL": "", "RARE": "Mist Glint", "GREAT": "Trail Spark",
	"EPIC": "Neon Pulse", "LEGENDARY": "Golden Aura", "MYTHIC": "Mythic Plasma Flame"
}

# Populated deterministically: 7 tiers x 30 items = 210 unique part-by-part items!
static var ITEMS: Array = []

var world = null
var services = null
var economy = null
var active_slot := "CAP"
var filter_zone := "ALL" # "ALL" or any of ZONES

static func _build_catalog() -> Array:
	if not ITEMS.is_empty():
		return ITEMS
	# Free starter defaults (1 per slot inside COMMON)
	var starters := {
		"CAP": "common_00", "GLASSES": "common_01", "BODY": "common_02", "PANTS": "common_03", "SHOES": "common_04"
	}
	for ti in TIERS.size():
		var tier: String = TIERS[ti]
		var pal: Array = _TIER_PALETTES[tier]
		for k in ITEMS_PER_TIER:
			var slot: String = SLOTS[k % SLOTS.size()]
			var zone: String = ZONES[(ti * 3 + k) % ZONES.size()]
			var noun_arr: Array = _SLOT_ITEMS[slot]
			var noun: String = noun_arr[(k / SLOTS.size()) % noun_arr.size()]
			var item_id := "%s_%02d" % [tier.to_lower(), k]
			var is_starter: bool = (tier == "COMMON" and str(starters.get(slot, "")) == item_id)
			var use_lb: bool = (tier in ["LEGENDARY", "MYTHIC"]) and (k % 2 == 1)
			var price: int = 0
			var curr := "LB" if use_lb else "TK"
			if not is_starter:
				if use_lb:
					price = int(_TIER_BASE_LB[tier]) + (k % 10) * 18
				else:
					var mult := 1.0 + float(k % 6) * 0.14
					if slot in ["CAP", "GLASSES"]: mult *= 0.68
					elif slot == "SHOES": mult *= 0.85
					price = roundi(float(_TIER_BASE_TK[tier]) * mult)
			var style_tag := "none"
			if slot == "CAP":
				style_tag = "helmet" if (ti >= 5 or noun == "Sport Helm") else ("hat" if (zone in ["VILLAGE", "FOREST"] or noun in ["Sun Hat", "Trek Hat"]) else "cap")
			elif slot == "GLASSES":
				style_tag = "visor" if (ti >= 6 or noun == "AR Visor") else ("goggles" if (zone == "OFFROAD" or noun in ["Dust Goggles", "Sport Lens"]) else "shades")
			elif slot == "BODY":
				style_tag = "panjabi" if noun == "Khadi Panjabi" else ("coat" if (noun == "Tactical Coat" or ti >= 5) else ("jacket" if noun in ["Denim Jacket", "Windbreaker", "Field Shirt"] else "tee"))
			elif slot == "PANTS":
				style_tag = "cargo" if noun in ["Cargo Pant", "Kevlar Pant"] else ("joggers" if noun in ["Joggers", "Dry-Fit Pant"] else "jeans")
			elif slot == "SHOES":
				style_tag = "sandal" if noun == "Leather Sandal" else ("boot" if noun in ["Mud Boot", "Climb Boot"] else "sneaker")
			ITEMS.append({
				"id": item_id,
				"slot": slot,
				"name": "%s %s %s" % [str(_ZONE_PREFIX[zone]), noun, ["I","II","III","IV","V","VI"][int(k / 5) % 6]],
				"tier": tier,
				"zone": zone,
				"curr": curr,
				"price": price,
				"starter": is_starter,
				"color": str(pal[k % pal.size()]),
				"buff_hp": (ti + 1) * (4 if slot == "BODY" else (3 if slot == "PANTS" else 2)),
				"buff_spd": (ti + 1) * (2 if slot == "SHOES" else 1),
				"aura": str(_TIER_AURAS[tier]),
				"style": style_tag,
			})
	return ITEMS

func all_items() -> Array:
	return _build_catalog()

func count_for_tier(tier: String) -> int:
	var n := 0
	for it in _build_catalog():
		if str(it.tier) == tier: n += 1
	return n

func bind(w, svc, econ) -> void:
	_build_catalog()
	world = w
	services = svc
	economy = econ
	_ensure_defaults()

func ready() -> bool:
	return services != null

func _state() -> Dictionary:
	if not ready(): return _default_state()
	var raw = services.read_flag(SAVE_KEY, {})
	if typeof(raw) != TYPE_DICTIONARY or raw.is_empty():
		var ds := _default_state()
		services.set_flag(SAVE_KEY, ds)
		return ds
	return raw

func _default_state() -> Dictionary:
	var owned: Array = []
	for it in _build_catalog():
		if bool(it.starter): owned.append(str(it.id))
	return {
		"owned": owned,
		"equipped": {
			"CAP": "common_00", "GLASSES": "common_01", "BODY": "common_02", "PANTS": "common_03", "SHOES": "common_04"
		}
	}

func _ensure_defaults() -> void:
	if not ready(): return
	var st := _state()
	if not st.has("owned"): st["owned"] = []
	var owned: Array = st["owned"]
	for it in _build_catalog():
		if bool(it.starter) and not owned.has(str(it.id)):
			owned.append(str(it.id))
	if not st.has("equipped"): st["equipped"] = _default_state()["equipped"]
	var eq: Dictionary = st["equipped"]
	var def_eq: Dictionary = _default_state()["equipped"]
	for s in SLOTS:
		if not eq.has(s) or spec(str(eq[s])).is_empty():
			eq[s] = def_eq[s]
	services.set_flag(SAVE_KEY, st)

func by_slot(slot_name: String, zone_filter: String = "") -> Array:
	var zf := filter_zone if zone_filter.is_empty() else zone_filter
	var out: Array = []
	for it in _build_catalog():
		if str(it.slot) != slot_name: continue
		if zf != "ALL" and str(it.zone) != zf: continue
		out.append(it)
	return out

func by_zone(zone_name: String) -> Array:
	var out: Array = []
	for it in _build_catalog():
		if str(it.zone) == zone_name: out.append(it)
	return out

func spec(item_id: String) -> Dictionary:
	for it in _build_catalog():
		if str(it.id) == item_id: return it
	return {}

func is_owned(item_id: String) -> bool:
	return (_state().get("owned", []) as Array).has(item_id)

func equipped_id(slot_name: String) -> String:
	return str((_state().get("equipped", {}) as Dictionary).get(slot_name, ""))

func total_buffs() -> Dictionary:
	var hp := 0; var spd := 0; var auras: Array = []
	var eq: Dictionary = _state().get("equipped", {})
	for slot_name in SLOTS:
		var it := spec(str(eq.get(slot_name, "")))
		if it.is_empty(): continue
		hp += int(it.get("buff_hp", 0))
		spd += int(it.get("buff_spd", 0))
		var au := str(it.get("aura", ""))
		if not au.is_empty() and not auras.has(au): auras.append(au)
	return {"hp_bonus": hp, "speed_bonus": spd, "auras": auras}

func equip_part(item_id: String) -> bool:
	var it := spec(item_id)
	if it.is_empty() or not is_owned(item_id): return false
	var st := _state()
	(st["equipped"] as Dictionary)[str(it.slot)] = item_id
	if ready(): services.set_flag(SAVE_KEY, st)
	apply_slot_to_hero(str(it.slot), it)
	if world != null and world.has_method("toast"):
		world.toast("%s: %s (%s)" % [str(it.slot), str(it.name), str(it.tier)])
	return true

func buy_part(item_id: String) -> Dictionary:
	var it := spec(item_id)
	if it.is_empty(): return {"ok": false, "reason": "Unknown item"}
	if is_owned(item_id):
		equip_part(item_id)
		return {"ok": true, "already_owned": true}
	var price := int(it.price)
	var curr := str(it.curr)
	if price > 0:
		if curr == "LB":
			if economy == null or not economy.spend_lb(price, "dress_" + item_id):
				return {"ok": false, "reason": "Insufficient Legacy Bond (LB)"}
		else:
			if not ready() or not services.spend(price):
				return {"ok": false, "reason": "Insufficient TAKA (TK %d)" % price}
	var st := _state()
	(st["owned"] as Array).append(item_id)
	(st["equipped"] as Dictionary)[str(it.slot)] = item_id
	if ready(): services.set_flag(SAVE_KEY, st)
	apply_slot_to_hero(str(it.slot), it)
	if world != null and world.has_method("toast"):
		world.toast("Unlocked %s [%s]: %s" % [str(it.slot), str(it.tier), str(it.name)])
	return {"ok": true, "item_id": item_id}

# Apply ONLY the single changed slot onto the 3D hero rig using real skinned garment meshes & Head BoneAttachment3D!
func apply_slot_to_hero(slot_name: String, it: Dictionary) -> void:
	if world == null or world.get("player") == null or world.player.get("hero") == null: return
	var hero = world.player.hero
	if hero.get("rig") == null: return
	var col := Color(str(it.get("color", "ffffff"))) if str(it.get("color", "000000")) != "000000" else Color.TRANSPARENT
	var style_tag := str(it.get("style", "none"))
	match slot_name:
		"BODY":
			if hero.rig.get("mat") != null: hero.rig.mat.set_shader_parameter("shirt", col)
			if hero.rig.has_method("set_modular_garment"):
				hero.rig.set_modular_garment("BODY", style_tag, col)
		"PANTS":
			if hero.rig.get("mat") != null: hero.rig.mat.set_shader_parameter("denim", col)
			if hero.rig.has_method("set_modular_garment"):
				hero.rig.set_modular_garment("PANTS", style_tag, col)
		"SHOES":
			if hero.rig.get("mat") != null: hero.rig.mat.set_shader_parameter("trim", col)
			if hero.rig.has_method("set_modular_garment"):
				hero.rig.set_modular_garment("SHOES", style_tag, col)
		"CAP":
			if hero.rig.has_method("set_modular_head_prop"):
				hero.rig.set_modular_head_prop("CAP", style_tag, col)
		"GLASSES":
			if hero.rig.has_method("set_modular_head_prop"):
				hero.rig.set_modular_head_prop("GLASSES", style_tag, col)

func apply_all_to_hero() -> void:
	var eq: Dictionary = _state().get("equipped", {})
	for slot_name in SLOTS:
		var it := spec(str(eq.get(slot_name, "")))
		if not it.is_empty(): apply_slot_to_hero(slot_name, it)
