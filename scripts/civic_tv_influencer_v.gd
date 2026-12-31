extends RefCounted
## URBAN LEGACY — Civic Emergency Services (Ambulance, Fire Service, Weekly Waste Truck),
## Factory/Garments/Company Operations Anime Slots, Legacy TV Reporters (auto-posting to FB/IG),
## and Influencer/Creator System (Sohan/Jarif/Farabi/RAN exact follower counts + shy fan selfies/autographs).
## All incidents, reports, and emergencies are strictly fictional, non-graphic arcade/PG-13.

const SAVE_CIVIC_KEY := "civic_tv_v1"
const SAVE_INF_KEY := "influencers_v1"
const MAX_REPORTS := 25

const REPORTERS := [
	{"name": "Riya Chowdhury", "role": "Chief Field Reporter", "female": true},
	{"name": "Tanvir Hasan",   "role": "City Crime & Traffic Desk", "female": false},
	{"name": "Nadia Rahman",   "role": "Business & Factory Correspondent", "female": true},
	{"name": "Kamrul Islam",   "role": "Sports & Culture Anchor", "female": false},
]

const FACTORY_WORK_CLIPS := {
	"garment_factory":       {"slot": "factory_garments_work",      "desc_bn": "গার্মেন্টস ফ্যাক্টরিতে কাপড় কাটিং, সেলাই ও এক্সপোর্ট প্যাকিং চলছে!"},
	"manufacturing_factory": {"slot": "factory_manufacturing_work", "desc_bn": "ম্যানুফ্যাকচারিং প্ল্যান্টে অটোমেটেড মেশিনে দ্রুত প্রোডাকশন চলছে!"},
	"food_factory":          {"slot": "factory_food_work",          "desc_bn": "ফুড ফ্যাক্টরিতে পরিষ্কার-পরিচ্ছন্ন বোতলজাত ও প্যাকিং লাইন চালু আছে!"},
	"logistics":             {"slot": "factory_logistics_work",     "desc_bn": "লজিস্টিকস ডিপো থেকে সাপ্তাহিক সাপ্লাই ট্রাকে মাল লোড হচ্ছে!"},
	"company_hq":            {"slot": "factory_office_work",        "desc_bn": "কোম্পানি অফিসে ম্যানেজার ও টিম মিটিং এবং পেরোল পরিচালনা চলছে!"},
}

const SOHAN_SPOTS := [
	{"loc": "Mirpur Tea Stall",         "caption": "মিরপুরের চা দোকানে সন্ধ্যায় দারুণ আড্ডা ও মজার চ্যালেঞ্জ!"},
	{"loc": "Gulistan National Stadium","caption": "গুলিস্তান স্টেডিয়ামের গ্যালারি থেকে লাইভ ভাইব! কে জিতবে আজ?"},
	{"loc": "Dhaka Commerce College",   "caption": "ক্যাম্পাসে বন্ধুদের সাথে সারপ্রাইজ ভ্লগ শুট!"},
	{"loc": "Cox's Bazar Pier",         "caption": "সমুদ্রের বাতাসে নতুন ট্র্যাভেল রিল — দারুণ দৃশ্য!"},
	{"loc": "Garment Factory Zone",     "caption": "মেইড ইন বাংলাদেশ! ফ্যাক্টরির দারুণ ব্যস্ততা দেখে এলাম!"},
	{"loc": "Mirpur Metro Platform",    "caption": "মেট্রোরেলের গতি আর ঢাকার skyline — অসাধারণ শট!"},
]

const DEFAULT_INFLUENCERS := {
	"sohan":  {"name": "Sohan (Hyper)", "char_idx": 4, "tiktok": 20000000, "ig": 15000000, "fb": 10000000, "title": "Mega Idol #1", "selfies": 142, "autographs": 95},
	"jarif":  {"name": "Jarif",         "char_idx": 6, "tiktok": 7000000,  "ig": 2500000,  "fb": 4000000,  "title": "Viral Creator", "selfies": 54,  "autographs": 31},
	"farabi": {"name": "Farabi",        "char_idx": 3, "tiktok": 7500000,  "ig": 3000000,  "fb": 2000000,  "title": "Viral Star",    "selfies": 61,  "autographs": 38},
	"ran":    {"name": "RAN (You)",     "char_idx": 0, "tiktok": 8500000,  "ig": 4200000,  "fb": 5100000,  "title": "City Hero (Shy Fans)", "selfies": 12, "autographs": 8},
}

const FAN_NAMES := ["Rafi", "Mitu", "Sajid", "Tania", "Nayeem", "Sumaiya", "Imran", "Farhana", "Mehedi", "Sadia"]

const FAN_SELFIE_LINES := [
	"প্লিজ প্লিজ ভাই! একটা সেলফি নেবেন?",
	"ও ভাইয়া, একটামাত্র ছবি তুলব প্লিজ!",
	"আপনাকে সামনে দেখব ভাবিনি! প্লিজ একটা সেলফি তুলি!",
	"ভাই প্লিজ, না বলবেন না—একটা ছবি তুললেই চলে যাব!",
	"প্লিজ প্লিজ, আমি আপনার সব ভিডিও দেখি—একটা সেলফি প্লিজ!",
]
const FAN_AUTOGRAPH_LINES := [
	"প্লিজ প্লিজ ভাই! একটা অটোগ্রাফ দিন!",
	"আমার খাতায় একটা সিগনেচার দেবেন প্লিজ?",
	"ভাইয়া প্লিজ, আপনার একটা অটোগ্রাফ পেলেই আমি অনেক খুশি!",
	"একটা সিগনেচার প্লিজ প্লিজ! বন্ধুদের দেখাব!",
	"দয়া করে একটা অটোগ্রাফ দিয়ে যান ভাই!",
]
const FAN_SHY_LINES := [
	"ইয়ে... ভাইয়া, আপনার অনেক বড় ফ্যান... একটা ছবি তোলা যাবে কি?",
	"প্লিজ রাগ করবেন না... দূরে দাঁড়িয়ে আছি, একটা সেলফি দেবেন?",
	"স্যরি বিরক্ত করলাম... আসলে একটা অটোগ্রাফ চাইতে খুব লজ্জা লাগছিল...",
	"ভাইয়া... একটামাত্র ছবি তুলতে পারব? আপনি আমার আসল হিরো!",
]
const FAN_THANKS_LINES := [
	"ওইইই! অসংখ্য ধন্যবাদ ভাই! আজ আমার জীবনের সেরা দিন!",
	"ইয়েস! বন্ধুদের দেখাব আমি! অনেক অনেক ধন্যবাদ!",
	"আলহামদুলিল্লাহ, স্বপ্ন পূরণ হলো! থ্যাংক ইউ সো মাচ!",
	"ওয়াও, দারুণ এসেছে! আপনি সত্যিই অনেক ভালো মানুষ!",
]

