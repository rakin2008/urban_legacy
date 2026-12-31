extends RefCounted
## Realistic right-hand smartphone OS UI ("URBAN OS") inspired by classic handheld open-world phones.
## Features:
## - Live 3D world remains visible behind the held phone chassis (status bar, clock, weather, battery)
## - Reminders / Notifications banner powered by live payroll, fees, missions, supply & matchday data
## - 3x3 circular touch-screen app grid (3 pages = 27 apps) + horizontal touch swipe paging
## - In-game offline App Store (free fictional download/install/uninstall with animated progress bar)
## - Persistent install state in services11 flag "phone_apps_v1"
## - Full touch Crew/Contacts view (12 characters, CALL / JOIN ME / DISMISS / OUTFIT)
## - Preserves legacy button IDs "fb", "ig", "face0..11", "call", "meet", "solo", "kit", "camera", "gallery"

const SAVE_KEY := "phone_apps_v1"
const ICONS_PER_PAGE := 9
const STORE_PER_PAGE := 5
const DOWNLOAD_DURATION := 0.95

# Pre-installed core apps so legacy flows and core utilities work immediately.
const DEFAULT_INSTALLED := ["bus_app", "fb", "ig", "contacts", "camera", "gallery", "store", "settings", "map", "events_app", "jobs_app", "travel_app", "cases_app", "skills_app"]

# 32 total apps organized across 4 clean 3x3 pages.
const APPS := [
	{"id":"bus_app","name":"Bus","glyph":"B","cat":"CITY","mb":0,"bg":Color("057888"),"fg":Color("ffffff"),"core":true,"cmd":"bus_open"},
	# --- Page 1: Social, Finance & Core (mirrors reference phone layout) ---
	{"id": "fb",        "name": "Facebook",  "glyph": "f",  "cat": "SOCIAL",    "mb": 42, "bg": Color("1877f2"), "fg": Color("ffffff"), "core": false, "cmd": "fb"},
	{"id": "ig",        "name": "Instagram", "glyph": "◎",  "cat": "SOCIAL",    "mb": 48, "bg": Color("d62976"), "fg": Color("ffffff"), "core": false, "cmd": "ig"},
	{"id": "reels",     "name": "Reels",     "glyph": "▶",  "cat": "SOCIAL",    "mb": 64, "bg": Color("9333ea"), "fg": Color("ffffff"), "core": false, "city10": "reels"},
	{"id": "bank",      "name": "Bank",      "glyph": "৳",  "cat": "FINANCE",   "mb": 18, "bg": Color("059669"), "fg": Color("ffffff"), "core": false, "city10": "bank"},
	{"id": "salary",    "name": "Salary",    "glyph": "💼", "cat": "FINANCE",   "mb": 22, "bg": Color("d97706"), "fg": Color("ffffff"), "core": false, "city10": "staff"},
	{"id": "contacts",  "name": "Crew",      "glyph": "☎",  "cat": "CORE",      "mb": 8,  "bg": Color("0ea5e9"), "fg": Color("ffffff"), "core": true,  "phone_screen": "contacts"},
	{"id": "camera",    "name": "Camera",    "glyph": "●",  "cat": "CORE",      "mb": 10, "bg": Color("475569"), "fg": Color("f8fafc"), "core": true,  "cmd": "camera"},
	{"id": "gallery",   "name": "Gallery",   "glyph": "▣",  "cat": "CORE",      "mb": 12, "bg": Color("0284c7"), "fg": Color("ffffff"), "core": true,  "cmd": "gallery"},
	{"id": "store",     "name": "App Store", "glyph": "↓",  "cat": "CORE",      "mb": 6,  "bg": Color("2563eb"), "fg": Color("ffffff"), "core": true,  "phone_screen": "store"},

	# --- Page 2: Business, Story & Lifestyle ---
	{"id": "missions",  "name": "Missions",  "glyph": "★",  "cat": "STORY",     "mb": 34, "bg": Color("dc2626"), "fg": Color("ffffff"), "core": false, "city10": "missions"},
	{"id": "empire",    "name": "Factories", "glyph": "▤",  "cat": "BUSINESS",  "mb": 29, "bg": Color("ea580c"), "fg": Color("ffffff"), "core": false, "city10": "empire"},
	{"id": "supply",    "name": "Supply",    "glyph": "⇄",  "cat": "BUSINESS",  "mb": 19, "bg": Color("0d9488"), "fg": Color("ffffff"), "core": false, "city10": "supply"},
	{"id": "dates",     "name": "Dates",     "glyph": "♥",  "cat": "SOCIAL",    "mb": 21, "bg": Color("e11d48"), "fg": Color("ffffff"), "core": false, "city10": "relations"},
	{"id": "cars",      "name": "Showroom",  "glyph": "◈",  "cat": "CITY",      "mb": 31, "bg": Color("4f46e5"), "fg": Color("ffffff"), "core": false, "city10": "cars"},
	{"id": "homes",     "name": "Homes",     "glyph": "⌂",  "cat": "CITY",      "mb": 24, "bg": Color("15803d"), "fg": Color("ffffff"), "core": false, "city10": "properties"},
	{"id": "feed",      "name": "Feed",      "glyph": "≡",  "cat": "SOCIAL",    "mb": 26, "bg": Color("0369a1"), "fg": Color("ffffff"), "core": false, "city10": "social"},
	{"id": "notes",     "name": "Cash",      "glyph": "▭",  "cat": "FINANCE",   "mb": 9,  "bg": Color("65a30d"), "fg": Color("ffffff"), "core": false, "city10": "notes"},
	{"id": "jewellery", "name": "Gold",      "glyph": "◆",  "cat": "FINANCE",   "mb": 15, "bg": Color("ca8a04"), "fg": Color("ffffff"), "core": false, "city10": "jewellery"},

	# --- Page 3: Sports, Style & System ---
	{"id": "sports",    "name": "Sports",    "glyph": "🏆", "cat": "SPORTS",    "mb": 27, "bg": Color("16a34a"), "fg": Color("ffffff"), "core": false, "city10": "sports"},
	{"id": "stadiums",  "name": "Stadiums",  "glyph": "🏟", "cat": "SPORTS",    "mb": 38, "bg": Color("1d4ed8"), "fg": Color("ffffff"), "core": false, "city10": "stadiums"},
	{"id": "clubs",     "name": "Clubs",     "glyph": "⚽", "cat": "SPORTS",    "mb": 28, "bg": Color("b45309"), "fg": Color("ffffff"), "core": false, "city10": "clubs"},
	{"id": "stars",     "name": "Stars 90",  "glyph": "✦",  "cat": "SPORTS",    "mb": 72, "bg": Color("f59e0b"), "fg": Color("0f172a"), "core": false, "city10": "stars"},
	{"id": "salon",     "name": "Salon",     "glyph": "✂",  "cat": "STYLE",     "mb": 14, "bg": Color("7c3aed"), "fg": Color("ffffff"), "core": false, "city10": "salon"},
	{"id": "armor",     "name": "Armor",     "glyph": "⬡",  "cat": "CITY",      "mb": 16, "bg": Color("334155"), "fg": Color("e2e8f0"), "core": false, "city10": "armor"},
	{"id": "lb_store",  "name": "LB Store",  "glyph": "♛",  "cat": "FINANCE",   "mb": 17, "bg": Color("78350f"), "fg": Color("fde68a"), "core": false, "city10": "lb_store"},
	{"id": "map",       "name": "GPS Map",   "glyph": "⌖",  "cat": "CORE",      "mb": 11, "bg": Color("0891b2"), "fg": Color("ffffff"), "core": true,  "cmd": "map"},
	{"id": "settings",  "name": "Settings",  "glyph": "⚙",  "cat": "CORE",      "mb": 7,  "bg": Color("64748b"), "fg": Color("ffffff"), "core": true,  "cmd": "settings"},

	# --- Page 4: Events, Jobs, Travel, Cases & Skills (moved off main HUD) ---
	{"id": "events_app","name": "Events",    "glyph": "🎁", "cat": "EVENTS",    "mb": 12, "bg": Color("f59e0b"), "fg": Color("0f172a"), "core": true,  "city10": "events"},
	{"id": "jobs_app",  "name": "Jobs",      "glyph": "⚡", "cat": "CITY",      "mb": 14, "bg": Color("eab308"), "fg": Color("0f172a"), "core": true,  "cmd": "jobs"},
	{"id": "travel_app","name": "Travel",    "glyph": "🚌", "cat": "CITY",      "mb": 16, "bg": Color("0ea5e9"), "fg": Color("ffffff"), "core": true,  "cmd": "tour99"},
	{"id": "cases_app", "name": "Cases",     "glyph": "📁", "cat": "STORY",     "mb": 15, "bg": Color("475569"), "fg": Color("ffffff"), "core": true,  "cmd": "files98"},
	{"id": "skills_app","name": "Skills",    "glyph": "▲",  "cat": "CORE",      "mb": 13, "bg": Color("10b981"), "fg": Color("ffffff"), "core": true,  "cmd": "characters_f"},
]

