extends RefCounted
## Distinct Voice Profile Registry for ALL 29 URBAN LEGACY characters:
## - 9 Blue Team boys (0..8)
## - 3 Blue Team girls (9..11: Brishty, Rashmila, Ummamma — explicit female voice matching)
## - 17 Villain Pack / Gang / Boss / Ally characters (ULC_01..ULC_17 — mapped to indices 12..28)
##
## Used by scripts/sfx.gd for:
## 1. Custom neural voice-pack lookup: res://assets/lines/cast/<ID>/<clip>.ogg
## 2. Smart Android TTS gender-matched Bengali voice selection + distinct pitch, rate & volume
## 3. Exact prosody reference for tools/generate_cast_voices.py (edge-tts Bengali Neural voices)

const CORE_IDS := [
	"CORE_RAN", "CORE_ALIF", "CORE_TAMIM", "CORE_FARABI", "CORE_HYPER", "CORE_ARNOB",
	"CORE_JARIF", "CORE_HANIF", "CORE_SINHA", "CORE_BRISHTY", "CORE_RASHMILA", "CORE_UMMAMMA",
]

const PROFILES := {
	# --- BLUE TEAM: 9 BOYS (unique personality-matched pitch, speed & neural voice) ---
	"CORE_RAN":      {"index": 0,  "name": "RAN",      "gender": "male",   "style": "lead_fiery",    "pitch": 0.94, "rate": 1.04, "vol_offset": 4,  "neural": "bn-BD-PradeepNeural",  "ssml_pitch": "+0Hz",  "ssml_rate": "+4%",  "sample_bn": "আমি র‍্যান। বন্ধুদের পাশে থাকব, অন্যায়ের বিরুদ্ধে লড়ব!"},
	"CORE_ALIF":     {"index": 1,  "name": "ALIF",     "gender": "male",   "style": "mentor_calm",   "pitch": 0.80, "rate": 0.90, "vol_offset": 2,  "neural": "bn-IN-BashkarNeural",  "ssml_pitch": "-18Hz", "ssml_rate": "-10%", "sample_bn": "আমি আলিফ। মাথা ঠান্ডা রাখো, কৌশলে এগোব।"},
	"CORE_TAMIM":    {"index": 2,  "name": "Tamim",    "gender": "male",   "style": "brother_wise",  "pitch": 0.86, "rate": 0.93, "vol_offset": 0,  "neural": "bn-BD-PradeepNeural",  "ssml_pitch": "-10Hz", "ssml_rate": "-7%",  "sample_bn": "আমি তামিম। যেকোনো দরকারে ভাইয়ের মতো পাশে আছি।"},
	"CORE_FARABI":   {"index": 3,  "name": "Farabi",   "gender": "male",   "style": "scout_bold",    "pitch": 0.98, "rate": 1.08, "vol_offset": 2,  "neural": "bn-BD-PradeepNeural",  "ssml_pitch": "+6Hz",  "ssml_rate": "+8%",  "sample_bn": "আমি ফারাবি! বিপদ যেখানেই হোক, আমি আগে পৌঁছাব।"},
	"CORE_HYPER":    {"index": 4,  "name": "Hyper",    "gender": "male",   "style": "energetic_fun", "pitch": 1.12, "rate": 1.16, "vol_offset": 4,  "neural": "bn-BD-PradeepNeural",  "ssml_pitch": "+20Hz", "ssml_rate": "+16%", "sample_bn": "ইয়ো! আমি হাইপার সোহান! ক্যামেরা অন করো, শুরু হোক ধামাকা!"},
	"CORE_ARNOB":    {"index": 5,  "name": "Arnob",    "gender": "male",   "style": "calm_sharp",    "pitch": 0.91, "rate": 0.98, "vol_offset": 0,  "neural": "bn-IN-BashkarNeural",  "ssml_pitch": "-4Hz",  "ssml_rate": "-2%",  "sample_bn": "আমি অর্ণব। শান্ত আছি মানে দুর্বল না, খেপালে কিন্তু বিপদ।"},
	"CORE_JARIF":    {"index": 6,  "name": "Jarif",    "gender": "male",   "style": "husky_wrench",  "pitch": 0.77, "rate": 0.92, "vol_offset": 2,  "neural": "bn-IN-BashkarNeural",  "ssml_pitch": "-22Hz", "ssml_rate": "-8%",  "sample_bn": "আমি জারিফ। বাইক, গাড়ি বা গ্যারেজ—কোনো কিছু নষ্ট থাকলে বলো।"},
	"CORE_HANIF":    {"index": 7,  "name": "Hanif",    "gender": "male",   "style": "warm_sporty",   "pitch": 0.88, "rate": 1.02, "vol_offset": 0,  "neural": "bn-BD-PradeepNeural",  "ssml_pitch": "-8Hz",  "ssml_rate": "+2%",  "sample_bn": "আমি হানিফ। মাঠে নামলে সব চিন্তা ভুলে যাই!"},
	"CORE_SINHA":    {"index": 8,  "name": "Sinha",    "gender": "male",   "style": "chill_deep",    "pitch": 0.84, "rate": 0.88, "vol_offset": -2, "neural": "bn-IN-BashkarNeural",  "ssml_pitch": "-12Hz", "ssml_rate": "-12%", "sample_bn": "আমি সিনহা। আস্তে ধীরে চলি, সব খবর রাখি।"},

	# --- BLUE TEAM: 3 GIRLS (EXPLICIT FEMALE VOICES — distinct warm, bright & youthful!) ---
	"CORE_BRISHTY":  {"index": 9,  "name": "Brishty",  "gender": "female", "style": "female_warm",   "pitch": 1.18, "rate": 0.94, "vol_offset": 2,  "neural": "bn-BD-NabanitaNeural", "ssml_pitch": "+0Hz",  "ssml_rate": "-6%",  "sample_bn": "আমি বৃষ্টি। কঠিন পরিস্থিতিতেও আমরা শান্ত থেকে জিতব।"},
	"CORE_RASHMILA": {"index": 10, "name": "Rashmila", "gender": "female", "style": "female_bright", "pitch": 1.26, "rate": 0.99, "vol_offset": 2,  "neural": "bn-IN-TanishaaNeural", "ssml_pitch": "+6Hz",  "ssml_rate": "-1%",  "sample_bn": "আমি রাশমিলা। শহরের মানুষ নিরাপদ থাকলেই আমাদের আসল জয়।"},
	"CORE_UMMAMMA":  {"index": 11, "name": "Ummamma",  "gender": "female", "style": "female_youth",  "pitch": 1.35, "rate": 1.08, "vol_offset": 3,  "neural": "bn-BD-NabanitaNeural", "ssml_pitch": "+18Hz", "ssml_rate": "+8%",  "sample_bn": "আমি উমাম্মা! সব তথ্য আর নথি আমি রেডি রেখেছি।"},

	# --- 17 VILLAIN PACK / GANG / BOSS / ALLY CHARACTERS (ULC_01..ULC_17) ---
	"ULC_01": {"index": 12, "name": "Arch",    "gender": "male", "style": "boss_heavy",    "pitch": 0.68, "rate": 0.84, "vol_offset": 6,  "neural": "bn-IN-BashkarNeural", "ssml_pitch": "-30Hz", "ssml_rate": "-16%", "sample_bn": "পুরান ঢাকার এই এলাকা কার কথায় চলে, আজ তা বুঝে নে!"},
	"ULC_02": {"index": 13, "name": "Tide",    "gender": "male", "style": "boss_highway",  "pitch": 0.78, "rate": 1.02, "vol_offset": 5,  "neural": "bn-BD-PradeepNeural", "ssml_pitch": "-20Hz", "ssml_rate": "+2%",  "sample_bn": "হাইওয়েতে আমার রাইডারদের টপকে যাওয়া এত সহজ না!"},
	"ULC_03": {"index": 14, "name": "Apex",    "gender": "male", "style": "rival_fast",    "pitch": 0.96, "rate": 1.18, "vol_offset": 4,  "neural": "bn-BD-PradeepNeural", "ssml_pitch": "+4Hz",  "ssml_rate": "+18%", "sample_bn": "গতি আর রাস্তার দখল—দুটোই নর্থলাইনের!"},
	"ULC_04": {"index": 15, "name": "Lt_04",   "gender": "male", "style": "enforcer_grit", "pitch": 0.74, "rate": 0.95, "vol_offset": 4,  "neural": "bn-IN-BashkarNeural", "ssml_pitch": "-24Hz", "ssml_rate": "-5%",  "sample_bn": "বসের আদেশ মানেই শেষ কথা!"},
	"ULC_05": {"index": 16, "name": "Boss_05", "gender": "male", "style": "boss_stadium",  "pitch": 0.72, "rate": 0.90, "vol_offset": 5,  "neural": "bn-IN-BashkarNeural", "ssml_pitch": "-26Hz", "ssml_rate": "-10%", "sample_bn": "মাঠের বাইরেও খেলা চলে—দেখি কতদূর টিকিস!"},
	"ULC_06": {"index": 17, "name": "Seven",   "gender": "male", "style": "rival_sharp",   "pitch": 0.89, "rate": 1.09, "vol_offset": 3,  "neural": "bn-BD-PradeepNeural", "ssml_pitch": "-6Hz",  "ssml_rate": "+9%",  "sample_bn": "মাঠে নামলে বোঝা যাবে আসল স্ট্রাইকার কে!"},
	"ULC_07": {"index": 18, "name": "Tech_07", "gender": "male", "style": "mechanic_raspy","pitch": 0.81, "rate": 0.94, "vol_offset": 2,  "neural": "bn-IN-BashkarNeural", "ssml_pitch": "-16Hz", "ssml_rate": "-6%",  "sample_bn": "আমার গ্যারেজের ইঞ্জিনের গর্জন থামাতে পারবি না।"},
	"ULC_08": {"index": 19, "name": "Boss_08", "gender": "male", "style": "boss_booming",  "pitch": 0.65, "rate": 0.82, "vol_offset": 7,  "neural": "bn-IN-BashkarNeural", "ssml_pitch": "-34Hz", "ssml_rate": "-18%", "sample_bn": "এই শহরের আসল নিয়ন্ত্রণ কার হাতে, এখন দেখ!"},
	"ULC_09": {"index": 20, "name": "Crown",   "gender": "male", "style": "villain_cold",  "pitch": 0.70, "rate": 0.80, "vol_offset": 6,  "neural": "bn-IN-BashkarNeural", "ssml_pitch": "-28Hz", "ssml_rate": "-20%", "sample_bn": "বন্ধুত্ব দুর্বলদের গল্প। ক্ষমতা ছাড়া কিছুই টিকে না।"},
	"ULC_10": {"index": 21, "name": "Driver",  "gender": "male", "style": "fast_smooth",   "pitch": 0.93, "rate": 1.12, "vol_offset": 2,  "neural": "bn-BD-PradeepNeural", "ssml_pitch": "-2Hz",  "ssml_rate": "+12%", "sample_bn": "স্টিয়ারিং ধরলেই রাস্তা আমার হয়ে যায়।"},
	"ULC_11": {"index": 22, "name": "Liaison", "gender": "male", "style": "slick_talker",  "pitch": 1.00, "rate": 1.04, "vol_offset": 2,  "neural": "bn-BD-PradeepNeural", "ssml_pitch": "+8Hz",  "ssml_rate": "+4%",  "sample_bn": "ক্লাবের সব হিসাব আর চুক্তি আমার হাত দিয়েই যায়।"},
	"ULC_12": {"index": 23, "name": "Pixel",   "gender": "male", "style": "roommate_warm", "pitch": 1.04, "rate": 1.05, "vol_offset": 1,  "neural": "bn-BD-PradeepNeural", "ssml_pitch": "+12Hz", "ssml_rate": "+5%",  "sample_bn": "আমি রুমমেট! কোনো খবর পেলেই তোকে জানাব।"},
	"ULC_13": {"index": 24, "name": "Campus",  "gender": "male", "style": "rival_cocky",   "pitch": 0.99, "rate": 1.11, "vol_offset": 3,  "neural": "bn-BD-PradeepNeural", "ssml_pitch": "+7Hz",  "ssml_rate": "+11%", "sample_bn": "ক্যাম্পাসের সেরা টিম কার, আজ ফয়সালা হবে!"},
	"ULC_14": {"index": 25, "name": "Guide",   "gender": "male", "style": "rural_steady",  "pitch": 0.76, "rate": 0.89, "vol_offset": 1,  "neural": "bn-IN-BashkarNeural", "ssml_pitch": "-20Hz", "ssml_rate": "-11%", "sample_bn": "এই গ্রামের প্রতিটি বাঁক আমি চোখ বন্ধ করে চিনি।"},
	"ULC_15": {"index": 26, "name": "Envoy",   "gender": "male", "style": "diplomat_calm", "pitch": 0.85, "rate": 0.91, "vol_offset": 1,  "neural": "bn-IN-BashkarNeural", "ssml_pitch": "-12Hz", "ssml_rate": "-9%",  "sample_bn": "কথায় কাজ হলে সংঘাতের দরকার পড়ে না।"},
	"ULC_16": {"index": 27, "name": "Anchor",  "gender": "male", "style": "detective_low", "pitch": 0.82, "rate": 0.87, "vol_offset": 0,  "neural": "bn-IN-BashkarNeural", "ssml_pitch": "-15Hz", "ssml_rate": "-13%", "sample_bn": "চুপচাপ থাকো—আমি ভেতর থেকে সব প্রমাণ জোগাড় করছি।"},
	"ULC_17": {"index": 28, "name": "Chota",   "gender": "male", "style": "young_loyal",   "pitch": 1.15, "rate": 1.14, "vol_offset": 3,  "neural": "bn-BD-PradeepNeural", "ssml_pitch": "+22Hz", "ssml_rate": "+14%", "sample_bn": "ভাই, আমি আর ওদের পাশে নাই—শেষ পর্যন্ত ব্লু টিমের সাথে আছি!"},
}

