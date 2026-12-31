extends RefCounted
## Phase L & M — Vehicle Showrooms/Workshops Ownership + Business & Property Manager.
## Expanded to 12 properties (meeting 10–15 target), restaurant bargaining,
## property upgrades, and showroom test-drive sessions bound to services11.

const Fleet = preload("res://scripts/fleet.gd")

const BUSINESSES := {
	"cafe": {"name": "Mirpur Cafe", "price": 18000, "daily": 240},
	"bookshop": {"name": "Campus Bookshop", "price": 24000, "daily": 320},
	"garden_shop": {"name": "Green Nursery", "price": 12000, "daily": 160},
	"esports_lounge": {"name": "HPX Gaming Hub", "price": 42000, "daily": 560},
}

# 12 fictional properties across Dhaka, Madhabdi, village, hills & coast.
const HOMES := {
	"studio": {"name": "Mirpur Studio", "price": 18000, "region": "Dhaka"},
	"flat": {"name": "Trust Apartment", "price": 35000, "region": "Dhaka"},
	"pallabi_loft": {"name": "Pallabi Loft", "price": 44000, "region": "Dhaka"},
	"agargaon_suite": {"name": "Agargaon Suite", "price": 52000, "region": "Dhaka"},
	"townhouse": {"name": "Heritage Townhouse", "price": 65000, "region": "Dhaka"},
	"lake_penthouse": {"name": "Lakeview Penthouse", "price": 140000, "region": "Dhaka"},
	"madhabdi_house": {"name": "Madhabdi Courtyard", "price": 32000, "region": "Madhabdi"},
	"madhabdi_duplex": {"name": "Madhabdi Duplex", "price": 58000, "region": "Madhabdi"},
	"village_home": {"name": "Village Homestead", "price": 26000, "region": "Village"},
	"river_cottage": {"name": "Riverbend Cottage", "price": 39000, "region": "Village"},
	"hill_villa": {"name": "Hill Crest Villa", "price": 85000, "region": "Hills"},
	"coast_resort": {"name": "Bay Breeze Suite", "price": 110000, "region": "Coast"},
}

var services
var test_drive_model: int = -1
var test_drive_timer: float = 0.0

func bind(adapter):
	services = adapter

func ready() -> bool:
	return services != null and is_instance_valid(services.world)

# --- Phase L: Showroom / Workshop / Test Drive ---
func valid_model(model: int) -> bool:
	return model >= 0 and model < Fleet.STOCK.size()

func _vkey(model: int, field: String) -> String:
	return "jkl_vehicle_%d_%s" % [model, field]

func owns_vehicle(model: int) -> bool:
	return ready() and valid_model(model) and bool(services.read_flag(_vkey(model, "owned"), false))

func purchase_vehicle(model: int, price: int, at_showroom: bool) -> bool:
	if not ready() or not at_showroom or not valid_model(model) or owns_vehicle(model) or price <= 0:
		return false
	if not services.spend(price):
		return false
	services.set_flag(_vkey(model, "owned"), true)
	services.set_flag(_vkey(model, "condition"), 100)
	return true

func start_test_drive(model: int, at_showroom: bool, duration: float = 90.0) -> bool:
	if not at_showroom or not valid_model(model) or duration <= 0.0:
		return false
	test_drive_model = model
	test_drive_timer = duration
	return true

func tick_test_drive(dt: float):
	if test_drive_model >= 0 and dt > 0.0:
		test_drive_timer -= dt
		if test_drive_timer <= 0.0:
			end_test_drive()

func end_test_drive():
	test_drive_model = -1
	test_drive_timer = 0.0

func vehicle_condition(model: int) -> int:
	if not ready():
		return 100
	return clampi(int(services.read_flag(_vkey(model, "condition"), 100)), 0, 100)

func record_vehicle_condition(model: int, hp: float):
	if ready() and owns_vehicle(model) and is_finite(hp):
		services.set_flag(_vkey(model, "condition"), clampi(roundi(hp), 0, 100))