var screen := "home"          # "home", "store", "reminders", "contacts"
var home_page := 0
var store_page := 0
var screen_rect := Rect2()
var installed_cache := {}
var loaded_for_game: Variant = null
var downloading_id := ""
var download_progress := 0.0
var download_queue: Array[String] = []
var swipe_start := Vector2.ZERO
var swipe_active := false

func total_pages() -> int:
	return maxi(1, ceili(float(APPS.size()) / float(ICONS_PER_PAGE)))

func total_store_pages() -> int:
	return maxi(1, ceili(float(APPS.size()) / float(STORE_PER_PAGE)))

func app_by_id(app_id: String) -> Dictionary:
	for app in APPS:
		if str(app.id) == app_id:
			return app
	return {}

func on_open():
	screen = "home"
	home_page = 0
	swipe_active = false

func ensure_loaded(g):
	if g == null or g.get("services11") == null:
		if installed_cache.is_empty():
			for id in DEFAULT_INSTALLED:
				installed_cache[id] = true
		return
	if loaded_for_game == g and not installed_cache.is_empty():
		return
	loaded_for_game = g
	installed_cache.clear()
	var saved: Dictionary = g.services11.read_flag(SAVE_KEY, {})
	if saved.is_empty():
		for id in DEFAULT_INSTALLED:
			installed_cache[id] = true
		persist(g)
	else:
		var inst: Dictionary = saved.get("installed", {})
		for k in inst.keys():
			if bool(inst[k]):
				installed_cache[str(k)] = true
		# Guarantee core apps stay accessible.
		for app in APPS:
			if bool(app.core):
				installed_cache[str(app.id)] = true

func persist(g):
	if g == null or g.get("services11") == null:
		return
	g.services11.set_flag(SAVE_KEY, {"installed": installed_cache.duplicate(true)})
	g.save()

