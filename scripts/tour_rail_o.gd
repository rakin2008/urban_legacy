extends RefCounted
## Phase O — Separate Tour Railway (22 Stops) & Saint Martin Island Ship Itinerary.
## Preserves the existing 5-station local urban metro (Phase N) independently.
## Plays authored 15-second scenic .ogv video clips between stops via director.gd.

const STOPS := [
	{"id": "dhaka_central", "name": "Dhaka Central",     "region": "Dhaka",    "fare": 0,   "clip": "chapter_0",     "caption": "ঢাকার আধুনিক শহর ও আলোঝলমলে পথ"},
	{"id": "airport_rail",  "name": "Airport Junction",  "region": "Dhaka",    "fare": 45,  "clip": "area_intro_4",  "caption": "নদীর পাড় ও দূরগামী যাত্রাপথ"},
	{"id": "tongi",         "name": "Tongi Bridge",      "region": "Dhaka",    "fare": 60,  "clip": "area_intro_6",  "caption": "সেতু ও শান্ত নদীর দৃশ্য"},
	{"id": "gazipur",       "name": "Gazipur Pines",     "region": "Dhaka",    "fare": 75,  "clip": "area_intro_5",  "caption": "সবুজ বন ও নিসর্গ পথ"},
	{"id": "narsingdi",     "name": "Narsingdi",         "region": "Madhabdi", "fare": 95,  "clip": "area_intro_7",  "caption": "দিগন্তজোড়া সবুজ ফসলের মাঠ"},
	{"id": "madhabdi_hub",  "name": "Madhabdi Yard",     "region": "Madhabdi", "fare": 110, "clip": "area_intro_16", "caption": "গ্রামবাংলা ও সবুজ প্রান্তর"},
	{"id": "bhairab",       "name": "Bhairab River",     "region": "Village",  "fare": 140, "clip": "area_intro_10", "caption": "মেঘনা-যমুনার বিস্তৃত জলধারা"},
	{"id": "brahmanbaria",  "name": "Brahmanbaria",      "region": "Village",  "fare": 160, "clip": "area_intro_11", "caption": "শান্ত গ্রামীণ মাঠ ও আকাশ"},
	{"id": "akhaura",       "name": "Akhaura Pass",      "region": "Village",  "fare": 180, "clip": "area_intro_12", "caption": "ভোরের কুয়াশাচ্ছন্ন প্রান্তর"},
	{"id": "srimangal",     "name": "Srimangal Tea",     "region": "Hills",    "fare": 220, "clip": "area_intro_21", "caption": "শ্রীমঙ্গলের সবুজ চা-বাগান"},
	{"id": "sylhet",        "name": "Sylhet Valley",     "region": "Hills",    "fare": 260, "clip": "area_intro_2",  "caption": "সিলেটের পাহাড়ি উপত্যকা ও চা-বাগান"},
	{"id": "cumilla",       "name": "Cumilla Ridge",     "region": "Village",  "fare": 195, "clip": "area_intro_17", "caption": "ঐতিহ্যবাহী জনপদ ও পাহাড়"},
	{"id": "feni",          "name": "Feni Crossing",     "region": "Village",  "fare": 230, "clip": "area_intro_18", "caption": "বিস্তৃত মাঠ ও রেলপথের দৃশ্য"},
	{"id": "sitakunda",     "name": "Sitakunda Hills",   "region": "Hills",    "fare": 275, "clip": "area_intro_20", "caption": "মেঘ-পাহাড় ও হাওরের সৌন্দর্য"},
	{"id": "chattogram",    "name": "Chattogram Port",   "region": "Coast",    "fare": 310, "clip": "area_intro_1",  "caption": "চট্টগ্রামের বন্দর ও পাহাড়ি শহর"},
	{"id": "rangamati",     "name": "Rangamati Lake",    "region": "Hills",    "fare": 340, "clip": "area_intro_0",  "caption": "রাঙামাটির কাপ্তাই লেক ও পাহাড়"},
	{"id": "bandarban",     "name": "Bandarban Crest",   "region": "Hills",    "fare": 360, "clip": "area_intro_8",  "caption": "ঐতিহ্য ও সুউচ্চ পাহাড়ি দিগন্ত"},
	{"id": "chakaria",      "name": "Chakaria Trail",    "region": "Coast",    "fare": 335, "clip": "area_intro_13", "caption": "জলাভূমি ও উপকূলীয় নিসর্গ"},
	{"id": "coxs_bazar",    "name": "Cox's Bazar Sea",   "region": "Coast",    "fare": 380, "clip": "area_intro_3",  "caption": "কক্সবাজারের দীর্ঘ সমুদ্রসৈকত"},
	{"id": "himchari",      "name": "Himchari Cliff",    "region": "Coast",    "fare": 395, "clip": "area_intro_19", "caption": "পাহাড়-সাগর ঘেরা উপকূল"},
	{"id": "inani",         "name": "Inani Shore",       "region": "Coast",    "fare": 410, "clip": "area_intro_14", "caption": "সোনালি বেলাভূমি ও ঐতিহ্য"},
	{"id": "teknaf_pier",   "name": "Teknaf Ferry Pier", "region": "Coast",    "fare": 440, "clip": "area_intro_15", "caption": "নাফ নদীর শান্ত উপকূল"},
]

