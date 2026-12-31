extends RefCounted
## Fictional Arcade Arsenal & Tactical Throwables System (PG-13 / non-graphic).
## 34 distinct weapons across 7 categories:
##   PISTOL (5), SMG (5), AR (6), MARKSMAN (5, with Scope), SNIPER (5, with Scope), SHOTGUN (5), TACTICAL (3).
## Persisted via services11 flag "arsenal_v1".

const SAVE_KEY := "arsenal_v1"
const CATEGORIES := ["PISTOL", "SMG", "AR", "MARKSMAN", "SNIPER", "SHOTGUN", "TACTICAL"]

const WEAPONS := [
	# --- PISTOL (5) ---
	{"id":"pistol_kestrel9","name":"Kestrel-9 Compact","cat":"PISTOL","tier":"COMMON","damage":28,"fire_rate":66,"range_m":45,"mag":15,"accuracy":76,"reload_s":1.3,"scope_zoom":1.0,"price_tk":0,"starter":true,"video_slot":"guide_weapon_pistol_9mm","desc_bn":"হালকা ও দ্রুত সাইডআর্ম — কাছের লড়াই ও শুরুর মিশনের জন্য সেরা।"},
	{"id":"pistol_phantomx","name":"Phantom-X Tac","cat":"PISTOL","tier":"NORMAL","damage":36,"fire_rate":62,"range_m":56,"mag":18,"accuracy":82,"reload_s":1.4,"scope_zoom":1.2,"price_tk":2200,"starter":false,"video_slot":"guide_weapon_pistol_tac","desc_bn":"ট্যাকটিক্যাল পিস্তল — স্থির গ্রিপ ও উন্নত নিশানা।"},
	{"id":"pistol_nova45","name":"Nova .45 Enforcer","cat":"PISTOL","tier":"RARE","damage":44,"fire_rate":54,"range_m":62,"mag":12,"accuracy":80,"reload_s":1.5,"scope_zoom":1.2,"price_tk":4100,"starter":false,"video_slot":"guide_weapon_pistol_tac","desc_bn":"উচ্চ ইমপ্যাক্ট রিভলভড সাইডআর্ম — শিল্ডে ভালো ড্যামেজ।"},
	{"id":"pistol_cobalt","name":"Cobalt Dual-18","cat":"PISTOL","tier":"EPIC","damage":40,"fire_rate":82,"range_m":50,"mag":28,"accuracy":74,"reload_s":1.8,"scope_zoom":1.0,"price_tk":6800,"starter":false,"video_slot":"guide_weapon_pistol_9mm","desc_bn":"দ্রুত অটো-ফিড পিস্তল — দ্রুত আর্কেড কম্বো তৈরি করে।"},
	{"id":"pistol_sovereign","name":"Sovereign Gold-9","cat":"PISTOL","tier":"LEGENDARY","damage":52,"fire_rate":72,"range_m":68,"mag":20,"accuracy":89,"reload_s":1.3,"scope_zoom":1.5,"price_tk":12000,"starter":false,"video_slot":"guide_weapon_pistol_tac","desc_bn":"লেজেন্ডারি গোল্ড-ফিনিশ সাইডআর্ম — দ্রুত রিলোড ও হাই একিউরেসি।"},

	# --- SMG (5) ---
	{"id":"smg_viper9","name":"Apex Viper-9","cat":"SMG","tier":"COMMON","damage":24,"fire_rate":92,"range_m":52,"mag":32,"accuracy":68,"reload_s":1.7,"scope_zoom":1.25,"price_tk":0,"starter":true,"video_slot":"guide_weapon_smg_viper","desc_bn":"দ্রুত ফায়ার-রেট SMG — সরু গলি ও রানিং ফাইটে দারুণ কার্যকর।"},
	{"id":"smg_monsoon","name":"Monsoon MPX","cat":"SMG","tier":"NORMAL","damage":29,"fire_rate":94,"range_m":60,"mag":35,"accuracy":74,"reload_s":1.6,"scope_zoom":1.5,"price_tk":4800,"starter":false,"video_slot":"guide_weapon_smg_pulse","desc_bn":"কম রিকয়েল ও স্মুথ হ্যান্ডলিংসহ আধুনিক SMG।"},
	{"id":"smg_vector","name":"Volt Vector-X","cat":"SMG","tier":"RARE","damage":32,"fire_rate":98,"range_m":58,"mag":30,"accuracy":76,"reload_s":1.5,"scope_zoom":1.5,"price_tk":7600,"starter":false,"video_slot":"guide_weapon_smg_pulse","desc_bn":"বিস্ময়কর ফায়ার-রেট — ক্লোজ-কোয়ার্টার বস শিল্ড ব্রেকার।"},
	{"id":"smg_scorpion","name":"Scorpion Evo-4","cat":"SMG","tier":"GREAT","damage":35,"fire_rate":95,"range_m":68,"mag":40,"accuracy":79,"reload_s":1.6,"scope_zoom":1.5,"price_tk":10400,"starter":false,"video_slot":"guide_weapon_smg_viper","desc_bn":"বড় ম্যাগাজিন ও হাই মোবিলিটিসহ প্রো SMG।"},
	{"id":"smg_eclipse","name":"Eclipse P90-Myth","cat":"SMG","tier":"MYTHIC","damage":42,"fire_rate":99,"range_m":76,"mag":50,"accuracy":86,"reload_s":1.5,"scope_zoom":2.0,"price_tk":22000,"starter":false,"video_slot":"guide_weapon_smg_pulse","desc_bn":"মিথিক ৫০-রাউন্ড হাই-টেক SMG — সায়ান-গোল্ড পালস ইফেক্টসহ!"},

	# --- AR (6) ---
	{"id":"ar_titanak","name":"Titan AK-M","cat":"AR","tier":"COMMON","damage":48,"fire_rate":76,"range_m":122,"mag":30,"accuracy":78,"reload_s":2.1,"scope_zoom":2.0,"price_tk":0,"starter":true,"video_slot":"guide_weapon_ar_dhaka","desc_bn":"শক্তিশালী ব্যালান্সড রাইফেল — সব ধরনের মিশনের ভরসা।"},
	{"id":"ar_valourm4","name":"Valour M416","cat":"AR","tier":"NORMAL","damage":46,"fire_rate":82,"range_m":140,"mag":32,"accuracy":86,"reload_s":1.9,"scope_zoom":2.0,"price_tk":7200,"starter":false,"video_slot":"guide_weapon_ar_vanguard","desc_bn":"অসাধারণ স্টেবিলিটি ও দ্রুত রিলোড — প্রিয় অ্যাসল্ট রাইফেল।"},
	{"id":"ar_scarh","name":"Vanguard SCAR-H","cat":"AR","tier":"RARE","damage":56,"fire_rate":72,"range_m":155,"mag":28,"accuracy":84,"reload_s":2.1,"scope_zoom":2.5,"price_tk":10800,"starter":false,"video_slot":"guide_weapon_ar_vanguard","desc_bn":"হেভি-ড্যামেজ AR — মাঝারি ও দূরপাল্লার লড়াইয়ে শক্তিশালী।"},
	{"id":"ar_tempest","name":"Tempest AUG-A3","cat":"AR","tier":"GREAT","damage":52,"fire_rate":84,"range_m":160,"mag":35,"accuracy":88,"reload_s":1.9,"scope_zoom":2.5,"price_tk":13500,"starter":false,"video_slot":"guide_weapon_ar_dhaka","desc_bn":"ইনবিল্ট অপটিক ও স্মার্ট স্টেবিলাইজারসহ ট্যাকটিক্যাল AR।"},
	{"id":"ar_groza","name":"Crimson Groza-X","cat":"AR","tier":"LEGENDARY","damage":60,"fire_rate":86,"range_m":150,"mag":36,"accuracy":85,"reload_s":2.0,"scope_zoom":2.5,"price_tk":19500,"starter":false,"video_slot":"guide_weapon_ar_vanguard","desc_bn":"লেজেন্ডারি হাই-পাওয়ার AR — বস ওয়েভে দুর্দান্ত কম্বো।"},
	{"id":"ar_aurora","name":"Aurora Pulse-AR","cat":"AR","tier":"MYTHIC","damage":66,"fire_rate":89,"range_m":175,"mag":42,"accuracy":92,"reload_s":1.7,"scope_zoom":3.0,"price_tk":29000,"starter":false,"video_slot":"guide_weapon_ar_vanguard","desc_bn":"মিথিক প্রিমিয়াম রাইফেল — নিখুঁত একিউরেসি ও গ্লোয়িং ট্রেইল!"},

	# --- MARKSMAN (DMR with Optical Scope! - 5) ---
	{"id":"dmr_falcon","name":"Falcon DMR-4x","cat":"MARKSMAN","tier":"NORMAL","damage":62,"fire_rate":52,"range_m":240,"mag":16,"accuracy":90,"reload_s":2.2,"scope_zoom":4.0,"price_tk":0,"starter":true,"video_slot":"guide_weapon_sniper_hawk","desc_bn":"4× স্কোপসহ দ্রুত মার্কসম্যান রাইফেল — মাঝারি-দূরপাল্লায় নিখুঁত!"},
	{"id":"dmr_mk14","name":"Tempest MK14-4x","cat":"MARKSMAN","tier":"RARE","damage":68,"fire_rate":58,"range_m":260,"mag":18,"accuracy":91,"reload_s":2.3,"scope_zoom":4.0,"price_tk":9400,"starter":false,"video_slot":"guide_weapon_sniper_hawk","desc_bn":"সেমি-অটো মার্কসম্যান রাইফেল — দ্রুত ফলো-আপ শটের জন্য সেরা।"},
	{"id":"dmr_sks","name":"Sentinel SKS-6x","cat":"MARKSMAN","tier":"GREAT","damage":70,"fire_rate":50,"range_m":285,"mag":20,"accuracy":93,"reload_s":2.1,"scope_zoom":6.0,"price_tk":12800,"starter":false,"video_slot":"guide_weapon_sniper_apex","desc_bn":"6× অপটিক স্কোপসহ ব্যালান্সড DMR — ওপেন এরিয়ায় অপ্রতিরোধ্য।"},
	{"id":"dmr_mini","name":"Striker Mini-14","cat":"MARKSMAN","tier":"EPIC","damage":66,"fire_rate":64,"range_m":275,"mag":22,"accuracy":94,"reload_s":1.9,"scope_zoom":6.0,"price_tk":16500,"starter":false,"video_slot":"guide_weapon_sniper_hawk","desc_bn":"অতি হালকা রিকয়েল ও দ্রুত শট-সাইকেলযুক্ত এপিক DMR।"},
	{"id":"dmr_dragunov","name":"Mirpur Dragon-6x","cat":"MARKSMAN","tier":"LEGENDARY","damage":78,"fire_rate":54,"range_m":310,"mag":15,"accuracy":96,"reload_s":2.1,"scope_zoom":6.0,"price_tk":24000,"starter":false,"video_slot":"guide_weapon_sniper_apex","desc_bn":"লেজেন্ডারি মার্কসম্যান — হাই-জুম 6× স্কোপ ও গোল্ড ট্রেইল!"},

	# --- SNIPER (with High-Zoom Optical Scope! - 5) ---
	{"id":"snp_hawk6","name":"Padma Hawk-6x","cat":"SNIPER","tier":"COMMON","damage":88,"fire_rate":24,"range_m":320,"mag":8,"accuracy":95,"reload_s":2.7,"scope_zoom":6.0,"price_tk":0,"starter":true,"video_slot":"guide_weapon_sniper_hawk","desc_bn":"6× অপটিক্যাল স্কোপসহ স্নাইপার রাইফেল — দূর থেকে নিখুঁত লক!"},
	{"id":"snp_apex8","name":"Eclipse AWM-8x","cat":"SNIPER","tier":"RARE","damage":96,"fire_rate":26,"range_m":400,"mag":10,"accuracy":98,"reload_s":2.5,"scope_zoom":8.0,"price_tk":14500,"starter":false,"video_slot":"guide_weapon_sniper_apex","desc_bn":"8× হাই-জুম স্কোপ ও ডিজিটাল রেঞ্জফাইন্ডারসহ প্রো স্নাইপার।"},
	{"id":"snp_kar98","name":"Legacy Kar98-8x","cat":"SNIPER","tier":"GREAT","damage":92,"fire_rate":30,"range_m":370,"mag":7,"accuracy":97,"reload_s":2.3,"scope_zoom":8.0,"price_tk":17000,"starter":false,"video_slot":"guide_weapon_sniper_hawk","desc_bn":"ক্লাসিক বোল্ট-অ্যাকশন লুক ও দ্রুত অ্যাডজাস্টেবল 8× স্কোপ।"},
	{"id":"snp_m24","name":"Horizon M24-10x","cat":"SNIPER","tier":"LEGENDARY","damage":98,"fire_rate":28,"range_m":440,"mag":9,"accuracy":99,"reload_s":2.4,"scope_zoom":10.0,"price_tk":25000,"starter":false,"video_slot":"guide_weapon_sniper_apex","desc_bn":"10× আল্ট্রা স্কোপ — পাহাড় ও শহরের দূরপাল্লায় অবিশ্বাস্য স্পষ্টতা।"},
	{"id":"snp_barrett","name":"Sovereign AMR-12x","cat":"SNIPER","tier":"MYTHIC","damage":100,"fire_rate":24,"range_m":520,"mag":10,"accuracy":100,"reload_s":2.6,"scope_zoom":12.0,"price_tk":38000,"starter":false,"video_slot":"guide_weapon_sniper_apex","desc_bn":"মিথিক 12× রেঞ্জমাস্টার — সর্বোচ্চ স্কোপ জুম ও এনার্জি শক!"},

	# --- SHOTGUN (5) ---
	{"id":"shg_s12","name":"Thunderbolt S12","cat":"SHOTGUN","tier":"COMMON","damage":90,"fire_rate":38,"range_m":24,"mag":8,"accuracy":62,"reload_s":2.5,"scope_zoom":1.0,"price_tk":0,"starter":true,"video_slot":"guide_weapon_shotgun_ramp","desc_bn":"শক্তিশালী ক্লোজ-রেঞ্জ শটগান — কাছে এক শটেই বড় আর্কেড নকব্যাক!"},
	{"id":"shg_breach","name":"Northline Breacher","cat":"SHOTGUN","tier":"NORMAL","damage":92,"fire_rate":46,"range_m":28,"mag":10,"accuracy":68,"reload_s":2.3,"scope_zoom":1.0,"price_tk":6800,"starter":false,"video_slot":"guide_weapon_shotgun_breach","desc_bn":"দ্রুত অটো-ফিড শটগান — ভিড় ও ওয়েভ ফাইটে দারুণ কার্যকর।"},
	{"id":"shg_valkyrie","name":"Valkyrie M88","cat":"SHOTGUN","tier":"RARE","damage":95,"fire_rate":42,"range_m":30,"mag":8,"accuracy":72,"reload_s":2.2,"scope_zoom":1.0,"price_tk":10200,"starter":false,"video_slot":"guide_weapon_shotgun_ramp","desc_bn":"টাইট স্প্রেড ও প্রিমিয়াম রিডাকশন গ্রিপসহ রেয়ার শটগান।"},
	{"id":"shg_striker","name":"Storm Striker-12","cat":"SHOTGUN","tier":"EPIC","damage":94,"fire_rate":56,"range_m":29,"mag":14,"accuracy":71,"reload_s":2.4,"scope_zoom":1.0,"price_tk":15800,"starter":false,"video_slot":"guide_weapon_shotgun_breach","desc_bn":"ড্রাম-ম্যাগ অটো শটগান — বড় বস শিল্ড মুহূর্তেই দুর্বল করে।"},
	{"id":"shg_hydra","name":"Hydra Pulse-SG","cat":"SHOTGUN","tier":"MYTHIC","damage":100,"fire_rate":52,"range_m":34,"mag":12,"accuracy":78,"reload_s":2.0,"scope_zoom":1.2,"price_tk":27500,"starter":false,"video_slot":"guide_weapon_shotgun_breach","desc_bn":"মিথিক সায়ান-পালস শটগান — ক্লোজ ফাইটে চূড়ান্ত পাওয়ার!"},

	# --- TACTICAL THROWABLES (3, non-graphic arcade effects!) ---
	{"id":"grenade_arc","name":"Pulse Grenade","cat":"TACTICAL","tier":"NORMAL","damage":82,"fire_rate":30,"range_m":40,"mag":3,"accuracy":78,"reload_s":1.2,"scope_zoom":1.0,"price_tk":350,"starter":true,"video_slot":"guide_weapon_grenade_arc","desc_bn":"কাল্পনিক আর্কেড গ্রেনেড — শকওয়েভে শত্রুদের শিল্ড দুর্বল করে (নন-গ্রাফিক)।"},
	{"id":"flashbang_arc","name":"Flashbang Pulse","cat":"TACTICAL","tier":"NORMAL","damage":12,"fire_rate":36,"range_m":36,"mag":4,"accuracy":82,"reload_s":1.0,"scope_zoom":1.0,"price_tk":220,"starter":true,"video_slot":"guide_weapon_flashbang_arc","desc_bn":"ফ্ল্যাশব্যাং — উজ্জ্বল আলোর ঝলকানিতে শত্রুদের সাময়িকভাবে থামিয়ে দেয়!"},
	{"id":"smoke_decoy","name":"Aero Smoke Decoy","cat":"TACTICAL","tier":"RARE","damage":0,"fire_rate":40,"range_m":38,"mag":3,"accuracy":85,"reload_s":1.0,"scope_zoom":1.0,"price_tk":280,"starter":true,"video_slot":"guide_weapon_flashbang_arc","desc_bn":"স্মোক কভার পড — কৌশলী পজিশন বদল ও নিরাপদ রিট্রিটের জন্য!"}
]

