extends RefCounted
## Wholesome Fictional NPC Friendship, Relationship, Dating & Car-Ride System.
## Strictly fictional, consensual, non-explicit PG-13 social bonding gameplay.
##
## Features:
## - 12 fictional adult local NPCs across Dhaka, Madhabdi, Village, Hill & Coast.
## - Progression: STRANGER -> ACQUAINTANCE -> FRIEND -> CLOSE_FRIEND -> DATING -> PARTNER.
## - Daily chat, gift giving (favorite gift bonus), cafe/restaurant/park/beach dates,
##   consensual relationship proposals, amicable breakups, and scenic car rides
##   with live distance tracking and shared memory log.
## - Fully persisted via services11 flag "npc_rel_s_v1".

const SAVE_KEY := "npc_rel_s_v1"

const STAGES := ["STRANGER", "ACQUAINTANCE", "FRIEND", "CLOSE_FRIEND", "DATING", "PARTNER"]

const GIFTS := {
	"coffee_box": {"name": "Artisan Coffee Box", "price": 120, "bonus": 8},
	"flower":     {"name": "Fresh Flower Bouquet", "price": 160, "bonus": 10},
	"book":       {"name": "Classic Poetry Book", "price": 220, "bonus": 11},
	"chocolate":  {"name": "Sweet Chocolate Pack", "price": 180, "bonus": 9},
	"watch":      {"name": "Minimal Wristwatch", "price": 950, "bonus": 16},
	"scarf":      {"name": "Handloom Silk Scarf", "price": 480, "bonus": 14},
}

const DATE_VENUES := {
	"cafe":       {"name": "Mirpur Rooftop Cafe",     "cost": 180, "affinity": 10, "trust": 8},
	"restaurant": {"name": "Lakeview Bistro",         "cost": 320, "affinity": 14, "trust": 10},
	"park":       {"name": "City Botanical Park",     "cost": 0,   "affinity": 8,  "trust": 9},
	"cinema":     {"name": "Metro Cineplex",          "cost": 260, "affinity": 12, "trust": 7},
	"riverfront": {"name": "Buriganga Sunset Ghat",   "cost": 60,  "affinity": 11, "trust": 11},
	"beach":      {"name": "Cox's Bazar Sea Deck",    "cost": 450, "affinity": 18, "trust": 14},
}

const NPCS := [
	{"id": "npc_nadia",   "name": "Nadia",   "region": "Dhaka",    "job": "Architect",        "fav_gift": "book",       "fav_venue": "cafe",       "ride_line": "ঢাকার সন্ধ্যাটা গাড়ির জানালা দিয়ে দারুণ লাগে!"},
	{"id": "npc_tashfiq", "name": "Tashfiq", "region": "Dhaka",    "job": "Photographer",     "fav_gift": "coffee_box", "fav_venue": "park",       "ride_line": "দারুণ ফ্রেম! এখানে একটু থামলে একটা ছবি তুলব।"},
	{"id": "npc_farhana", "name": "Farhana", "region": "Dhaka",    "job": "Cafe Owner",       "fav_gift": "coffee_box", "fav_venue": "restaurant", "ride_line": "আজকের ড্রাইভটা সত্যিই খুব আরামদায়ক লাগছে।"},
	{"id": "npc_sajid",   "name": "Sajid",   "region": "Dhaka",    "job": "Music Producer",   "fav_gift": "watch",      "fav_venue": "cinema",     "ride_line": "গানের ছন্দে লং ড্রাইভ—এর চেয়ে ভালো কিছু হয় না!"},
	{"id": "npc_mehjabin","name": "Mehjabin","region": "Madhabdi", "job": "Textile Designer", "fav_gift": "scarf",      "fav_venue": "riverfront", "ride_line": "মাধবদীর এই রাস্তাটা আমার খুব পছন্দের।"},
	{"id": "npc_shakib",  "name": "Shakib",  "region": "Madhabdi", "job": "Auto Engineer",    "fav_gift": "coffee_box", "fav_venue": "cafe",       "ride_line": "তোমার গাড়ির টিউনিংটা কিন্তু দারুণ স্মুথ!"},
	{"id": "npc_laboni",  "name": "Laboni",  "region": "Village",  "job": "Florist",          "fav_gift": "flower",     "fav_venue": "park",       "ride_line": "সবুজ মাঠের বাতাসটা মন ভালো করে দেয়!"},
	{"id": "npc_imran",   "name": "Imran",   "region": "Village",  "job": "Boat Guide",       "fav_gift": "chocolate",  "fav_venue": "riverfront", "ride_line": "নদীর পাড় ধরে গাড়ি চালানোর মজাই আলাদা।"},
	{"id": "npc_tania",   "name": "Tania",   "region": "Hill",     "job": "Tea Curator",      "fav_gift": "book",       "fav_venue": "cafe",       "ride_line": "পাহাড়ি কুয়াশার ভেতর দিয়ে ড্রাইভ—অসাধারণ!"},
	{"id": "npc_rafiq",   "name": "Rafiq",   "region": "Hill",     "job": "Trail Ranger",     "fav_gift": "watch",      "fav_venue": "park",       "ride_line": "নিরাপদ গতিতে চালাচ্ছ—এটাই প্রকৃত ড্রাইভারের গুণ।"},
	{"id": "npc_sumaiya", "name": "Sumaiya", "region": "Coast",    "job": "Travel Blogger",   "fav_gift": "flower",     "fav_venue": "beach",      "ride_line": "সমুদ্রের ধারের এই মেরিন ড্রাইভ যেন স্বপ্নের মতো!"},
	{"id": "npc_adnan",   "name": "Adnan",   "region": "Coast",    "job": "Resort Chef",      "fav_gift": "chocolate",  "fav_venue": "restaurant", "ride_line": "ড্রাইভ শেষে আজ আমার রেস্টুরেন্টে ডিনার করো!"},
]