# 10 fictional NPC TikTokers, YouTubers & IG Influencers whose idol hierarchy is:
# #1 Sohan (Hyper) -> #2 Jarif -> #3 Farabi
const NPC_CREATORS := [
	{"id": "npc_cr_01", "name": "MirpurVlogs_BD",  "platform": "YouTube",   "followers": 1800000, "idol": "Sohan (Hyper)", "shoutout_bn": "সোহান (হাইপার) ভাইয়ের মতো ভ্লগ বানানোই আমার স্বপ্ন!"},
	{"id": "npc_cr_02", "name": "DhakaBeat_TT",    "platform": "TikTok",    "followers": 2400000, "idol": "Sohan (Hyper)", "shoutout_bn": "২০ মিলিয়ন! হাইপার সোহান ভাই বাংলাদেশের আসল কিং!"},
	{"id": "npc_cr_03", "name": "NishaFrames_IG",  "platform": "Instagram", "followers": 950000,  "idol": "Sohan (Hyper)", "shoutout_bn": "সোহান ভাইয়ের নতুন রিল থেকে আইডিয়া নিয়ে আজ শুট করলাম!"},
	{"id": "npc_cr_04", "name": "RiderRafi_TT",    "platform": "TikTok",    "followers": 1150000, "idol": "Sohan (Hyper)", "shoutout_bn": "সোহান ভাইয়ের বাইক এনার্জি কেউ ছুঁতে পারবে না!"},
	{"id": "npc_cr_05", "name": "TechTania_YT",    "platform": "YouTube",   "followers": 780000,  "idol": "Jarif",         "shoutout_bn": "জারিফ ভাইয়ের গ্যারেজ ও টেক ভিডিওগুলো সেরা!"},
	{"id": "npc_cr_06", "name": "StreetEdit_TT",   "platform": "TikTok",    "followers": 1320000, "idol": "Jarif",         "shoutout_bn": "জারিফ ভাইয়ের এডিটিং স্টাইল ফলো করি প্রতিদিন!"},
	{"id": "npc_cr_07", "name": "LensRimon_IG",    "platform": "Instagram", "followers": 640000,  "idol": "Jarif",         "shoutout_bn": "জারিফ ভাইয়ের সাথে একবার কোলাব করতে চাই!"},
	{"id": "npc_cr_08", "name": "SprintSiam_TT",   "platform": "TikTok",    "followers": 1480000, "idol": "Farabi",        "shoutout_bn": "ফারাবি ভাইয়ের সাহসী স্টান্ট আর রিল দেখেই শুরু করেছিলাম!"},
	{"id": "npc_cr_09", "name": "VibeShila_IG",    "platform": "Instagram", "followers": 890000,  "idol": "Farabi",        "shoutout_bn": "ফারাবি ভাই সবসময় ফুল এনার্জি দেয়!"},
	{"id": "npc_cr_10", "name": "CampusCrew_YT",   "platform": "YouTube",   "followers": 1050000, "idol": "Farabi",        "shoutout_bn": "সোহান ভাই, জারিফ ভাই ও ফারাবি ভাই—আমাদের ক্যাম্পাসের তিন আইডল!"},
]

var world = null
var services = null
var social = null
var economy = null

var active_incident: Dictionary = {}
var pending_fan_req: Dictionary = {}
var fan_anim_state := "IDLE"   # IDLE | pleading_wave | shy_peek | selfie_pose | autograph_sign | fan_celebrate
var fan_anim_t := 0.0
var fan_celebrate_timer := 0.0
var selfie_flash := 0.0
var _fan_node: Node3D = null
var _fan_arm_l: Node3D = null
var _fan_arm_r: Node3D = null
var _fan_head: Node3D = null
var _fan_phone: Node3D = null
var _fan_notebook: Node3D = null
var incident_cooldown := 85.0
var fan_cooldown := 55.0
var sohan_vlog_cooldown := 75.0
var tv_cooldown := 90.0
var rng := RandomNumberGenerator.new()

func bind(w, svc, soc, econ) -> void:
	world = w
	services = svc
	social = soc
	economy = econ
	rng.seed = 202701
	_ensure_defaults()

func ready() -> bool:
	return services != null

func _civic_state() -> Dictionary:
	if not ready():
		return {"reports": [], "ambulance_runs": 0, "fire_runs": 0, "waste_runs": 0, "last_waste_day": -1}
	var raw = services.read_flag(SAVE_CIVIC_KEY, {})
	if not (raw is Dictionary) or raw.is_empty():
		return {"reports": [], "ambulance_runs": 0, "fire_runs": 0, "waste_runs": 0, "last_waste_day": -1}
	var st: Dictionary = raw.duplicate(true)
	if not st.has("reports"): st["reports"] = []
	if not st.has("ambulance_runs"): st["ambulance_runs"] = 0
	if not st.has("fire_runs"): st["fire_runs"] = 0
	if not st.has("waste_runs"): st["waste_runs"] = 0
	if not st.has("last_waste_day"): st["last_waste_day"] = -1
	return st

func _save_civic_state(st: Dictionary) -> void:
	if ready():
		var reps: Array = st.get("reports", [])
		while reps.size() > MAX_REPORTS:
			reps.pop_front()
		st["reports"] = reps
		services.set_flag(SAVE_CIVIC_KEY, st)

func _inf_state() -> Dictionary:
	if not ready():
		return {"profiles": DEFAULT_INFLUENCERS.duplicate(true), "vlog_idx": 0, "fan_moments": 0}
	var raw = services.read_flag(SAVE_INF_KEY, {})
	if not (raw is Dictionary) or raw.is_empty():
		return {"profiles": DEFAULT_INFLUENCERS.duplicate(true), "vlog_idx": 0, "fan_moments": 0}
	var st: Dictionary = raw.duplicate(true)
	if not st.has("profiles"): st["profiles"] = DEFAULT_INFLUENCERS.duplicate(true)
	if not st.has("vlog_idx"): st["vlog_idx"] = 0
	if not st.has("fan_moments"): st["fan_moments"] = 0
	return st

func _save_inf_state(st: Dictionary) -> void:
	if ready():
		services.set_flag(SAVE_INF_KEY, st)