const THROWABLE_ORDER := ["grenade_arc", "flashbang_arc", "smoke_decoy"]
var world = null
var services = null
var scope_active := false
var ads_active := false
var scope_zoom_level := 1.0
var scope_preview_only := false
var scope_mode := ""
var flash_stun_timer := 0.0
var smoke_cloud_timer := 0.0
var grenade_blast_timer := 0.0
var selected_throwable_idx := 0

func selected_throwable_id() -> String:
	return THROWABLE_ORDER[posmod(selected_throwable_idx, THROWABLE_ORDER.size())]

func cycle_throwable() -> String:
	selected_throwable_idx = (selected_throwable_idx + 1) % THROWABLE_ORDER.size()
	var tid := selected_throwable_id()
	var wp := spec(tid)
	if world != null and world.has_method("toast"):
		world.toast("থ্রোয়েবল: %s (×%d)" % [str(wp.get("name", tid)), throwable_count(tid)])
	return tid

func bind(w, svc) -> void:
	world = w
	services = svc
	_ensure_defaults()

func ready() -> bool:
	return services != null

func _state() -> Dictionary:
	if not ready():
		return _default_state()
	var raw = services.read_flag(SAVE_KEY, {})
	if typeof(raw) != TYPE_DICTIONARY or raw.is_empty():
		var ds := _default_state()
		services.set_flag(SAVE_KEY, ds)
		return ds
	return raw