const FEMALE_HINTS := ["female", "woman", "girl", "nabanita", "tanishaa", "bng-f", "bnf", "bn-bd-a", "bn-in-a", "bn-in-c", "sfg-f", "wavenet-a", "wavenet-c", "f-"]
const MALE_HINTS := ["male", "man", "boy", "pradeep", "bashkar", "bng-m", "bnm", "bn-bd-b", "bn-in-b", "bn-in-d", "wavenet-b", "wavenet-d", "m-"]

static func id_for_index(idx: int) -> String:
	if idx >= 0 and idx < CORE_IDS.size():
		return str(CORE_IDS[idx])
	if idx >= 12 and idx <= 28:
		return "ULC_%02d" % (idx - 11)
	return "CORE_RAN"

static func profile_for_id(char_id: String) -> Dictionary:
	var cid := char_id.strip_edges().to_upper()
	if PROFILES.has(cid):
		var p: Dictionary = PROFILES[cid].duplicate()
		p["id"] = cid
		return p
	var fb: Dictionary = PROFILES["CORE_RAN"].duplicate()
	fb["id"] = "CORE_RAN"
	return fb

static func profile_for_index(idx: int) -> Dictionary:
	return profile_for_id(id_for_index(idx))

static func all_ids() -> Array:
	return PROFILES.keys()