func _ensure_defaults() -> void:
	if not ready():
		return
	var cst := _civic_state()
	if (cst.get("reports", []) as Array).is_empty():
		_save_civic_state(cst)
		publish_tv_report("event", "Mirpur & Dhaka", "হ্যাপি নিউ ইয়ার উপলক্ষ্যে শহরে উৎসবের আমেজ—ফ্রি ৫০,০০০ TK ও ৫০০ LB ইভেন্ট চালু!", true)
	var ist := _inf_state()
	if not (services.read_flag(SAVE_INF_KEY, {}) is Dictionary) or (services.read_flag(SAVE_INF_KEY, {}) as Dictionary).is_empty():
		_save_inf_state(ist)

# --- A. EMERGENCY & CIVIC SERVICES (AMBULANCE / FIRE / WASTE) ---
func dispatch_ambulance(location: String = "Mirpur Main Road") -> Dictionary:
	if not ready():
		return {"ok": false}
	var st := _civic_state()
	st["ambulance_runs"] = int(st.get("ambulance_runs", 0)) + 1
	_save_civic_state(st)
	active_incident = {
		"kind": "ambulance",
		"location": location,
		"status": "RESCUING",
		"timer": 18.0,
		"clip_slot": "service_ambulance_rescue",
		"summary_bn": "%s-এ একটি হালকা সড়ক দুর্ঘটনা ঘটেছে! অ্যাম্বুলেন্স আহতদের হাসপাতালে নিয়ে যাচ্ছে।" % location,
	}
	if world != null:
		if world.sound != null:
			world.sound.play("siren")
			world.sound.say_narrator("civic_ambulance", active_incident.summary_bn, false)
		if world.film != null:
			world.film.play_civic_clip("service_ambulance_rescue", active_incident.summary_bn)
		world.toast("🚑 অ্যাম্বুলেন্স যাচ্ছে: " + location)
	publish_tv_report("accident", location, active_incident.summary_bn, true)
	return active_incident.duplicate(true)

func dispatch_fire_service(location: String = "New Market Lane") -> Dictionary:
	if not ready():
		return {"ok": false}
	var st := _civic_state()
	st["fire_runs"] = int(st.get("fire_runs", 0)) + 1
	_save_civic_state(st)
	active_incident = {
		"kind": "fire",
		"location": location,
		"status": "EXTINGUISHING",
		"timer": 18.0,
		"clip_slot": "service_fire_extinguish",
		"summary_bn": "%s-এ আগুন লেগেছে! ফায়ার সার্ভিসের গাড়ি পানি ছিটিয়ে আগুন নেভাচ্ছে!" % location,
	}
	if world != null:
		if world.sound != null:
			world.sound.play("siren")
			world.sound.play("water_spray")
			world.sound.say_narrator("civic_fire", active_incident.summary_bn, false)
		if world.film != null:
			world.film.play_civic_clip("service_fire_extinguish", active_incident.summary_bn)
		world.toast("🚒 ফায়ার সার্ভিস যাচ্ছে: " + location)
	publish_tv_report("fire", location, active_incident.summary_bn, true)
	return active_incident.duplicate(true)

func run_waste_collection(day_num: int = 1) -> Dictionary:
	if not ready():
		return {"ok": false}
	var st := _civic_state()
	var bonus := 0
	var lb_gain := 0
	if int(st.get("last_waste_day", -1)) != day_num:
		bonus = 50
		lb_gain = 2
		services.earn(bonus)
		if economy != null:
			economy.award_lb(lb_gain, "waste_clean_d%d" % day_num, "civic")
		st["last_waste_day"] = day_num
	st["waste_runs"] = int(st.get("waste_runs", 0)) + 1
	_save_civic_state(st)
	active_incident = {
		"kind": "waste",
		"location": "Residential Blocks",
		"status": "COLLECTING",
		"timer": 14.0,
		"clip_slot": "service_waste_truck",
		"summary_bn": "সাপ্তাহিক ময়লা নেওয়ার গাড়ি বাড়ি বাড়ি থেকে আবর্জনা সংগ্রহ করছে — পরিচ্ছন্ন শহর!",
	}
	if world != null:
		if world.sound != null:
			world.sound.play("horn")
			world.sound.say_narrator("civic_waste", active_incident.summary_bn, true)
		if world.film != null:
			world.film.play_civic_clip("service_waste_truck", active_incident.summary_bn)
		world.toast("🧹 সাপ্তাহিক ময়লা সংগ্রহ সম্পন্ন (+%d TK)" % bonus if bonus > 0 else "🧹 ময়লার গাড়ি এলাকায় কাজ করছে!")
	return {"ok": true, "bonus_tk": bonus, "bonus_lb": lb_gain, "runs": int(st.waste_runs)}

func civic_summary() -> Dictionary:
	var st := _civic_state()
	return {
		"ambulance_runs": int(st.get("ambulance_runs", 0)),
		"fire_runs": int(st.get("fire_runs", 0)),
		"waste_runs": int(st.get("waste_runs", 0)),
		"reports_count": (st.get("reports", []) as Array).size(),
		"active_incident": active_incident.duplicate(true),
	}

# --- A2. EMERGENCY HOTLINE DIRECTORY & DIALER ---
const EMERGENCY_HOTLINES := [
	{"num": "999",   "name": "National Emergency Control", "name_bn": "জাতীয় জরুরি সেবা",          "action": "hub",       "desc_bn": "পুলিশ, অ্যাম্বুলেন্স ও ফায়ার সার্ভিস — এক নম্বরে সব জরুরি সহায়তা।"},
	{"num": "199",   "name": "Ambulance & Medical Rescue", "name_bn": "অ্যাম্বুলেন্স ও চিকিৎসা",     "action": "ambulance", "desc_bn": "দুর্ঘটনা বা আহত অবস্থায় দ্রুত অ্যাম্বুলেন্স টিম ঘটনাস্থলে পৌঁছাবে।"},
	{"num": "102",   "name": "Fire Service & Rescue",      "name_bn": "ফায়ার সার্ভিস ও উদ্ধার",     "action": "fire",      "desc_bn": "আগুন লাগলে বা উদ্ধারকাজে ফায়ার ট্রাক ও ওয়াটার স্প্রে টিম আসবে।"},
	{"num": "100",   "name": "City Patrol / Police Help",  "name_bn": "সিটি টহল ও পুলিশ হেল্প",    "action": "police",    "desc_bn": "অপরাধ বা বিপদের খবর দিলে টহল পুলিশ এসে এলাকা নিরাপদ করবে।"},
	{"num": "16163", "name": "City Waste / Clean Truck",   "name_bn": "পরিচ্ছন্নতা ও ময়লার গাড়ি",   "action": "waste",     "desc_bn": "সাপ্তাহিক আবর্জনা সংগ্রহ ও পরিচ্ছন্নতা ট্রাক ডাকতে কল করো।"},
	{"num": "109",   "name": "Civic Support & Help Desk",  "name_bn": "নাগরিক সহায়তা হেল্পডেস্ক",  "action": "support",   "desc_bn": "নিরাপদ জোন, রুট বা শহরের সাধারণ সহায়তা তথ্য পাওয়া যাবে।"},
	{"num": "16263", "name": "Health & Pharmacy Desk",     "name_bn": "স্বাস্থ্য ও ফার্মেসি ডেস্ক", "action": "health",    "desc_bn": "মেডিসিন, ভ্যাকসিন ও প্রাথমিক চিকিৎসার পরামর্শ পাওয়া যাবে।"},
]