func _default_state() -> Dictionary:
	var owned: Array = []
	for wp in WEAPONS:
		if bool(wp.starter):
			owned.append(str(wp.id))
	return {
		"owned": owned,
		"equipped": {
			"PISTOL": "pistol_kestrel9",
			"SMG": "smg_viper9",
			"AR": "ar_titanak",
			"MARKSMAN": "dmr_falcon",
			"SNIPER": "snp_hawk6",
			"SHOTGUN": "shg_s12",
			"TACTICAL": "grenade_arc"
		},
		"active_cat": "AR",
		"ammo": {"grenade_arc": 4, "flashbang_arc": 5, "smoke_decoy": 3}
	}

func _ensure_defaults() -> void:
	if not ready():
		return
	var st := _state()
	if not st.has("owned"): st["owned"] = []
	var owned: Array = st["owned"]
	for wp in WEAPONS:
		if bool(wp.starter) and not owned.has(str(wp.id)):
			owned.append(str(wp.id))
	if not st.has("equipped"): st["equipped"] = _default_state()["equipped"]
	var eq: Dictionary = st["equipped"]
	for cat in _default_state()["equipped"].keys():
		if not eq.has(cat) or spec(str(eq[cat])).is_empty():
			eq[cat] = _default_state()["equipped"][cat]
	if not st.has("ammo"): st["ammo"] = _default_state()["ammo"]
	var am: Dictionary = st["ammo"]
	if not am.has("smoke_decoy"): am["smoke_decoy"] = 3
	services.set_flag(SAVE_KEY, st)