static func _matches_any(haystack: String, needles: Array) -> bool:
	var low := haystack.to_lower()
	for nd in needles:
		if low.contains(str(nd)):
			return true
	return false

static func pick_tts_voice_id(voices_meta: Array, profile: Dictionary) -> String:
	if voices_meta.is_empty():
		return ""
	var want_female := str(profile.get("gender", "male")) == "female"
	var hints: Array = FEMALE_HINTS if want_female else MALE_HINTS
	var opposite: Array = MALE_HINTS if want_female else FEMALE_HINTS
	var matches: Array = []
	var fallback: Array = []
	for item in voices_meta:
		var vid := ""
		var label := ""
		if item is Dictionary:
			vid = str(item.get("id", ""))
			label = (vid + " " + str(item.get("name", "")) + " " + str(item.get("language", ""))).to_lower()
		else:
			vid = str(item)
			label = vid.to_lower()
		if vid.is_empty():
			continue
		if _matches_any(label, hints) and not _matches_any(label, opposite):
			matches.append(vid)
		elif not _matches_any(label, opposite):
			fallback.append(vid)
	var idx := int(profile.get("index", 0))
	if not matches.is_empty():
		return str(matches[posmod(idx, matches.size())])
	if not fallback.is_empty():
		return str(fallback[posmod(idx, fallback.size())])
	var first_item = voices_meta[posmod(idx, voices_meta.size())]
	return str(first_item.get("id", "")) if first_item is Dictionary else str(first_item)