var services
var economy
var bonds: Dictionary = {}
var riding_npc_id: String = ""
var ride_distance_km: float = 0.0
var ride_safe_drive: bool = true

func bind(services_adapter, economy_adapter = null) -> void:
	services = services_adapter
	economy = economy_adapter
	load_state()

func load_state() -> void:
	bonds.clear()
	riding_npc_id = ""
	ride_distance_km = 0.0
	if services == null:
		return
	var raw = services.read_flag(SAVE_KEY, {})
	if raw is Dictionary:
		var b = raw.get("bonds", {})
		if b is Dictionary:
			bonds = b.duplicate(true)

func save_state() -> void:
	if services == null:
		return
	services.set_flag(SAVE_KEY, {
		"version": 1,
		"bonds": bonds.duplicate(true),
	})

func get_npc(npc_id: String) -> Dictionary:
	for row in NPCS:
		if str(row.id) == npc_id:
			return row.duplicate(true)
	return {}

func _ensure_bond(npc_id: String) -> Dictionary:
	if not bonds.has(npc_id):
		bonds[npc_id] = {
			"affinity": 0,
			"trust": 0,
			"stage": "STRANGER",
			"last_chat_day": -1,
			"last_gift_day": -1,
			"last_hangout_day": -1,
			"dates_done": 0,
			"rides_done": 0,
			"memories": [],
		}
	return bonds[npc_id]

func bond_info(npc_id: String) -> Dictionary:
	if get_npc(npc_id).is_empty():
		return {}
	return _ensure_bond(npc_id).duplicate(true)

func stage_for(npc_id: String) -> String:
	if get_npc(npc_id).is_empty():
		return "UNKNOWN"
	return str(_ensure_bond(npc_id).get("stage", "STRANGER"))

func _update_friendship_stage(rec: Dictionary) -> void:
	var cur := str(rec.get("stage", "STRANGER"))
	if cur in ["DATING", "PARTNER"]:
		return # Romantic stages only advance via consensual proposal.
	var aff := int(rec.get("affinity", 0))
	if aff >= 50:
		rec["stage"] = "CLOSE_FRIEND"
	elif aff >= 30:
		rec["stage"] = "FRIEND"
	elif aff >= 15:
		rec["stage"] = "ACQUAINTANCE"
	else:
		rec["stage"] = "STRANGER"

func _add_memory(rec: Dictionary, text: String) -> void:
	var mem: Array = rec.get("memories", [])
	mem.append(text.left(80))
	if mem.size() > 15:
		mem.pop_front()
	rec["memories"] = mem