const SHIP_ROUTE := {
	"id": "saint_martin_ferry",
	"name": "Saint Martin Coral Ferry",
	"origin": "teknaf_pier",
	"destination": "saint_martin_island",
	"fare_per_person": 650,
	"duration_sec": 15.0,
	"clip": "area_intro_22",
	"caption": "নীল সমুদ্র ও প্রবাল দ্বীপ সেন্ট মার্টিন",
}

const TravelScenic = preload("res://scripts/travel_scenic_pack.gd")
var travel_scenic := TravelScenic.new()
var current_stop_id: String = "dhaka_central"
var services
var active_trip: Dictionary = {}

func bind(adapter):
	services = adapter

func ready() -> bool:
	return services != null and is_instance_valid(services.world)

func stop_count() -> int:
	return STOPS.size()

func get_stop(id: String) -> Dictionary:
	for row in STOPS:
		if str(row.id) == id:
			return row
	return {}

func segment_clip_path(clip_key: String) -> String:
	if services != null and is_instance_valid(services.world) and services.world.film != null:
		return services.world.film.video_path(clip_key)
	return ""

func _start_clip(clip_key: String, caption: String) -> bool:
	if services != null and is_instance_valid(services.world) and services.world.film != null:
		return services.world.film.play_scenic_clip(clip_key, caption)
	return false

func _stop_clip():
	if services != null and is_instance_valid(services.world) and services.world.film != null:
		services.world.film.stop_video()

# Resolve an adjacent rail/ship segment clip (forward or reverse) without modifying fares or state.
func resolve_segment_clip(mode: String, origin_id: String, dest_id: String) -> Dictionary:
	return travel_scenic.resolve_segment(mode, origin_id, dest_id)

# Trigger the 15s silent scenic video when a boarded train actually departs toward an adjacent station.
func depart_rail_segment(origin_id: String, next_id: String) -> Dictionary:
	var row := travel_scenic.resolve_segment("rail", origin_id, next_id)
	if row.is_empty():
		return {"ok": false, "reason": "no_adjacent_segment"}
	var clip_key := str(row.get("key", ""))
	var started := _start_clip(clip_key, "")
	active_trip = {
		"mode": "rail",
		"origin_id": origin_id,
		"dest_id": next_id,
		"dest_name": str(get_stop(next_id).get("name", next_id)),
		"group_size": maxi(1, int(active_trip.get("group_size", 1))),
		"fare": 0,
		"elapsed": 0.0,
		"duration": 15.0,
		"arrived": false,
		"clip": clip_key,
		"clip_path": str(row.get("asset_path", "")),
		"announcement": "",
	}
	if ready():
		services.set_flag("tour_rail_active", active_trip.duplicate(true))
	return {"ok": true, "clip_key": clip_key, "clip_path": str(row.get("asset_path", "")), "started": started}