func hotlines() -> Array:
	return EMERGENCY_HOTLINES

func dial_emergency(num_str: String, location: String = "Mirpur City Center") -> Dictionary:
	var code := num_str.strip_edges()
	var matched: Dictionary = {}
	for h in EMERGENCY_HOTLINES:
		if str(h.num) == code:
			matched = h
			break
	if matched.is_empty():
		return {"ok": false, "reason": "অপরিচিত জরুরি নম্বর: " + code}
	var action := str(matched.action)
	var dispatch_res: Dictionary = {}
	match action:
		"ambulance":
			dispatch_res = dispatch_ambulance(location)
		"fire":
			dispatch_res = dispatch_fire_service(location)
		"waste":
			var day_num := 7
			if world != null and world.get("life") != null:
				day_num = maxi(1, int(world.life.state.get("day", 7)))
			dispatch_res = run_waste_collection(day_num)
		"police":
			if world != null:
				if world.get("sound") != null:
					world.sound.play("siren")
				if world.get("incidents") != null and int(world.incidents) > 0:
					world.incidents = maxi(0, int(world.incidents) - 1)
				world.toast("🚓 ১০০: সিটি টহল পুলিশ " + location + "-এ রওনা দিয়েছে!")
			dispatch_res = {"ok": true, "service": "police", "location": location}
		"hub":
			if world != null:
				if world.get("sound") != null:
					world.sound.play("notif")
				world.toast("📞 ৯৯৯: ১৯৯=অ্যাম্বুলেন্স • ১০২=ফায়ার • ১০০=পুলিশ")
			dispatch_res = {"ok": true, "service": "hub", "options": ["199", "102", "100"]}
		"support":
			if world != null:
				if world.get("sound") != null:
					world.sound.play("notif")
				world.toast("☎ ১০৯: নাগরিক সহায়তা ডেস্ক চালু আছে — নিকটস্থ সেফ জোন প্রস্তুত!")
			dispatch_res = {"ok": true, "service": "support"}
		"health":
			if world != null:
				if world.get("sound") != null:
					world.sound.play("notif")
				world.toast("💊 ১৬২৬৩: ফার্মেসি থেকে মেডিসিন (TK 120) ও ভ্যাকসিন (TK 320) পাওয়া যায়!")
			dispatch_res = {"ok": true, "service": "health"}
	return {
		"ok": true,
		"number": code,
		"service_name": str(matched.name),
		"service_name_bn": str(matched.name_bn),
		"action": action,
		"dispatch": dispatch_res,
	}

var last_civic_clip := ""

func _pick_non_repeat(pool: Array) -> String:
	if pool.is_empty():
		return ""
	if pool.size() == 1:
		last_civic_clip = str(pool[0])
		return last_civic_clip
	var cands: Array = []
	for item in pool:
		if str(item) != last_civic_clip:
			cands.append(str(item))
	if cands.is_empty():
		cands = pool
	last_civic_clip = str(cands[rng.randi_range(0, cands.size() - 1)])
	return last_civic_clip

const FACTORY_WORK_VARIANTS := {
	"garment_factory":       ["factory_garments_work", "factory_garments_work_02"],
	"manufacturing_factory": ["factory_manufacturing_work", "factory_manufacturing_work_02"],
	"food_factory":          ["factory_food_work", "factory_food_work_02"],
	"logistics":             ["factory_logistics_work", "factory_logistics_work_02"],
	"company_hq":            ["factory_office_work", "factory_office_work_02"],
}

const TV_EVENT_CLIPS := {
	"accident":   ["legacy_tv_accident_report", "legacy_tv_field_ambulance", "legacy_tv_tanvir_hasan"],
	"ambulance":  ["legacy_tv_field_ambulance", "legacy_tv_accident_report", "legacy_tv_riya_chowdhury"],
	"fire":       ["legacy_tv_fire_report", "legacy_tv_field_fire", "legacy_tv_kamrul_islam"],
	"waste":      ["legacy_tv_field_clean_city", "legacy_tv_nadia_rahman"],
	"clean_city": ["legacy_tv_field_clean_city", "legacy_tv_nadia_rahman"],
	"dispute":    ["legacy_tv_neighborhood_dispute", "legacy_tv_field_dispute", "legacy_tv_riya_chowdhury"],
	"clash":      ["legacy_tv_neighborhood_dispute", "legacy_tv_field_dispute", "legacy_tv_kamrul_islam"],
	"theft":      ["legacy_tv_theft_report", "legacy_tv_field_theft", "legacy_tv_tanvir_hasan"],
	"robbery":    ["legacy_tv_theft_report", "legacy_tv_field_theft", "legacy_tv_tanvir_hasan"],
	"event":      ["legacy_tv_field_event", "legacy_tv_riya_chowdhury", "legacy_tv_nadia_rahman"],
}

# --- B. FACTORY / GARMENTS / COMPANY WORK ANIME (10 clips across 5 workplace types) ---
func watch_factory_ops(venue_type: String, venue_name: String = "Factory") -> Dictionary:
	var spec: Dictionary = FACTORY_WORK_CLIPS.get(venue_type, FACTORY_WORK_CLIPS["garment_factory"])
	var variants: Array = FACTORY_WORK_VARIANTS.get(venue_type, [str(spec.slot)])
	var slot := _pick_non_repeat(variants)
	var line := "%s: %s" % [venue_name, str(spec.desc_bn)]
	if world != null:
		if world.film != null:
			world.film.play_civic_clip(slot, line)
		elif world.sound != null:
			world.sound.say_narrator(slot, line, true)
		world.toast("🏭 " + str(spec.desc_bn))
	return {"ok": true, "slot": slot, "line": line}