func chat(npc_id: String, day: int) -> Dictionary:
	if get_npc(npc_id).is_empty():
		return {"ok": false, "reason": "not_found"}
	var rec := _ensure_bond(npc_id)
	var first_today := (int(rec.get("last_chat_day", -1)) != day)
	var gain_aff := 6 if first_today else 1
	var gain_tr := 5 if first_today else 1
	rec["affinity"] = mini(100, int(rec["affinity"]) + gain_aff)
	rec["trust"] = mini(100, int(rec["trust"]) + gain_tr)
	rec["last_chat_day"] = day
	_update_friendship_stage(rec)
	save_state()
	return {"ok": true, "affinity": int(rec["affinity"]), "trust": int(rec["trust"]), "stage": str(rec["stage"])}

func give_gift(npc_id: String, gift_id: String, day: int) -> Dictionary:
	var npc := get_npc(npc_id)
	if npc.is_empty() or not GIFTS.has(gift_id):
		return {"ok": false, "reason": "invalid"}
	var rec := _ensure_bond(npc_id)
	if int(rec.get("last_gift_day", -1)) == day:
		return {"ok": false, "reason": "daily_cooldown"}
	var gspec: Dictionary = GIFTS[gift_id]
	if services != null and not services.spend(int(gspec.price)):
		return {"ok": false, "reason": "insufficient_funds"}
	var fav := (str(npc.fav_gift) == gift_id)
	var gain := int(gspec.bonus) + (8 if fav else 0)
	rec["affinity"] = mini(100, int(rec["affinity"]) + gain)
	rec["trust"] = mini(100, int(rec["trust"]) + (6 if fav else 3))
	rec["last_gift_day"] = day
	_add_memory(rec, "Day %d: Gifted %s%s" % [day, str(gspec.name), " (fav!)" if fav else ""])
	_update_friendship_stage(rec)
	save_state()
	return {"ok": true, "favorite": fav, "affinity": int(rec["affinity"]), "stage": str(rec["stage"])}

func go_on_date(npc_id: String, venue_id: String, day: int) -> Dictionary:
	var npc := get_npc(npc_id)
	if npc.is_empty() or not DATE_VENUES.has(venue_id):
		return {"ok": false, "reason": "invalid"}
	var rec := _ensure_bond(npc_id)
	var st := str(rec.get("stage", "STRANGER"))
	if st == "STRANGER":
		return {"ok": false, "reason": "build_friendship_first"}
	var vspec: Dictionary = DATE_VENUES[venue_id]
	var cost := int(vspec.cost)
	if cost > 0 and services != null and not services.spend(cost):
		return {"ok": false, "reason": "insufficient_funds"}
	var fav := (str(npc.fav_venue) == venue_id)
	rec["affinity"] = mini(100, int(rec["affinity"]) + int(vspec.affinity) + (6 if fav else 0))
	rec["trust"] = mini(100, int(rec["trust"]) + int(vspec.trust) + (4 if fav else 0))
	rec["dates_done"] = int(rec.get("dates_done", 0)) + 1
	rec["last_hangout_day"] = day
	_add_memory(rec, "Day %d: Outing at %s" % [day, str(vspec.name)])
	_update_friendship_stage(rec)
	if economy != null and int(rec["dates_done"]) == 1:
		economy.award_lb(3, "first_date_" + npc_id, "social")
	save_state()
	return {"ok": true, "favorite": fav, "affinity": int(rec["affinity"]), "trust": int(rec["trust"]), "stage": str(rec["stage"])}

func propose_relationship(npc_id: String, target_stage: String) -> Dictionary:
	if get_npc(npc_id).is_empty():
		return {"ok": false, "reason": "not_found"}
	var rec := _ensure_bond(npc_id)
	var aff := int(rec.get("affinity", 0))
	var tr := int(rec.get("trust", 0))
	var cur := str(rec.get("stage", "STRANGER"))
	if target_stage == "DATING":
		if cur in ["DATING", "PARTNER"]:
			return {"ok": false, "reason": "already_together"}
		if aff < 65 or tr < 40:
			return {"ok": false, "reason": "need_more_bond", "need_affinity": 65, "need_trust": 40}
		rec["stage"] = "DATING"
		_add_memory(rec, "Started dating!")
		if economy != null:
			economy.award_lb(8, "rel_dating_" + npc_id, "social")
		save_state()
		return {"ok": true, "stage": "DATING"}
	elif target_stage == "PARTNER":
		if cur != "DATING":
			return {"ok": false, "reason": "must_be_dating_first"}
		if aff < 88 or tr < 70:
			return {"ok": false, "reason": "need_more_bond", "need_affinity": 88, "need_trust": 70}
		rec["stage"] = "PARTNER"
		_add_memory(rec, "Became committed partners!")
		if economy != null:
			economy.award_lb(15, "rel_partner_" + npc_id, "social")
		save_state()
		return {"ok": true, "stage": "PARTNER"}
	return {"ok": false, "reason": "invalid_stage"}