func by_category(cat: String) -> Array:
	var out: Array = []
	for wp in WEAPONS:
		if str(wp.cat) == cat:
			out.append(wp)
	return out

func spec(weapon_id: String) -> Dictionary:
	for wp in WEAPONS:
		if str(wp.id) == weapon_id:
			return wp
	return {}

func is_owned(weapon_id: String) -> bool:
	return (_state().get("owned", []) as Array).has(weapon_id)

func active_category() -> String:
	return str(_state().get("active_cat", "AR"))

func select_category(cat: String) -> void:
	if cat not in CATEGORIES: return
	var st := _state()
	st["active_cat"] = cat
	if ready(): services.set_flag(SAVE_KEY, st)
	if cat not in ["SNIPER", "MARKSMAN"] and scope_active:
		scope_active = false
		scope_zoom_level = 1.0
	if cat not in ["PISTOL", "SMG", "AR", "SHOTGUN"] and ads_active:
		ads_active = false
	_apply_camera_fov()
	sync_hand_weapon()

func equipped_id(cat: String = "") -> String:
	var c := active_category() if cat.is_empty() else cat
	return str((_state().get("equipped", {}) as Dictionary).get(c, ""))

func equipped_spec(cat: String = "") -> Dictionary:
	return spec(equipped_id(cat))