func is_installed(g, app_id: String) -> bool:
	ensure_loaded(g)
	return bool(installed_cache.get(app_id, false))

func installed_count(g) -> int:
	ensure_loaded(g)
	var cnt := 0
	for app in APPS:
		if bool(installed_cache.get(str(app.id), false)):
			cnt += 1
	return cnt

func start_download(g, app_id: String) -> bool:
	ensure_loaded(g)
	var app := app_by_id(app_id)
	if app.is_empty() or bool(installed_cache.get(app_id, false)):
		return false
	if downloading_id == app_id:
		return true
	if downloading_id.is_empty():
		downloading_id = app_id
		download_progress = 0.0
		if g != null:
			g.toast("ডাউনলোড হচ্ছে: %s (%d MB)..." % [str(app.name), int(app.mb)])
	elif not download_queue.has(app_id):
		download_queue.append(app_id)
	return true

func download_all(g) -> int:
	ensure_loaded(g)
	var added := 0
	for app in APPS:
		var aid := str(app.id)
		if not bool(installed_cache.get(aid, false)) and aid != downloading_id and not download_queue.has(aid):
			if downloading_id.is_empty():
				downloading_id = aid
				download_progress = 0.0
			else:
				download_queue.append(aid)
			added += 1
	if added > 0 and g != null:
		g.toast("অ্যাপ স্টোর: %dটি অ্যাপ ডাউনলোড শুরু হয়েছে" % added)
	return added

func uninstall_app(g, app_id: String) -> bool:
	ensure_loaded(g)
	var app := app_by_id(app_id)
	if app.is_empty() or bool(app.core):
		return false
	if not bool(installed_cache.get(app_id, false)):
		return false
	installed_cache.erase(app_id)
	persist(g)
	if g != null:
		g.toast(str(app.name) + " আনইন্সটল করা হয়েছে")
	return true

func tick(dt: float, g):
	if downloading_id.is_empty():
		return
	download_progress += dt / DOWNLOAD_DURATION
	if download_progress >= 1.0:
		var finished := downloading_id
		installed_cache[finished] = true
		var app := app_by_id(finished)
		persist(g)
		downloading_id = ""
		download_progress = 0.0
		if g != null:
			g.sound.play("click")
			g.toast("✓ %s ইন্সটল সম্পন্ন!" % str(app.get("name", finished)))
		if not download_queue.is_empty():
			downloading_id = download_queue.pop_front()
			download_progress = 0.0

func notifications(g) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if g == null:
		return out
	var day := int(g.life.state.day) if (g.get("life") != null and g.life.state != null) else 1
	if g.get("events_login_v") != null:
		var ev = g.events_login_v
		if ev.can_claim_new_year():
			out.append({"title": "Happy New Year!", "sub": "FREE 50,000 TK + 500 LB • Tap to claim!", "app": "_events", "col": Color("f59e0b")})
		if ev.can_claim_daily():
			var pr: Dictionary = ev.daily_preview()
			out.append({"title": "Daily Login [%s]" % str(pr.tier), "sub": "Day %d/30 • +%d TK +%d LB" % [int(pr.day), int(pr.tk), int(pr.lb)], "app": "_events", "col": ev.tier_color(str(pr.tier))})
	if g.get("civic_tv_v") != null:
		var ctv = g.civic_tv_v
		if not ctv.active_incident.is_empty():
			out.append({"title": "City Alert: " + str(ctv.active_incident.kind).to_upper(), "sub": str(ctv.active_incident.location) + " • Rescue active!", "app": "_services", "col": Color("ef4444")})
		if not ctv.pending_fan_req.is_empty():
			out.append({"title": "Fan Request!", "sub": str(ctv.pending_fan_req.fan_name) + " wants a " + str(ctv.pending_fan_req.kind), "app": "_influencers", "col": Color("ec4899")})
		var reps: Array = ctv.reports()
		if not reps.is_empty():
			out.append({"title": "Legacy TV News", "sub": str(reps.back().headline_bn).left(42), "app": "_tv", "col": Color("38bdf8")})
	if g.get("hr_payroll_m") != null:
		var hsum: Dictionary = g.hr_payroll_m.summary(day)
		var sc := int(hsum.get("staff_count", 0))
		if sc > 0:
			out.append({"title": "Salary / Payroll", "sub": "%d staff • TK %d due in %dD" % [sc, int(hsum.get("monthly_payroll", 0)), int(hsum.get("days_to_payroll", 30))], "app": "salary", "col": Color("f59e0b")})
	if g.get("plus") != null:
		var fee := str(g.plus.hostel_status())
		if not fee.is_empty():
			out.append({"title": "Hostel Fee", "sub": fee, "app": "homes", "col": Color("22c55e")})
		out.append({"title": "College Fee", "sub": str(g.plus.college_status()), "app": "feed", "col": Color("38bdf8")})
	if g.get("commerce_empire_m") != null:
		var esum: Dictionary = g.commerce_empire_m.summary(day)
		out.append({"title": "Weekly Supply", "sub": "Restock in %d day(s) • %d/120 owned" % [int(esum.get("days_to_supply", 7)), int(esum.get("owned", 0))], "app": "supply", "col": Color("14b8a6")})
	if g.get("red_vs_blue_w") != null:
		var cleared := int(g.red_vs_blue_w.cleared_missions.size())
		out.append({"title": "Red vs Blue", "sub": "%d/96 main missions cleared" % cleared, "app": "missions", "col": Color("ef4444")})
	if g.get("stadium_sports_t") != null:
		var fx: Dictionary = g.stadium_sports_t.schedule_for_day("dhaka_national_football", day)
		if not fx.is_empty():
			out.append({"title": "Gulistan Stadium", "sub": str(fx.get("title", "Matchday")), "app": "stadiums", "col": Color("3b82f6")})
	if g.get("economy_j") != null:
		out.append({"title": "Bank Balance", "sub": "Bank TK %d • Wallet TK %d" % [g.economy_j.bank_balance(), int(g.coins)], "app": "bank", "col": Color("10b981")})
	return out