# --- C. LEGACY TV CHANNEL & LIVE REPORTERS (14 clips, AUTO-POSTS TO FB/IG + PHONE NOTIF) ---
func reports() -> Array:
	return _civic_state().get("reports", []).duplicate(true)

func publish_tv_report(kind: String, location: String, headline_bn: String, cross_post_social: bool = true) -> Dictionary:
	if not ready():
		return {}
	var st := _civic_state()
	var rep_list: Array = st.get("reports", [])
	var r_info: Dictionary = REPORTERS[rep_list.size() % REPORTERS.size()]
	var clip_pool: Array = TV_EVENT_CLIPS.get(kind.to_lower(), ["legacy_tv_riya_chowdhury", "legacy_tv_tanvir_hasan", "legacy_tv_nadia_rahman", "legacy_tv_kamrul_islam"])
	var tv_clip := _pick_non_repeat(clip_pool)
	var entry := {
		"id": "tv_%d_%d" % [rep_list.size() + 1, Time.get_ticks_msec() % 10000],
		"channel": "LEGACY TV",
		"kind": kind,
		"location": location,
		"reporter": str(r_info.name),
		"headline_bn": headline_bn,
		"female": bool(r_info.female),
		"clip": tv_clip,
	}
	rep_list.append(entry)
	st["reports"] = rep_list
	_save_civic_state(st)
	if cross_post_social and social != null:
		social.add_post("Legacy TV • " + str(r_info.name), "[%s] %s — %s" % [kind.to_upper(), location, headline_bn], "tv_news", "city_vlog")
	return entry

func generate_random_tv_report() -> Dictionary:
	var pool := [
		["dispute", "Old Dhaka", "এলাকায় স্থানীয় মতবিরোধ—লিগ্যাসি টিভির লাইভ রিপোর্টে শান্তির আহ্বান!"],
		["theft", "Mirpur-2", "বাণিজ্যিক এলাকায় কাল্পনিক চুরির ঘটনা—সিসিটিভি ফুটেজ খতিয়ে দেখা হচ্ছে।"],
		["accident", "Airport Road", "সড়ক দুর্ঘটনায় অ্যাম্বুলেন্স দ্রুত পৌঁছে আহত ব্যক্তিকে উদ্ধার করেছে।"],
		["fire", "Textile Lane", "গার্মেন্টস গুদামের বাইরে অগ্নিকাণ্ড—ফায়ার সার্ভিস দ্রুত নিয়ন্ত্রণে এনেছে।"],
		["clean_city", "Dhanmondi", "সিটি কর্পোরেশনের পরিচ্ছন্নতা অভিযানে এলাকা এখন ঝকঝকে!"],
		["event", "City Center", "নতুন কমিউনিটি ইভেন্ট ও উৎসবে শহরজুড়ে দারুণ আনন্দ!"],
	]
	var pick: Array = pool[rng.randi_range(0, pool.size() - 1)]
	var rep := publish_tv_report(str(pick[0]), str(pick[1]), str(pick[2]), true)
	var tv_clip := str(rep.get("clip", "legacy_tv_riya_chowdhury"))
	if world != null and world.sound != null:
		world.sound.play("crowd_shout")
	if world != null and world.film != null:
		world.film.play_civic_clip(tv_clip, str(pick[2]))
	return rep

# --- D. INFLUENCERS, EXACT FOLLOWERS, SOHAN VLOGS & FAN SELFIES / AUTOGRAPHS ---
func influencer_profile(key: String) -> Dictionary:
	var profs: Dictionary = _inf_state().get("profiles", DEFAULT_INFLUENCERS)
	return profs.get(key, {}).duplicate(true)

func all_influencers() -> Array:
	var profs: Dictionary = _inf_state().get("profiles", DEFAULT_INFLUENCERS)
	var out: Array = []
	for k in ["sohan", "farabi", "jarif", "ran"]:
		if profs.has(k):
			var d: Dictionary = profs[k].duplicate(true)
			d["key"] = k
			out.append(d)
	return out

static func fmt_followers(n: int) -> String:
	if n >= 1000000:
		var m := float(n) / 1000000.0
		return ("%.1fM" % m).replace(".0M", "M")
	if n >= 1000:
		return "%dK" % roundi(float(n) / 1000.0)
	return str(n)

func npc_creators() -> Array:
	return NPC_CREATORS.duplicate(true)

func trigger_npc_creator_post() -> Dictionary:
	var st := _inf_state()
	var idx := int(st.get("npc_cr_idx", 0))
	var cr: Dictionary = NPC_CREATORS[idx % NPC_CREATORS.size()]
	st["npc_cr_idx"] = idx + 1
	_save_inf_state(st)
	var post_d := {}
	if social != null:
		var author_lbl := "%s [%s • %s]" % [str(cr.name), str(cr.platform), fmt_followers(int(cr.followers))]
		post_d = social.add_post(author_lbl, "%s  (#Idol_%s)" % [str(cr.shoutout_bn), str(cr.idol).replace(" ", "_").replace("(", "").replace(")", "")], "npc_creator_video", "dance_wave")
	if world != null:
		if world.sound != null:
			world.sound.play("crowd_shout")
			world.sound.say_npc("commuter", str(cr.shoutout_bn), idx + 11)
		world.toast("📱 %s (%s): Idol %s!" % [str(cr.name), str(cr.platform), str(cr.idol)])
	return {"ok": true, "creator": cr.duplicate(true), "post": post_d}

func trigger_sohan_vlog() -> Dictionary:
	var st := _inf_state()
	var idx := int(st.get("vlog_idx", 0))
	var spot: Dictionary = SOHAN_SPOTS[idx % SOHAN_SPOTS.size()]
	st["vlog_idx"] = idx + 1
	var profs: Dictionary = st.profiles
	if profs.has("sohan"):
		profs["sohan"]["tiktok"] = int(profs["sohan"]["tiktok"]) + 25000
		profs["sohan"]["ig"] = int(profs["sohan"]["ig"]) + 18000
		profs["sohan"]["fb"] = int(profs["sohan"]["fb"]) + 12000
	st["profiles"] = profs
	_save_inf_state(st)
	var vlog_clip := _pick_non_repeat(["influencer_sohan_hyper_record_edit_upload", "influencer_sohan_vlog"])
	var post_d := {}
	if social != null:
		post_d = social.add_post("Sohan (Hyper • 20M)", "[TikTok/IG/FB • %s] %s" % [str(spot.loc), str(spot.caption)], "viral_vlog", "city_vlog")
	if world != null:
		if world.sound != null:
			world.sound.play("camera_shutter")
			world.sound.play("crowd_cheer")
		if world.film != null:
			world.film.play_civic_clip(vlog_clip, str(spot.caption))
		world.toast("🔥 সোহান (হাইপার)-এর নতুন ভ্লগ আপলোড (TT/IG/FB): " + str(spot.loc))
	return {"ok": true, "spot": spot, "post": post_d, "clip": vlog_clip}