func throwable_count(item_id: String) -> int:
	return maxi(0, int((_state().get("ammo", {}) as Dictionary).get(item_id, 0)))

func equip(weapon_id: String) -> bool:
	var wp := spec(weapon_id)
	if wp.is_empty() or not is_owned(weapon_id): return false
	var st := _state()
	var eq: Dictionary = st.get("equipped", {})
	eq[str(wp.cat)] = weapon_id
	st["equipped"] = eq
	st["active_cat"] = str(wp.cat)
	if ready(): services.set_flag(SAVE_KEY, st)
	sync_hand_weapon()
	if world != null and world.has_method("toast"):
		world.toast("Equipped: " + str(wp.name))
	return true

func set_unarmed() -> void:
	var st := _state()
	st["active_cat"] = "UNARMED"
	if ready(): services.set_flag(SAVE_KEY, st)
	ads_active = false
	if scope_active: toggle_scope(false)
	else: _apply_camera_fov()
	sync_hand_weapon()

func sync_hand_weapon() -> void:
	if world == null or world.get("player") == null: return
	var p = world.player
	if p == null or p.get("hero") == null or p.hero == null or p.hero.get("rig") == null: return
	var cat := active_category()
	var wid := equipped_id(cat) if cat != "UNARMED" else ""
	if p.hero.rig.has_method("set_equipped_weapon"):
		p.hero.rig.set_equipped_weapon(cat, wid)

