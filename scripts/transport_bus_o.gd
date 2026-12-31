extends RefCounted
## Physical Public Bus Transport, Live Schedules & Online Mobile Ticketing (Realistic BDT Fares).
## 4 Route Classes:
##   LOCAL  - Urban local bus (frequent stops, occasional Dhaka traffic jams, never force-drops!)
##   TOWN   - Inter-town counter express
##   SECTOR - Cross-sector highway coach (online mobile ticket booking)
##   AREA   - Long-distance area/district AC coach (live departure schedule + online booking)
## Also provides Tour Train live timetable & online mobile ticket booking.

const SAVE_KEY := "transport_tickets_v1"

const BUS_ROUTES := [
	{"id":"bus_loc_01","kind":"LOCAL","name":"Mirpur Local #10","fare_tk":20,"stops":["Mirpur-10","Kazipara","Shewrapara","Agargaon","Farmgate"],"departs_min":[0,12,24,36,48],"jam_chance":0.45},
	{"id":"bus_loc_02","kind":"LOCAL","name":"Ring Road Local #4","fare_tk":25,"stops":["Gabtoli","Technical","Kallayanpur","Shyamoli","Mirpur-1"],"departs_min":[5,18,32,46],"jam_chance":0.40},
	{"id":"bus_twn_01","kind":"TOWN","name":"Mirpur ↔ Old Dhaka","fare_tk":70,"stops":["Mirpur-10","Shahbagh","Gulistan","Sadarghat"],"departs_min":[0,20,40],"jam_chance":0.25},
	{"id":"bus_twn_02","kind":"TOWN","name":"Mirpur ↔ Tongi Town","fare_tk":85,"stops":["Mirpur-10","Uttara","Airport","Tongi"],"departs_min":[10,30,50],"jam_chance":0.22},
	{"id":"bus_sec_01","kind":"SECTOR","name":"Gazipur Industrial Coach","fare_tk":220,"stops":["Sector 01 Mirpur","Sector 03 Northline","Konabari"],"departs_min":[0,30],"jam_chance":0.14},
	{"id":"bus_sec_02","kind":"SECTOR","name":"Madhabdi Loom Express","fare_tk":280,"stops":["Sector 01 Mirpur","Sector 04 Madhabdi","Shekherchar"],"departs_min":[15,45],"jam_chance":0.12},
	{"id":"bus_area_01","kind":"AREA","name":"Cox's Bazar AC Sleeper","fare_tk":950,"stops":["Dhaka Central","Chittagong","Cox's Bazar Marine"],"departs_min":[0,45],"jam_chance":0.06},
	{"id":"bus_area_02","kind":"AREA","name":"Bandarban Hill Coach","fare_tk":820,"stops":["Dhaka Central","Keranihat","Bandarban Base"],"departs_min":[20],"jam_chance":0.08},
	{"id":"bus_area_03","kind":"AREA","name":"Noakhali Delta Express","fare_tk":540,"stops":["Dhaka Central","Comilla","Maijdee Town"],"departs_min":[10,40],"jam_chance":0.10},
	{"id":"bus_area_04","kind":"AREA","name":"Bogura North AC","fare_tk":650,"stops":["Dhaka Central","Tangail","Bogura Twin Field"],"departs_min":[5,35],"jam_chance":0.10},
]

const TRAIN_SCHEDULE := [
	{"id":"trn_cox","name":"Cox's Bazar Express","from":"Dhaka Central","to":"Cox's Bazar","fare_tk":695,"depart":"06:30","platform":2},
	{"id":"trn_hill","name":"Bandarban Scenic","from":"Dhaka Central","to":"Hill Base","fare_tk":520,"depart":"09:15","platform":4},
	{"id":"trn_north","name":"Bogura Twin Rail","from":"Dhaka Central","to":"Bogura","fare_tk":440,"depart":"13:00","platform":1},
	{"id":"trn_river","name":"Padma Intercity","from":"Dhaka Central","to":"Mawa Riverfront","fare_tk":280,"depart":"16:45","platform":3},
	{"id":"trn_night","name":"Sylhet/Delta Mail","from":"Dhaka Central","to":"Noakhali","fare_tk":380,"depart":"21:20","platform":5},
]

var world = null
var services = null
var riding_bus: Dictionary = {} # {} when not on bus; otherwise {"route_id", "stop_idx", "in_jam", "jam_timer"}
var bus_tick_acc := 0.0

func bind(w, svc) -> void:
	world = w; services = svc

func bus_schedule() -> Array:
	return BUS_ROUTES

func train_schedule() -> Array:
	return TRAIN_SCHEDULE

func _tickets() -> Array:
	if services == null: return []
	var raw = services.read_flag(SAVE_KEY, [])
	return raw if typeof(raw) == TYPE_ARRAY else []

func booked_tickets() -> Array:
	return _tickets()

