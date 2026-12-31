extends RefCounted
## Phase V — Fictional Smartphone Social Feed & Sohan Video Recording Activities.
## Manages persistent social posts, likes/comments/shares, and Sohan's
## original dance/comedy/gesture video recording flow via services11.

const MAX_POSTS := 40
const ANIM_PRESETS := ["dance_wave", "comedy_skit", "street_gesture", "city_vlog"]

var services
var rec_state: String = "IDLE" # IDLE | FRAMING | RECORDING
var rec_anim: String = "dance_wave"
var rec_elapsed: float = 0.0

func bind(adapter):
	services = adapter

func ready() -> bool:
	return services != null and is_instance_valid(services.world)

func posts() -> Array:
	if not ready():
		return []
	var raw = services.read_flag("social_v_posts", [])
	return raw.duplicate(true) if raw is Array else []

func _save_posts(list: Array):
	while list.size() > MAX_POSTS:
		list.pop_front()
	services.set_flag("social_v_posts", list)

func add_post(author: String, caption: String, kind: String = "text", anim_preset: String = "") -> Dictionary:
	if not ready() or caption.strip_edges().is_empty():
		return {}
	var list := posts()
	var post_id := "p_%d_%d" % [list.size() + 1, Time.get_ticks_msec() % 100000]
	var row := {
		"id": post_id,
		"author": author if not author.is_empty() else "Sohan",
		"caption": caption.strip_edges().left(160),
		"kind": kind,
		"anim": anim_preset,
		"likes": 0,
		"shares": 0,
		"comments": [],
	}
	list.append(row)
	_save_posts(list)
	return row

func like_post(post_id: String) -> bool:
	if not ready():
		return false
	var list := posts()
	for row in list:
		if str(row.get("id", "")) == post_id:
			row["likes"] = int(row.get("likes", 0)) + 1
			_save_posts(list)
			return true
	return false

func comment_post(post_id: String, author: String, text: String) -> bool:
	if not ready() or text.strip_edges().is_empty():
		return false
	var list := posts()
	for row in list:
		if str(row.get("id", "")) == post_id:
			var comms: Array = row.get("comments", []) if row.get("comments", []) is Array else []
			comms.append({"author": author, "text": text.strip_edges().left(120)})
			if comms.size() > 20:
				comms.pop_front()
			row["comments"] = comms
			_save_posts(list)
			return true
	return false

func share_post(post_id: String) -> bool:
	if not ready():
		return false
	var list := posts()
	for row in list:
		if str(row.get("id", "")) == post_id:
			row["shares"] = int(row.get("shares", 0)) + 1
			_save_posts(list)
			return true
	return false

# --- Sohan Video Recording Flow ---
func start_framing(preset: String = "dance_wave") -> bool:
	if preset not in ANIM_PRESETS:
		return false
	rec_anim = preset
	rec_state = "FRAMING"
	rec_elapsed = 0.0
	return true

func start_recording() -> bool:
	if rec_state != "FRAMING":
		return false
	rec_state = "RECORDING"
	rec_elapsed = 0.0
	return true

func tick_recording(dt: float):
	if rec_state == "RECORDING" and dt > 0.0:
		rec_elapsed += dt

func finish_and_post(caption: String) -> Dictionary:
	if rec_state != "RECORDING":
		return {}
	var anim := rec_anim
	rec_state = "IDLE"
	rec_elapsed = 0.0
	return add_post("Sohan", caption, "video", anim)

const POLLS := [
	{"id": "poll_weekend_tour", "question": "সপ্তাহান্তে কোন গন্তব্যে যাবে?", "options": ["কক্সবাজার", "সেন্ট মার্টিন", "সিলেট চা-বাগান"]},
	{"id": "poll_hpx_mvp", "question": "HPX লিগের সেরা খেলোয়াড় কে?", "options": ["র‍্যান", "আলিফ", "হাইপার"]},
]