func buy(weapon_id: String) -> Dictionary:
	var wp := spec(weapon_id)
	if wp.is_empty(): return {"ok": false, "reason": "Unknown weapon"}
	var price := int(wp.price_tk)
	var st := _state()
	if str(wp.cat) == "TACTICAL" and is_owned(weapon_id):
		if price > 0 and (not ready() or not services.spend(price)):
			return {"ok": false, "reason": "Insufficient TAKA"}
		var ammo: Dictionary = st.get("ammo", {})
		ammo[weapon_id] = mini(25, int(ammo.get(weapon_id, 0)) + 2)
		st["ammo"] = ammo
		if ready(): services.set_flag(SAVE_KEY, st)
		if world != null and world.has_method("toast"): world.toast("+2 " + str(wp.name))
		return {"ok": true, "refill": true, "ammo": int(ammo[weapon_id])}
	if is_owned(weapon_id):
		equip(weapon_id)
		return {"ok": true, "already_owned": true}
	if price > 0 and (not ready() or not services.spend(price)):
		return {"ok": false, "reason": "Insufficient TAKA"}
	var owned: Array = st.get("owned", [])
	owned.append(weapon_id)
	st["owned"] = owned
	var eq: Dictionary = st.get("equipped", {})
	eq[str(wp.cat)] = weapon_id
	st["equipped"] = eq
	st["active_cat"] = str(wp.cat)
	if ready(): services.set_flag(SAVE_KEY, st)
	sync_hand_weapon()
	if world != null and world.has_method("toast"):
		world.toast("Unlocked & Equipped: " + str(wp.name))
	return {"ok": true, "weapon_id": weapon_id}

