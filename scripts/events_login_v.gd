extends RefCounted
## First Public Event (Happy New Year: 50,000 TK + 500 LB free first-login claim),
## 30-day tiered Daily Login Rewards (COMMON / NORMAL / RARE / GREAT),
## and fictional arcade Healing System (Medicine & Vaccine).
## Persists duplicate-safe state inside services11 flags "events_login_v1" and "heal_items_v1".

const SAVE_EVENTS_KEY := "events_login_v1"
const SAVE_HEAL_KEY := "heal_items_v1"
const NEW_YEAR_EVENT_ID := "event_new_year_2027"
const NEW_YEAR_TITLE_BN := "হ্যাপি নিউ ইয়ার ২০২৭ ইভেন্ট"
const NEW_YEAR_TK := 50000
const NEW_YEAR_LB := 500

const RARE_DAYS := [7, 14, 21, 28]
const NORMAL_DAYS := [3, 5, 10, 12, 16, 18, 24, 26]

const HEAL_ITEMS := {
	"medicine": {
		"name": "Medicine Pack",
		"name_bn": "মেডিসিন",
		"price": 120,
		"hp": 50.0,
		"stamina": 25.0,
		"armor": 0.0,
		"cures_sick": false,
	},
	"vaccine": {
		"name": "Recovery Vaccine",
		"name_bn": "ভ্যাকসিন",
		"price": 320,
		"hp": 75.0,
		"stamina": 60.0,
		"armor": 50.0,
		"cures_sick": true,
	},
	"injection": {
		"name": "Bio Injection",
		"name_bn": "ইনজেকশন",
		"price": 550,
		"hp": 100.0,
		"stamina": 100.0,
		"armor": 70.0,
		"cures_sick": true,
	},
}

var world = null
var services = null
var economy = null

func bind(w, svc, econ) -> void:
	world = w
	services = svc
	economy = econ
	_ensure_heal_starter()

func ready() -> bool:
	return services != null

func _event_state() -> Dictionary:
	if not ready():
		return {"new_year_claimed": false, "cycle_day": 1, "total_claims": 0, "last_claim_date": "", "last_tier": ""}
	var raw = services.read_flag(SAVE_EVENTS_KEY, {})
	if not (raw is Dictionary) or raw.is_empty():
		return {"new_year_claimed": false, "cycle_day": 1, "total_claims": 0, "last_claim_date": "", "last_tier": ""}
	var st: Dictionary = raw.duplicate(true)
	if not st.has("new_year_claimed"): st["new_year_claimed"] = false
	if not st.has("cycle_day"): st["cycle_day"] = 1
	if not st.has("total_claims"): st["total_claims"] = 0
	if not st.has("last_claim_date"): st["last_claim_date"] = ""
	if not st.has("last_tier"): st["last_tier"] = ""
	return st

func _save_event_state(st: Dictionary) -> void:
	if ready():
		services.set_flag(SAVE_EVENTS_KEY, st)

func _today_key(override_key: String = "") -> String:
	if not override_key.is_empty():
		return override_key
	return Time.get_date_string_from_system()

# --- EVENT #1: HAPPY NEW YEAR (50,000 TK + 500 LB FREE FIRST LOGIN) ---
func can_claim_new_year() -> bool:
	if not ready():
		return false
	return not bool(_event_state().get("new_year_claimed", false))

func claim_new_year() -> Dictionary:
	if not ready():
		return {"ok": false, "reason": "not_ready"}
	var st := _event_state()
	if bool(st.get("new_year_claimed", false)):
		return {"ok": false, "reason": "already_claimed"}
	services.earn(NEW_YEAR_TK)
	if economy != null:
		economy.award_lb(NEW_YEAR_LB, NEW_YEAR_EVENT_ID, "event")
	st["new_year_claimed"] = true
	st["new_year_claim_date"] = _today_key()
	_save_event_state(st)
	if world != null:
		world.toast("🎉 হ্যাপি নিউ ইয়ার! +%d TK ও +%d LB ফ্রি পাওয়া গেছে!" % [NEW_YEAR_TK, NEW_YEAR_LB])
		world.save()
	return {"ok": true, "tk": NEW_YEAR_TK, "lb": NEW_YEAR_LB, "event_id": NEW_YEAR_EVENT_ID}