func book_bus_ticket(route_id: String, online_mobile: bool = true) -> Dictionary:
	var r: Dictionary = {}
	for row in BUS_ROUTES:
		if str(row.id) == route_id: r = row; break
	if r.is_empty(): return {"ok": false, "reason": "Route not found"}
	var fare := int(r.fare_tk)
	if services != null and not services.spend(fare):
		return {"ok": false, "reason": "Insufficient TAKA (TK %d)" % fare}
	var tk := {"id": "BT_%s_%d" % [route_id, _tickets().size() + 1], "mode": "BUS", "route_id": route_id, "name": str(r.name), "fare_tk": fare, "online": online_mobile}
	var arr := _tickets()
	arr.append(tk)
	if services != null: services.set_flag(SAVE_KEY, arr)
	if world != null and world.has_method("toast"):
		world.toast("🎫 Bus Ticket Booked: %s (TK %d)" % [str(r.name), fare])
	return {"ok": true, "ticket": tk}

func book_train_ticket(train_id: String, online_mobile: bool = true) -> Dictionary:
	var tr: Dictionary = {}
	for row in TRAIN_SCHEDULE:
		if str(row.id) == train_id: tr = row; break
	if tr.is_empty(): return {"ok": false, "reason": "Train not found"}
	var fare := int(tr.fare_tk)
	if services != null and not services.spend(fare):
		return {"ok": false, "reason": "Insufficient TAKA (TK %d)" % fare}
	var tk := {"id": "TT_%s_%d" % [train_id, _tickets().size() + 1], "mode": "TRAIN", "train_id": train_id, "name": str(tr.name), "fare_tk": fare, "depart": str(tr.depart), "platform": int(tr.platform), "online": online_mobile}
	var arr := _tickets()
	arr.append(tk)
	if services != null: services.set_flag(SAVE_KEY, arr)
	if world != null and world.has_method("toast"):
		world.toast("🚆 Train Ticket: %s • Dep %s (TK %d)" % [str(tr.name), str(tr.depart), fare])
	return {"ok": true, "ticket": tk}

func board_bus(route_id: String) -> Dictionary:
	var r: Dictionary = {}
	for row in BUS_ROUTES:
		if str(row.id) == route_id: r = row; break
	if r.is_empty(): return {"ok": false, "reason": "Route not found"}
	riding_bus = {"route_id": route_id, "name": str(r.name), "kind": str(r.kind), "stop_idx": 0, "stops": r.stops, "in_jam": false, "jam_timer": 0.0, "jam_chance": float(r.jam_chance)}
	if world != null and world.has_method("toast"):
		world.toast("🚌 Boarded %s — নামতে চাইলে যেকোনো স্টপে GET OFF চাপো!" % str(r.name))
	return {"ok": true, "riding": riding_bus.duplicate(true)}

# Player ALWAYS decides when to step off — NEVER force-dropped!
func get_off_bus() -> Dictionary:
	if riding_bus.is_empty(): return {"ok": false, "reason": "Not riding a bus"}
	var stops: Array = riding_bus.get("stops", ["Stop"])
	var stop_name := str(stops[clampi(int(riding_bus.get("stop_idx", 0)), 0, stops.size() - 1)])
	var bname := str(riding_bus.get("name", "Bus"))
	riding_bus = {}
	if world != null and world.has_method("toast"):
		world.toast("Got off %s at %s" % [bname, stop_name])
	return {"ok": true, "stop": stop_name}

func tick(dt: float) -> void:
	if riding_bus.is_empty(): return
	if bool(riding_bus.get("in_jam", false)):
		riding_bus["jam_timer"] = float(riding_bus.get("jam_timer", 0.0)) - dt
		if float(riding_bus["jam_timer"]) <= 0.0:
			riding_bus["in_jam"] = false
			if world != null and world.has_method("toast"): world.toast("🚦 জ্যাম ছেড়েছে — বাস আবার চলছে!")
		return
	bus_tick_acc += dt
	if bus_tick_acc >= 8.0:
		bus_tick_acc = 0.0
		var stops: Array = riding_bus.get("stops", [])
		if stops.is_empty(): return
		# Realistic Dhaka local bus traffic jam chance!
		var seed_v := fmod(Time.get_unix_time_from_system() * 0.37, 1.0)
		if str(riding_bus.get("kind", "")) == "LOCAL" and seed_v < float(riding_bus.get("jam_chance", 0.35)):
			riding_bus["in_jam"] = true
			riding_bus["jam_timer"] = 4.5
			if world != null and world.has_method("toast"): world.toast("🚌⚠ রাস্তায় জ্যাম লেগেছে! লোকাল বাস ধীরে চলছে...")
			return
		# Loop calmly across stops so player is NEVER force-dropped!
		var next_idx := (int(riding_bus.get("stop_idx", 0)) + 1) % stops.size()
		riding_bus["stop_idx"] = next_idx
		if world != null and world.has_method("toast"):
			world.toast("🚌 Next Stop: %s (GET OFF anytime)" % str(stops[next_idx]))