func trigger_influencer_vlog(key: String) -> Dictionary:
	if key == "sohan":
		return trigger_sohan_vlog()
	var clip_map := {"farabi": "influencer_farabi_vlog", "jarif": "influencer_jarif_vlog", "ran": "influencer_ran_vlog"}
	var clip_id: String = str(clip_map.get(key, "influencer_ran_vlog"))
	var prof := influencer_profile(key)
	var cap := "%s-এর নতুন লোকেশন ভ্লগ এখন লাইভ!" % str(prof.get("name", key))
	if social != null:
		social.add_post(str(prof.get("name", key)), cap, "viral_vlog", "city_vlog")
	if world != null and world.film != null:
		world.film.play_civic_clip(clip_id, cap)
	return {"ok": true, "key": key, "clip": clip_id}

func _clear_fan_node() -> void:
	if is_instance_valid(_fan_node):
		_fan_node.queue_free()
	_fan_node = null
	_fan_arm_l = null
	_fan_arm_r = null
	_fan_head = null
	_fan_phone = null
	_fan_notebook = null

func _spawn_fan_node(is_shy: bool) -> void:
	_clear_fan_node()
	if world == null or world.player == null or int(world.indoor) >= 0:
		return
	var root := Node3D.new()
	root.name = "AnimatedFanNPC"
	var p: Vector3 = world.player.position
	var fwd := Vector3.FORWARD
	if world.player.hero != null:
		fwd = -world.player.hero.global_basis.z
		fwd.y = 0.0
		if fwd.length_squared() < 0.01:
			fwd = Vector3.FORWARD
		else:
			fwd = fwd.normalized()
	var dist := 4.0 if is_shy else 2.2
	var spawn_pos := Vector3(p.x + fwd.x * dist, 0.0, p.z + fwd.z * dist)
	var look_target := Vector3(p.x, 0.0, p.z)
	if spawn_pos.distance_squared_to(look_target) > 0.0001:
		root.look_at_from_position(spawn_pos, look_target, Vector3.UP)
	else:
		root.position = spawn_pos

	var body_mat := StandardMaterial3D.new()
	body_mat.albedo_color = Color("ec4899") if is_shy else Color("0ea5e9")
	var skin_mat := StandardMaterial3D.new()
	skin_mat.albedo_color = Color("d8a47f")

	var torso := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(0.42, 0.62, 0.24)
	torso.mesh = bm
	torso.material_override = body_mat
	torso.position = Vector3(0.0, 1.12, 0.0)
	root.add_child(torso)

	var head := MeshInstance3D.new()
	var hm := SphereMesh.new()
	hm.radius = 0.16
	hm.height = 0.32
	head.mesh = hm
	head.material_override = skin_mat
	head.position = Vector3(0.0, 1.58, 0.0)
	root.add_child(head)
	_fan_head = head

	var leg_m := BoxMesh.new()
	leg_m.size = Vector3(0.16, 0.78, 0.18)
	var leg_mat := StandardMaterial3D.new()
	leg_mat.albedo_color = Color("1e293b")
	for sx in [-0.11, 0.11]:
		var leg := MeshInstance3D.new()
		leg.mesh = leg_m
		leg.material_override = leg_mat
		leg.position = Vector3(sx, 0.39, 0.0)
		root.add_child(leg)

	var arm_m := BoxMesh.new()
	arm_m.size = Vector3(0.12, 0.50, 0.12)
	for side in [-1, 1]:
		var pivot := Node3D.new()
		pivot.position = Vector3(0.28 * float(side), 1.38, 0.0)
		var arm := MeshInstance3D.new()
		arm.mesh = arm_m
		arm.material_override = body_mat
		arm.position = Vector3(0.0, -0.22, 0.0)
		pivot.add_child(arm)
		root.add_child(pivot)
		if side < 0:
			_fan_arm_l = pivot
		else:
			_fan_arm_r = pivot

	# Glowing smartphone prop in right hand (visible during selfie pose!)
	var ph := MeshInstance3D.new()
	var pm := BoxMesh.new()
	pm.size = Vector3(0.09, 0.16, 0.025)
	ph.mesh = pm
	var ph_mat := StandardMaterial3D.new()
	ph_mat.albedo_color = Color("e0f2fe")
	ph_mat.emission_enabled = true
	ph_mat.emission = Color("38bdf8")
	ph_mat.emission_energy_multiplier = 1.4
	ph.material_override = ph_mat
	ph.position = Vector3(0.0, -0.48, -0.07)
	ph.visible = false
	_fan_arm_r.add_child(ph)
	_fan_phone = ph

	# Autograph notebook prop in left hand (visible during autograph_sign!)
	var nb := MeshInstance3D.new()
	var nm := BoxMesh.new()
	nm.size = Vector3(0.20, 0.24, 0.03)
	nb.mesh = nm
	var nb_mat := StandardMaterial3D.new()
	nb_mat.albedo_color = Color("fef9c3")
	nb.material_override = nb_mat
	nb.position = Vector3(0.04, -0.46, -0.10)
	nb.visible = false
	_fan_arm_l.add_child(nb)
	_fan_notebook = nb

	world.add_child(root)
	_fan_node = root