func repair_vehicle(model: int, at_workshop: bool) -> bool:
	if not ready() or not at_workshop or not owns_vehicle(model):
		return false
	var cond := vehicle_condition(model)
	if cond >= 100:
		return false
	if not services.spend((100 - cond) * 25):
		return false
	services.set_flag(_vkey(model, "condition"), 100)
	return true

func paint_vehicle(model: int, palette: int, at_workshop: bool) -> bool:
	if not ready() or not at_workshop or not owns_vehicle(model) or palette < 0 or palette > 7:
		return false
	if not services.spend(500):
		return false
	services.set_flag(_vkey(model, "paint"), palette)
	return true

# --- Phase M: Business & Property Ownership, Bargaining & Upgrades ---
func owns_asset(kind: String, id: String) -> bool:
	return ready() and bool(services.read_flag("jklm_%s_%s" % [kind, id], false))

func buy_business(id: String, at_office: bool, day: int) -> bool:
	if not ready() or not at_office or day < 0 or not BUSINESSES.has(id) or owns_asset("business", id):
		return false
	if not services.spend(int(BUSINESSES[id].price)):
		return false
	services.set_flag("jklm_business_" + id, true)
	services.set_flag("jklm_income_" + id, day)
	return true

func collect_business_income(id: String, day: int, at_office: bool) -> bool:
	if not ready() or not at_office or not BUSINESSES.has(id) or not owns_asset("business", id):
		return false
	var last := int(services.read_flag("jklm_income_" + id, day))
	if day <= last or last < 0:
		return false
	var payout: int = mini(day - last, 7) * int(BUSINESSES[id].daily)
	if not services.earn(payout):
		return false
	services.set_flag("jklm_income_" + id, day)
	return true

func mark_home_viewed(id: String):
	if ready() and HOMES.has(id):
		services.set_flag("jklm_viewed_" + id, true)

func is_home_viewed(id: String) -> bool:
	return ready() and bool(services.read_flag("jklm_viewed_" + id, false))

func agreed_home_price(id: String) -> int:
	if not HOMES.has(id):
		return 0
	var base := int(HOMES[id].price)
	if not ready():
		return base
	return maxi(int(base * 0.85), int(services.read_flag("jklm_price_" + id, base)))

func negotiate_home(id: String, offer_pct: int, at_meeting: bool) -> bool:
	# Restaurant bargaining: sellers accept realistic offers between 88% and 100% of asking price.
	if not ready() or not at_meeting or not HOMES.has(id) or owns_asset("home", id):
		return false
	if offer_pct < 88 or offer_pct > 100:
		return false
	var deal: int = roundi(float(HOMES[id].price) * float(offer_pct) / 100.0)
	services.set_flag("jklm_price_" + id, deal)
	return true

func buy_home(id: String, at_agent: bool) -> bool:
	if not ready() or not at_agent or not HOMES.has(id) or not is_home_viewed(id) or owns_asset("home", id):
		return false
	if not services.spend(agreed_home_price(id)):
		return false
	services.set_flag("jklm_home_" + id, true)
	return true

func home_upgrade_level(id: String) -> int:
	if not ready() or not HOMES.has(id):
		return 0
	return clampi(int(services.read_flag("jklm_upg_" + id, 0)), 0, 3)

func upgrade_home(id: String, at_door: bool) -> bool:
	if not ready() or not at_door or not owns_asset("home", id):
		return false
	var lv := home_upgrade_level(id)
	if lv >= 3:
		return false
	var cost: int = 4500 * (lv + 1)
	if not services.spend(cost):
		return false
	services.set_flag("jklm_upg_" + id, lv + 1)
	return true

func can_enter_home(id: String, at_door: bool) -> bool:
	return ready() and at_door and HOMES.has(id) and owns_asset("home", id)