# --- 30-DAY TIERED DAILY LOGIN REWARDS ---
static func tier_for_day(day_idx: int) -> String:
	var d := clampi(day_idx, 1, 30)
	if d == 30:
		return "GREAT"
	if d in RARE_DAYS:
		return "RARE"
	if d in NORMAL_DAYS:
		return "NORMAL"
	return "COMMON"

static func tier_color(tier: String) -> Color:
	match tier:
		"GREAT": return Color("f59e0b")
		"RARE": return Color("a855f7")
		"NORMAL": return Color("38bdf8")
		_: return Color("94a3b8")

static func reward_for_day(day_idx: int) -> Dictionary:
	var d := clampi(day_idx, 1, 30)
	var tier := tier_for_day(d)
	match tier:
		"GREAT":
			return {"day": d, "tier": "GREAT", "tk": 25000, "lb": 250, "medicine": 3, "vaccine": 2, "armor": 50}
		"RARE":
			var wk := int(d / 7)
			return {"day": d, "tier": "RARE", "tk": 5000 + wk * 1250, "lb": 40 + wk * 10, "medicine": 2, "vaccine": 1, "armor": 20}
		"NORMAL":
			return {"day": d, "tier": "NORMAL", "tk": 1500 + (d * 50), "lb": 12 + int(d / 4), "medicine": 1, "vaccine": 0, "armor": 0}
		_:
			return {"day": d, "tier": "COMMON", "tk": 500 + (d * 15), "lb": (2 if (d % 2 == 1) else 0), "medicine": (1 if (d % 2 == 0) else 0), "vaccine": 0, "armor": 0}

func current_cycle_day() -> int:
	return clampi(int(_event_state().get("cycle_day", 1)), 1, 30)

func can_claim_daily(date_override: String = "") -> bool:
	if not ready():
		return false
	var st := _event_state()
	return str(st.get("last_claim_date", "")) != _today_key(date_override)

func daily_preview() -> Dictionary:
	return reward_for_day(current_cycle_day())

func claim_daily(date_override: String = "") -> Dictionary:
	if not ready():
		return {"ok": false, "reason": "not_ready"}
	var st := _event_state()
	var today := _today_key(date_override)
	if str(st.get("last_claim_date", "")) == today:
		return {"ok": false, "reason": "already_claimed_today", "day": current_cycle_day()}
	var d := clampi(int(st.get("cycle_day", 1)), 1, 30)
	var rw := reward_for_day(d)
	var tk := int(rw.tk)
	var lb := int(rw.lb)
	var med := int(rw.medicine)
	var vac := int(rw.vaccine)
	var arm := int(rw.armor)
	services.earn(tk)
	if economy != null and lb > 0:
		var claim_id := "daily_login_%s_d%d_n%d" % [today, d, int(st.get("total_claims", 0)) + 1]
		economy.award_lb(lb, claim_id, "daily_login")
	if med > 0:
		grant_item("medicine", med)
	if vac > 0:
		grant_item("vaccine", vac)
	if arm > 0:
		var cur_a := clampi(int(services.read_flag("player_armor", 0)), 0, 100)
		services.set_flag("player_armor", clampi(cur_a + arm, 0, 100))
	st["last_claim_date"] = today
	st["last_tier"] = str(rw.tier)
	st["total_claims"] = int(st.get("total_claims", 0)) + 1
	st["cycle_day"] = 1 if d >= 30 else d + 1
	_save_event_state(st)
	if world != null:
		world.toast("🎁 Day %d [%s]: +%d TK%s%s" % [d, str(rw.tier), tk, (" +%d LB" % lb if lb > 0 else ""), (" +Items" if (med + vac) > 0 else "")])
		world.save()
	return {"ok": true, "reward": rw, "next_day": int(st.cycle_day)}

func summary() -> Dictionary:
	var st := _event_state()
	return {
		"new_year_ready": can_claim_new_year(),
		"daily_ready": can_claim_daily(),
		"cycle_day": current_cycle_day(),
		"total_claims": int(st.get("total_claims", 0)),
		"last_tier": str(st.get("last_tier", "")),
		"preview": daily_preview(),
	}

