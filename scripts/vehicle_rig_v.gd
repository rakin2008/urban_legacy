extends RefCounted
## Part-by-Part Modular Vehicle Rig & 126-Model Area-Specific Catalog (7 AREAS x 18 MODELS = 126).
## Areas: CITY, VILLAGE, HILL, FOREST, RIVER, OFFROAD, SEA.
## Types: CAR, BIKE, OFFROAD, BOAT. Tiers: COMMON..MYTHIC (BOOST strictly for RARE+ higher tiers!).
## Realistic Bangladesh-scale BDT pricing, Workshop Body/Tire/Puncture/Engine/Nitro repairs,
## 8 Part-by-Part Upgrades (Lv 0-5), and Legal Registration Support for stolen/unregistered vehicles.
## Preserves Fleet.STOCK indices 0..23 untouched.

const SAVE_KEY := "vehicle_rig_v1"
const TYPES := ["CAR", "BIKE", "OFFROAD", "BOAT"]
const ZONES := ["CITY", "VILLAGE", "HILL", "FOREST", "RIVER", "OFFROAD", "SEA"]
const TIERS := ["COMMON", "NORMAL", "RARE", "GREAT", "EPIC", "LEGENDARY", "MYTHIC"]
const BOOST_TIERS := ["RARE", "GREAT", "EPIC", "LEGENDARY", "MYTHIC"]
const MODELS_PER_ZONE := 18

const UPGRADE_PARTS := [
	{"id":"engine",     "name":"Engine Core",      "base_tk":22000, "desc":"Top speed & torque"},
	{"id":"turbo",      "name":"Turbo / Boost",    "base_tk":35000, "desc":"Nitro boost power & duration"},
	{"id":"tires",      "name":"Grip Tires / Prop","base_tk":14000, "desc":"Cornering & puncture resist"},
	{"id":"body",       "name":"Body Armor Panel", "base_tk":28000, "desc":"Body durability & impact defense"},
	{"id":"brakes",     "name":"Ceramic Brakes",   "base_tk":12000, "desc":"Shorter braking distance"},
	{"id":"suspension", "name":"Hill Suspension",  "base_tk":18000, "desc":"Smooth village/hill/off-road ride"},
	{"id":"exhaust",    "name":"Exhaust VFX",      "base_tk":16000, "desc":"Backfire sparks & sound roar"},
	{"id":"neon",       "name":"Underbody Neon",   "base_tk":20000, "desc":"Tier glow & night aura"},
]

