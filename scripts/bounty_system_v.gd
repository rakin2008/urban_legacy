extends RefCounted
## Free-Roam Boss / Gang / Villain Bounty System (bounty_v1)
## Outside story missions, bosses, gang leaders, and villains periodically drive or travel
## across the city with a floating 3D overhead icon + map/minimap marker + HUD alert.
## Defeating a roaming target pays tier-scaled bonus TK & LB (strictly duplicate-safe).

const SAVE_KEY := "bounty_v1"

const TARGETS := [
	{"id": "ULC_01", "name_bn": "বস ফুয়াদ (পুরান ঢাকা)", "tier": "KINGPIN", "boss_key": "boss_mahir", "vehicle": "কালো SUV", "tk": 18000, "lb": 60, "speed": 10.5, "from_spot": 0, "to_spot": 6},
	{"id": "ULC_02", "name_bn": "জিহাদ (হাইওয়ে রাইডার)", "tier": "LIEUTENANT", "boss_key": "boss_mahir", "vehicle": "লাল সুপারবাইক", "tk": 9500, "lb": 30, "speed": 14.0, "from_spot": 2, "to_spot": 11},
	{"id": "ULC_03", "name_bn": "মাহফুজ (নর্থলাইন)", "tier": "BOSS", "boss_key": "boss_rifat", "vehicle": "স্পোর্টস কুপে", "tk": 14000, "lb": 45, "speed": 13.0, "from_spot": 4, "to_spot": 14},
	{"id": "ULC_04", "name_bn": "মাহমুদ (এনফোর্সার)", "tier": "GANG", "boss_key": "boss_mahir", "vehicle": "আর্মার্ড ভ্যান", "tk": 6500, "lb": 20, "speed": 9.0, "from_spot": 1, "to_spot": 8},
	{"id": "ULC_05", "name_bn": "তালহা (ক্লাব ব্রোকার)", "tier": "LIEUTENANT", "boss_key": "boss_nabil", "vehicle": "লাক্সারি সেডান", "tk": 10500, "lb": 35, "speed": 11.0, "from_spot": 5, "to_spot": 12},
	{"id": "ULC_08", "name_bn": "আকাশ (সিন্ডিকেট লিডার)", "tier": "KINGPIN", "boss_key": "boss_nabil", "vehicle": "বুলেটপ্রুফ জিপ", "tk": 22000, "lb": 75, "speed": 10.0, "from_spot": 7, "to_spot": 16},
	{"id": "ULC_09", "name_bn": "মুনতাসির (মাস্টারমাইন্ড)", "tier": "KINGPIN", "boss_key": "boss_nil", "vehicle": "রয়্যাল লিমো", "tk": 25000, "lb": 85, "speed": 11.5, "from_spot": 3, "to_spot": 15},
	{"id": "ULC_13", "name_bn": "ইরফান (ক্যাম্পাস রাইভাল)", "tier": "GANG", "boss_key": "boss_sayem", "vehicle": "কাস্টম বাইক", "tk": 7000, "lb": 22, "speed": 12.5, "from_spot": 0, "to_spot": 10},
]

var world = null
var active_bounty: Dictionary = {} # {uid, id, name_bn, tier, boss_key, vehicle, tk, lb, pos, from_pos, to_pos, progress, speed, engaged}
var spawn_timer := 18.0
var _uid_seq := 0
var claimed_uids: Dictionary = {}
var cooldowns: Dictionary = {} # target_id -> remaining seconds
var total_claimed := 0
var total_tk_earned := 0
var total_lb_earned := 0
var beacon_root: Node3D = null
var _pulse_t := 0.0

func bind(w) -> void:
	world = w
	load_state()
	_ensure_beacon_node()

func _ensure_beacon_node() -> void:
	if world == null or not (world is Node3D):
		return
	if is_instance_valid(beacon_root):
		return
	beacon_root = Node3D.new()
	beacon_root.name = "BountyBeacon3D"
	beacon_root.visible = false
	# Compact vehicle hull + glowing crimson/gold overhead diamond icon
	var body := MeshInstance3D.new()
	var bmesh := BoxMesh.new()
	bmesh.size = Vector3(2.1, 1.35, 4.2)
	body.mesh = bmesh
	var bmat := StandardMaterial3D.new()
	bmat.albedo_color = Color("1f2937")
	bmat.roughness = 0.45
	body.material_override = bmat
	body.position = Vector3(0.0, 0.72, 0.0)
	beacon_root.add_child(body)

	var icon := MeshInstance3D.new()
	icon.name = "OverheadIcon"
	var imesh := PrismMesh.new()
	imesh.size = Vector3(1.1, 1.35, 1.1)
	icon.mesh = imesh
	var imat := StandardMaterial3D.new()
	imat.albedo_color = Color("ef4444")
	imat.emission_enabled = true
	imat.emission = Color("f59e0b")
	imat.emission_energy_multiplier = 2.4
	imat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	icon.material_override = imat
	icon.position = Vector3(0.0, 3.4, 0.0)
	icon.rotation_degrees = Vector3(180.0, 0.0, 0.0)
	beacon_root.add_child(icon)
	world.add_child(beacon_root)

