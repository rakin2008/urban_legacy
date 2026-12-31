extends RefCounted
## Strictly Fictional Arcade Underground Market / Fence Network (PG-13 game mechanics).
## 28 Specialized Buyers across the 15x15 km2 map:
##   7 Gold & Diamond Brokers
##   7 Antique & Relic Dealers
##   7 Unregistered Bike Buyers
##   7 Unregistered Car Buyers
## Supports fictional stash loot drops (Gold, Diamonds, Gems, Antiques + lucky LB bonus)
## and resale of unregistered vehicles (or legal registration at Workshop via vehicle_rig_v).

const SAVE_KEY := "underground_stash_v1"

const LOOT_ITEMS := {
	"gold_bar":      {"name":"Fictional Gold Bar",   "cat":"GOLD",    "val_tk":420000, "lb_chance":0.25},
	"diamond_ring":  {"name":"Diamond Relic Ring",   "cat":"GOLD",    "val_tk":680000, "lb_chance":0.35},
	"emerald_gem":   {"name":"Emerald Stone",        "cat":"GOLD",    "val_tk":290000, "lb_chance":0.20},
	"antique_clock": {"name":"Vintage Brass Clock",  "cat":"ANTIQUE", "val_tk":185000, "lb_chance":0.18},
	"royal_watch":   {"name":"Collector Watch",      "cat":"ANTIQUE", "val_tk":340000, "lb_chance":0.28},
	"heritage_art":  {"name":"Historic Canvas Piece","cat":"ANTIQUE", "val_tk":520000, "lb_chance":0.32},
}

# 28 Fictional Underground Buyers/Fences (7 per category!)
static var BUYERS: Array = []

var world = null
var services = null
var economy = null
var vehicle_rig = null

static func _build_buyers() -> Array:
	if not BUYERS.is_empty(): return BUYERS
	var defs := [
		["GOLD",    "Gold & Diamond Broker",  ["Old Dhaka","Skyline","Madhabdi","Mirpur","Gazipur","Bogura","Cox's"]],
		["ANTIQUE", "Antique & Relic Dealer", ["Lalbagh","Sadarghat","Campus","Hill Base","Forest","River","Mirpur"]],
		["BIKE",    "Unreg. Bike Buyer",      ["Delta","Mirpur","Tongi","Bogura","Madhabdi","Hill","Coast"]],
		["CAR",     "Unreg. Car Buyer",       ["Gazipur","Old Dhaka","Skyline","Noakhali","Bogura","River","Offroad"]],
	]
	var idx := 0
	for group in defs:
		var cat: String = str(group[0])
		var role: String = str(group[1])
		var areas: Array = group[2]
		for k in 7:
			var angle := float(idx) * (TAU / 28.0)
			var dist := 1400.0 + float((idx * 430) % 4400)
			BUYERS.append({
				"id": "fence_%02d" % idx,
				"name": "%s #%d (%s)" % [role, k + 1, str(areas[k])],
				"cat": cat,
				"area": str(areas[k]),
				"pos": Vector2(roundf(cos(angle) * dist), roundf(sin(angle) * dist)),
				"rate": 0.72 + float(k % 4) * 0.06, # Realistic resale margin
			})
			idx += 1
	return BUYERS

func all_buyers() -> Array:
	return _build_buyers()

func buyers_for_cat(cat: String) -> Array:
	var out: Array = []
	for b in _build_buyers():
		if str(b.cat) == cat: out.append(b)
	return out

func bind(w, svc, econ, vrig) -> void:
	_build_buyers()
	world = w; services = svc; economy = econ; vehicle_rig = vrig

func _stash() -> Dictionary:
	if services == null: return {}
	var raw = services.read_flag(SAVE_KEY, {})
	return raw if typeof(raw) == TYPE_DICTIONARY else {}

func stash_contents() -> Dictionary:
	return _stash().duplicate()