func _update_fan_animation(dt: float) -> void:
	fan_anim_t += dt
	selfie_flash = maxf(0.0, selfie_flash - dt * 3.8)
	if fan_celebrate_timer > 0.0:
		fan_celebrate_timer -= dt
		if fan_celebrate_timer <= 1.6 and fan_anim_state in ["selfie_pose", "autograph_sign"]:
			fan_anim_state = "fan_celebrate"
		if fan_celebrate_timer <= 0.0:
			fan_anim_state = "IDLE"
			_clear_fan_node()
			return
	if not is_instance_valid(_fan_node):
		return
	var base_y := 0.0
	match fan_anim_state:
		"pleading_wave":
			# Excited double-hand wave + grounded tiny pleading hop!
			_fan_node.position.y = base_y + absf(sin(fan_anim_t * 6.0)) * 0.06
			if is_instance_valid(_fan_arm_l):
				_fan_arm_l.rotation = Vector3(0.0, 0.0, -2.2 + sin(fan_anim_t * 10.0) * 0.35)
			if is_instance_valid(_fan_arm_r):
				_fan_arm_r.rotation = Vector3(0.0, 0.0, 2.2 - sin(fan_anim_t * 10.0) * 0.35)
			if is_instance_valid(_fan_head):
				_fan_head.rotation.y = sin(fan_anim_t * 3.5) * 0.14
			if is_instance_valid(_fan_phone): _fan_phone.visible = false
			if is_instance_valid(_fan_notebook): _fan_notebook.visible = false
		"shy_peek":
			# Shy hesitant tiny wave & bashful side-glance (for RAN's shy fans!)
			_fan_node.position.y = base_y
			if is_instance_valid(_fan_arm_l):
				_fan_arm_l.rotation = Vector3(0.0, 0.0, -0.25)
			if is_instance_valid(_fan_arm_r):
				_fan_arm_r.rotation = Vector3(0.0, 0.0, 1.15 + sin(fan_anim_t * 4.0) * 0.18)
			if is_instance_valid(_fan_head):
				_fan_head.rotation.y = sin(fan_anim_t * 1.8) * 0.38
			if is_instance_valid(_fan_phone): _fan_phone.visible = false
			if is_instance_valid(_fan_notebook): _fan_notebook.visible = false
		"selfie_pose":
			# Grounded selfie pose: right arm holds glowing phone up, left arm waves V-pose!
			_fan_node.position.y = base_y
			if is_instance_valid(_fan_arm_r):
				_fan_arm_r.rotation = Vector3(-1.85 + sin(fan_anim_t * 3.0) * 0.08, -0.25, 0.35)
			if is_instance_valid(_fan_arm_l):
				_fan_arm_l.rotation = Vector3(-0.35, 0.0, -2.55 + sin(fan_anim_t * 6.0) * 0.18)
			if is_instance_valid(_fan_head):
				_fan_head.rotation = Vector3(-0.12, 0.15, 0.12)
			if is_instance_valid(_fan_phone): _fan_phone.visible = true
			if is_instance_valid(_fan_notebook): _fan_notebook.visible = false
		"autograph_sign":
			# Grounded autograph pose: left hand holds notebook steady, right hand signs smoothly!
			_fan_node.position.y = base_y
			if is_instance_valid(_fan_arm_l):
				_fan_arm_l.rotation = Vector3(-1.15, 0.25, -0.18)
			if is_instance_valid(_fan_arm_r):
				_fan_arm_r.rotation = Vector3(-1.10 + sin(fan_anim_t * 11.0) * 0.18, -0.22 + cos(fan_anim_t * 8.0) * 0.14, 0.22)
			if is_instance_valid(_fan_head):
				_fan_head.rotation = Vector3(0.22, 0.0, 0.0)
			if is_instance_valid(_fan_phone): _fan_phone.visible = false
			if is_instance_valid(_fan_notebook): _fan_notebook.visible = true
		"fan_celebrate":
			# Joyful jump & cheer after getting photo/autograph!
			_fan_node.position.y = base_y + absf(sin(fan_anim_t * 9.5)) * 0.22
			if is_instance_valid(_fan_arm_l):
				_fan_arm_l.rotation = Vector3(0.0, 0.0, -2.6 + sin(fan_anim_t * 14.0) * 0.25)
			if is_instance_valid(_fan_arm_r):
				_fan_arm_r.rotation = Vector3(0.0, 0.0, 2.6 - sin(fan_anim_t * 14.0) * 0.25)
			if is_instance_valid(_fan_phone): _fan_phone.visible = false
			if is_instance_valid(_fan_notebook): _fan_notebook.visible = false

func spawn_fan_request(char_idx: int = -1, force_kind: String = "") -> Dictionary:
	var ci := char_idx
	if ci < 0:
		ci = int(world.player.identity) if (world != null and world.player != null) else 0
	var cname := "RAN"
	if world != null and world.get("CP") != null and ci >= 0 and ci < world.CP.NAMES.size():
		cname = str(world.CP.NAMES[ci])
	var is_shy := (ci == 0) # RAN's street fans are famously shy to approach directly!
	var kind := force_kind if not force_kind.is_empty() else ("selfie" if rng.randi() % 2 == 0 else "autograph")
	var fname: String = FAN_NAMES[rng.randi_range(0, FAN_NAMES.size() - 1)]
	var line_pool: Array = FAN_SHY_LINES if is_shy else (FAN_SELFIE_LINES if kind == "selfie" else FAN_AUTOGRAPH_LINES)
	var plead_line: String = str(line_pool[rng.randi_range(0, line_pool.size() - 1)])
	fan_anim_state = "shy_peek" if is_shy else "pleading_wave"
	fan_anim_t = 0.0
	fan_celebrate_timer = 0.0
	pending_fan_req = {
		"active": true,
		"char_idx": ci,
		"char_name": cname,
		"fan_name": fname,
		"kind": kind,
		"is_shy": is_shy,
		"anim_state": fan_anim_state,
		"voice_line": plead_line,
		"timer": 22.0,
		"prompt_bn": ("😳 %s: \"%s\"" % [fname, plead_line]) if is_shy else ("📸 %s: \"%s\"" % [fname, plead_line]),
	}
	_spawn_fan_node(is_shy)
	if world != null:
		if world.sound != null:
			world.sound.say_npc("commuter", plead_line, absi(fname.hash()) + ci)
		world.toast(str(pending_fan_req.prompt_bn))
	return pending_fan_req.duplicate(true)

const FAN_CLIPS_BY_LOC := {
	"stadium": ["fan_jersey_queue", "fan_autograph_jersey", "fan_street_crowd"],
	"college": ["fan_autograph_notebook", "fan_shy_friend_group", "fan_shy_wave"],
	"market":  ["fan_group_autograph_market", "fan_street_crowd", "fan_selfie_street"],
	"mall":    ["fan_group_selfie_mall", "fan_cafe_autograph", "fan_selfie_street"],
	"park":    ["fan_selfie_park", "fan_shy_wave", "fan_shy_friend_group"],
	"metro":   ["fan_metro_request", "fan_selfie_street", "fan_street_crowd"],
	"cafe":    ["fan_cafe_autograph", "fan_autograph_notebook", "fan_selfie_park"],
	"street":  ["fan_selfie_street", "fan_street_crowd", "fan_shy_wave", "fan_autograph_jersey"],
}