const AMBIENT_POSTS := [
	{"author": "Dhaka Pulse News", "caption": "মিরপুর মেট্রো ও ট্যুর রেলপথ এখন পুরোপুরি সচল — যাত্রায় নিরাপদ থাকুন।", "kind": "news"},
	{"author": "HPX Sports Desk", "caption": "ক্রিকেট ও ফুটবল লিগে নতুন টুর্নামেন্ট শুরু! মাঠে এসে দলকে সমর্থন দাও।", "kind": "sports"},
	{"author": "Mirpur Auto Showcase", "caption": "নতুন ২৪টি গাড়ির শোরুম ও টেস্ট-ড্রাইভ চালু হয়েছে — আজই ঘুরে আসো!", "kind": "ad"},
	{"author": "Alif", "caption": "কলেজ শেষে চা-দোকানে আড্ডা আর নতুন মিশনের প্রস্তুতি চলছে!", "kind": "npc"},
]

func seed_ambient_feed() -> int:
	if not ready():
		return 0
	if bool(services.read_flag("social_v_ambient_seeded", false)):
		return 0
	var added := 0
	for item in AMBIENT_POSTS:
		if not add_post(str(item.author), str(item.caption), str(item.kind), "").is_empty():
			added += 1
	services.set_flag("social_v_ambient_seeded", true)
	return added

func vote_poll(poll_id: String, option_idx: int) -> bool:
	if not ready() or poll_id.is_empty():
		return false
	var target: Dictionary = {}
	for p in POLLS:
		if str(p.id) == poll_id:
			target = p
			break
	if target.is_empty():
		return false
	var opts: Array = target.get("options", [])
	if option_idx < 0 or option_idx >= opts.size():
		return false
	var votes_raw = services.read_flag("social_v_votes", {})
	var votes: Dictionary = votes_raw.duplicate(true) if votes_raw is Dictionary else {}
	votes[poll_id] = option_idx
	services.set_flag("social_v_votes", votes)
	return true

func poll_choice(poll_id: String) -> int:
	if not ready():
		return -1
	var votes_raw = services.read_flag("social_v_votes", {})
	if votes_raw is Dictionary and votes_raw.has(poll_id):
		return int(votes_raw[poll_id])
	return -1

func cancel_recording():
	rec_state = "IDLE"
	rec_elapsed = 0.0

# --- World Football Anime Reels (IG / FB style with Like, Comment, Share & Video Clip) ---
const WORLD_FB_JSON := "res://story/world_football_anime_clips.json"

func seed_football_reels() -> int:
	if not ready():
		return 0
	if bool(services.read_flag("social_v_fb_reels_seeded", false)):
		return 0
	if not FileAccess.file_exists(WORLD_FB_JSON):
		return 0
	var parsed = JSON.parse_string(FileAccess.get_file_as_string(WORLD_FB_JSON))
	if not (parsed is Dictionary):
		return 0
	var reels: Array = parsed.get("social_reels", [])
	var list := posts()
	var added := 0
	for r in reels:
		if not (r is Dictionary):
			continue
		var slot := str(r.get("slot", ""))
		var row := {
			"id": "reel_" + slot,
			"author": str(r.get("author", "World Football")),
			"caption": str(r.get("caption_bn", "")),
			"kind": "football_reel",
			"reel_type": str(r.get("type", "goal")),
			"player_id": str(r.get("player_id", "")),
			"clip_slot": "fb_world:" + slot,
			"anim": "",
			"likes": 120 + (added * 37) % 480,
			"shares": 18 + (added * 11) % 90,
			"comments": [
				{"author": "Alif", "text": "অসাধারণ ক্লিপ! কী দুর্দান্ত মুহূর্ত!"},
			],
		}
		list.append(row)
		added += 1
	while list.size() > MAX_POSTS:
		list.pop_front()
	services.set_flag("social_v_posts", list)
	services.set_flag("social_v_fb_reels_seeded", true)
	return added

func football_reels() -> Array:
	var out: Array = []
	for p in posts():
		if str(p.get("kind", "")) == "football_reel":
			out.append(p)
	return out

func reel_clip_key(post_row: Dictionary) -> String:
	return str(post_row.get("clip_slot", ""))

# --- Original In-Game Social App: Legacy Feed & Legacy Reels (Offline, Zero External Login) ---
const FootballSocialMedia = preload("res://scripts/football_social_media.gd")
const FootballStarsMedia = preload("res://scripts/football_stars_media.gd")
const APP_STATE_KEY := "social_v_app_state"