# --- HEALING SYSTEM (MEDICINE & VACCINE) ---
func _heal_bag() -> Dictionary:
	if not ready():
		return {"medicine": 2, "vaccine": 2, "injection": 1}
	var raw = services.read_flag(SAVE_HEAL_KEY, {})
	if not (raw is Dictionary) or raw.is_empty():
		return {}
	return raw.duplicate(true)

func _ensure_heal_starter() -> void:
	if not ready():
		return
	var raw = services.read_flag(SAVE_HEAL_KEY, {})
	if not (raw is Dictionary) or raw.is_empty():
		services.set_flag(SAVE_HEAL_KEY, {"medicine": 2, "vaccine": 2, "injection": 1})
	elif not raw.has("injection"):
		var bag: Dictionary = raw.duplicate(true)
		bag["injection"] = 1
		services.set_flag(SAVE_HEAL_KEY, bag)

func item_count(item_id: String) -> int:
	_ensure_heal_starter()
	return maxi(0, int(_heal_bag().get(item_id, 0)))

func grant_item(item_id: String, qty: int = 1) -> int:
	if not ready() or not HEAL_ITEMS.has(item_id) or qty <= 0:
		return item_count(item_id)
	_ensure_heal_starter()
	var bag := _heal_bag()
	var next_v := clampi(int(bag.get(item_id, 0)) + qty, 0, 99)
	bag[item_id] = next_v
	services.set_flag(SAVE_HEAL_KEY, bag)
	return next_v

func buy_item(item_id: String, qty: int = 1) -> Dictionary:
	if not ready() or not HEAL_ITEMS.has(item_id) or qty <= 0:
		return {"ok": false, "reason": "invalid_item"}
	var spec: Dictionary = HEAL_ITEMS[item_id]
	var cost := int(spec.price) * qty
	if not services.spend(cost):
		return {"ok": false, "reason": "not_enough_tk", "cost": cost}
	var next_qty := grant_item(item_id, qty)
	if world != null:
		world.save()
	return {"ok": true, "item": item_id, "qty": next_qty, "cost": cost}

func use_item(item_id: String, player) -> Dictionary:
	if not ready() or not HEAL_ITEMS.has(item_id) or player == null:
		return {"ok": false, "reason": "invalid"}
	var cnt := item_count(item_id)
	if cnt <= 0:
		if world != null:
			world.toast("%s শেষ হয়ে গেছে! ফার্মেসি থেকে কিনো।" % str(HEAL_ITEMS[item_id].name_bn))
		return {"ok": false, "reason": "empty"}
	var spec: Dictionary = HEAL_ITEMS[item_id]
	var cur_armor := clampf(float(services.read_flag("player_armor", 0.0)), 0.0, 100.0)
	var is_sick := bool(services.read_flag("sick", false))
	var needs_hp := float(player.health) < 100.0
	var needs_stam := float(player.stamina) < 100.0
	var needs_arm := float(spec.armor) > 0.0 and cur_armor < 100.0
	if not needs_hp and not needs_stam and not needs_arm and not (bool(spec.cures_sick) and is_sick):
		if world != null:
			world.toast("স্বাস্থ্য ইতিমধ্যেই পূর্ণ!")
		return {"ok": false, "reason": "already_full"}
	var bag := _heal_bag()
	bag[item_id] = maxi(0, cnt - 1)
	services.set_flag(SAVE_HEAL_KEY, bag)
	player.health = clampf(float(player.health) + float(spec.hp), 0.0, 100.0)
	player.stamina = clampf(float(player.stamina) + float(spec.stamina), 0.0, 100.0)
	if float(spec.armor) > 0.0:
		services.set_flag("player_armor", clampf(cur_armor + float(spec.armor), 0.0, 100.0))
	if bool(spec.cures_sick) and is_sick:
		services.set_flag("sick", false)
	if world != null:
		world.toast("✚ %s ব্যবহার হয়েছে! HP %d%%" % [str(spec.name_bn), roundi(player.health)])
		world.save()
	return {"ok": true, "item": item_id, "left": int(bag[item_id]), "hp": float(player.health), "armor": float(services.read_flag("player_armor", 0.0))}