func launch_app(h, app_id: String):
	var g = h.g
	var app := app_by_id(app_id)
	if app.is_empty():
		return
	if not is_installed(g, app_id):
		start_download(g, app_id)
		return
	if app.has("phone_screen"):
		screen = str(app.phone_screen)
		return
	if app.has("city10"):
		var target := str(app.city10)
		if target in ["social", "reels"] and g.social_feed_v != null:
			g.social_feed_v.seed_ambient_feed()
			g.social_feed_v.seed_football_reels()
		g.plus.open(target)
		return
	if app.has("cmd"):
		h.command(str(app.cmd))

func handle_command(h, k: String) -> bool:
	var g = h.g
	if k == "ph_home":
		screen = "home"
		return true
	if k == "ph_store":
		screen = "store"
		return true
	if k == "ph_reminders":
		screen = "reminders"
		return true
	if k == "ph_contacts":
		screen = "contacts"
		return true
	if k == "ph_exit":
		g.switch("play")
		return true
	if k == "ph_back":
		if screen == "home":
			g.switch("play")
		else:
			screen = "home"
		return true
	if k == "ph_prev":
		home_page = posmod(home_page - 1, total_pages())
		return true
	if k == "ph_next":
		home_page = posmod(home_page + 1, total_pages())
		return true
	if k == "ph_st_prev":
		store_page = posmod(store_page - 1, total_store_pages())
		return true
	if k == "ph_st_next":
		store_page = posmod(store_page + 1, total_store_pages())
		return true
	if k == "ph_get_all":
		download_all(g)
		return true
	if k == "ph_test_ring":
		if g != null and g.sound != null:
			if g.sound.ringtone_active:
				g.sound.stop_ringtone()
			else:
				g.sound.start_ringtone()
		return true
	if k == "ph_test_notif":
		if g != null and g.sound != null:
			g.sound.play_notif(true)
		return true
	if k.begins_with("ph_dial_"):
		var num := k.substr(8)
		if g != null and g.get("civic_tv_v") != null:
			g.civic_tv_v.dial_emergency(num)
		return true
	if k == "ph_voice_preview":
		if g != null and g.sound != null:
			var prof: Dictionary = g.sound.VoiceCast.profile_for_index(h.contact)
			g.sound.say_cast(str(prof.id), "intro", str(prof.get("sample_bn", h.CP.NAMES[h.contact])))
			g.toast("Voice: %s (%s)" % [str(prof.name), str(prof.gender).to_upper()])
		return true
	if k.begins_with("ph_app_"):
		launch_app(h, k.substr(7))
		return true
	if k.begins_with("ph_get_"):
		start_download(g, k.substr(7))
		return true
	if k.begins_with("ph_rm_"):
		uninstall_app(g, k.substr(6))
		return true
	if k.begins_with("ph_open_"):
		launch_app(h, k.substr(8))
		return true
	if k.begins_with("ph_notif_"):
		var tgt := k.substr(9)
		if tgt in ["_events", "_services", "_tv", "_influencers"]:
			if g != null and g.plus != null:
				g.plus.open(tgt.substr(1))
		else:
			launch_app(h, tgt)
		return true
	return false

func begin_swipe(p: Vector2) -> bool:
	if screen == "home" and screen_rect.has_point(p):
		swipe_active = true
		swipe_start = p
		return true
	return false

func end_swipe(p: Vector2) -> bool:
	if not swipe_active:
		return false
	swipe_active = false
	var dx := p.x - swipe_start.x
	if absf(dx) > 42.0 and screen == "home":
		home_page = posmod(home_page + (-1 if dx > 0.0 else 1), total_pages())
		return true
	return false

func _clock_str(clock: float) -> String:
	var hr24 := int(clock) % 24
	var mn := int(fmod(maxf(0.0, clock) * 60.0, 60.0))
	var suffix := "pm" if hr24 >= 12 else "am"
	var hr12 := hr24 % 12
	if hr12 == 0:
		hr12 = 12
	return "%d:%02d %s" % [hr12, mn, suffix]