func has_scope() -> bool:
	var c := active_category()
	return c in ["SNIPER", "MARKSMAN"]

func is_sniper_equipped() -> bool:
	return has_scope()

func _apply_camera_fov() -> void:
	if world == null or world.get("player") == null or world.player.get("camera") == null: return
	var cam: Camera3D = world.player.camera
	if scope_active:
		cam.fov = clampf(60.0 / maxf(1.0, scope_zoom_level), 8.0, 42.0)
	elif ads_active:
		cam.fov = 40.0
	else:
		cam.fov = 60.0

func toggle_scope(preview_mode: bool = false) -> bool:
	if scope_active:
		scope_active = false
		scope_zoom_level = 1.0
		scope_preview_only = false
		_apply_camera_fov()
		return false
	if not preview_mode and not has_scope():
		var c := active_category()
		if c in ["PISTOL", "SMG", "AR", "SHOTGUN"]:
			ads_active = not ads_active
			_apply_camera_fov()
			return ads_active
		if world != null and world.has_method("toast"):
			world.toast("এইম করতে পিস্তল, রাইফেল বা স্নাইপার সিলেক্ট করো!")
		return false
	ads_active = false
	var wp := equipped_spec()
	if not has_scope() or wp.is_empty() or float(wp.get("scope_zoom", 1.0)) < 4.0:
		wp = equipped_spec("SNIPER")
	if wp.is_empty():
		wp = spec("snp_hawk6")
	scope_active = true
	scope_zoom_level = float(wp.get("scope_zoom", 6.0))
	scope_preview_only = preview_mode
	if world != null:
		scope_mode = str(world.mode)
	_apply_camera_fov()
	return true

func cycle_scope_zoom() -> float:
	if not scope_active: return 1.0
	var wp := equipped_spec() if has_scope() else equipped_spec("SNIPER")
	if wp.is_empty():
		wp = spec("snp_hawk6")
	var max_z := maxf(4.0, float(wp.get("scope_zoom", 8.0)))
	if scope_zoom_level < 3.5:
		scope_zoom_level = 4.0
	elif scope_zoom_level < max_z - 0.1:
		scope_zoom_level = minf(max_z, scope_zoom_level + 2.0)
	else:
		scope_zoom_level = 2.0
	_apply_camera_fov()
	return scope_zoom_level

var _thrown_projs: Array = []

func _spawn_thrown_3d(item_id: String) -> void:
	if world == null or not world.is_inside_tree() or world.get("player") == null: return
	var p = world.player
	var mi := MeshInstance3D.new()
	var sph := SphereMesh.new(); sph.radius = 0.14; sph.height = 0.28
	mi.mesh = sph
	var m := StandardMaterial3D.new()
	m.albedo_color = Color("f97316") if item_id == "grenade_arc" else (Color("fef08a") if item_id == "flashbang_arc" else Color("94a3b8"))
	m.emission_enabled = true; m.emission = m.albedo_color; m.emission_energy_multiplier = 1.6
	mi.material_override = m
	var yaw := float(p.yaw)
	var fwd := Vector3(-sin(yaw), 0.0, -cos(yaw)).normalized()
	mi.position = p.position + Vector3(0.0, 1.45, 0.0) + fwd * 0.65
	world.add_child(mi)
	_thrown_projs.append({"node": mi, "vel": fwd * 14.5 + Vector3(0.0, 5.8, 0.0), "id": item_id, "life": 0.0, "exploded": false})

