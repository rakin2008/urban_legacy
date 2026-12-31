extends RefCounted
## Ambient / Free-Roam Spontaneous Character, Villain, Boss & Gang Dialogue System.
## Periodically triggers natural, personality-matched Bengali dialogues during free gameplay
## (player character monologues, Blue Team crew radio check-ins, and Villain/Boss/Gang street chatter
## with optional 2-line back-and-forth replies), voiced via sfx.gd:say_cast() using each character's
## own distinct voice profile. Pauses automatically during active boss encounters (M4 handles those).

signal ambient_line(speaker_id: String, speaker_name: String, is_enemy: bool, text_bn: String)

const HERO_CODES := [
	"CORE_RAN", "CORE_ALIF", "CORE_TAMIM", "CORE_FARABI", "CORE_HYPER", "CORE_ARNOB",
	"CORE_JARIF", "CORE_HANIF", "CORE_SINHA", "CORE_BRISHTY", "CORE_RASHMILA", "CORE_UMMAMMA"
]

const HERO_LINES := {
	"CORE_RAN": [
		"ঢাকার রাস্তাগুলো আজ বেশ জমজমাট—চলো দেখে আসি কোনো নতুন মিশন আছে নাকি!",
		"বন্ধুরা পাশে থাকলে কোনো গ্যাংই আমাদের আটকাতে পারবে না।",
		"পুরোনো দিনগুলোর কথা মনে পড়ছে... কিন্তু এখন আমাদের শহরটাকে নিরাপদ রাখতে হবে।",
		"গাড়িটা একটু সার্ভিসিং করানো দরকার, জারিফের গ্যারেজে যাওয়া যাক।",
	],
	"CORE_ALIF": [
		"পরিকল্পনা ছাড়া এগোনো ঠিক না—ম্যাপটা ভালো করে দেখে নিই।",
		"প্রতিপক্ষের দুর্বল জায়গাটা আগে খুঁজে বের করতে হবে।",
		"সবাই মাথা ঠান্ডা রাখো, কৌশলেই আমরা জিতব।",
	],
	"CORE_TAMIM": [
		"র‍্যান, কোনো ঝামেলা হলেই ডাক দিও—আমি পাশেই আছি।",
		"এক কাপ গরম চা হলে মন্দ হতো না, কী বলো?",
	],
	"CORE_FARABI": [
		"বিপদ যেখানেই হোক, সবার আগে আমি পৌঁছাব!",
		"গতি বাড়িয়ে দাও—সময় নষ্ট করার সুযোগ নেই!",
	],
	"CORE_HYPER": [
		"ইয়ো গাইজ! হাইপার সোহান লাইভ ফ্রম ঢাকা সিটি—আজকের ব্লগটা জমে যাবে!",
		"ক্যামেরা রেডি, লাইট রেডি—চলো দারুণ কিছু অ্যাকশন দেখাই!",
	],
	"CORE_ARNOB": [
		"শান্ত আছি মানে দুর্বল না—কেউ গায়ে পড়লে জবাব পাবে।",
		"রাস্তার প্রতিটি মোড়ে চোখ খোলা রাখতে হবে।",
	],
	"CORE_JARIF": [
		"ইঞ্জিনের সাউন্ডটা দারুণ! টার্বো আপগ্রেড করলে আরও উড়বে!",
		"বাইক আর গাড়ির যত্ন নিলে রাস্তায় কখনো ধোঁকা দেবে না।",
	],
	"CORE_HANIF": [
		"মাঠে নেমে একটা ম্যাচ খেলতে ইচ্ছে করছে—মিরপুর স্টেডিয়ামে যাওয়া যাক!",
		"খেলাধুলা আর বন্ধুত্ব—দুটোই আমার সবচেয়ে প্রিয়।",
	],
	"CORE_SINHA": [
		"আস্তে ধীরে চলো, শহরের সব খবর আমার কানে আসে।",
		"শত্রুদের পরের চালটা আগেই আন্দাজ করতে পেরেছি।",
	],
	"CORE_BRISHTY": [
		"কঠিন সময়েও শান্ত থাকলে সঠিক পথ ঠিকই খুঁজে পাওয়া যায়।",
		"সবাই নিরাপদে থেকো, অকারণে ঝুঁকি নেওয়ার দরকার নেই।",
	],
	"CORE_RASHMILA": [
		"নদীর ধারের বাতাসটা আজ খুব সুন্দর—শহরটা শান্ত থাকলেই ভালো লাগে।",
		"মানুষের পাশে দাঁড়ানোই আমাদের সবচেয়ে বড় শক্তি।",
	],
	"CORE_UMMAMMA": [
		"সব রিপোর্ট আর ম্যাপের ডেটা আপডেট করে রেখেছি—দরকার হলেই দেখে নিও!",
		"গাইড বুকে নতুন তথ্য যোগ হয়েছে, চোখ বুলিয়ে নিও।",
	],
}