func _draw_phone_chassis(h, px: float, py: float, pw: float, ph: float) -> Rect2:
	# Very light ambient dim so the live 3D world behind the phone remains bright and clear.
	h.rect(0, 0, h.W, h.H, Color(0.01, 0.03, 0.06, 0.16))

	# Subtle realistic hand/thumb silhouette cradling the phone on the right side.
	var skin_dark := Color(0.36, 0.23, 0.17, 0.92)
	var skin_mid := Color(0.49, 0.32, 0.24, 0.94)
	# Fingers gripping left edge
	for fi in 3:
		h.panel(px - 22, py + 150 + fi * 68, 30, 50, skin_dark, 14)
	# Palm base under phone
	h.panel(px + 26, py + ph - 26, pw - 40, 66, skin_dark, 24)
	# Right thumb silhouette hugging right bezel
	h.panel(px + pw - 8, py + 190, 44, 152, skin_mid, 20)
	h.panel(px + pw + 8, py + 286, 56, 260, skin_dark, 26)

	# Outer metallic/matte body + subtle drop shadow
	h.panel(px + 4, py + 8, pw, ph, Color(0, 0, 0, 0.36), 34)
	h.panel(px, py, pw, ph, Color("2e3136"), 34, Color(0.75, 0.78, 0.82, 0.35))
	# Bottom & top glass bezels (matches classic handheld phone look)
	h.panel(px + 6, py + 6, pw - 12, ph - 12, Color("c4c8cc"), 30)
	# Top dark earpiece bar
	h.panel(px + 6, py + 6, pw - 12, 42, Color("1f2226"), 24)
	h.panel(px + pw * 0.5 - 32, py + 22, 64, 6, Color("0b0d10"), 3)
	h.draw_circle(Vector2(px + pw * 0.5 - 52, py + 25), 5.0, Color("101826"))
	h.draw_circle(Vector2(px + pw * 0.5 - 52, py + 25), 2.2, Color("3b82f6"))
	# Bottom chin home button pill
	h.panel(px + pw * 0.5 - 24, py + ph - 36, 48, 16, Color("1c1f24"), 8)
	h.pieces["ph_home"] = Rect2(px + pw * 0.5 - 56, py + ph - 52, 112, 48)

	var sr := Rect2(px + 14, py + 48, pw - 28, ph - 102)
	# Bright glossy wallpaper gradient inside screen (sky-teal-slate look from reference photo)
	h.panel(sr.position.x, sr.position.y, sr.size.x, sr.size.y, Color("2c4f63"), 10)
	h.rect(sr.position.x, sr.position.y, sr.size.x, sr.size.y * 0.34, Color(0.68, 0.78, 0.86, 0.42))
	h.rect(sr.position.x, sr.position.y + sr.size.y * 0.34, sr.size.x, sr.size.y * 0.34, Color(0.24, 0.52, 0.58, 0.48))
	h.rect(sr.position.x, sr.position.y + sr.size.y * 0.68, sr.size.x, sr.size.y * 0.32, Color(0.11, 0.24, 0.31, 0.72))
	# Sweeping curved wallpaper arc (iconic reference photo accent!)
	h.draw_arc(Vector2(sr.position.x - 16, sr.position.y + sr.size.y * 0.56), 192.0, -1.05, 1.15, 40, Color(0.75, 0.96, 0.98, 0.42), 3.0, true)
	h.draw_arc(Vector2(sr.position.x - 20, sr.position.y + sr.size.y * 0.56), 185.0, -1.0, 1.1, 40, Color(0.16, 0.72, 0.70, 0.30), 10.0, true)
	return sr

func _draw_status_bar(h, sr: Rect2, g):
	var sy := sr.position.y
	h.rect(sr.position.x, sy, sr.size.x, 26, Color(0.06, 0.12, 0.18, 0.44))
	# Signal dots
	for i in 4:
		h.rect(sr.position.x + 10 + i * 5, sy + 16 - i * 2.5, 3.5, 4 + i * 2.5, Color("ffffff"))
	h.txt(_clock_str(g.clock), sr.position.x + 38, sy + 13, 13, Color("ffffff"), h.FONT, 0)
	var temp: String = str(["31°", "29°", "25°"][clampi(int(g.weather), 0, 2)])
	var w_lbl: String = str(["SUN", "HAZE", "RAIN"][clampi(int(g.weather), 0, 2)])
	h.txt(w_lbl + " " + temp, sr.end.x - 42, sy + 13, 12, Color("fff7e4"), h.FONT, 2)
	# Battery pill
	h.panel(sr.end.x - 34, sy + 7, 24, 12, Color(1, 1, 1, 0.25), 3, Color("ffffff"))
	h.rect(sr.end.x - 32, sy + 9, 17, 8, Color("4ade80"))

func _draw_side_hints(h, right_x: float, bottom_y: float):
	# Touch-friendly subtle action hints beside the phone (matching reference photo bottom-right).
	var items := [
		["ph_reminders", "REMINDERS", "◉"],
		["ph_store",     "APP STORE", "↓"],
		["ph_back",      "BACK",      "↩"],
		["ph_exit",      "EXIT",      "✕"],
	]
	for i in items.size():
		var ry := bottom_y - float(items.size() - i) * 38.0
		var id: String = items[i][0]
		var lbl: String = items[i][1]
		var gly: String = items[i][2]
		h.panel(right_x, ry, 136, 31, Color(0.03, 0.08, 0.14, 0.56), 8, Color(1, 1, 1, 0.14))
		h.txt(lbl, right_x + 12, ry + 16, 13, Color("f8fafc"), h.FONT, 0, 92)
		h.draw_circle(Vector2(right_x + 118, ry + 15.5), 10.5, Color(1, 1, 1, 0.22))
		h.txt(gly, right_x + 118, ry + 15.5, 12, h.SUN if id == "ph_store" else Color("ffffff"), h.FONT, 1)
		h.pieces[id] = Rect2(right_x, ry, 136, 31)