const _ZONE_NAMES := {
	"CITY":    ["Dhaka", "Mirpur", "Gulshan", "Metro", "Legacy", "Urban"],
	"VILLAGE": ["Gram", "Polli", "Haat", "Khet", "Shyamol", "Bangla"],
	"HILL":    ["Bandarban", "Nilgiri", "Sajek", "Alpine", "Ridge", "Cloud"],
	"FOREST":  ["Sundarban", "Mangrove", "Jungle", "Ranger", "Emerald", "Shadow"],
	"RIVER":   ["Padma", "Meghna", "Jamuna", "Delta", "River", "Tide"],
	"OFFROAD": ["Dakar", "Dune", "Canyon", "Titan", "Nomad", "Mud"],
	"SEA":     ["Cox's", "Marine", "Ocean", "Coral", "Saint", "Bay"],
}
const _TYPE_NOUNS := {
	"CAR":     ["BM-X Sport Sedan", "Luxury SUV", "GT Supercar", "Executive M5", "Coupe Turbo", "Hypercar V12"],
	"BIKE":    ["Mountain Cycle", "150R Street", "Classic 350", "Dirt-X Cross", "Superbike R1", "Cyber-Bike"],
	"OFFROAD": ["4x4 Jeep", "Boss 6x6 Range", "Heavy Cargo Truck", "Mud Crawler", "Rally SUV", "Titan 6x6"],
	"BOAT":    ["Speedboat", "JetSki Turbo", "River Launch", "Sea Cruiser", "Coastal Yacht", "Hydro Catamaran"],
}
const _ZONE_TYPES := {
	"CITY":    ["CAR","CAR","CAR","CAR","CAR","CAR","CAR","CAR","BIKE","BIKE","BIKE","BIKE","BIKE","BIKE","OFFROAD","OFFROAD","OFFROAD","OFFROAD"],
	"VILLAGE": ["CAR","CAR","CAR","CAR","BIKE","BIKE","BIKE","BIKE","BIKE","OFFROAD","OFFROAD","OFFROAD","OFFROAD","OFFROAD","BOAT","BOAT","BOAT","BOAT"],
	"HILL":    ["CAR","CAR","BIKE","BIKE","BIKE","BIKE","BIKE","OFFROAD","OFFROAD","OFFROAD","OFFROAD","OFFROAD","OFFROAD","OFFROAD","OFFROAD","OFFROAD","CAR","CAR"],
	"FOREST":  ["BIKE","BIKE","BIKE","BIKE","OFFROAD","OFFROAD","OFFROAD","OFFROAD","OFFROAD","OFFROAD","OFFROAD","OFFROAD","BOAT","BOAT","BOAT","BOAT","CAR","CAR"],
	"RIVER":   ["BOAT","BOAT","BOAT","BOAT","BOAT","BOAT","BOAT","BOAT","BOAT","BOAT","CAR","CAR","BIKE","BIKE","OFFROAD","OFFROAD","OFFROAD","OFFROAD"],
	"OFFROAD": ["OFFROAD","OFFROAD","OFFROAD","OFFROAD","OFFROAD","OFFROAD","OFFROAD","OFFROAD","OFFROAD","OFFROAD","BIKE","BIKE","BIKE","BIKE","BIKE","CAR","CAR","CAR"],
	"SEA":     ["BOAT","BOAT","BOAT","BOAT","BOAT","BOAT","BOAT","BOAT","BOAT","CAR","CAR","CAR","BIKE","BIKE","BIKE","OFFROAD","OFFROAD","OFFROAD"],
}
const _TIER_KMH := {"COMMON": 85, "NORMAL": 135, "RARE": 175, "GREAT": 208, "EPIC": 238, "LEGENDARY": 272, "MYTHIC": 310}
const _TIER_BOOST := {"COMMON": 1.0, "NORMAL": 1.0, "RARE": 1.18, "GREAT": 1.24, "EPIC": 1.30, "LEGENDARY": 1.38, "MYTHIC": 1.48}
const _TIER_AURA := {"COMMON":"","NORMAL":"","RARE":"Aqua/Cyan Trail","GREAT":"Trail Sparks","EPIC":"Twin Flame VFX","LEGENDARY":"Golden Storm Aura","MYTHIC":"Mythic Plasma Wave"}

# Realistic Bangladesh-scale prices (TK)
const _REAL_PRICES_TK := {
	"CAR":     {"COMMON": 950000, "NORMAL": 2400000, "RARE": 5200000, "GREAT": 9500000, "EPIC": 18000000, "LEGENDARY": 38000000, "MYTHIC": 75000000},
	"BIKE":    {"COMMON": 115000, "NORMAL": 245000,  "RARE": 480000,  "GREAT": 850000,  "EPIC": 1650000,  "LEGENDARY": 3200000,  "MYTHIC": 6800000},
	"OFFROAD": {"COMMON": 1800000,"NORMAL": 4200000, "RARE": 8500000, "GREAT": 14500000,"EPIC": 26000000, "LEGENDARY": 48000000, "MYTHIC": 90000000},
	"BOAT":    {"COMMON": 140000, "NORMAL": 580000,  "RARE": 2100000, "GREAT": 4800000, "EPIC": 12000000, "LEGENDARY": 29000000, "MYTHIC": 65000000},
}
const _TIER_LB := {"LEGENDARY": 240, "MYTHIC": 520}

static var CATALOG: Array = []

var world = null
var services = null
var economy = null
var boost_timer := 0.0
var boost_cooldown := 0.0
var active_type := "CAR"
var filter_zone := "ALL"
var selected_vehicle_id := "city_00"