const CONTEXT_RAIN := [
	"বৃষ্টি নেমেছে! রাস্তায় গাড়ি সাবধানে চালানো দরকার।",
	"ঢাকার বৃষ্টিতে শহরটা দেখতে অসাধারণ লাগছে!",
]
const CONTEXT_DRIVING := [
	"ইঞ্জিন একদম স্মুথ চলছে—রেডিওতে একটা ভালো গান চালানো যাক!",
	"হাইওয়ে খালি আছে, কিন্তু ট্রাফিক সিগন্যাল খেয়াল রাখতে হবে।",
]

const VILLAIN_CHATTER := [
	{"id": "ULC_01", "name": "বস ফুয়াদ", "line": "পুরান ঢাকার গলিগুলোতে ব্লু টিমের কাউকে দেখলেই খবর দিবি!", "reply": "শুনলে তো? ফুয়াদ আবার সক্রিয় হচ্ছে—সতর্ক থাকো!"},
	{"id": "ULC_02", "name": "জিহাদ (হাইওয়ে)", "line": "হাইওয়ের দখল আমাদের—র‍্যানের দল এদিকে এলে টিকতে পারবে না!", "reply": "দেখা যাবে হাইওয়েতে কার স্পিড বেশি!"},
	{"id": "ULC_03", "name": "মাহফুজ (নর্থলাইন)", "line": "নর্থলাইন গ্যাং রেডি থাক—রাতের রেসে আজ আমরাই জিতব!", "reply": "নর্থলাইন আবার রাস্তা দখলের চেষ্টা করছে!"},
	{"id": "ULC_04", "name": "মাহমুদ", "line": "বসের আদেশ চলে এসেছে—সব চেকপোস্টে নজর রাখো!", "reply": "ওদের চেকপোস্ট এড়িয়ে এগোতে হবে।"},
	{"id": "ULC_05", "name": "তালহা", "line": "ক্লাবের সব ডিল আমাদের হাতে—ব্লু টিম কিছুই জানতে পারবে না!", "reply": "সিনহা বলেছিল তালহা কিছু একটা লুকাচ্ছে।"},
	{"id": "ULC_08", "name": "আকাশ (সিন্ডিকেট)", "line": "এই শহরের আসল নিয়ন্ত্রণ সিন্ডিকেটের হাতেই থাকবে!", "reply": "আকাশের দাদাগিরি বেশিদিন চলবে না!"},
	{"id": "ULC_09", "name": "মুনতাসির", "line": "বন্ধুত্ব দুর্বলদের গল্প... আসল খেলা তো এখন শুরু হবে!", "reply": "মুনতাসিরের নতুন কোনো চাল আছে—প্রস্তুত থাকো!"},
	{"id": "ULC_13", "name": "ইরফান", "line": "ক্যাম্পাস এরিয়ায় আমাদের কথাই শেষ কথা!", "reply": "ক্যাম্পাস সবার—কারো একার না!"},
]

var world = null
var cooldown := 12.0
var display_timer := 0.0
var speaker_id := ""
var speaker_name := ""
var text_bn := ""
var is_enemy := false
var _pending_reply := ""
var _pending_timer := 0.0
var _seq := 0
var history: Array = []

func bind(w) -> void:
	world = w