func use_throwable(item_id: String) -> Dictionary:
	var wp := spec(item_id)
	if wp.is_empty() or str(wp.cat) != "TACTICAL": return {"ok": false, "reason": "Not a throwable"}
	var cnt := throwable_count(item_id)
	if cnt <= 0: return {"ok": false, "reason": "Out of " + str(wp.name)}
	var st := _state()
	var ammo: Dictionary = st.get("ammo", {})
	ammo[item_id] = cnt - 1
	st["ammo"] = ammo
	if ready(): services.set_flag(SAVE_KEY, st)
	_spawn_thrown_3d(item_id)
	if item_id == "flashbang_arc":
		flash_stun_timer = 1.6
	elif item_id == "smoke_decoy":
		smoke_cloud_timer = 6.0
	elif item_id == "grenade_arc":
		grenade_blast_timer = 0.55
	if world != null:
		if world.get("sound") != null:
			world.sound.play("pulse" if item_id == "grenade_arc" else "camera_shutter")
		var enc = world.get("encounter_w")
		if enc != null and bool(enc.get("active")):
			if item_id == "grenade_arc":
				if enc.has_method("_damage_boss"):
					enc._damage_boss(55.0, true, false)
				enc.boss_stun_s = maxf(float(enc.boss_stun_s), 1.2)
			elif item_id == "flashbang_arc":
				enc.boss_stun_s = maxf(float(enc.boss_stun_s), 3.0)
				enc.telegraph_active = false
			elif item_id == "smoke_decoy":
				enc.attack_tokens_held.clear()
		if world.has_method("toast"):
			var msg := "💥 Pulse Grenade থ্রো করা হয়েছে! এরিয়া ড্যামেজ!" if item_id == "grenade_arc" else ("⚡ Flashbang থ্রো! শত্রুরা স্তব্ধ!" if item_id == "flashbang_arc" else "💨 Smoke Cover থ্রো হয়েছে!")
			world.toast(msg)
	return {"ok": true, "remaining": cnt - 1, "id": item_id}

func tick(dt: float) -> void:
	if not is_finite(dt) or dt <= 0.0:
		return
	if flash_stun_timer > 0.0:
		flash_stun_timer = maxf(0.0, flash_stun_timer - dt)
	if smoke_cloud_timer > 0.0:
		smoke_cloud_timer = maxf(0.0, smoke_cloud_timer - dt)
	if grenade_blast_timer > 0.0:
		grenade_blast_timer = maxf(0.0, grenade_blast_timer - dt)
	# Update real 3D thrown projectiles
	var keep: Array = []
	for pr in _thrown_projs:
		var nd: MeshInstance3D = pr.node
		if not is_instance_valid(nd): continue
		pr.life = float(pr.life) + dt
		if not bool(pr.exploded):
			pr.vel = Vector3(pr.vel) + Vector3(0.0, -17.5 * dt, 0.0)
			nd.position += Vector3(pr.vel) * dt
			if nd.position.y <= 0.16 or float(pr.life) >= 1.1:
				nd.position.y = maxf(0.16, nd.position.y)
				pr.exploded = true
				pr.life = 0.0
				nd.scale = Vector3.ONE * (14.0 if str(pr.id) == "smoke_decoy" else 9.0)
				if world != null and world.get("bounty_system_v") != null:
					var bs = world.bounty_system_v
					if not bs.active_bounty.is_empty() and nd.position.distance_to(bs.bounty_pos) < 18.0:
						bs.engage_active_bounty()
		else:
			if float(pr.life) >= (4.5 if str(pr.id) == "smoke_decoy" else 0.45):
				nd.queue_free()
				continue
		keep.append(pr)
	_thrown_projs = keep