func _draw_dock(h, sr: Rect2):
	var dy := sr.end.y - 54
	h.panel(sr.position.x + 10, dy, sr.size.x - 20, 44, Color(0.05, 0.10, 0.16, 0.72), 20, Color(1, 1, 1, 0.18))
	var dw := (sr.size.x - 28) / 3.0
	var dock_items := [
		["ph_home",     "Home"],
		["ph_contacts", "Crew"],
		["ph_exit",     "Close"],
	]
	for i in 3:
		var bx := sr.position.x + 14 + float(i) * dw
		var active: bool = (i == 0 and screen == "home") or (i == 1 and screen == "contacts")
		if active:
			h.panel(bx + 2, dy + 4, dw - 4, 36, Color(1, 1, 1, 0.18), 16)
		h.txt(dock_items[i][1], bx + dw * 0.5, dy + 22, 14, h.SUN if active else Color("f8fafc"), h.FONT, 1)
		h.pieces[dock_items[i][0]] = Rect2(bx, dy, dw, 44)

func _draw_home(h, sr: Rect2, g):
	var notifs := notifications(g)
	# Dark translucent Reminders notification card (just like the reference photo!)
	var ny := sr.position.y + 36
	h.panel(sr.position.x + 14, ny, sr.size.x - 28, 70, Color(0.07, 0.09, 0.12, 0.80), 14, Color(1, 1, 1, 0.16))
	h.draw_circle(Vector2(sr.position.x + 36, ny + 26), 11.0, Color("6366f1"))
	h.txt("✦", sr.position.x + 36, ny + 26, 12, Color("ffffff"), h.FONT, 1)
	h.txt("Reminders", sr.position.x + 54, ny + 24, 19, Color("ffffff"), h.ITALIC, 0)
	var status_sub := ("%d Notifications  •  TK %d" % [notifs.size(), int(g.coins)]) if downloading_id.is_empty() else ("Downloading %s  %d%%" % [str(app_by_id(downloading_id).get("name", "")), roundi(download_progress * 100.0)])
	h.txt(status_sub, sr.position.x + 28, ny + 51, 13, h.SEA if not downloading_id.is_empty() else Color("cbd5e1"), h.FONT, 0, sr.size.x - 56)
	h.pieces["ph_reminders"] = Rect2(sr.position.x + 14, ny, sr.size.x - 28, 70)

	# 3x3 circular app icon grid (clean spacing matching reference image)
	var grid_top := ny + 88
	var cell_w := (sr.size.x - 24) / 3.0
	var cell_h := 94.0
	var start_idx := home_page * ICONS_PER_PAGE
	for slot in ICONS_PER_PAGE:
		var idx := start_idx + slot
		if idx >= APPS.size():
			break
		var app: Dictionary = APPS[idx]
		var aid := str(app.id)
		var inst := is_installed(g, aid)
		var is_dl := (downloading_id == aid)
		var col_i := slot % 3
		var row_i := floori(float(slot) / 3.0)
		var cx := sr.position.x + 12 + (float(col_i) + 0.5) * cell_w
		var cy := grid_top + float(row_i) * cell_h + 32
		var r := 29.0

		# Soft glass halo behind icon
		h.draw_circle(Vector2(cx, cy), r + 3.0, Color(1, 1, 1, 0.28 if inst else 0.14))
		var icon_col: Color = app.bg
		if not inst:
			icon_col = icon_col.darkened(0.45)
			icon_col.a = 0.85
		h.draw_circle(Vector2(cx, cy), r, icon_col)
		h.txt(str(app.glyph), cx, cy, 24 if str(app.glyph).length() == 1 else 18, app.fg, h.FONT, 1)

		# Progress arc if currently downloading, or small cloud download badge if not installed.
		if is_dl:
			h.draw_arc(Vector2(cx, cy), r + 3.0, -PI * 0.5, -PI * 0.5 + TAU * clampf(download_progress, 0.0, 1.0), 28, h.SUN, 4.0, true)
		elif not inst:
			h.draw_circle(Vector2(cx + 20, cy + 19), 10.5, Color("0f172a"))
			h.draw_circle(Vector2(cx + 20, cy + 19), 8.5, h.SEA)
			h.txt("↓", cx + 20, cy + 19, 12, Color("082f49"), h.FONT, 1)
		elif aid == "store":
			var avail := APPS.size() - installed_count(g)
			if avail > 0:
				h.draw_circle(Vector2(cx + 20, cy - 19), 10.5, Color("ef4444"))
				h.txt(str(avail), cx + 20, cy - 19, 11, Color("ffffff"), h.FONT, 1)

		# Icon label beneath circle
		var label_txt := ("%d%%" % roundi(download_progress * 100.0)) if is_dl else str(app.name)
		h.txt(label_txt, cx, cy + 44, 13, h.SUN if is_dl else Color("f8fafc"), h.FONT, 1, cell_w - 6)

		# Preserve legacy direct keys "fb" and "ig" on Page 1 for test & touch compatibility!
		var hit := Rect2(cx - cell_w * 0.46, cy - 32, cell_w * 0.92, 86)
		if aid == "fb" or aid == "ig":
			h.pieces[aid] = hit
		else:
			h.pieces["ph_app_" + aid] = hit

	# Page dots & prev/next touch controls
	var py_dots := sr.end.y - 84
	h.panel(sr.position.x + 18, py_dots - 11, 34, 24, Color(0, 0, 0, 0.35), 10)
	h.txt("‹", sr.position.x + 35, py_dots + 1, 18, Color("ffffff"), h.FONT, 1)
	h.pieces["ph_prev"] = Rect2(sr.position.x + 12, py_dots - 16, 48, 34)

	var pc := total_pages()
	for pi in pc:
		var dx := sr.position.x + sr.size.x * 0.5 + (float(pi) - float(pc - 1) * 0.5) * 18.0
		h.draw_circle(Vector2(dx, py_dots + 1), 4.5 if pi == home_page else 3.2, Color("ffffff") if pi == home_page else Color(1, 1, 1, 0.42))

	h.panel(sr.end.x - 52, py_dots - 11, 34, 24, Color(0, 0, 0, 0.35), 10)
	h.txt("›", sr.end.x - 35, py_dots + 1, 18, Color("ffffff"), h.FONT, 1)
	h.pieces["ph_next"] = Rect2(sr.end.x - 60, py_dots - 16, 48, 34)

	# Tiny swipe hint label
	var page_titles := ["HOME & SOCIAL", "BUSINESS & STORY", "SPORTS & STYLE"]
	h.txt(page_titles[home_page % page_titles.size()], sr.position.x + sr.size.x * 0.5, py_dots + 17, 10, Color(1, 1, 1, 0.72), h.FONT, 1)