func loot_fictional_stash(source_label: String = "NPC Vault", seed_val: int = -1) -> Dictionary:
	var keys := LOOT_ITEMS.keys()
	var pick_idx := absi(seed_val if seed_val >= 0 else int(Time.get_ticks_msec())) % keys.size()
	var item_id := str(keys[pick_idx])
	var spec: Dictionary = LOOT_ITEMS[item_id]
	var st := _stash()
	st[item_id] = int(st.get(item_id, 0)) + 1
	if services != null: services.set_flag(SAVE_KEY, st)
	# Lucky Legacy Bond bonus drop!
	var lucky_lb := 0
	if ((pick_idx + (seed_val if seed_val >= 0 else 1)) % 3 == 0) and economy != null:
		lucky_lb = 15 + (pick_idx * 5)
		economy.award_lb(lucky_lb, "lucky_stash_%s_%d" % [item_id, int(st[item_id])], "loot")
	if world != null:
		if world.get("incidents") != null:
			world.incidents = mini(5, int(world.incidents) + 1)
		world.toast("💎 Looted %s from %s%s" % [str(spec.name), source_label, (" (+%d Lucky LB!)" % lucky_lb) if lucky_lb > 0 else ""])
	return {"ok": true, "item_id": item_id, "name": str(spec.name), "lucky_lb": lucky_lb}

func sell_loot(buyer_id: String, item_id: String) -> Dictionary:
	var buyer: Dictionary = {}
	for b in _build_buyers():
		if str(b.id) == buyer_id: buyer = b; break
	if buyer.is_empty(): return {"ok": false, "reason": "Buyer not found"}
	if not LOOT_ITEMS.has(item_id): return {"ok": false, "reason": "Unknown loot item"}
	var spec: Dictionary = LOOT_ITEMS[item_id]
	if str(buyer.cat) != str(spec.cat):
		return {"ok": false, "reason": "This buyer only accepts " + str(buyer.cat)}
	var st := _stash()
	var qty := int(st.get(item_id, 0))
	if qty <= 0: return {"ok": false, "reason": "None in stash"}
	st[item_id] = qty - 1
	if services != null: services.set_flag(SAVE_KEY, st)
	var payout := roundi(float(spec.val_tk) * float(buyer.rate))
	if services != null: services.earn(payout)
	if world != null and world.has_method("toast"):
		world.toast("Sold %s to %s (+%d TK)" % [str(spec.name), str(buyer.name), payout])
	return {"ok": true, "payout_tk": payout, "buyer": str(buyer.name)}

func sell_unregistered_vehicle(buyer_id: String, vid: String) -> Dictionary:
	if vehicle_rig == null: return {"ok": false, "reason": "Vehicle rig missing"}
	var buyer: Dictionary = {}
	for b in _build_buyers():
		if str(b.id) == buyer_id: buyer = b; break
	if buyer.is_empty(): return {"ok": false, "reason": "Buyer not found"}
	var v: Dictionary = vehicle_rig.spec(vid)
	if v.is_empty(): return {"ok": false, "reason": "Unknown vehicle"}
	var is_bike := str(v.type) == "BIKE"
	if is_bike and str(buyer.cat) != "BIKE": return {"ok": false, "reason": "Buyer does not buy bikes"}
	if not is_bike and str(buyer.cat) != "CAR": return {"ok": false, "reason": "Buyer does not buy cars"}
	if not vehicle_rig.remove_unregistered(vid):
		return {"ok": false, "reason": "Vehicle is not unregistered"}
	var base_tk := int(v.price) if str(v.curr) == "TK" else 5000000
	var payout := roundi(float(base_tk) * 0.42 * float(buyer.rate))
	if services != null: services.earn(payout)
	if world != null and world.has_method("toast"):
		world.toast("Sold unregistered %s (+%d TK)" % [str(v.name), payout])
	return {"ok": true, "payout_tk": payout, "vehicle_id": vid}