# --- 2 DEDICATED ANIME / STADIUM NARRATOR VOICES (separate from 29 story cast) ---
const NARRATORS := {
	"NARRATOR_A": {"id": "NARRATOR_A", "index": 30, "name": "Narrator Male",   "gender": "male",   "style": "story_dramatic", "pitch": 0.85, "rate": 0.93, "vol_offset": 4, "neural": "bn-BD-PradeepNeural",  "ssml_pitch": "-12Hz", "ssml_rate": "-7%", "sample_bn": "শহরের বাতাসে নতুন গল্পের সূচনা—রেড বনাম ব্লু!"},
	"NARRATOR_B": {"id": "NARRATOR_B", "index": 31, "name": "Narrator Female", "gender": "female", "style": "host_expressive","pitch": 1.14, "rate": 1.00, "vol_offset": 3, "neural": "bn-BD-NabanitaNeural", "ssml_pitch": "-4Hz",  "ssml_rate": "+0%", "sample_bn": "চলুন দেখে নেওয়া যাক শহরের এই সুন্দর মুহূর্তটি!"},
}

# --- 8 DISTINCT ORDINARY NPC / SHOPKEEPER / FACTORY WORKER VOICES ---
# Intentionally distinct pitches & styles so NPCs never collide with Blue Heroes or Red Villains.
const NPC_VOICES := {
	"npc_shop_m":      {"id": "npc_shop_m",      "index": 40, "gender": "male",   "pitch": 0.75, "rate": 1.06, "vol_offset": 1, "neural": "bn-IN-BashkarNeural",  "ssml_pitch": "-22Hz", "ssml_rate": "+6%",  "sample_bn": "আসুন ভাই, কী লাগবে বলুন—সব ভালো মাল আছে!"},
	"npc_shop_f":      {"id": "npc_shop_f",      "index": 41, "gender": "female", "pitch": 1.22, "rate": 1.04, "vol_offset": 1, "neural": "bn-IN-TanishaaNeural", "ssml_pitch": "+4Hz",  "ssml_rate": "+4%",  "sample_bn": "স্বাগতম! দেখে নিন, আপনার পছন্দের জিনিস পাবেন।"},
	"npc_factory_boss":{"id": "npc_factory_boss","index": 42, "gender": "male",   "pitch": 0.71, "rate": 0.96, "vol_offset": 3, "neural": "bn-IN-BashkarNeural",  "ssml_pitch": "-26Hz", "ssml_rate": "-4%",  "sample_bn": "আজকের প্রোডাকশন ঠিক সময়েই শিপমেন্টে যাবে!"},
	"npc_worker_m":    {"id": "npc_worker_m",    "index": 43, "gender": "male",   "pitch": 0.92, "rate": 1.07, "vol_offset": 0, "neural": "bn-BD-PradeepNeural",  "ssml_pitch": "-3Hz",  "ssml_rate": "+7%",  "sample_bn": "কাজ ভালোই চলছে ভাই, একটু পর টিফিন।"},
	"npc_worker_f":    {"id": "npc_worker_f",    "index": 44, "gender": "female", "pitch": 1.30, "rate": 1.02, "vol_offset": 0, "neural": "bn-BD-NabanitaNeural", "ssml_pitch": "+10Hz", "ssml_rate": "+2%",  "sample_bn": "সব সেলাই একদম ঠিকমতো হচ্ছে আপা/ভাই।"},
	"npc_vendor":      {"id": "npc_vendor",      "index": 45, "gender": "male",   "pitch": 1.06, "rate": 1.15, "vol_offset": 2, "neural": "bn-BD-PradeepNeural",  "ssml_pitch": "+14Hz", "ssml_rate": "+15%", "sample_bn": "টাটকা জিনিস নিয়ে যান ভাই, দাম একদম কম!"},
	"npc_commuter_m":  {"id": "npc_commuter_m",  "index": 46, "gender": "male",   "pitch": 0.87, "rate": 0.97, "vol_offset": 0, "neural": "bn-IN-BashkarNeural",  "ssml_pitch": "-9Hz",  "ssml_rate": "-3%",  "sample_bn": "এই এলাকায় সারাদিনই বেশ জমজমাট থাকে।"},
	"npc_commuter_f":  {"id": "npc_commuter_f",  "index": 47, "gender": "female", "pitch": 1.24, "rate": 0.96, "vol_offset": 0, "neural": "bn-IN-TanishaaNeural", "ssml_pitch": "+5Hz",  "ssml_rate": "-4%",  "sample_bn": "এখানে হাঁটতে আর বন্ধুদের সাথে আড্ডা দিতে ভালো লাগে।"},
}