func _draw_store(h, sr: Rect2, g):
	var top := sr.position.y + 34
	h.txt("LEGACY APP STORE", sr.position.x + 16, top + 14, 18, Color("ffffff"), h.ITALIC, 0)
	h.txt("%d/%d" % [installed_count(g), APPS.size()], sr.end.x - 16, top + 14, 13, h.SEA, h.FONT, 2)
	h.btn("ph_get_all", "GET ALL FREE APPS", sr.position.x + 14, top + 30, sr.size.x - 28, 34, true, 14)

	var list_y := top + 74
	var start_idx := store_page * STORE_PER_PAGE
	for i in STORE_PER_PAGE:
		var idx := start_idx + i
		if idx >= APPS.size():
			break
		var app: Dictionary = APPS[idx]
		var aid := str(app.id)
		var inst := is_installed(g, aid)
		var is_dl := (downloading_id == aid)
		var queued := download_queue.has(aid)
		var ry := list_y + float(i) * 66.0
		h.panel(sr.position.x + 12, ry, sr.size.x - 24, 58, Color(0.05, 0.11, 0.18, 0.84), 12, Color(1, 1, 1, 0.14))
		h.draw_circle(Vector2(sr.position.x + 39, ry + 29), 18.0, app.bg)
		h.txt(str(app.glyph), sr.position.x + 39, ry + 29, 15, app.fg, h.FONT, 1)
		h.txt(str(app.name), sr.position.x + 65, ry + 20, 15, Color("ffffff"), h.FONT, 0, 128)
		h.txt("%s • %d MB" % [str(app.cat), int(app.mb)], sr.position.x + 65, ry + 40, 11, Color("94a3b8"), h.FONT, 0, 128)

		if is_dl:
			h.panel(sr.end.x - 94, ry + 15, 74, 28, Color("1e293b"), 10)
			h.rect(sr.end.x - 92, ry + 17, 70 * clampf(download_progress, 0.0, 1.0), 24, h.SUN)
			h.txt("%d%%" % roundi(download_progress * 100.0), sr.end.x - 57, ry + 29, 12, Color("0f172a"), h.FONT, 1)
		elif queued:
			h.panel(sr.end.x - 94, ry + 15, 74, 28, Color("1e293b"), 10)
			h.txt("QUEUE", sr.end.x - 57, ry + 29, 11, h.SEA, h.FONT, 1)
		elif inst:
			h.btn("ph_open_" + aid, "OPEN", sr.end.x - 94, ry + 14, 52, 30, false, 12)
			if not bool(app.core):
				h.btn("ph_rm_" + aid, "×", sr.end.x - 38, ry + 14, 22, 30, false, 14)
		else:
			h.btn("ph_get_" + aid, "GET", sr.end.x - 94, ry + 14, 74, 30, true, 13)

	var py := sr.end.y - 96
	h.btn("ph_st_prev", "‹", sr.position.x + 14, py, 56, 32, false, 18)
	h.txt("PAGE %d / %d" % [store_page + 1, total_store_pages()], sr.position.x + sr.size.x * 0.5, py + 16, 13, Color("e2e8f0"), h.FONT, 1)
	h.btn("ph_st_next", "›", sr.end.x - 70, py, 56, 32, false, 18)

func _draw_reminders(h, sr: Rect2, g):
	var top := sr.position.y + 34
	h.txt("REMINDERS", sr.position.x + 16, top + 14, 19, Color("ffffff"), h.ITALIC, 0)
	h.txt("LIVE STATUS", sr.end.x - 16, top + 14, 12, h.SEA, h.FONT, 2)
	var notifs := notifications(g)
	var ny := top + 34
	for i in mini(notifs.size(), 4):
		var n: Dictionary = notifs[i]
		var ry := ny + float(i) * 58.0
		h.panel(sr.position.x + 12, ry, sr.size.x - 24, 50, Color(0.05, 0.11, 0.18, 0.84), 12, Color(1, 1, 1, 0.14))
		h.draw_circle(Vector2(sr.position.x + 28, ry + 25), 6.0, n.col)
		h.txt(str(n.title), sr.position.x + 42, ry + 18, 14, Color("ffffff"), h.FONT, 0, sr.size.x - 86)
		h.txt(str(n.sub), sr.position.x + 42, ry + 35, 11, Color("cbd5e1"), h.FONT, 0, sr.size.x - 86)
		h.txt("›", sr.end.x - 24, ry + 25, 18, h.SEA, h.FONT, 1)
		h.pieces["ph_notif_" + str(n.app)] = Rect2(sr.position.x + 12, ry, sr.size.x - 24, 50)
	var em_y := sr.end.y - 178
	h.txt("EMERGENCY HOTLINES", sr.position.x + 14, em_y - 6, 10, Color("fca5a5"), h.FONT, 0)
	var em_nums := [["999", "HUB"], ["199", "AMB"], ["102", "FIRE"], ["100", "POL"]]
	var ew := (sr.size.x - 40.0) / 4.0
	for ei in em_nums.size():
		var pair: Array = em_nums[ei]
		var ex := sr.position.x + 14.0 + float(ei) * (ew + 4.0)
		h.btn("ph_dial_" + str(pair[0]), str(pair[0]) + " " + str(pair[1]), ex, em_y + 2, ew, 30, ei == 0, 10)
	var py_btns := sr.end.y - 134
	var bw := (sr.size.x - 34) * 0.5
	var r_on: bool = (g != null and g.sound != null and g.sound.ringtone_active)
	h.btn("ph_test_ring", "Stop Ring" if r_on else "Test Ringtone", sr.position.x + 14, py_btns, bw, 30, r_on, 12)
	h.btn("ph_test_notif", "Test Notif", sr.position.x + 20 + bw, py_btns, bw, 30, false, 12)
	h.btn("ph_home", "BACK TO HOME", sr.position.x + 14, sr.end.y - 96, sr.size.x - 28, 32, false, 13)