func _player_hero_id() -> String:
	var pid := 0
	if world != null and "player" in world and world.player != null and "identity" in world.player:
		pid = clampi(int(world.player.identity), 0, HERO_CODES.size() - 1)
	return HERO_CODES[pid]

func _player_hero_name() -> String:
	var pid := 0
	if world != null and "player" in world and world.player != null and "identity" in world.player:
		pid = clampi(int(world.player.identity), 0, 11)
	if pid < CharacterProfiles.NAMES.size():
		return str(CharacterProfiles.NAMES[pid])
	return "RAN"

func _emit_line(sp_id: String, sp_name: String, enemy_flag: bool, line: String) -> void:
	if line.is_empty():
		return
	speaker_id = sp_id
	speaker_name = sp_name
	is_enemy = enemy_flag
	text_bn = line
	display_timer = 4.8
	history.append({"speaker_id": sp_id, "speaker": sp_name, "is_enemy": enemy_flag, "text": line})
	if history.size() > 24:
		history.pop_front()
	if world != null and "sound" in world and world.sound != null and world.sound.has_method("say_cast"):
		world.sound.say_cast(sp_id, "", line)
	ambient_line.emit(sp_id, sp_name, enemy_flag, line)

func trigger_next(force_enemy: int = -1) -> Dictionary:
	# force_enemy: -1 = auto alternate, 0 = hero/context, 1 = villain/boss/gang
	var use_enemy: bool = (force_enemy == 1) if force_enemy >= 0 else (_seq % 2 == 1)
	_seq += 1

	if use_enemy:
		# If a free-roam bounty boss is currently moving, let that boss talk!
		var picked: Dictionary = {}
		if world != null and "bounty_system_v" in world and world.bounty_system_v != null and not world.bounty_system_v.active_bounty.is_empty():
			var bid := str(world.bounty_system_v.active_bounty.get("id", ""))
			for vc in VILLAIN_CHATTER:
				if str(vc.id) == bid:
					picked = vc
					break
		if picked.is_empty():
			picked = VILLAIN_CHATTER[_seq % VILLAIN_CHATTER.size()]
		_emit_line(str(picked.id), str(picked.name), true, str(picked.line))
		_pending_reply = str(picked.get("reply", ""))
		_pending_timer = 3.6
	else:
		var hid := _player_hero_id()
		var hname := _player_hero_name()
		var pool: Array = HERO_LINES.get(hid, HERO_LINES["CORE_RAN"]).duplicate()
		if world != null and "player" in world and world.player != null and world.player.ride != null:
			pool.append_array(CONTEXT_DRIVING)
		if world != null and "rain" in world and float(world.rain) > 0.25:
			pool.append_array(CONTEXT_RAIN)
		var line := str(pool[_seq % pool.size()])
		_emit_line(hid, hname, false, line)
		_pending_reply = ""
		_pending_timer = 0.0

	return {"speaker_id": speaker_id, "speaker": speaker_name, "is_enemy": is_enemy, "text": text_bn}

func tick(dt: float) -> void:
	if not is_finite(dt) or dt <= 0.0:
		return
	if display_timer > 0.0:
		display_timer = maxf(0.0, display_timer - dt)

	# Only run during free-roam play mode (never clash with boss encounters or menus)
	if world != null:
		if "mode" in world and str(world.mode) != "play":
			return
		if "encounter_w" in world and world.encounter_w != null and bool(world.encounter_w.active):
			return

	if not _pending_reply.is_empty():
		_pending_timer -= dt
		if _pending_timer <= 0.0:
			var rep := _pending_reply
			_pending_reply = ""
			_emit_line(_player_hero_id(), _player_hero_name(), false, rep)
		return

	cooldown -= dt
	if cooldown <= 0.0:
		cooldown = 22.0
		trigger_next()

func get_hud_state() -> Dictionary:
	return {
		"active": display_timer > 0.0 and not text_bn.is_empty(),
		"speaker_id": speaker_id,
		"speaker": speaker_name,
		"is_enemy": is_enemy,
		"text": text_bn,
		"timer": display_timer,
	}
