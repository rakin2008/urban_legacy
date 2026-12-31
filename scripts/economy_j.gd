extends RefCounted
## Phase J — Dual-currency economy (TAKA + Legacy Bond), bank/ATM ledger,
## duplicate-safe daily jobs, denomination breakdown, and valuables registry.
## Adapted from handoff 08/09 economy drafts and bound directly to services11.
## No real-money purchases, paid random draws, or gambling mechanics.

const MAX_BANK := 100000000
const MAX_TRANSFER := 1000000
const MAX_LB := 1000000
const MAX_HISTORY := 50
const DENOMINATIONS := [1000, 500, 200, 100, 50, 20, 10, 5, 2, 1]

const JOBS := {
	"library": 180,
	"delivery": 250,
	"shop": 220,
	"gardening": 160,
}

# Fictional in-game valuables (gold / jewellery / diamonds).
# TAKA can buy normal & expensive items; LB unlocks exclusive tier rewards.
const VALUABLES := {
	"gold_ring": {"name": "Gold Ring", "currency": "tk", "price": 4500, "resell": 3600},
	"gold_chain": {"name": "Gold Chain", "currency": "tk", "price": 12000, "resell": 9600},
	"diamond_pendant": {"name": "Diamond Pendant", "currency": "tk", "price": 45000, "resell": 36000},
	"legacy_watch": {"name": "Heritage Watch", "currency": "tk", "price": 28000, "resell": 22400},
	"legacy_emblem": {"name": "Legacy Crest", "currency": "lb", "price": 25, "resell": 0},
}

var services

func bind(adapter):
	services = adapter

func ready() -> bool:
	return services != null and is_instance_valid(services.world)

# --- TAKA (uses existing world.coins via services11) ---
func taka_balance() -> int:
	return maxi(0, int(services.world.coins)) if ready() else 0

func bank_balance() -> int:
	return maxi(0, int(services.read_flag("jkl_bank", 0))) if ready() else 0

func deposit(amount: int, at_bank_or_atm: bool) -> bool:
	if not ready() or not at_bank_or_atm or amount <= 0 or amount > MAX_TRANSFER:
		return false
	if bank_balance() + amount > MAX_BANK:
		return false
	if not services.spend(amount):
		return false
	services.set_flag("jkl_bank", bank_balance() + amount)
	log_transaction("deposit", amount, "tk")
	return true

func withdraw(amount: int, at_bank_or_atm: bool) -> bool:
	if not ready() or not at_bank_or_atm or amount <= 0 or amount > bank_balance():
		return false
	if not services.earn(amount):
		return false
	services.set_flag("jkl_bank", bank_balance() - amount)
	log_transaction("withdraw", amount, "tk")
	return true

# --- LEGACY BOND (LB) — separate progression currency ---
func lb_balance() -> int:
	return maxi(0, int(services.read_flag("econ_j_lb", 0))) if ready() else 0

func _claims() -> Dictionary:
	var raw = services.read_flag("econ_j_lb_claims", {})
	return raw.duplicate(true) if raw is Dictionary else {}

func has_claimed_lb(source_id: String) -> bool:
	if not ready() or source_id.is_empty():
		return false
	return _claims().has(source_id)

func award_lb(amount: int, source_id: String, category: String = "achievement") -> bool:
	if not ready() or amount <= 0 or amount > MAX_LB or source_id.is_empty():
		return false
	var claims := _claims()
	if claims.has(source_id):
		return false
	var next_bal := lb_balance() + amount
	if next_bal > MAX_LB:
		return false
	claims[source_id] = category
	services.set_flag("econ_j_lb_claims", claims)
	services.set_flag("econ_j_lb", next_bal)
	log_transaction("lb_earn:" + source_id, amount, "lb")
	return true

func spend_lb(amount: int, item_id: String = "") -> bool:
	if not ready() or amount <= 0 or amount > lb_balance():
		return false
	services.set_flag("econ_j_lb", lb_balance() - amount)
	log_transaction("lb_spend:" + item_id, amount, "lb")
	return true