# Trigger the dedicated 15s Saint Martin ship scenic clip (uses travel_ship_22, NOT rail area_intro_22).
func depart_ship_segment(origin_id: String = "teknaf_pier", dest_id: String = "saint_martin_island") -> Dictionary:
	var resolved_origin := "teknaf_pier" if origin_id == "coxs_bazar_ship_terminal" else origin_id
	var row := travel_scenic.resolve_segment("ship", resolved_origin, dest_id)
	if row.is_empty():
		return {"ok": false, "reason": "no_ship_segment"}
	var clip_key := str(row.get("key", ""))
	var started := _start_clip(clip_key, "")
	active_trip = {
		"mode": "ship",
		"origin_id": origin_id,
		"dest_id": dest_id,
		"dest_name": "Saint Martin Island",
		"group_size": maxi(1, int(active_trip.get("group_size", 1))),
		"fare": 0,
		"elapsed": 0.0,
		"duration": 15.0,
		"arrived": false,
		"clip": clip_key,
		"clip_path": str(row.get("asset_path", "")),
		"announcement": "",
	}
	if ready():
		services.set_flag("tour_rail_active", active_trip.duplicate(true))
	return {"ok": true, "clip_key": clip_key, "clip_path": str(row.get("asset_path", "")), "started": started}

func book_rail_ticket(dest_id: String, group_size: int = 1, at_station: bool = true) -> bool:
	if not ready() or not at_station or group_size < 1 or group_size > 4:
		return false
	var stop := get_stop(dest_id)
	if stop.is_empty():
		return false
	var total_fare: int = int(stop.fare) * group_size
	if total_fare > 0 and not services.spend(total_fare):
		return false
	var clip_key: String = str(stop.get("clip", "area_intro_0"))
	var caption: String = str(stop.get("caption", "পরবর্তী গন্তব্য: " + str(stop.name)))
	active_trip = {
		"mode": "rail",
		"dest_id": dest_id,
		"dest_name": str(stop.name),
		"group_size": group_size,
		"fare": total_fare,
		"elapsed": 0.0,
		"duration": 15.0,
		"arrived": false,
		"clip": clip_key,
		"clip_path": segment_clip_path(clip_key),
		"announcement": caption,
	}
	_start_clip(clip_key, caption)
	services.set_flag("tour_rail_active", active_trip.duplicate(true))
	return true

func book_ship_ticket(group_size: int = 1, at_pier: bool = true) -> bool:
	if not ready() or not at_pier or group_size < 1 or group_size > 4:
		return false
	var total_fare: int = int(SHIP_ROUTE.fare_per_person) * group_size
	if not services.spend(total_fare):
		return false
	var clip_key: String = str(SHIP_ROUTE.clip)
	var caption: String = str(SHIP_ROUTE.caption)
	active_trip = {
		"mode": "ship",
		"dest_id": str(SHIP_ROUTE.destination),
		"dest_name": "Saint Martin Island",
		"group_size": group_size,
		"fare": total_fare,
		"elapsed": 0.0,
		"duration": float(SHIP_ROUTE.duration_sec),
		"arrived": false,
		"clip": clip_key,
		"clip_path": segment_clip_path(clip_key),
		"announcement": caption,
	}
	_start_clip(clip_key, caption)
	services.set_flag("tour_rail_active", active_trip.duplicate(true))
	return true

func skip_scenic_video():
	_stop_clip()
	if not active_trip.is_empty():
		active_trip["elapsed"] = float(active_trip.get("duration", 15.0))
		active_trip["arrived"] = true
		services.set_flag("tour_rail_active", active_trip.duplicate(true))

func tick_trip(dt: float):
	if active_trip.is_empty() or dt <= 0.0 or bool(active_trip.get("arrived", false)):
		return
	active_trip["elapsed"] = float(active_trip.get("elapsed", 0.0)) + dt
	if float(active_trip["elapsed"]) >= float(active_trip.get("duration", 15.0)):
		active_trip["arrived"] = true
		active_trip["announcement"] = str(active_trip.get("dest_name", "")) + " স্টেশনে পৌঁছেছে — নামতে পারেন।"
		_stop_clip()
		services.set_flag("tour_rail_active", active_trip.duplicate(true))

func exit_at_destination() -> String:
	if active_trip.is_empty() or not bool(active_trip.get("arrived", false)):
		return ""
	_stop_clip()
	var dest: String = str(active_trip.get("dest_id", ""))
	if not dest.is_empty():
		current_stop_id = dest
	active_trip.clear()
	services.set_flag("tour_rail_active", {})
	return dest