func pick_fan_clip(loc_hint: String, kind: String, is_shy: bool, is_group: bool) -> String:
	var pool: Array = []
	var lk := loc_hint.to_lower()
	for k in FAN_CLIPS_BY_LOC.keys():
		if lk.contains(k):
			pool.append_array(FAN_CLIPS_BY_LOC[k])
			break
	if pool.is_empty():
		if is_shy:
			pool = ["fan_shy_friend_group", "fan_shy_wave"] if is_group else ["fan_shy_wave", "fan_selfie_park"]
		elif kind == "autograph":
			pool = ["fan_group_autograph_market", "fan_jersey_queue", "fan_autograph_jersey", "fan_autograph_notebook", "fan_cafe_autograph"]
		else:
			pool = ["fan_group_selfie_mall", "fan_street_crowd", "fan_selfie_street", "fan_selfie_park", "fan_metro_request"]
	return _pick_non_repeat(pool)

func decline_fan_request() -> Dictionary:
	if pending_fan_req.is_empty() or not bool(pending_fan_req.get("active", false)):
		return {"ok": false, "reason": "no_fan_request"}
	var fname := str(pending_fan_req.get("fan_name", "ফ্যান"))
	pending_fan_req = {}
	fan_anim_state = "IDLE"
	_clear_fan_node()
	if world != null and world.has_method("toast"):
		world.toast("🙏 %s-কে বিনয়ের সাথে জানানো হলো: \"এখন একটু তাড়া আছে, আরেকদিন অবশ্যই ছবি তুলব!\"" % fname)
	return {"ok": true, "declined": true, "fan_name": fname}

func fulfill_fan_request() -> Dictionary:
	if pending_fan_req.is_empty() or not bool(pending_fan_req.get("active", false)):
		return {"ok": false, "reason": "no_fan_request"}
	var req := pending_fan_req.duplicate(true)
	pending_fan_req = {}
	var st := _inf_state()
	var key := "ran"
	match int(req.char_idx):
		4: key = "sohan"
		6: key = "jarif"
		3: key = "farabi"
		_: key = "ran"
	var profs: Dictionary = st.profiles
	if profs.has(key):
		var field := "selfies" if str(req.kind) == "selfie" else "autographs"
		profs[key][field] = int(profs[key].get(field, 0)) + 1
		profs[key]["tiktok"] = int(profs[key].get("tiktok", 0)) + 1500
		profs[key]["ig"] = int(profs[key].get("ig", 0)) + 1000
		profs[key]["fb"] = int(profs[key].get("fb", 0)) + 800
	st["profiles"] = profs
	st["fan_moments"] = int(st.get("fan_moments", 0)) + 1
	_save_inf_state(st)
	if economy != null and int(st.fan_moments) % 3 == 0:
		economy.award_lb(1, "fan_love_%d" % int(st.fan_moments), "influencer")
	var thanks_line: String = str(FAN_THANKS_LINES[rng.randi_range(0, FAN_THANKS_LINES.size() - 1)])
	var is_selfie := (str(req.kind) == "selfie")
	fan_anim_state = "selfie_pose" if is_selfie else "autograph_sign"
	fan_anim_t = 0.0
	fan_celebrate_timer = 3.2
	if is_selfie:
		selfie_flash = 1.0
	var loc_hint: String = str(world.sector_banner_text) if (world != null and "sector_banner_text" in world) else "street"
	var fan_clip := pick_fan_clip(loc_hint, str(req.kind), bool(req.get("is_shy", false)), (int(st.fan_moments) % 2 == 0))
	if world != null:
		if world.player != null and world.player.hero != null:
			world.player.hero.begin_interaction("greet", 2.2)
		if world.sound != null:
			world.sound.play("camera_shutter" if is_selfie else "click")
			world.sound.play("crowd_cheer")
		if world.film != null:
			world.film.play_civic_clip(fan_clip, "%s ও %s — %s" % [str(req.char_name), str(req.fan_name), thanks_line])
		world.toast("✨ %s: \"%s\"" % [str(req.fan_name), thanks_line])
	if social != null:
		social.add_post(str(req.fan_name) + " (Fan)", "আজ %s-এর সাথে %s পেলাম! %s" % [str(req.char_name), ("সেলফি" if is_selfie else "অটোগ্রাফ"), thanks_line], "fan_post", "dance_wave")
	return {"ok": true, "kind": str(req.kind), "key": key, "fan_moments": int(st.fan_moments), "thanks_line": thanks_line, "anim_state": fan_anim_state, "clip": fan_clip}

func tick(dt: float, day_num: int = 1) -> void:
	if not ready() or dt <= 0.0:
		return
	_update_fan_animation(dt)
	if not active_incident.is_empty():
		active_incident["timer"] = float(active_incident.get("timer", 0.0)) - dt
		if float(active_incident.timer) <= 0.0:
			active_incident = {}
	if not pending_fan_req.is_empty():
		pending_fan_req["timer"] = float(pending_fan_req.get("timer", 0.0)) - dt
		if float(pending_fan_req.timer) <= 0.0:
			pending_fan_req = {}
			fan_anim_state = "IDLE"
			_clear_fan_node()
	if world != null and world.mode != "play":
		return
	# Periodic weekly waste truck trigger
	if day_num % 7 == 0 and int(_civic_state().get("last_waste_day", -1)) != day_num:
		run_waste_collection(day_num)
	incident_cooldown -= dt
	if incident_cooldown <= 0.0 and active_incident.is_empty():
		incident_cooldown = 160.0
		if rng.randi() % 2 == 0:
			dispatch_ambulance("Mirpur Ring Road")
		else:
			dispatch_fire_service("Madhabdi Market")
	sohan_vlog_cooldown -= dt
	if sohan_vlog_cooldown <= 0.0:
		sohan_vlog_cooldown = 140.0
		trigger_sohan_vlog()
		trigger_npc_creator_post()
	fan_cooldown -= dt
	if fan_cooldown <= 0.0 and pending_fan_req.is_empty():
		fan_cooldown = 110.0
		spawn_fan_request()
	tv_cooldown -= dt
	if tv_cooldown <= 0.0:
		tv_cooldown = 175.0
		generate_random_tv_report()