# --- Daily Jobs (duplicate-safe per character per day) ---
func complete_job(job: String, actor: int, day: int, objective_complete: bool) -> bool:
	if not ready() or not objective_complete or not JOBS.has(job):
		return false
	if actor < 0 or actor >= 12 or day < 0:
		return false
	var key := "jkl_job_%s_%d" % [job, actor]
	if int(services.read_flag(key, -1)) >= day:
		return false
	var pay := int(JOBS[job])
	if not services.earn(pay):
		return false
	services.set_flag(key, day)
	log_transaction("job:" + job, pay, "tk")
	return true

# --- Valuables / Jewellery / Gold / Diamonds ---
func valuable_count(id: String) -> int:
	if not ready() or not VALUABLES.has(id):
		return 0
	return maxi(0, int(services.read_flag("econ_j_val_" + id, 0)))

func buy_valuable(id: String, at_shop: bool) -> bool:
	if not ready() or not at_shop or not VALUABLES.has(id):
		return false
	var spec: Dictionary = VALUABLES[id]
	var cost := int(spec.price)
	if spec.currency == "lb":
		if not spend_lb(cost, id):
			return false
	else:
		if not services.spend(cost):
			return false
		log_transaction("buy:" + id, cost, "tk")
	services.set_flag("econ_j_val_" + id, valuable_count(id) + 1)
	return true

func sell_valuable(id: String, at_shop: bool) -> bool:
	if not ready() or not at_shop or not VALUABLES.has(id):
		return false
	var spec: Dictionary = VALUABLES[id]
	var resell := int(spec.resell)
	var count := valuable_count(id)
	if resell <= 0 or count <= 0:
		return false
	if not services.earn(resell):
		return false
	services.set_flag("econ_j_val_" + id, count - 1)
	log_transaction("sell:" + id, resell, "tk")
	return true

# X.4 — Legacy Bond (LB) Exclusive Prestige Store (earned via progression only, zero real-money)
const LB_EXCLUSIVE_STORE := {
	"legacy_jacket": {"name": "Mirpur Legacy Jacket", "lb": 15, "bonus": "cosmetic"},
	"legacy_armor_pack": {"name": "Reinforced Armor Kit", "lb": 20, "bonus": "armor_100"},
	"legacy_garage_kit": {"name": "Master Tuner Kit", "lb": 30, "bonus": "tune_discount"},
	"legacy_tour_pass": {"name": "Bangladesh Gold Pass", "lb": 40, "bonus": "tour_vip"},
}

func owns_lb_exclusive(id: String) -> bool:
	if not ready() or not LB_EXCLUSIVE_STORE.has(id):
		return false
	return bool(services.read_flag("econ_j_lb_item_" + id, false))

func buy_lb_exclusive(id: String) -> bool:
	if not ready() or not LB_EXCLUSIVE_STORE.has(id) or owns_lb_exclusive(id):
		return false
	var spec: Dictionary = LB_EXCLUSIVE_STORE[id]
	var cost := int(spec.get("lb", 0))
	if cost <= 0 or not spend_lb(cost, "lb_store_" + id):
		return false
	services.set_flag("econ_j_lb_item_" + id, true)
	if str(spec.get("bonus", "")) == "armor_100":
		services.set_flag("player_armor", 100)
	return true

# --- Fictional Cash Denomination Breakdown ---
func denomination_breakdown(amount: int) -> Dictionary:
	var rem := maxi(0, amount)
	var out: Dictionary = {}
	for d in DENOMINATIONS:
		if rem >= d:
			out[d] = floori(float(rem) / float(d))
			rem %= d
	return out

# --- Bounded Transaction Ledger (last 50 entries) ---
func history() -> Array:
	if not ready():
		return []
	var records = services.read_flag("jkl_bank_history", [])
	return records.duplicate(true) if records is Array else []

func log_transaction(kind: String, amount: int, currency: String = "tk"):
	if not ready():
		return
	var records := history()
	records.append({
		"kind": kind,
		"amount": amount,
		"currency": currency,
		"bank": bank_balance(),
		"lb": lb_balance(),
	})
	while records.size() > MAX_HISTORY:
		records.pop_front()
	services.set_flag("jkl_bank_history", records)