func end_relationship(npc_id: String) -> Dictionary:
	if get_npc(npc_id).is_empty():
		return {"ok": false, "reason": "not_found"}
	var rec := _ensure_bond(npc_id)
	rec["stage"] = "FRIEND" if int(rec.get("affinity", 0)) >= 30 else "ACQUAINTANCE"
	rec["trust"] = maxi(0, int(rec.get("trust", 0)) - 10)
	_add_memory(rec, "Parted ways amicably.")
	if riding_npc_id == npc_id:
		riding_npc_id = ""
		ride_distance_km = 0.0
	save_state()
	return {"ok": true, "stage": str(rec["stage"])}

# --- Car Ride / Long Drive Together ---
func start_car_ride(npc_id: String, in_vehicle: bool = true) -> Dictionary:
	var npc := get_npc(npc_id)
	if npc.is_empty():
		return {"ok": false, "reason": "not_found"}
	if not in_vehicle:
		return {"ok": false, "reason": "need_vehicle"}
	var st := stage_for(npc_id)
	if st == "STRANGER":
		return {"ok": false, "reason": "say_hello_first"}
	riding_npc_id = npc_id
	ride_distance_km = 0.0
	ride_safe_drive = true
	return {"ok": true, "npc": str(npc.name), "line": str(npc.ride_line)}

func tick_car_ride(dt: float, speed_kmh: float) -> void:
	if riding_npc_id.is_empty() or dt <= 0.0 or not is_finite(speed_kmh):
		return
	ride_distance_km += maxf(0.0, speed_kmh) * (dt / 3600.0)
	if speed_kmh > 110.0:
		ride_safe_drive = false

func finish_car_ride(destination: String, day: int) -> Dictionary:
	if riding_npc_id.is_empty():
		return {"ok": false, "reason": "no_active_ride"}
	var npc_id := riding_npc_id
	var dist := ride_distance_km
	var safe := ride_safe_drive
	riding_npc_id = ""
	ride_distance_km = 0.0
	var rec := _ensure_bond(npc_id)
	var aff_gain := clampi(roundi(dist * 4.0) + (6 if safe else 2), 4, 18)
	var tr_gain := 7 if safe else 2
	rec["affinity"] = mini(100, int(rec["affinity"]) + aff_gain)
	rec["trust"] = mini(100, int(rec["trust"]) + tr_gain)
	rec["rides_done"] = int(rec.get("rides_done", 0)) + 1
	rec["last_hangout_day"] = day
	_add_memory(rec, "Day %d: Scenic ride to %s (%.1f km)" % [day, destination, dist])
	_update_friendship_stage(rec)
	save_state()
	return {"ok": true, "npc_id": npc_id, "distance_km": snappedf(dist, 0.01), "safe_drive": safe, "affinity_gain": aff_gain, "stage": str(rec["stage"])}

func advance_day(current_day: int) -> void:
	var changed := false
	for npc_id in bonds.keys():
		var rec: Dictionary = bonds[npc_id]
		var last_h := int(rec.get("last_hangout_day", current_day))
		if last_h >= 0 and current_day - last_h >= 5:
			var next_aff := maxi(0, int(rec.get("affinity", 0)) - 2)
			if next_aff != int(rec.get("affinity", 0)):
				rec["affinity"] = next_aff
				changed = true
	if changed:
		save_state()

func partner_count() -> int:
	var cnt := 0
	for rec in bonds.values():
		if str(rec.get("stage", "")) in ["DATING", "PARTNER"]:
			cnt += 1
	return cnt