static func _build_catalog() -> Array:
	if not CATALOG.is_empty(): return CATALOG
	for zi in ZONES.size():
		var zone: String = ZONES[zi]
		var znames: Array = _ZONE_NAMES[zone]
		var ztypes: Array = _ZONE_TYPES[zone]
		for k in MODELS_PER_ZONE:
			var tp: String = ztypes[k]
			var tier: String = TIERS[k % TIERS.size()]
			var vid := "%s_%02d" % [zone.to_lower(), k]
			var starter: bool = (zone == "CITY" and k == 0) or (zone == "CITY" and k == 8)
			var use_lb: bool = (tier in ["LEGENDARY", "MYTHIC"]) and (k % 3 == 0)
			var price := 0
			var curr := "LB" if use_lb else "TK"
			if not starter:
				if use_lb:
					price = int(_TIER_LB[tier]) + (k % 4) * 35
				else:
					price = roundi(float(_REAL_PRICES_TK[tp][tier]) * (1.0 + float(k % 5) * 0.09))
			var kmh_base := int(_TIER_KMH[tier])
			if tp == "BOAT": kmh_base = roundi(float(kmh_base) * 0.56)
			elif tp == "OFFROAD": kmh_base = roundi(float(kmh_base) * 0.78)
			var fidx := (zi * 3 + k) % 24
			if tp == "BIKE": fidx = [1, 5, 6, 17, 23][k % 5]
			elif tp == "OFFROAD": fidx = [8, 10, 11, 22][k % 4]
			elif tp == "BOAT": fidx = [0, 9, 13, 16, 20][k % 5]
			var nouns: Array = _TYPE_NOUNS[tp]
			CATALOG.append({
				"id": vid,
				"fleet_idx": fidx,
				"name": "%s %s %s" % [str(znames[k % znames.size()]), str(nouns[int(k / 3) % nouns.size()]), ["S","GT","Pro","X","RS","EX"][k % 6]],
				"type": tp,
				"zone": zone,
				"tier": tier,
				"curr": curr,
				"price": price,
				"starter": starter,
				"top_kmh": kmh_base,
				"boost": float(_TIER_BOOST[tier]),
				"aura": str(_TIER_AURA[tier]),
				"reg_fee_tk": maxi(15000, roundi(float(_REAL_PRICES_TK[tp][tier]) * 0.08)),
			})
	return CATALOG

func all_models() -> Array:
	return _build_catalog()

func bind(w, svc, econ) -> void:
	_build_catalog()
	world = w; services = svc; economy = econ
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

func _default_part_state() -> Dictionary:
	return {
		"body_hp": 100.0, "tires_hp": 100.0, "tire_punctured": false,
		"engine_hp": 100.0, "nitro_hp": 100.0, "registered": true,
		"upgrades": {"engine":0,"turbo":0,"tires":0,"body":0,"brakes":0,"suspension":0,"exhaust":0,"neon":0}
	}

func _default_state() -> Dictionary:
	var owned: Array = []
	var parts: Dictionary = {}
	for v in _build_catalog():
		if bool(v.starter): owned.append(str(v.id))
		parts[str(v.id)] = _default_part_state()
	return {"owned": owned, "unregistered": [], "parts": parts, "equipped": {"CAR":"city_00","BIKE":"city_08","OFFROAD":"","BOAT":""}}

func _ensure_defaults() -> void:
	if not ready(): return
	var st := _state()
	if not st.has("owned"): st["owned"] = []
	if not st.has("unregistered"): st["unregistered"] = []
	if not st.has("parts"): st["parts"] = {}
	var owned: Array = st["owned"]
	var parts: Dictionary = st["parts"]
	for v in _build_catalog():
		var vid := str(v.id)
		if bool(v.starter) and not owned.has(vid): owned.append(vid)
		if not parts.has(vid): parts[vid] = _default_part_state()
	services.set_flag(SAVE_KEY, st)

func by_type(t_name: String, zone_filter: String = "") -> Array:
	var zf := filter_zone if zone_filter.is_empty() else zone_filter
	var out: Array = []
	for v in _build_catalog():
		if str(v.type) != t_name: continue
		if zf != "ALL" and str(v.zone) != zf: continue
		out.append(v)
	return out