func _spot_pos(idx: int) -> Vector3:
	if world != null and "SPOTS" in world and world.SPOTS.size() > 0:
		return world.SPOTS[posmod(idx, world.SPOTS.size())]
	return Vector3(float(idx) * 35.0, 0.0, float(idx) * 20.0)

func spawn_bounty(target_idx: int = -1) -> Dictionary:
	var pool: Array = []
	for i in TARGETS.size():
		var tid := str(TARGETS[i].id)
		if float(cooldowns.get(tid, 0.0)) <= 0.0:
			pool.append(i)
	if pool.is_empty():
		pool = [0]
	var chosen_idx: int = target_idx if (target_idx >= 0 and target_idx < TARGETS.size()) else int(pool[_uid_seq % pool.size()])
	var spec: Dictionary = TARGETS[chosen_idx]
	_uid_seq += 1
	var uid := "bnt_%s_%d" % [str(spec.id), _uid_seq]
	var from_p := _spot_pos(int(spec.from_spot))
	var to_p := _spot_pos(int(spec.to_spot))
	if from_p.distance_to(to_p) < 15.0:
		to_p = from_p + Vector3(140.0, 0.0, 90.0)
	active_bounty = {
		"uid": uid,
		"id": str(spec.id),
		"name_bn": str(spec.name_bn),
		"tier": str(spec.tier),
		"boss_key": str(spec.boss_key),
		"vehicle": str(spec.vehicle),
		"tk": int(spec.tk),
		"lb": int(spec.lb),
		"speed": float(spec.speed),
		"from_pos": from_p,
		"to_pos": to_p,
		"pos": from_p,
		"progress": 0.0,
		"engaged": false,
	}
	if is_instance_valid(beacon_root):
		beacon_root.position = from_p
		beacon_root.visible = true
	if world != null and world.has_method("toast"):
		world.toast("🎯 BOSS ON THE MOVE: %s (%s) • +%d TK / +%d LB" % [str(spec.name_bn), str(spec.vehicle), int(spec.tk), int(spec.lb)])
	return active_bounty

func tick(dt: float) -> void:
	if not is_finite(dt) or dt <= 0.0:
		return
	for k in cooldowns.keys():
		cooldowns[k] = maxf(0.0, float(cooldowns[k]) - dt)
		if float(cooldowns[k]) <= 0.0:
			cooldowns.erase(k)

	# Pause free-roam bounty spawns during active story missions
	var in_story_fight := false
	if world != null and "encounter_w" in world and world.encounter_w != null and bool(world.encounter_w.active):
		if active_bounty.is_empty() or not bool(active_bounty.get("engaged", false)):
			in_story_fight = true
	if in_story_fight:
		return

	if active_bounty.is_empty():
		spawn_timer -= dt
		if spawn_timer <= 0.0:
			spawn_timer = 45.0
			spawn_bounty()
		return

	# Check if engaged encounter just ended in victory
	if bool(active_bounty.get("engaged", false)):
		if world != null and "encounter_w" in world and world.encounter_w != null and not bool(world.encounter_w.active):
			if bool(world.encounter_w.victory):
				claim_bounty(str(active_bounty.get("uid", "")))
			else:
				active_bounty["engaged"] = false
		return

	# Advance boss vehicle along patrol route
	var from_p: Vector3 = active_bounty.from_pos
	var to_p: Vector3 = active_bounty.to_pos
	var dist := maxf(1.0, from_p.distance_to(to_p))
	active_bounty["progress"] = float(active_bounty.progress) + (float(active_bounty.speed) * dt) / dist
	if float(active_bounty.progress) >= 1.0:
		# Reached destination — despawn and schedule next roaming boss
		active_bounty.clear()
		spawn_timer = 35.0
		if is_instance_valid(beacon_root):
			beacon_root.visible = false
		return

	var cur_p := from_p.lerp(to_p, float(active_bounty.progress))
	active_bounty["pos"] = cur_p
	if is_instance_valid(beacon_root):
		beacon_root.visible = true
		beacon_root.position = cur_p
		_pulse_t += dt * 3.5
		var icon := beacon_root.get_node_or_null("OverheadIcon")
		if icon is Node3D:
			icon.position.y = 3.4 + sin(_pulse_t) * 0.35
			icon.rotation.y += dt * 2.2