func _draw_contacts(h, sr: Rect2, g):
	var top := sr.position.y + 34
	h.txt("THE CREW (12)", sr.position.x + 16, top + 14, 18, Color("ffffff"), h.ITALIC, 0)
	h.txt("%d TK" % int(g.coins), sr.end.x - 16, top + 14, 13, h.SUN, h.FONT, 2)

	var gx := sr.position.x + 12
	var gy := top + 30
	var cw := (sr.size.x - 36) / 3.0
	var ch := 88.0
	for i in 12:
		var a := gx + float(i % 3) * (cw + 6.0)
		var b := gy + floorf(float(i) / 3.0) * (ch + 6.0)
		h.panel(a, b, cw, ch, Color("102638"), 10, h.SUN if i == h.contact else Color(1, 1, 1, 0.14))
		h.portrait(i, Rect2(a + cw * 0.5 - 24, b + 6, 48, 52))
		h.txt(h.CP.NAMES[i], a + cw * 0.5, b + 71, 12, h.SUN if h.contact == i else h.PAPER, h.FONT, 1, cw - 8)
		h.pieces["face" + str(i)] = Rect2(a, b, cw, ch)

	# Selected contact floating card beside the phone on the left (clean, super readable!)
	var cx := maxf(28.0, sr.position.x - 420.0)
	var cy := sr.position.y + 42.0
	var cw_card := 386.0
	h.panel(cx, cy, cw_card, 388.0, Color(0.03, 0.08, 0.14, 0.88), 18, Color(1, 1, 1, 0.22))
	h.portrait(h.contact, Rect2(cx + 20, cy + 20, 96, 108))
	h.txt(h.CP.NAMES[h.contact], cx + 132, cy + 40, 32, h.SUN, h.ITALIC, 0, 232)
	h.txt("AGE %s  •  %d MISSIONS" % [h.CP.YEARS[h.contact], int(StoryManager.counts[h.contact])], cx + 132, cy + 74, 15, h.PAPER, h.FONT, 0, 232)
	h.txt(h.CP.HOMES[h.contact], cx + 132, cy + 100, 14, h.SEA, h.FONT, 0, 232)
	h.txt("FAV  " + h.Fleet.STOCK[h.CP.FAV[h.contact]][0], cx + 132, cy + 124, 14, h.SKY, h.FONT, 0, 232)
	h.para(h.CP.BIO[h.contact], cx + 20, cy + 152, cw_card - 40, 17, 4)
	if h.contact != 0:
		if g.friend == h.contact:
			h.txt(StoryManager.calls[h.contact], cx + 20, cy + 258, 15, h.SEA, h.bn, 0, cw_card - 40)
		h.btn("call", "CALL", cx + 20, cy + 286, 110, 48, false, 18)
		h.btn("meet", "JOIN ME", cx + 138, cy + 286, 114, 48, true, 18)
		h.btn("solo", "DISMISS", cx + 260, cy + 286, 106, 48, false, 17)
	else:
		h.btn("kit", "OUTFIT  /  " + (g.local98.looks[g.kit] if g.kit < 6 else g.shop21.CATALOG["Clothing"][g.kit - 6]), cx + 20, cy + 286, cw_card - 40, 48, true, 16)
	h.btn("ph_voice_preview", "🔊 VOICE", cx + 20, cy + 342, 168, 34, false, 15)
	h.btn("eat", "FRUIT  " + str(g.inventory.get("fruit", 0)), cx + 198, cy + 342, cw_card - 218, 34, false, 15)

func draw(h):
	var g = h.g
	ensure_loaded(g)
	var pw := 336.0
	var ph := minf(624.0, h.H - 56.0)
	var px := clampf(h.W - pw - 164.0, 24.0, h.W - pw - 16.0)
	var py: float = (float(h.H) - ph) * 0.5
	var sr := _draw_phone_chassis(h, px, py, pw, ph)
	screen_rect = sr
	_draw_status_bar(h, sr, g)
	match screen:
		"store": _draw_store(h, sr, g)
		"reminders": _draw_reminders(h, sr, g)
		"contacts": _draw_contacts(h, sr, g)
		_: _draw_home(h, sr, g)
	_draw_dock(h, sr)
	if h.W - (px + pw) >= 146.0:
		_draw_side_hints(h, px + pw + 18.0, py + ph - 12.0)