func by_zone(zone_name: String) -> Array:
	var out: Array = []
	for v in _build_catalog():
		if str(v.zone) == zone_name: out.append(v)
	return out

func spec(vid: String) -> Dictionary:
	for v in _build_catalog():
		if str(v.id) == vid: return v
	return {}

func is_owned(vid: String) -> bool:
	return (_state().get("owned", []) as Array).has(vid)

func unregistered_list() -> Array:
	return (_state().get("unregistered", []) as Array).duplicate()

func add_unregistered(vid: String) -> bool:
	var v := spec(vid)
	if v.is_empty() or not ready(): return false
	var st := _state()
	var unr: Array = st.get("unregistered", [])
	if not unr.has(vid): unr.append(vid)
	st["unregistered"] = unr
	services.set_flag(SAVE_KEY, st)
	return true

# Legal Workshop Registration -> moves unregistered vehicle into permanent owned garage!
func register_vehicle(vid: String) -> Dictionary:
	var v := spec(vid)
	if v.is_empty() or not ready(): return {"ok": false, "reason": "Unknown vehicle"}
	var st := _state()
	var unr: Array = st.get("unregistered", [])
	if not unr.has(vid): return {"ok": false, "reason": "Not an unregistered vehicle"}
	var fee := int(v.get("reg_fee_tk", 50000))
	if not services.spend(fee):
		return {"ok": false, "reason": "Need TK %d registration fee" % fee}
	unr.erase(vid)
	st["unregistered"] = unr
	var owned: Array = st.get("owned", [])
	if not owned.has(vid): owned.append(vid)
	st["owned"] = owned
	st["parts"][vid]["registered"] = true
	services.set_flag(SAVE_KEY, st)
	if world != null and world.has_method("toast"):
		world.toast("Registered at Workshop! %s is now yours (-%d TK)" % [str(v.name), fee])
	return {"ok": true, "fee_tk": fee, "vehicle_id": vid}

func remove_unregistered(vid: String) -> bool:
	if not ready(): return false
	var st := _state()
	var unr: Array = st.get("unregistered", [])
	if not unr.has(vid): return false
	unr.erase(vid)
	st["unregistered"] = unr
	services.set_flag(SAVE_KEY, st)
	return true

func parts_of(vid: String) -> Dictionary:
	return (_state().get("parts", {}) as Dictionary).get(vid, _default_part_state())

func buy_vehicle(vid: String) -> Dictionary:
	var v := spec(vid)
	if v.is_empty(): return {"ok": false, "reason": "Unknown vehicle"}
	if is_owned(vid): return equip_vehicle(vid)
	var price := int(v.price)
	var curr := str(v.curr)
	if price > 0:
		if curr == "LB":
			if economy == null or not economy.spend_lb(price, "veh_" + vid):
				return {"ok": false, "reason": "Insufficient Legacy Bond (LB)"}
		else:
			if not ready() or not services.spend(price):
				return {"ok": false, "reason": "Insufficient TAKA (TK %d)" % price}
	var st := _state()
	(st["owned"] as Array).append(vid)
	(st["equipped"] as Dictionary)[str(v.type)] = vid
	if ready(): services.set_flag(SAVE_KEY, st)
	selected_vehicle_id = vid
	if world != null and world.has_method("toast"):
		world.toast("Bought %s [%s]" % [str(v.name), str(v.tier)])
	return {"ok": true, "vehicle_id": vid}

func equip_vehicle(vid: String) -> Dictionary:
	var v := spec(vid)
	if v.is_empty() or not is_owned(vid): return {"ok": false, "reason": "Not owned"}
	var st := _state()
	(st["equipped"] as Dictionary)[str(v.type)] = vid
	if ready(): services.set_flag(SAVE_KEY, st)
	selected_vehicle_id = vid
	if world != null and world.has_method("toast"):
		world.toast("Active %s: %s" % [str(v.type), str(v.name)])
	return {"ok": true, "vehicle_id": vid}