func engage_active_bounty() -> Dictionary:
	if active_bounty.is_empty():
		return {"ok": false, "reason": "no_active_bounty"}
	if bool(active_bounty.get("engaged", false)):
		return {"ok": false, "reason": "already_engaged"}
	var enc_ok := false
	if world != null and "encounter_w" in world and world.encounter_w != null:
		var bkey := str(active_bounty.get("boss_key", "boss_mahir"))
		var origin: Vector3 = active_bounty.get("pos", Vector3.ZERO)
		if world.encounter_w.active: return {"ok": false, "reason": "busy"}
		enc_ok = world.encounter_w.start_encounter(bkey, [], origin, [["rival_striker", "shield_captain"]], [active_bounty.id])
	if not enc_ok: return {"ok": false, "reason": "encounter_failed"}
	active_bounty["engaged"] = true
	if world != null and world.has_method("toast"):
		world.toast("⚔️ বাউন্টি ফাইট শুরু: %s!" % str(active_bounty.get("name_bn", "")))
	return {"ok": true, "uid": str(active_bounty.uid), "encounter_started": enc_ok}

func claim_bounty(uid: String = "") -> Dictionary:
	if active_bounty.is_empty():
		return {"ok": false, "reason": "no_active_bounty"}
	var target_uid := uid if not uid.is_empty() else str(active_bounty.get("uid", ""))
	if target_uid != str(active_bounty.get("uid", "")):
		return {"ok": false, "reason": "uid_mismatch"}
	if claimed_uids.has(target_uid):
		return {"ok": false, "reason": "duplicate_claim"}
	claimed_uids[target_uid] = true
	var tk_pay := int(active_bounty.get("tk", 5000))
	var lb_pay := int(active_bounty.get("lb", 20))
	var tid := str(active_bounty.get("id", ""))
	var tname := str(active_bounty.get("name_bn", "বস"))
	total_claimed += 1
	total_tk_earned += tk_pay
	total_lb_earned += lb_pay
	cooldowns[tid] = 120.0
	if world != null:
		if "coins" in world:
			world.coins += tk_pay
		if "lb" in world:
			world.lb += lb_pay
		if world.has_method("toast"):
			world.toast("🏆 বাউন্টি জয়! %s পরাজিত • +%d TK  +%d LB" % [tname, tk_pay, lb_pay])
	active_bounty.clear()
	spawn_timer = 40.0
	if is_instance_valid(beacon_root):
		beacon_root.visible = false
	save_state()
	return {"ok": true, "uid": target_uid, "tk": tk_pay, "lb": lb_pay, "total_claimed": total_claimed}

func get_state() -> Dictionary:
	return {
		"active": not active_bounty.is_empty(),
		"bounty": active_bounty.duplicate(true),
		"total_claimed": total_claimed,
		"total_tk_earned": total_tk_earned,
		"total_lb_earned": total_lb_earned,
	}

func serialize() -> Dictionary:
	return {
		"total_claimed": total_claimed,
		"total_tk_earned": total_tk_earned,
		"total_lb_earned": total_lb_earned,
		"claimed_uids": claimed_uids.keys().slice(maxi(0, claimed_uids.size() - 32), claimed_uids.size()),
		"uid_seq": _uid_seq,
	}

func deserialize(data: Dictionary) -> void:
	if data.is_empty():
		return
	total_claimed = maxi(0, int(data.get("total_claimed", 0)))
	total_tk_earned = maxi(0, int(data.get("total_tk_earned", 0)))
	total_lb_earned = maxi(0, int(data.get("total_lb_earned", 0)))
	_uid_seq = maxi(0, int(data.get("uid_seq", 0)))
	claimed_uids.clear()
	for u in data.get("claimed_uids", []):
		claimed_uids[str(u)] = true

func save_state() -> void:
	if world != null and "services11" in world and world.services11 != null and world.services11.has_method("set_flag"):
		world.services11.set_flag(SAVE_KEY, serialize())

func load_state() -> void:
	if world != null and "services11" in world and world.services11 != null and world.services11.has_method("read_flag"):
		var raw = world.services11.read_flag(SAVE_KEY, {})
		if raw is Dictionary:
			deserialize(raw)