static func narrator_profile(use_female: bool = false) -> Dictionary:
	return (NARRATORS["NARRATOR_B"] if use_female else NARRATORS["NARRATOR_A"]).duplicate()

static func npc_profile(role_hint: String, seed_int: int = 0) -> Dictionary:
	var low := role_hint.to_lower()
	if low.contains("factory") or low.contains("garment") or low.contains("company") or low.contains("manager"):
		return NPC_VOICES["npc_factory_boss"].duplicate()
	if low.contains("worker"):
		return NPC_VOICES["npc_worker_f" if (seed_int % 2 == 1) else "npc_worker_m"].duplicate()
	if low.contains("vendor") or low.contains("fruit") or low.contains("tea"):
		return NPC_VOICES["npc_vendor"].duplicate()
	if low.contains("shop") or low.contains("clothing") or low.contains("book") or low.contains("restaurant") or low.contains("grocery"):
		return NPC_VOICES["npc_shop_f" if (seed_int % 3 == 1) else "npc_shop_m"].duplicate()
	return NPC_VOICES["npc_commuter_f" if (seed_int % 2 == 1) else "npc_commuter_m"].duplicate()

static func auto_narration_bn(clip_key: String) -> String:
	var k := clip_key.to_lower()
	if k.contains("travel_ship"):
		return "নীল সমুদ্র পেরিয়ে আমাদের জাহাজ এগিয়ে চলেছে সেন্টমার্টিনের পথে! দারুণ দৃশ্য!"
	if k.contains("travel_rail"):
		return "রেলগাড়ির জানালা দিয়ে বয়ে চলেছে বাংলাদেশের অপরূপ সবুজ প্রকৃতি!"
	if k.contains("clubcin:") or k.contains("club_"):
		return "ক্লাব মাঠে চলছে জোরদার প্রস্তুতি—লক্ষ্য জাতীয় দলে জায়গা করে নেওয়া!"
	if k.contains("wmatch:") or k.contains("world_match"):
		return "গুলিস্তান জাতীয় স্টেডিয়ামে শুরু হলো বিশ্বমানের এক রোমাঞ্চকর ফুটবল লড়াই!"
	if k.contains("smatch:") or k.contains("stadium_cricket"):
		return "মিরপুর শের-ই-বাংলা স্টেডিয়ামে আজ বাংলাদেশের বিশাল ম্যাচ—গ্যালারি ভর্তি দর্শক!"
	if k.contains("stadium_football"):
		return "গুলিস্তান জাতীয় স্টেডিয়ামে উত্তেজনাপূর্ণ ফুটবল ম্যাচ চলছে—দর্শকদের উল্লাস তুঙ্গে!"
	if k.contains("fstar:") or k.contains("star"):
		return "অবিশ্বাস্য স্কিল আর গতি! অ্যানিমে ফুটবল হাইলাইটস দেখে নিন।"
	if k.contains("fsocial:") or k.contains("reel"):
		return "লেগ্যাসি রিলসে আজকের সেরা মুহূর্ত—লাইক, সেভ আর কমেন্ট করতে ভুলবেন না!"
	if k.contains("rvb_opening"):
		return "একই বন্ধু মহল থেকে আজ দুটি আলাদা পথ—রেড বনাম ব্লু! শুরু হলো আরবান লেগ্যাসির আসল অধ্যায়।"
	if k.contains("rvb_"):
		return "নতুন সংঘাতের ডাক! ব্লু টিম প্রস্তুত—মাঠে নেমে জবাব দেওয়ার সময় এখনই!"
	if k.contains("exit_happy"):
		return "অসাধারণ জয়! গ্যালারি থেকে সবাই খুশি মনে উল্লাস করতে করতে বের হচ্ছে!"
	if k.contains("exit_sad"):
		return "কঠিন হার... সবাই মন খারাপ করে বের হচ্ছে, তবে পরের ম্যাচে ফিরবে আরও শক্ত হয়ে!"
	if k.contains("exit_draw"):
		return "দারুণ লড়াইয়ের পর ম্যাচ ড্র! দুই দলকেই দর্শকরা করতালি দিয়ে বিদায় জানাচ্ছে।"
	return "আরবান লেগ্যাসির নতুন দৃশ্য—চলুন গল্পের পরবর্তী মুহূর্তে যাই!"