func apply_damage(vid: String, part_name: String, amount: float) -> void:
	if not ready(): return
	var st := _state()
	var ps: Dictionary = st.get("parts", {}).get(vid, _default_part_state())
	match part_name:
		"body": ps["body_hp"] = maxf(0.0, float(ps.get("body_hp", 100.0)) - amount)
		"engine": ps["engine_hp"] = maxf(0.0, float(ps.get("engine_hp", 100.0)) - amount)
		"tires":
			ps["tires_hp"] = maxf(0.0, float(ps.get("tires_hp", 100.0)) - amount)
			if float(ps["tires_hp"]) <= 20.0: ps["tire_punctured"] = true
	st["parts"][vid] = ps
	services.set_flag(SAVE_KEY, st)

func repair_part(vid: String, part_name: String) -> Dictionary:
	if not ready(): return {"ok": false}
	var st := _state()
	var ps: Dictionary = st.get("parts", {}).get(vid, _default_part_state())
	var cost := 1200
	match part_name:
		"body": cost = 4500
		"tires": cost = 1800
		"engine": cost = 6500
		"nitro": cost = 1500
	if not services.spend(cost):
		return {"ok": false, "reason": "Insufficient TAKA (TK %d)" % cost}
	match part_name:
		"body": ps["body_hp"] = 100.0
		"tires": ps["tires_hp"] = 100.0; ps["tire_punctured"] = false
		"engine": ps["engine_hp"] = 100.0
		"nitro": ps["nitro_hp"] = 100.0
	st["parts"][vid] = ps
	services.set_flag(SAVE_KEY, st)
	if world != null and world.has_method("toast"):
		world.toast("Workshop repaired %s (-%d TK)" % [part_name.to_upper(), cost])
	return {"ok": true, "cost": cost, "part": part_name}

func upgrade_part(vid: String, upgrade_id: String) -> Dictionary:
	if not ready() or not is_owned(vid): return {"ok": false, "reason": "Vehicle not owned"}
	var st := _state()
	var ps: Dictionary = st.get("parts", {}).get(vid, _default_part_state())
	var ups: Dictionary = ps.get("upgrades", {})
	var cur_lv := int(ups.get(upgrade_id, 0))
	if cur_lv >= 5: return {"ok": false, "reason": "Already MAX Lv 5"}
	var base_cost := 15000
	for u in UPGRADE_PARTS:
		if str(u.id) == upgrade_id: base_cost = int(u.base_tk); break
	var cost := base_cost * (cur_lv + 1)
	if not services.spend(cost):
		return {"ok": false, "reason": "Insufficient TAKA (TK %d)" % cost}
	ups[upgrade_id] = cur_lv + 1
	ps["upgrades"] = ups
	st["parts"][vid] = ps
	services.set_flag(SAVE_KEY, st)
	if world != null and world.has_method("toast"):
		world.toast("Upgraded %s to Lv %d!" % [upgrade_id.to_upper(), cur_lv + 1])
	return {"ok": true, "level": cur_lv + 1, "cost": cost}

func has_boost(vid: String = "") -> bool:
	var v := spec(selected_vehicle_id if vid.is_empty() else vid)
	return not v.is_empty() and BOOST_TIERS.has(str(v.get("tier", "COMMON")))

func trigger_boost() -> bool:
	if not has_boost():
		if world != null and world.has_method("toast"):
			world.toast("Boost is available on Rare+ higher-tier vehicles only!")
		return false
	if boost_cooldown > 0.0:
		if world != null and world.has_method("toast"):
			world.toast("Boost recharging (%.1fs)" % boost_cooldown)
		return false
	boost_timer = 2.6; boost_cooldown = 5.0
	if world != null:
		if world.get("sound") != null: world.sound.play("pulse")
		if world.get("player") != null and world.player.ride != null:
			world.player.ride.speed = clampf(world.player.ride.speed * 1.28 + 4.5, -20.0, 86.0)
		if world.has_method("toast"): world.toast("⚡ NITRO BOOST ACTIVE!")
	return true

func tick(dt: float) -> void:
	if boost_timer > 0.0: boost_timer = maxf(0.0, boost_timer - dt)
	if boost_cooldown > 0.0: boost_cooldown = maxf(0.0, boost_cooldown - dt)