const NPC_PROFILES := [
	{"id": "legacy_sports", "name": "Legacy Sports Desk", "bio": "Daily anime football skills & highlights"},
	{"id": "mirpur_cricket_hub", "name": "Mirpur Cricket Hub", "bio": "Sher-e-Bangla matchday updates"},
	{"id": "gulistan_fc_desk", "name": "Gulistan FC Desk", "bio": "National Stadium football news"},
	{"id": "dhaka_youth_xi", "name": "Dhaka Youth XI", "bio": "Local club trials & training tips"},
]

func _app_state() -> Dictionary:
	var def := {"liked": {}, "saved": {}, "shares": {}, "comments": {}, "following": {}}
	if not ready():
		return def
	var raw = services.read_flag(APP_STATE_KEY, {})
	if raw is Dictionary:
		for k in def.keys():
			if raw.get(k) is Dictionary:
				def[k] = raw[k].duplicate(true)
	return def

func _save_app_state(st: Dictionary) -> void:
	if ready():
		services.set_flag(APP_STATE_KEY, st.duplicate(true))

func legacy_reels() -> Array[Dictionary]:
	return FootballSocialMedia.ENTRIES.duplicate(true)

func football_stars_catalog() -> Array[Dictionary]:
	return FootballStarsMedia.ENTRIES.duplicate(true)

func is_reel_liked(post_id: String) -> bool:
	return bool(_app_state()["liked"].get(post_id, false))

func toggle_reel_like(post_id: String) -> bool:
	if not ready() or post_id.is_empty():
		return false
	var st := _app_state()
	var next := not bool(st["liked"].get(post_id, false))
	st["liked"][post_id] = next
	_save_app_state(st)
	return next

func is_reel_saved(post_id: String) -> bool:
	return bool(_app_state()["saved"].get(post_id, false))

func toggle_reel_save(post_id: String) -> bool:
	if not ready() or post_id.is_empty():
		return false
	var st := _app_state()
	var next := not bool(st["saved"].get(post_id, false))
	st["saved"][post_id] = next
	_save_app_state(st)
	return next

func saved_reel_ids() -> Array:
	var out: Array = []
	var sv: Dictionary = _app_state()["saved"]
	for k in sv.keys():
		if bool(sv[k]):
			out.append(k)
	return out

func reel_share_count(post_id: String) -> int:
	return maxi(0, int(_app_state()["shares"].get(post_id, 0)))

func share_reel(post_id: String) -> int:
	if not ready() or post_id.is_empty():
		return 0
	var st := _app_state()
	var next := maxi(0, int(st["shares"].get(post_id, 0))) + 1
	st["shares"][post_id] = next
	_save_app_state(st)
	return next

func reel_comments(post_id: String) -> Array:
	var raw = _app_state()["comments"].get(post_id, [])
	return raw.duplicate(true) if raw is Array else []

func add_reel_comment(post_id: String, author: String, text: String) -> bool:
	var clean := text.strip_edges().left(120)
	if not ready() or post_id.is_empty() or clean.length() < 2:
		return false
	if clean.find("http://") >= 0 or clean.find("https://") >= 0:
		return false # Safe local spam guard
	var st := _app_state()
	var lst: Array = st["comments"].get(post_id, []) if st["comments"].get(post_id, []) is Array else []
	lst.append({"author": author.strip_edges().left(24) if not author.strip_edges().is_empty() else "RAN", "text": clean})
	while lst.size() > 20:
		lst.pop_front()
	st["comments"][post_id] = lst
	_save_app_state(st)
	return true

func delete_reel_comment(post_id: String, index: int) -> bool:
	if not ready() or post_id.is_empty():
		return false
	var st := _app_state()
	var lst: Array = st["comments"].get(post_id, []) if st["comments"].get(post_id, []) is Array else []
	if index < 0 or index >= lst.size():
		return false
	lst.remove_at(index)
	st["comments"][post_id] = lst
	_save_app_state(st)
	return true

func is_following_npc(author_id: String) -> bool:
	return bool(_app_state()["following"].get(author_id, false))

func toggle_follow_npc(author_id: String) -> bool:
	if not ready() or author_id.is_empty():
		return false
	var st := _app_state()
	var next := not bool(st["following"].get(author_id, false))
	st["following"][author_id] = next
	_save_app_state(st)
	return next
