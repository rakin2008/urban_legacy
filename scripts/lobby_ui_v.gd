extends RefCounted
## 3D Video-Like Loading Screen (non-skippable) & Free Fire-style Live 3D Main Lobby UI.
## Left-Rail Buttons (7):
##   DRESS UP (part-by-part CAP/GLASSES/BODY/PANTS/SHOES/HAIR, 7 tiers, TK/LB, auras)
##   INVENTORY (currency, healing, owned items, buffs, throwables)
##   WEAPONS (34 weapons across 7 categories incl. MARKSMAN DMR & SNIPER w/ optical Scope)
##   VEHICLES (48 tiered CAR/BIKE/OFFROAD/BOAT + Workshop part repair + 8 part upgrades)
##   REPLAY (Lobby-only archive of watched/skipped clips ONLY; unseen clips hidden)
##   CREW (12 Blue Team characters & skills)
##   GAME GUIDE (10-tab living Encyclopedia + 71 .ogv slots)

const LOADING_BG = preload("res://assets/art/loading_bg_3d.jpg")
const LOBBY_BG = preload("res://assets/art/lobby_bg_3d.jpg")
const LOADING_OGV := "res://assets/art/loading_bg.ogv"
const LOBBY_OGV := "res://assets/art/lobby_bg.ogv"
const GameGuideV = preload("res://scripts/game_guide_v.gd")

const KIT_NAMES := ["STREET CLASSIC", "BLUE VANGUARD", "NIGHT OPS"]
const TIPS_BN := [
	"টিপ: ম্যাপে দুই আঙুলে পিঞ্চ করে জুম ইন/আউট করো — Area → Town → Sector → Village → Abashon!",
	"টিপ: Red vs Blue মেইন স্টোরিতে আছে ৯৬টি মিশন ও ৫৪টি সাইড মিশন।",
	"টিপ: হ্যাপি নিউ ইয়ার ইভেন্টে ৫০,০০০ TK এবং ৫০০ LB ফ্রি ক্লেইম করো!",
	"টিপ: জরুরি নম্বর ৯৯৯, ১৯৯ (অ্যাম্বুলেন্স), ১০২ (ফায়ার) ও ১০০ (পুলিশ) ডায়াল করো!",
	"টিপ: লবির DRESS UP থেকে Cap, Glasses, Body, Pants, Shoes আলাদা আলাদা বদলানো যায়!",
	"টিপ: VEHICLES থেকে গাড়ি/বাইক/নৌকা কিনে Workshop-এ Body, Tire, Engine রিপেয়ার করো!"
]

const PROFILE_SAVE_KEY := "player_profile_v1"
const PROFILE_BANNERS := [
	{"name":"Sunset Dhaka",   "bg":Color("7c2d12"), "edge":Color("fbbf24")},
	{"name":"Neon Mirpur",    "bg":Color("0c4a6e"), "edge":Color("38bdf8")},
	{"name":"Gold Legacy",    "bg":Color("422006"), "edge":Color("f59e0b")},
	{"name":"Crimson Boss",   "bg":Color("450a0a"), "edge":Color("ef4444")},
	{"name":"Emerald Bengal", "bg":Color("064e3b"), "edge":Color("34d399")},
	{"name":"Royal Navy",     "bg":Color("1e1b4b"), "edge":Color("818cf8")},
	{"name":"Cyber Storm",    "bg":Color("3b0764"), "edge":Color("e879f9")},
	{"name":"Classic Leather","bg":Color("291d16"), "edge":Color("d4a373")},
]
const NAME_PRESETS := ["RAN", "MIRPUR KING", "DHAKA BOSS", "LEGACY PRO", "SHADOW BD", "HYPER X", "TIGER 01", "RED SLAYER"]

var bg_mode := "3d"
var name_edit:LineEdit
var drawer := "" # "", "dress", "inventory", "weapons", "vehicles", "replay", "guide", "profile"
var dress_page := 0
var weapon_page := 0
var vehicle_page := 0
var vehicle_mode := "list" # "list" or "workshop"
var hero_yaw_offset := 0.0
var preview_yaw := 0.0
var return_to_title := false
var guide = GameGuideV.new()
var video_player: VideoStreamPlayer = null
var video_loaded_path := ""
var has_loading_ogv := false
var has_lobby_ogv := false
var _checked_ogv := false
var _spark_seeds: Array = []

func _profile_data(g) -> Dictionary:
	var fallback := {"name": "", "avatar": -1, "banner": 0, "renames": 0}
	if g == null or g.get("services11") == null: return fallback
	var raw = g.services11.read_flag(PROFILE_SAVE_KEY, {})
	if not (raw is Dictionary) or raw.is_empty(): return fallback
	var out := fallback.duplicate()
	for k in raw.keys(): out[k] = raw[k]
	return out

func _save_profile(g, data: Dictionary) -> void:
	if g == null or g.get("services11") == null: return
	g.services11.set_flag(PROFILE_SAVE_KEY, data)
	g.save()

func _init():
	for i in 28:
		_spark_seeds.append({
			"x": fmod(float(i) * 0.371 + 0.13, 1.0),
			"y": fmod(float(i) * 0.619 + 0.27, 1.0),
			"speed": 0.045 + fmod(float(i) * 0.097, 0.11),
			"size": 1.6 + fmod(float(i) * 0.73, 2.8),
			"drift": (fmod(float(i) * 1.37, 2.0) - 1.0) * 0.04,
			"warm": (i % 3) != 0
		})

func ensure_video_caps(hud: Control):
	if not _checked_ogv:
		_checked_ogv = true
		has_loading_ogv = ResourceLoader.exists(LOADING_OGV) or FileAccess.file_exists(LOADING_OGV)
		has_lobby_ogv = ResourceLoader.exists(LOBBY_OGV) or FileAccess.file_exists(LOBBY_OGV)
	if video_player == null and hud != null and is_instance_valid(hud):
		video_player = VideoStreamPlayer.new()
		video_player.name = "LobbyVideoBG"
		video_player.expand = true
		video_player.loop = true
		video_player.volume_db = -80.0
		video_player.mouse_filter = Control.MOUSE_FILTER_IGNORE
		video_player.show_behind_parent = true
		video_player.visible = false
		video_player.set_anchors_preset(Control.PRESET_FULL_RECT)
		hud.add_child(video_player)
		hud.move_child(video_player, 0)

func _sync_video(hud: Control, target_path: String, want_play: bool):
	ensure_video_caps(hud)
	if video_player == null: return
	if not want_play or target_path.is_empty():
		if video_player.visible: video_player.visible = false
		if video_player.is_playing(): video_player.stop()
		return
	if video_loaded_path != target_path:
		var stream = load(target_path) if ResourceLoader.exists(target_path) else null
		if stream == null:
			video_player.visible = false
			return
		video_player.stream = stream
		video_loaded_path = target_path
	video_player.visible = true
	if not video_player.is_playing(): video_player.play()

func hide_video():
	if video_player != null:
		if video_player.visible: video_player.visible = false
		if video_player.is_playing(): video_player.stop()

func cycle_bg_mode(hud: Control):
	ensure_video_caps(hud)
	if bg_mode == "3d": bg_mode = "art"
	elif bg_mode == "art": bg_mode = "video" if has_lobby_ogv else "3d"
	else: bg_mode = "3d"
	if bg_mode != "video": hide_video()

func _bg_label() -> String:
	match bg_mode:
		"art": return "BG: 3D ART"
		"video": return "BG: VIDEO"
		_: return "BG: 3D LIVE"

func _tier_color(tier: String) -> Color:
	match tier:
		"MYTHIC": return Color("f43f5e")
		"LEGENDARY": return Color("fbbf24")
		"EPIC": return Color("a78bfa")
		"GREAT": return Color("4ade80")
		"RARE": return Color("38bdf8")
		"NORMAL": return Color("e2e8f0")
		_: return Color("94a3b8")

func _draw_cover_parallax(h, pic: Texture2D, t: float, zoom_amt: float, pan_x: float, pan_y: float):
	if pic == null:
		h.rect(0, 0, h.W, h.H, Color("07121e"))
		return
	var ps: Vector2 = pic.get_size()
	var base_scale := maxf(h.W / maxf(1.0, ps.x), h.H / maxf(1.0, ps.y))
	var scale := base_scale * (1.0 + zoom_amt)
	var sz := ps * scale
	var ox: float = (float(h.W) - sz.x) * 0.5 + pan_x * sin(t * 0.37)
	var oy: float = (float(h.H) - sz.y) * 0.5 + pan_y * cos(t * 0.29)
	h.draw_texture_rect(pic, Rect2(ox, oy, sz.x, sz.y), false)

func _draw_sparks(h, t: float, alpha_scale: float = 1.0, red_tint: bool = true):
	for sp in _spark_seeds:
		var yy := fposmod(float(sp.y) - t * float(sp.speed), 1.0)
		var xx := fposmod(float(sp.x) + t * float(sp.drift) + sin(t * 1.4 + float(sp.x) * 9.0) * 0.015, 1.0)
		var pulse := 0.45 + 0.55 * sin(t * 3.8 + float(sp.x) * 14.0)
		var col := Color(1.0, 0.46 if red_tint else 0.78, 0.18 if red_tint else 0.35, 0.65 * pulse * alpha_scale) if bool(sp.warm) else Color(0.32, 0.92, 0.88, 0.52 * pulse * alpha_scale)
		h.draw_circle(Vector2(xx * h.W, yy * h.H), float(sp.size), col)

func _draw_reticle(h, center: Vector2, rad: float, t: float, col: Color):
	h.draw_arc(center, rad, t * 0.9, t * 0.9 + PI * 1.4, 32, col, 2.0, true)
	h.draw_arc(center, rad * 0.68, -t * 1.25, -t * 1.25 + PI * 1.2, 24, Color(col.r, col.g, col.b, col.a * 0.7), 1.5, true)
	h.draw_line(center + Vector2(-rad * 0.26, 0), center + Vector2(rad * 0.26, 0), col, 1.4)
	h.draw_line(center + Vector2(0, -rad * 0.26), center + Vector2(0, rad * 0.26), col, 1.4)

func _draw_corners(h, pad: float, ln: float, col: Color):
	var w: float = h.W; var hh: float = h.H
	h.draw_line(Vector2(pad, pad), Vector2(pad + ln, pad), col, 2.2)
	h.draw_line(Vector2(pad, pad), Vector2(pad, pad + ln), col, 2.2)
	h.draw_line(Vector2(w - pad, pad), Vector2(w - pad - ln, pad), col, 2.2)
	h.draw_line(Vector2(w - pad, pad), Vector2(w - pad, pad + ln), col, 2.2)
	h.draw_line(Vector2(pad, hh - pad), Vector2(pad + ln, hh - pad), col, 2.2)
	h.draw_line(Vector2(pad, hh - pad), Vector2(pad, hh - pad - ln), col, 2.2)
	h.draw_line(Vector2(w - pad, hh - pad), Vector2(w - pad - ln, hh - pad), col, 2.2)
	h.draw_line(Vector2(w - pad, hh - pad), Vector2(w - pad, hh - pad - ln), col, 2.2)

func draw_splash(h):
	var g = h.g
	var launch: bool = g.mode == "splash"
	var t: float = h.ui_t
	var max_t := 4.2 if launch else 1.8
	var progress := clampf(g.loading / max_t, 0.0, 1.0)
	ensure_video_caps(h)
	if has_loading_ogv:
		_sync_video(h, LOADING_OGV, true)
		h.rect(0, 0, h.W, h.H, Color(0.03, 0.06, 0.11, 0.22))
	else:
		hide_video()
		_draw_cover_parallax(h, LOADING_BG, t, 0.045 + progress * 0.055 + 0.012 * sin(t * 0.7), 18.0, 8.0)
		h.rect(0, 0, h.W, 148, Color(0.03, 0.05, 0.09, 0.56))
		h.rect(0, h.H - 178, h.W, 178, Color(0.02, 0.05, 0.10, 0.78))
	_draw_sparks(h, t, 0.95, true)
	_draw_corners(h, 20.0, 34.0, Color(0.32, 0.92, 0.84, 0.72))
	_draw_reticle(h, Vector2(h.W - 58, 56), 24.0, t, Color(0.32, 0.92, 0.84, 0.75))
	_draw_reticle(h, Vector2(58, h.H - 64), 22.0, -t, Color(1.0, 0.73, 0.26, 0.65))

	h.panel(h.C.x - 208, 18, 416, 86, Color(0.03, 0.07, 0.13, 0.68), 14, Color(0.32, 0.92, 0.84, 0.52))
	h.txt("URBAN", h.C.x - 6, 48, 46, h.PAPER, h.ITALIC, 2)
	h.txt("LEGACY", h.C.x + 6, 48, 46, h.SUN, h.ITALIC, 0)
	h.txt("RED VS BLUE  •  DHAKA OPEN WORLD  •  v0.10.0", h.C.x, 82, 15, h.SEA, h.FONT, 1)

	var bw := minf(h.W * 0.74, 860.0)
	var bx: float = h.C.x - bw * 0.5
	var by: float = h.H - 102.0
	var tip_idx := int(floor(t * 0.45)) % TIPS_BN.size()
	h.txt("DHAKA / MIRPUR" if launch else (g.episode.title if g.story else "মিরপুর শহর"), bx, by - 36, 20, h.PAPER, h.ITALIC if launch else h.bn, 0, bw * 0.55)
	h.txt("LOADING...  %d%%" % roundi(progress * 100.0), h.C.x, by - 16, 20, h.SEA, h.FONT, 1)
	h.txt("v0.10.0", bx + bw, by - 36, 16, h.SUN, h.FONT, 2)

	h.panel(bx - 3, by - 3, bw + 6, 18, Color(0.04, 0.09, 0.16, 0.92), 9, Color(0.32, 0.92, 0.84, 0.75))
	var fill_w := maxf(8.0, bw * progress)
	h.rect(bx, by, fill_w, 12, Color("0ea5e9"))
	h.rect(bx, by, fill_w * 0.55, 6, Color("67e8f9"))
	if progress > 0.65:
		h.rect(bx + bw * 0.65, by, maxf(0.0, fill_w - bw * 0.65), 12, h.SUN)
	var sheen_x := bx + fposmod(t * 280.0, maxf(24.0, fill_w))
	if sheen_x + 34.0 < bx + fill_w:
		h.rect(sheen_x, by, 34.0, 12, Color(1, 1, 1, 0.42))

	h.txt(TIPS_BN[tip_idx], h.C.x, by + 35, 16, Color(0.95, 0.94, 0.88, 0.92), h.bn, 1, bw)
	# Strictly non-skippable loading screen (no interactive tap zone registered)
	h.txt("LOADING GAME ASSETS... PLEASE WAIT", h.C.x, by + 62, 15, Color(1.0, 0.78, 0.34, 0.6 + 0.4 * sin(t * 4.0)), h.FONT, 1)

func draw_title(h):
	var g = h.g
	var t: float = h.ui_t
	var W: float = h.W; var H: float = h.H
	var resume: bool = not g.red_vs_blue_w.active_mission_id.is_empty() or not g.red_vs_blue_w.cleared_missions.is_empty()
	ensure_video_caps(h)

	if bg_mode == "video" and has_lobby_ogv:
		_sync_video(h, LOBBY_OGV, true)
		_draw_sparks(h, t, 0.42, false)
	elif bg_mode == "art":
		hide_video()
		_draw_cover_parallax(h, LOBBY_BG, t, 0.045 + 0.015 * sin(t * 0.35), 22.0, 8.0)
		_draw_sparks(h, t, 0.55, false)
	else:
		hide_video()
		_draw_sparks(h, t, 0.32, false)

	h.rect(0, 0, W, 80, Color(0.02, 0.05, 0.10, 0.54))
	h.rect(0, 80, 212, H - 170, Color(0.02, 0.05, 0.10, 0.36))
	h.rect(0, H - 92, W, 92, Color(0.02, 0.05, 0.10, 0.72 if not h.classic else 0.82))
	h.rect(0, H - 94, W, 2, Color("ffbb43") if h.classic else Color(0.32, 0.92, 0.84, 0.55))

	# Top-Left: Brand + Profile
	h.panel(16, 12, 232, 54, Color(0.03, 0.07, 0.13, 0.88), 11, Color(0.32, 0.92, 0.84, 0.45))
	h.txt("URBAN", 28, 36, 26, h.PAPER, h.ITALIC)
	h.txt("LEGACY", 95, 36, 26, h.SUN, h.ITALIC)
	h.txt("v0.10.0  •  3D LOBBY", 28, 55, 11, h.SEA, h.FONT)

	var pid: int = clampi(int(g.player.identity), 0, 11)
	var prof: Dictionary = _profile_data(g)
	var disp_name: String = str(prof.get("name", ""))
	if disp_name.is_empty(): disp_name = g.CP.NAMES[pid]
	var av_idx: int = int(prof.get("avatar", -1))
	var face_i: int = pid if av_idx < 0 else clampi(av_idx,0,28)
	var ban_i: int = clampi(int(prof.get("banner", 0)), 0, PROFILE_BANNERS.size() - 1)
	var ban: Dictionary = PROFILE_BANNERS[ban_i]
	var lv: int = int(g.character_f.skills.level(pid)) if (g.character_f != null and g.character_f.skills != null) else 1
	var lb_bal: int = int(g.economy_j.lb_balance()) if g.get("economy_j") != null else 0
	h.panel(256, 12, 286, 54, ban.bg, 11, ban.edge)
	h.portrait(face_i, Rect2(264, 18, 42, 42))
	if av_idx >= 12:
		h.panel(264, 48, 42, 12, Color("b91c1ce6"), 2)
		h.txt("BOSS", 285, 55, 8, Color("ffffff"), h.FONT, 1)
	h.txt("%s  •  LV %d  ✎" % [disp_name, lv], 314, 30, 15, h.PAPER, h.bn, 0, 220)
	h.txt("৳ %d TK   •   ♛ %d LB" % [int(g.coins), lb_bal], 314, 50, 13, h.SUN, h.FONT, 0, 220)
	h.pieces["lobby_profile"] = Rect2(256, 12, 286, 54)

	if g.get("events_login_v") != null and bool(g.events_login_v.can_claim_new_year()):
		var pulse := 0.78 + 0.22 * sin(t * 5.0)
		h.panel(540, 16, 162, 46, Color(0.75, 0.18, 0.16, 0.92 * pulse), 10, h.SUN)
		h.txt("★ NEW YEAR", 621, 32, 12, h.SUN, h.FONT, 1)
		h.txt("50K TK + 500 LB", 621, 49, 12, h.PAPER, h.FONT, 1)
		h.pieces["lobby_events"] = Rect2(540, 16, 162, 46)

	# Top-Right Utility Controls
	var rx := W - 16.0
	h.btn("lobby_settings", "SETTINGS", rx - 98, 16, 98, 44, false, 14)
	rx -= 104.0
	h.btn("look94", "CLASSIC" if h.classic else "CINEMA", rx - 88, 16, 88, 44, false, 14)
	rx -= 94.0
	h.btn("lobby_bg", _bg_label(), rx - 104, 16, 104, 44, bg_mode == "3d", 13)
	rx -= 110.0
	h.btn("lobby_social", "SOCIAL", rx - 80, 16, 80, 44, false, 14)
	rx -= 86.0
	h.btn("lobby_events", "EVENTS", rx - 80, 16, 80, 44, false, 14)

	# Left Vertical Action Rail (Free Fire style: slanted dark panel, yellow accent, vector icon + label)
	var rail_x := 14.0; var rail_y := 84.0; var rail_w := 188.0; var rail_h := 46.0; var rail_gap := 6.0
	var rail_items := [
		["lobby_dress",    "DRESS UP",   drawer == "dress",     "PART-BY-PART",   "dress"],
		["lobby_inv",      "INVENTORY",  drawer == "inventory", "VAULT & GEAR",   "inventory"],
		["lobby_weapons",  "WEAPONS",    drawer == "weapons",   "34 GUNS + SCOPE","weapons"],
		["lobby_vehicles", "GARAGE",     drawer == "vehicles",  "126 + WORKSHOP", "vehicles"],
		["lobby_replay",   "REPLAY",     drawer == "replay",    "WATCHED ONLY",   "replay"],
		["lobby_crew",     "CREW (12)",  false,                 "HEROES & SKILLS","crew"],
		["lobby_guide",    "GAME GUIDE", drawer == "guide",     "JOURNAL BOOK",   "guide"]
	]
	for idx in rail_items.size():
		var item: Array = rail_items[idx]
		var yy := rail_y + float(idx) * (rail_h + rail_gap)
		var active: bool = bool(item[2])
		var kind: String = str(item[4])
		var slant := 10.0
		var poly := PackedVector2Array([
			Vector2(rail_x + 4.0, yy),
			Vector2(rail_x + rail_w, yy),
			Vector2(rail_x + rail_w - slant, yy + rail_h),
			Vector2(rail_x, yy + rail_h),
		])
		var fill_col: Color = Color("f59e0b") if active else Color(0.04, 0.08, 0.13, 0.92)
		var border_col: Color = Color("fef08a") if active else Color("f59e0b88")
		h.draw_colored_polygon(poly, fill_col)
		h.draw_polyline(PackedVector2Array([poly[0], poly[1], poly[2], poly[3], poly[0]]), border_col, 1.8, true)
		var accent: Color = h.NIGHT if active else Color("fbbf24")
		h.draw_colored_polygon(PackedVector2Array([
			Vector2(rail_x + 4.0, yy + 3.0),
			Vector2(rail_x + 9.0, yy + 3.0),
			Vector2(rail_x + 6.0, yy + rail_h - 3.0),
			Vector2(rail_x + 1.0, yy + rail_h - 3.0),
		]), accent)
		var icon_col: Color = h.NIGHT if active else Color("fde047")
		_draw_rail_icon(h, kind, rail_x + 27.0, yy + rail_h * 0.5, icon_col)
		h.txt(str(item[1]), rail_x + 46.0, yy + 17.0, 14, h.NIGHT if active else h.PAPER, h.FONT)
		h.txt(str(item[3]), rail_x + 46.0, yy + 34.0, 9, Color(0.06, 0.10, 0.16, 0.85) if active else Color("cbd5e1"), h.FONT)
		h.pieces[str(item[0])] = Rect2(rail_x, yy, rail_w, rail_h)

	if drawer.is_empty():
		var hx: float = h.C.x - 108.0; var hy: float = H - 148.0
		h.btn("lobby_rot_l", "⟲", hx, hy, 44, 38, false, 18)
		h.panel(hx + 50, hy, 128, 38, Color(0.03, 0.07, 0.13, 0.80), 8, Color(0.32, 0.92, 0.84, 0.35))
		h.txt(g.CP.NAMES[pid], hx + 114, hy + 13, 13, h.PAPER, h.FONT, 1)
		h.txt(KIT_NAMES[clampi(int(g.kit), 0, 2)], hx + 114, hy + 28, 10, h.SUN, h.FONT, 1)
		h.btn("lobby_rot_r", "⟳", hx + 184, hy, 44, 38, false, 18)
	else:
		_draw_drawer(h)

	var mission_label := "MISSIONS  %d / 54" % g.cleared.size()
	if g.get("red_vs_blue_w") != null:
		var prog: Dictionary = g.red_vs_blue_w.progress_summary()
		mission_label = "MAIN %d/%d • SIDE %d/%d" % [
			int(prog.get("main_cleared", 0)), int(prog.get("main_total", 96)),
			int(prog.get("side_cleared", 0)), int(prog.get("side_total", 54))
		]
	# Free Fire style Bottom Quick Bar (VAULT / WEAPON / GARAGE with icons — Guide stays on left rail only)
	var qb_items := [
		["lobby_inv", "VAULT", "inventory", drawer == "inventory"],
		["lobby_weapons", "WEAPON", "weapons", drawer == "weapons"],
		["lobby_vehicles", "GARAGE", "vehicles", drawer == "vehicles"],
	]
	var qbx := 20.0
	var qby := H - 72.0
	for qbi in qb_items.size():
		var qi: Array = qb_items[qbi]
		var qact: bool = bool(qi[3])
		var qbw := 106.0
		h.panel(qbx, qby, qbw, 48, Color("f59e0b") if qact else Color("0d1824e6"), 6, Color("fef08a") if qact else Color("f59e0b66"))
		_draw_rail_icon(h, str(qi[2]), qbx + 22.0, qby + 24.0, h.NIGHT if qact else Color("fde047"))
		h.txt(str(qi[1]), qbx + 40.0, qby + 29.0, 12, h.NIGHT if qact else h.PAPER, h.FONT)
		h.pieces[str(qi[0]) + "_bot"] = Rect2(qbx, qby, qbw, 48)
		qbx += qbw + 8.0

	var right := W - 20.0
	h.btn("story", "CONTINUE" if resume else "START STORY", right - 248, H - 76, 248, 56, true, 24)
	h.btn("free", "FREE ROAM", right - 426, H - 76, 166, 56, false, 20)
	h.btn("lobby_missions", mission_label, right - 672, H - 76, 234, 56, false, 16)

func _draw_lock_icon(h, cx: float, cy: float, col: Color):
	# Crisp vector padlock (shackle + body + keyhole)
	h.draw_arc(Vector2(cx, cy - 4.0), 5.0, PI, TAU, 12, col, 2.0, true)
	h.draw_rect(Rect2(cx - 7.0, cy - 3.0, 14.0, 11.0), col, true)
	h.draw_circle(Vector2(cx, cy + 2.0), 1.8, Color("09121c"))

func _draw_rail_icon(h, kind: String, cx: float, cy: float, col: Color):
	match kind:
		"dress":
			# T-shirt / outfit silhouette
			h.draw_colored_polygon(PackedVector2Array([
				Vector2(cx - 5, cy - 9), Vector2(cx + 5, cy - 9),
				Vector2(cx + 11, cy - 4), Vector2(cx + 8, cy + 1),
				Vector2(cx + 6, cy - 1), Vector2(cx + 6, cy + 9),
				Vector2(cx - 6, cy + 9), Vector2(cx - 6, cy - 1),
				Vector2(cx - 8, cy + 1), Vector2(cx - 11, cy - 4)
			]), col)
		"inventory":
			# Vault / tactical crate box
			h.draw_rect(Rect2(cx - 9, cy - 7, 18, 14), col, false, 2.0)
			h.draw_line(Vector2(cx - 9, cy - 1), Vector2(cx + 9, cy - 1), col, 2.0)
			h.draw_rect(Rect2(cx - 3, cy - 3, 6, 5), col, true)
		"weapons":
			# Sleek rifle / pistol silhouette
			h.draw_rect(Rect2(cx - 11, cy - 4, 21, 5), col, true)
			h.draw_rect(Rect2(cx - 5, cy + 1, 5, 7), col, true)
			h.draw_rect(Rect2(cx + 4, cy - 6, 5, 2), col, true)
		"vehicles":
			# Steering wheel / car icon
			h.draw_arc(Vector2(cx, cy), 9.0, 0.0, TAU, 18, col, 2.2, true)
			h.draw_circle(Vector2(cx, cy), 2.6, col)
			h.draw_line(Vector2(cx - 8, cy), Vector2(cx + 8, cy), col, 1.8)
			h.draw_line(Vector2(cx, cy), Vector2(cx, cy + 8), col, 1.8)
		"replay":
			# Film frame + play triangle
			h.draw_rect(Rect2(cx - 9, cy - 7, 18, 14), col, false, 1.8)
			h.draw_colored_polygon(PackedVector2Array([
				Vector2(cx - 3, cy - 4), Vector2(cx + 5, cy), Vector2(cx - 3, cy + 4)
			]), col)
		"crew":
			# Squad silhouettes
			h.draw_circle(Vector2(cx - 4, cy - 5), 3.6, col)
			h.draw_rect(Rect2(cx - 9, cy, 10, 7), col, true)
			h.draw_circle(Vector2(cx + 5, cy - 4), 3.0, col)
			h.draw_rect(Rect2(cx + 2, cy + 1, 7, 6), col, true)
		"guide":
			# Open journal book
			h.draw_rect(Rect2(cx - 10, cy - 7, 9, 14), col, false, 1.8)
			h.draw_rect(Rect2(cx + 1, cy - 7, 9, 14), col, false, 1.8)
			h.draw_line(Vector2(cx - 7, cy - 3), Vector2(cx - 3, cy - 3), col, 1.4)
			h.draw_line(Vector2(cx + 3, cy - 3), Vector2(cx + 7, cy - 3), col, 1.4)
		_:
			h.draw_circle(Vector2(cx, cy), 6.0, col)

func _draw_drawer(h):
	var W: float = h.W; var H: float = h.H
	var dw := minf(680.0, W * 0.62)
	var dh := H - 188.0
	var dx := W - dw - 20.0; var dy := 78.0
	h.panel(dx, dy, dw, dh, Color(0.03, 0.08, 0.14, 0.96), 14, Color(0.32, 0.92, 0.84, 0.62))
	h.btn("lobby_drawer_close", "✕", dx + dw - 46, dy + 10, 34, 32, false, 15)
	match drawer:
		"dress": _draw_dress_drawer(h, dx, dy, dw, dh)
		"inventory": _draw_inventory_drawer(h, dx, dy, dw, dh)
		"weapons": _draw_weapons_drawer(h, dx, dy, dw, dh)
		"vehicles": _draw_vehicles_drawer(h, dx, dy, dw, dh)
		"replay": _draw_replay_drawer(h, dx, dy, dw, dh)
		"guide": guide.draw(h, dx, dy, dw, dh)
		"profile": _draw_profile_drawer(h, dx, dy, dw, dh)

func _draw_profile_drawer(h, dx: float, dy: float, dw: float, _dh: float):
	var g = h.g
	var prof: Dictionary = _profile_data(g)
	var pid: int = clampi(int(g.player.identity), 0, 11)
	var cur_name: String = str(prof.get("name", ""))
	if cur_name.is_empty(): cur_name = g.CP.NAMES[pid]
	var av: int = int(prof.get("avatar", pid))
	if av<0:av=pid
	var ban_i: int = clampi(int(prof.get("banner", 0)), 0, PROFILE_BANNERS.size() - 1)
	var ban: Dictionary = PROFILE_BANNERS[ban_i]
	var renames: int = int(prof.get("renames", 0))
	var fee_txt := "1ST RENAME FREE!" if renames == 0 else "RENAME FEE: 50 LB"

	h.txt("PLAYER PROFILE  /  DP, BANNER & NAME", dx + 18, dy + 26, 17, h.SUN, h.ITALIC)
	# Live Profile Banner Preview
	h.panel(dx + 18, dy + 46, dw - 36, 74, ban.bg, 10, ban.edge)
	h.portrait(pid if av < 0 else av, Rect2(dx + 28, dy + 54, 58, 58))
	if av >= 12:
		h.panel(dx + 28, dy + 96, 58, 16, Color("b91c1ce6"), 3)
		h.txt("BOSS #%02d" % (av - 11), dx + 57, dy + 105, 9, Color("ffffff"), h.FONT, 1)
	h.txt(cur_name, dx + 98, dy + 72, 20, h.PAPER, h.bn, 0, dw-124)
	h.txt("BANNER: %s  •  %s" % [str(ban.name), fee_txt], dx + 98, dy + 98, 11, h.SUN, h.FONT)

	h.txt("CHANGE NAME  •  "+fee_txt,dx+18,dy+140,12,h.SEA,h.FONT)
	if is_instance_valid(name_edit):
		name_edit.position=Vector2(dx+18,dy+159)
		name_edit.size=Vector2(dw-170,48)
	h.btn("lobby_prof_save","SAVE NAME",dx+dw-142,dy+159,124,48,true,16)

	if av>=12:h.btn("lobby_prof_photo","CHOOSE LOCAL PHOTO  •  ULC_%02d"%(av-11),dx+18,dy+211,dw-36,26,false,13)
	# Avatar / DP Selector (29 total: 12 Blue Heroes + 17 Red Villains/Bosses/Gangs)
	h.txt("AVATAR / DP  (12 HEROES + 17 VILLAINS/BOSSES = 29)", dx + 18, dy + 246, 12, h.SEA, h.FONT)
	var av_lbl: String = ("HERO: " + str(g.CP.NAMES[pid if av<0 else av])) if av < 12 else ("VILLAIN/BOSS #%02d (ULC_%02d)" % [av - 11, av - 11])
	h.btn("lobby_prof_av_prev", "‹ PREV DP", dx + 18, dy + 262, 116, 38, false, 12)
	h.panel(dx + 142, dy + 262, dw - 284, 38, Color("0d1c28"), 8, Color("38bdf866"))
	h.txt("%d / 29  •  %s" % [posmod(av, 29) + 1, av_lbl], dx + dw * 0.5, dy + 282, 12, h.PAPER, h.FONT, 1)
	h.btn("lobby_prof_av_next", "NEXT DP ›", dx + dw - 134, dy + 262, 116, 38, false, 12)

	# Banner Selector (8 stylish banners)
	h.txt("PROFILE BANNER (8 STYLES)", dx + 18, dy + 322, 12, h.SEA, h.FONT)
	var bw := (dw - 54.0) / 4.0
	for bi in PROFILE_BANNERS.size():
		var col := bi % 4
		var row := int(bi / 4)
		var bspec: Dictionary = PROFILE_BANNERS[bi]
		var bx := dx + 18.0 + float(col) * (bw + 6.0)
		var by := dy + 338.0 + float(row) * 44.0
		h.panel(bx, by, bw, 38, bspec.bg, 7, Color("fef08a") if bi == ban_i else bspec.edge)
		h.txt(str(bspec.name), bx + bw * 0.5, by + 20, 10, h.PAPER, h.FONT, 1)
		h.pieces["lobby_prof_ban_" + str(bi)] = Rect2(bx, by, bw, 38)

func _draw_dress_drawer(h, dx: float, dy: float, dw: float, dh: float):
	var g = h.g
	var mr = g.get("modular_rig_v")
	# Subtle "Drag to turn" hint below the live 3D character on the left
	h.txt("⟲ Drag to turn character", 36, h.H - 118, 12, Color(0.92, 0.96, 1.0, 0.78), h.FONT)
	h.txt("OUTFITS & WARDROBE  /  210 ITEMS", dx + 18, dy + 25, 17, h.SUN, h.ITALIC)
	var buffs: Dictionary = mr.total_buffs() if mr != null else {"hp_bonus":0,"speed_bonus":0,"auras":[]}
	h.txt("BUFF: +%d HP • +%d SPD • AURA: %d" % [int(buffs.hp_bonus), int(buffs.speed_bonus), (buffs.auras as Array).size()], dx + 18, dy + 46, 11, h.SEA, h.FONT)
	if mr == null: return

	# Vertical Category Icon Rail (Outfits/Body, Cap, Glasses, Pants, Shoes, Hair — matches reference screenshot)
	var rail_x := dx + 14.0
	var rail_y := dy + 64.0
	var rail_w := 56.0
	var rail_h := dh - 84.0
	h.panel(rail_x, rail_y, rail_w, rail_h, Color("121629e8"), 24, Color("a855f788"))
	var slots := [
		["BODY", "👕", "Tops"],
		["PANTS", "👖", "Pants"],
		["SHOES", "👟", "Shoes"],
		["CAP", "🧢", "Cap"],
		["GLASSES", "🕶", "Glass"],
		["HAIR", "💈", "Hair"],
	]
	var slot_h := minf(56.0, (rail_h - 16.0) / float(slots.size()))
	for i in slots.size():
		var sl: Array = slots[i]
		var sid := str(sl[0])
		var sy := rail_y + 8.0 + float(i) * slot_h
		var active: bool = (mr.active_slot == sid)
		if active:
			h.panel(rail_x + 5.0, sy + 2.0, rail_w - 10.0, slot_h - 6.0, Color("7c3aed"), 16, Color("e9d5ff"))
		h.txt(str(sl[1]), rail_x + rail_w * 0.5, sy + slot_h * 0.36, 16, Color("ffffff"), h.FONT, 1)
		h.txt(str(sl[2]), rail_x + rail_w * 0.5, sy + slot_h * 0.72, 9, Color("ffffff") if active else Color("cbd5e1"), h.FONT, 1)
		h.pieces["lobby_dslot_" + sid] = Rect2(rail_x + 4.0, sy, rail_w - 8.0, slot_h - 4.0)

	# Right Side: 3-Column Visual Outfit Card Grid
	var gx := dx + 82.0
	var gw := dw - 98.0
	var gy := dy + 64.0
	if mr.active_slot == "HAIR":
		var pid: int = clampi(int(g.player.identity), 0, 11)
		var cur_style: String = str(g.salon_j.hair_style(pid)) if g.get("salon_j") != null else "classic"
		var styles: Array = g.salon_j.STYLES if g.get("salon_j") != null else []
		var cw := (gw - 16.0) / 3.0
		var ch := 118.0
		for i in mini(styles.size(), 6):
			var st: Dictionary = styles[i]
			var sx := gx + float(i % 3) * (cw + 8.0)
			var sy := gy + float(int(i / 3)) * (ch + 10.0)
			var active := str(st.id) == cur_style
			h.panel(sx, sy, cw, ch, Color("1e1b4b") if active else Color("111b2a"), 11, Color("c084fc") if active else Color("334155aa"))
			h.draw_circle(Vector2(sx + cw * 0.5, sy + 36.0), 20.0, Color("d8a47f"))
			h.draw_arc(Vector2(sx + cw * 0.5, sy + 30.0), 20.0, PI, TAU, 20, Color("1e293b"), 7.0, true)
			h.txt(str(st.name), sx + cw * 0.5, sy + 72.0, 12, h.PAPER, h.FONT, 1, cw - 12.0)
			h.txt("ACTIVE" if active else ("TK %d" % int(st.price)), sx + cw * 0.5, sy + 96.0, 11, Color("a855f7") if active else h.SUN, h.FONT, 1)
			h.pieces["lobby_hair_" + str(st.id)] = Rect2(sx, sy, cw, ch)
	else:
		var list: Array = mr.by_slot(mr.active_slot)
		var per_page := 6
		var pages := maxi(1, int(ceil(float(list.size()) / float(per_page))))
		dress_page = posmod(dress_page, pages)
		var eq_id: String = mr.equipped_id(mr.active_slot)
		var cw := (gw - 16.0) / 3.0
		var ch := minf(152.0, (dh - 134.0) * 0.5)
		for row_i in per_page:
			var idx := dress_page * per_page + row_i
			if idx >= list.size(): break
			var it: Dictionary = list[idx]
			var iid := str(it.id)
			var owned: bool = mr.is_owned(iid)
			var eq := (eq_id == iid)
			var tc := _tier_color(str(it.tier))
			var col_i := row_i % 3
			var r_i := int(row_i / 3)
			var cx := gx + float(col_i) * (cw + 8.0)
			var cy := gy + float(r_i) * (ch + 8.0)
			var item_col: Color = Color(str(it.color)) if str(it.color) != "000000" else Color("475569")
			h.panel(cx, cy, cw, ch, Color("1a2438") if eq else Color("0d1624"), 11, Color("a855f7") if eq else tc)
			# Mini Full-Body Outfit Preview Silhouette inside each card
			var mx := cx + cw * 0.5
			var my := cy + 16.0
			h.draw_circle(Vector2(mx, my + 12.0), 8.5, Color("d8a47f"))
			if mr.active_slot == "CAP":
				h.draw_rect(Rect2(mx - 10.0, my + 2.0, 20.0, 6.0), item_col, true)
			elif mr.active_slot == "GLASSES":
				h.draw_rect(Rect2(mx - 8.0, my + 10.0, 16.0, 4.0), item_col, true)
			var top_c: Color = item_col if mr.active_slot == "BODY" else Color("334155")
			var pant_c: Color = item_col if mr.active_slot == "PANTS" else Color("1e293b")
			var shoe_c: Color = item_col if mr.active_slot == "SHOES" else Color("e2e8f0")
			h.draw_rect(Rect2(mx - 12.0, my + 22.0, 24.0, 26.0), top_c, true)
			h.draw_rect(Rect2(mx - 10.0, my + 49.0, 8.5, 24.0), pant_c, true)
			h.draw_rect(Rect2(mx + 1.5, my + 49.0, 8.5, 24.0), pant_c, true)
			h.draw_rect(Rect2(mx - 11.0, my + 74.0, 9.5, 5.0), shoe_c, true)
			h.draw_rect(Rect2(mx + 1.5, my + 74.0, 9.5, 5.0), shoe_c, true)
			if not owned:
				_draw_lock_icon(h, cx + cw - 16.0, cy + 16.0, Color("94a3b8"))
			h.txt(str(it.name), mx, cy + ch - 42.0, 11, tc if owned else h.PAPER, h.FONT, 1, cw - 10.0)
			if owned:
				h.btn("lobby_deq_" + iid, "EQUIPPED" if eq else "EQUIP", cx + 8.0, cy + ch - 30.0, cw - 16.0, 24.0, eq, 10)
			else:
				h.btn("lobby_dbuy_" + iid, "%s %d" % [str(it.curr), int(it.price)], cx + 8.0, cy + ch - 30.0, cw - 16.0, 24.0, true, 10)
		var py := dy + dh - 44.0
		h.btn("lobby_dp_prev", "‹ PREV", gx, py, 86, 30, false, 11)
		h.txt("PAGE %d / %d" % [dress_page + 1, pages], gx + gw * 0.5, py + 15, 11, h.SEA, h.FONT, 1)
		h.btn("lobby_dp_next", "NEXT ›", gx + gw - 86, py, 86, 30, false, 11)

func _draw_inventory_drawer(h, dx: float, dy: float, dw: float, _dh: float):
	var g = h.g
	h.txt("INVENTORY  /  BAG & LOADOUT", dx + 18, dy + 26, 19, h.SUN, h.ITALIC)
	var lb_bal := int(g.economy_j.lb_balance()) if g.get("economy_j") != null else 0
	var armor_v := clampi(int(g.services11.read_flag("player_armor", 0)), 0, 100) if g.get("services11") != null else 0
	var med_c := int(g.events_login_v.item_count("medicine")) if g.get("events_login_v") != null else 0
	var vac_c := int(g.events_login_v.item_count("vaccine")) if g.get("events_login_v") != null else 0
	var fruit_c := int(g.inventory.get("fruit", 0))
	var cw := (dw - 48.0) / 3.0
	var tiles := [
		["TAKA", "%d TK" % int(g.coins), h.SUN], ["LEGACY BOND", "%d LB" % lb_bal, h.SEA],
		["ARMOR", "%d%%" % armor_v, Color("60a5fa")], ["MEDICINE", "× %d" % med_c, Color("4ade80")],
		["VACCINE", "× %d" % vac_c, Color("2dd4bf")], ["FRUIT", "× %d" % fruit_c, Color("fb923c")]
	]
	for i in tiles.size():
		var tx := dx + 18.0 + float(i % 3) * (cw + 6.0)
		var ty := dy + 56.0 + float(int(i / 3)) * 58.0
		var tile: Array = tiles[i]
		h.panel(tx, ty, cw, 50, Color("0f2233"), 9, Color(tile[2].r, tile[2].g, tile[2].b, 0.50))
		h.txt(str(tile[0]), tx + cw * 0.5, ty + 16, 10, h.SKY, h.FONT, 1)
		h.txt(str(tile[1]), tx + cw * 0.5, ty + 35, 16, tile[2], h.FONT, 1)

	h.txt("UNLOCKED COLLECTION & EQUIPPED GEAR", dx + 18, dy + 184, 13, h.SEA, h.FONT)
	var w_own := 0; var w_tot := 34
	if g.get("arsenal_w") != null:
		w_tot = g.arsenal_w.WEAPONS.size()
		for wp in g.arsenal_w.WEAPONS:
			if g.arsenal_w.is_owned(str(wp.id)): w_own += 1
	var v_own := 0; var v_tot := 126
	if g.get("vehicle_rig_v") != null:
		g.vehicle_rig_v._build_catalog()
		v_tot = g.vehicle_rig_v.CATALOG.size()
		for vh in g.vehicle_rig_v.CATALOG:
			if g.vehicle_rig_v.is_owned(str(vh.id)): v_own += 1
	var d_own := 0; var d_tot := 210
	if g.get("modular_rig_v") != null:
		var dress_items: Array = g.modular_rig_v.all_items()
		d_tot = dress_items.size()
		for dr in dress_items:
			if g.modular_rig_v.is_owned(str(dr.id)): d_own += 1
	var sum_w := (dw - 48.0) / 3.0
	var sums := [
		["WEAPONS", "%d / %d" % [w_own, w_tot], w_own < w_tot],
		["GARAGE",  "%d / %d" % [v_own, v_tot], v_own < v_tot],
		["DRESSES", "%d / %d" % [d_own, d_tot], d_own < d_tot],
	]
	for si in sums.size():
		var sx := dx + 18.0 + float(si) * (sum_w + 6.0)
		var sy := dy + 200.0
		var sm: Array = sums[si]
		h.panel(sx, sy, sum_w, 34, Color("0c1c2c"), 7, Color("4ade8066") if not bool(sm[2]) else Color("f59e0b66"))
		if bool(sm[2]):
			_draw_lock_icon(h, sx + 16.0, sy + 17.0, Color("f59e0b"))
		h.txt("%s: %s" % [str(sm[0]), str(sm[1])], sx + 30.0, sy + 21.0, 11, h.PAPER, h.FONT)
	if g.get("modular_rig_v") != null:
		var mr = g.modular_rig_v
		for si in mr.SLOTS.size():
			var sl := str(mr.SLOTS[si])
			var it: Dictionary = mr.spec(mr.equipped_id(sl))
			var py := dy + 240.0 + float(si) * 21.0
			h.panel(dx + 18, py, dw - 36, 19, Color("0a1926"), 5)
			h.txt("✓ %s: %s [%s]" % [sl, str(it.get("name", "Default")), str(it.get("tier", "COMMON"))], dx + 26, py + 13, 11, _tier_color(str(it.get("tier", "COMMON"))), h.FONT, 0, dw - 56)

	var bw := (dw - 44.0) * 0.5
	h.btn("lobby_use_med", "USE MEDICINE (×%d)" % med_c, dx + 18, dy + 348, bw, 38, med_c > 0, 12)
	h.btn("lobby_use_vac", "USE VACCINE (×%d)" % vac_c, dx + 26 + bw, dy + 348, bw, 38, vac_c > 0, 12)
	h.btn("lobby_open_armor", "ARMOR & PHARMACY", dx + 18, dy + 394, bw, 38, false, 12)
	h.btn("lobby_open_lb", "LEGACY BOND STORE", dx + 26 + bw, dy + 394, bw, 38, false, 12)

func _draw_weapons_drawer(h, dx: float, dy: float, dw: float, dh: float):
	var g = h.g
	var aw = g.get("arsenal_w")
	h.txt("WEAPONS  /  34 MODELS (INC. MARKSMAN & SCOPE)", dx + 18, dy + 25, 18, h.SUN, h.ITALIC)
	if aw == null: return
	var cats: Array = aw.CATEGORIES
	var active_cat: String = aw.active_category()
	var gap := 4.0
	var cw := (dw - 36.0 - gap * float(cats.size() - 1)) / float(cats.size())
	for i in cats.size():
		var c := str(cats[i])
		h.btn("lobby_wcat_" + c, c, dx + 18.0 + float(i) * (cw + gap), dy + 50, cw, 30, c == active_cat, 10)

	var list: Array = aw.by_category(active_cat)
	var per_page := 2
	var pages := maxi(1, int(ceil(float(list.size()) / float(per_page))))
	weapon_page = posmod(weapon_page, pages)
	var eq_id: String = aw.equipped_id(active_cat)
	# 360-degree interactive weapon preview stage
	guide._draw_weapon_preview(h, dx + 18, dy + 86, dw - 140, 74.0, active_cat, h.ui_t * 0.75 + preview_yaw)
	h.btn("lobby_prev_rot_l", "⟲ 360°", dx + dw - 114, dy + 86, 96, 34, false, 11)
	h.btn("lobby_prev_rot_r", "360° ⟳", dx + dw - 114, dy + 126, 96, 34, false, 11)
	for row_i in per_page:
		var idx := weapon_page * per_page + row_i
		if idx >= list.size(): break
		var wp: Dictionary = list[idx]
		var wid := str(wp.id)
		var owned: bool = aw.is_owned(wid)
		var eq := (eq_id == wid)
		var tc := _tier_color(str(wp.get("tier", "COMMON")))
		var cy := dy + 170.0 + float(row_i) * 116.0
		var unlocked_card: bool = owned or (active_cat == "TACTICAL" and aw.throwable_count(wid) > 0)
		var card_bg: Color = Color("102436") if eq else (Color("091724") if unlocked_card else Color("060d14"))
		var card_edge: Color = tc if eq else (Color(tc.r, tc.g, tc.b, 0.55) if unlocked_card else Color("47556988"))
		h.panel(dx + 18, cy, dw - 36, 108, card_bg, 10, card_edge)
		var sc_tag := "  •  SCOPE %.0f×" % float(wp.scope_zoom) if float(wp.scope_zoom) >= 2.0 else ""
		var title_x := dx + 30.0
		if not unlocked_card:
			_draw_lock_icon(h, dx + 34.0, cy + 20.0, Color("94a3b8"))
			title_x = dx + 50.0
		var status_tag := "  [UNLOCKED]" if unlocked_card else "  [LOCKED]"
		h.txt("%s  [%s]%s%s" % [str(wp.name), str(wp.get("tier", "COMMON")), sc_tag, status_tag], title_x, cy + 18, 14, tc if unlocked_card else Color("94a3b8"), h.FONT, 0, dw - 210)
		h.txt(str(wp.desc_bn), dx + 30, cy + 36, 11, h.SKY if unlocked_card else Color("64748b"), h.bn, 0, dw - 196)
		var bw := dw - 245.0
		var stats := [["DMG", float(wp.damage), 100.0, Color("ef4444")], ["RNG", float(wp.range_m), 520.0, Color("38bdf8")], ["ACC", float(wp.accuracy), 100.0, Color("4ade80")]]
		for si in stats.size():
			var st: Array = stats[si]
			var sy := cy + 54.0 + float(si) * 16.0
			h.txt(str(st[0]), dx + 30, sy + 4, 10, h.SKY if unlocked_card else Color("64748b"), h.FONT)
			h.rect(dx + 64, sy, bw - 34.0, 8, Color("142736"))
			var bar_col: Color = st[3] if unlocked_card else Color("475569")
			h.rect(dx + 64, sy, maxf(4.0, (bw - 34.0) * clampf(float(st[1]) / float(st[2]), 0.0, 1.0)), 8, bar_col)
			h.txt("%d" % roundi(float(st[1])), dx + 68 + bw - 30.0 + 26.0, sy + 4, 10, h.PAPER if unlocked_card else Color("94a3b8"), h.FONT, 2)
		var ax := dx + dw - 160.0
		if active_cat == "TACTICAL":
			h.btn("lobby_wuse_" + wid, "TEST (×%d)" % aw.throwable_count(wid), ax, cy + 14, 130, 34, true, 11)
			h.btn("lobby_wbuy_" + wid, "REFILL +2 • TK %d" % int(wp.price_tk), ax, cy + 56, 130, 34, false, 10)
		elif owned:
			h.btn("lobby_weq_" + wid, "EQUIPPED" if eq else "EQUIP", ax, cy + 14, 130, 34, eq, 12)
			if active_cat in ["SNIPER", "MARKSMAN"]:
				h.btn("lobby_scope_test", "◎ TEST SCOPE", ax, cy + 56, 130, 34, true, 11)
		else:
			h.btn("lobby_wbuy_" + wid, "UNLOCK • TK %d" % int(wp.price_tk), ax, cy + 32, 130, 38, false, 11)

	var py := dy + dh - 48.0
	h.btn("lobby_wp_prev", "‹ PREV", dx + 18, py, 86, 32, false, 12)
	h.txt("PAGE %d / %d" % [weapon_page + 1, pages], dx + dw * 0.5, py + 16, 12, h.SEA, h.FONT, 1)
	h.btn("lobby_wp_next", "NEXT ›", dx + dw - 104, py, 86, 32, false, 12)

func _draw_vehicles_drawer(h, dx: float, dy: float, dw: float, dh: float):
	var g = h.g
	var vr = g.get("vehicle_rig_v")
	h.txt("VEHICLES & WORKSHOP  /  126 MODELS (7 AREAS × 18)", dx + 18, dy + 25, 17, h.SUN, h.ITALIC)
	if vr == null: return
	h.btn("lobby_vmode_list", "SHOWROOM (126)", dx + 18, dy + 48, 150, 30, vehicle_mode == "list", 11)
	h.btn("lobby_vmode_ws", "WORKSHOP / PARTS", dx + 176, dy + 48, 160, 30, vehicle_mode == "workshop", 11)

	if vehicle_mode == "list":
		var types: Array = vr.TYPES
		var tw := (dw - 36.0 - 15.0) / 4.0
		for i in types.size():
			var tp := str(types[i])
			h.btn("lobby_vtype_" + tp, tp, dx + 18.0 + float(i) * (tw + 5.0), dy + 86, tw, 28, vr.active_type == tp, 11)
		var list: Array = vr.by_type(vr.active_type)
		var per_page := 3
		var pages := maxi(1, int(ceil(float(list.size()) / float(per_page))))
		vehicle_page = posmod(vehicle_page, pages)
		# Showroom 360-degree interactive vehicle stage (sleek spotlight + blue Get in Car pill)
		guide._draw_vehicle_preview(h, dx + 18, dy + 120, dw - 140, 82.0, vr.active_type, h.ui_t * 0.7 + preview_yaw, Color("38bdf8"))
		h.btn("lobby_prev_rot_l", "⟲ 360°", dx + dw - 114, dy + 120, 96, 36, false, 11)
		h.btn("lobby_prev_rot_r", "360° ⟳", dx + dw - 114, dy + 162, 96, 36, false, 11)
		for row_i in per_page:
			var idx := vehicle_page * per_page + row_i
			if idx >= list.size(): break
			var v: Dictionary = list[idx]
			var vid := str(v.id)
			var owned: bool = vr.is_owned(vid)
			var sel: bool = (str(vr.selected_vehicle_id) == vid)
			var tc := _tier_color(str(v.tier))
			var cy := dy + 210.0 + float(row_i) * 70.0
			var vbg: Color = Color("102436") if sel else (Color("0a1826") if owned else Color("060d14"))
			var vedge: Color = Color("3b82f6") if sel else (tc if owned else Color("47556988"))
			h.panel(dx + 18, cy, dw - 36, 62, vbg, 10, vedge)
			var vx_txt := dx + 30.0
			if not owned:
				_draw_lock_icon(h, dx + 34.0, cy + 23.0, Color("94a3b8"))
				vx_txt = dx + 50.0
			var vstat := " [UNLOCKED]" if owned else " [LOCKED]"
			h.txt("%s [%s • %s]%s" % [str(v.name), str(v.tier), str(v.zone), vstat], vx_txt, cy + 19, 13, tc if owned else Color("94a3b8"), h.FONT, 0, dw - 220)
			var aura := " • ✨" + str(v.aura) if not str(v.aura).is_empty() else ""
			h.txt("~%d KM/H • BOOST ×%.2f%s" % [int(v.top_kmh), float(v.boost), aura], vx_txt, cy + 41, 11, h.PAPER if owned else Color("64748b"), h.FONT, 0, dw - 220)
			var ax := dx + dw - 160.0
			if owned:
				# Sleek blue "Get in / Selected" pill button matching showroom screenshot
				h.panel(ax, cy + 14, 132, 34, Color("2563eb") if not sel else Color("0ea5e9"), 16, Color("93c5fd"))
				h.txt("🚗 READY" if sel else "🚗 GET IN", ax + 66, cy + 31, 12, Color("ffffff"), h.FONT, 1)
				h.pieces["lobby_vsel_" + vid] = Rect2(ax, cy + 14, 132, 34)
			else:
				h.btn("lobby_vbuy_" + vid, "BUY %s %d" % [str(v.curr), int(v.price)], ax, cy + 14, 132, 34, false, 11)
		var py := dy + dh - 48.0
		h.btn("lobby_vp_prev", "‹ PREV", dx + 18, py, 86, 32, false, 12)
		h.txt("PAGE %d / %d" % [vehicle_page + 1, pages], dx + dw * 0.5, py + 16, 12, h.SEA, h.FONT, 1)
		h.btn("lobby_vp_next", "NEXT ›", dx + dw - 104, py, 86, 32, false, 12)
	else:
		var vid: String = vr.selected_vehicle_id
		var v: Dictionary = vr.spec(vid)
		var ps: Dictionary = vr.parts_of(vid)
		h.txt("WORKSHOP: %s" % str(v.get("name", vid)), dx + 18, dy + 96, 16, h.SUN, h.FONT)
		# Repair buttons (Body, Tires/Puncture, Engine, Nitro)
		var rep_items := [
			["body",   "BODY %d%% (TK 200)" % roundi(float(ps.get("body_hp", 100.0)))],
			["tires",  ("PUNCTURE!" if bool(ps.get("tire_punctured", false)) else "TIRES %d%%") % roundi(float(ps.get("tires_hp", 100.0))) + " (TK 150)"],
			["engine", "ENGINE %d%% (TK 280)" % roundi(float(ps.get("engine_hp", 100.0)))],
			["nitro",  "NITRO %d%% (TK 120)" % roundi(float(ps.get("nitro_hp", 100.0)))]
		]
		var rw := (dw - 44.0) * 0.5
		for ri in rep_items.size():
			var pair: Array = rep_items[ri]
			h.btn("lobby_vrep_" + str(pair[0]), "REPAIR " + str(pair[1]), dx + 18.0 + float(ri % 2) * (rw + 8.0), dy + 114.0 + float(int(ri / 2)) * 42.0, rw, 36, false, 11)
		h.txt("PART-BY-PART UPGRADES (Lv 0-5)", dx + 18, dy + 214, 13, h.SEA, h.FONT)
		var ups: Dictionary = ps.get("upgrades", {})
		for ui in vr.UPGRADE_PARTS.size():
			var u: Dictionary = vr.UPGRADE_PARTS[ui]
			var lv := int(ups.get(str(u.id), 0))
			var cost := int(u.base_tk) * (lv + 1)
			var ux := dx + 18.0 + float(ui % 2) * (rw + 8.0)
			var uy := dy + 230.0 + float(int(ui / 2)) * 50.0
			var lbl := "%s  Lv %d/5%s" % [str(u.name), lv, " (MAX)" if lv >= 5 else " • TK %d" % cost]
			h.btn("lobby_vup_" + str(u.id), lbl, ux, uy, rw, 42, lv >= 5, 11)

func _draw_replay_drawer(h, dx: float, dy: float, dw: float, _dh: float):
	var g = h.g
	h.txt("REPLAY ARCHIVE  /  দেখা বা স্কিপ করা ক্লিপ", dx + 18, dy + 26, 18, h.SUN, h.bn)
	h.txt("যে ক্লিপগুলো এখনো দেখোনি সেগুলো এখানে দেখাবে না।", dx + 18, dy + 48, 12, h.SKY, h.bn, 0, dw - 76)
	var list: Array = g.watched_replays() if g.has_method("watched_replays") else []
	if list.is_empty():
		h.panel(dx + 18, dy + 86, dw - 36, 120, Color("0a1826"), 10, Color(0.32, 0.92, 0.84, 0.30))
		h.txt("এখনো কোনো ক্লিপ দেখা বা স্কিপ করা হয়নি।", dx + dw * 0.5, dy + 132, 16, h.PAPER, h.bn, 1)
		h.txt("স্টোরি মিশন বা ইন্ট্রো ক্লিপ দেখলে/স্কিপ করলে এখানে জমা হবে!", dx + dw * 0.5, dy + 162, 12, h.SEA, h.bn, 1)
		return
	for i in mini(list.size(), 7):
		var row: Dictionary = list[i]
		var ry := dy + 78.0 + float(i) * 48.0
		h.panel(dx + 18, ry, dw - 36, 42, Color("0c1e2e"), 8, Color("a78bfa88"))
		h.txt("▶  " + str(row.get("title", row.get("id", "Clip"))), dx + 30, ry + 21, 13, h.PAPER, h.bn, 0, dw - 160)
		h.btn("lobby_rplay_" + str(row.get("id", "")), "REPLAY", dx + dw - 122, ry + 6, 94, 30, true, 12)

func draw_sniper_scope(h):
	var g = h.g
	if g == null or g.get("arsenal_w") == null or not bool(g.arsenal_w.scope_active): return
	var W: float = h.W; var H: float = h.H; var C: Vector2 = h.C
	var rad := minf(W, H) * 0.41
	var zoom_v := float(g.arsenal_w.scope_zoom_level)
	h.rect(0, 0, W, C.y - rad, Color(0, 0, 0, 0.96))
	h.rect(0, C.y + rad, W, H - (C.y + rad), Color(0, 0, 0, 0.96))
	h.rect(0, C.y - rad, C.x - rad, rad * 2.0, Color(0, 0, 0, 0.96))
	h.rect(C.x + rad, C.y - rad, W - (C.x + rad), rad * 2.0, Color(0, 0, 0, 0.96))
	# Thick outer matte ring fills the 4 square corners outside the circular lens cleanly!
	h.draw_arc(C, rad + 95.0, 0, TAU, 80, Color(0, 0, 0, 0.96), 192.0, true)
	h.draw_arc(C, rad, 0, TAU, 72, Color("061018"), 20.0, true)
	h.draw_arc(C, rad - 8.0, 0, TAU, 72, Color("38bdf8"), 2.2, true)
	h.draw_line(Vector2(C.x - rad + 16, C.y), Vector2(C.x + rad - 16, C.y), Color(0.25, 0.95, 0.85, 0.85), 1.5)
	h.draw_line(Vector2(C.x, C.y - rad + 16), Vector2(C.x, C.y + rad - 16), Color(0.25, 0.95, 0.85, 0.85), 1.5)
	for i in range(-4, 5):
		if i == 0: continue
		var d := float(i) * 32.0
		h.draw_line(Vector2(C.x + d, C.y - 6), Vector2(C.x + d, C.y + 6), Color("38bdf8"), 1.3)
		h.draw_line(Vector2(C.x - 6, C.y + d), Vector2(C.x + 6, C.y + d), Color("38bdf8"), 1.3)
	h.draw_circle(C, 4.0, Color("ef4444"))
	h.panel(C.x - 118, 22, 236, 40, Color(0.03, 0.08, 0.14, 0.88), 8, Color("38bdf8"))
	h.txt("OPTICAL SCOPE  •  %.1f× ZOOM" % zoom_v, C.x, 42, 15, h.SUN, h.FONT, 1)
	h.btn("scope_zoom_h", "CYCLE ZOOM (%.0f×)" % zoom_v, C.x - 170, H - 64, 162, 44, false, 14)
	h.btn("scope_exit_h", "EXIT SCOPE", C.x + 8, H - 64, 162, 44, true, 14)

func handle_command(h, k: String) -> bool:
	if k.begins_with("guide_"): return guide.handle_command(h, k)
	if not k.begins_with("lobby_"): return false
	if k.ends_with("_bot"): k = k.substr(0, k.length() - 4)
	var g = h.g
	if k == "lobby_bg": cycle_bg_mode(h); return true
	if k == "lobby_drawer_close": drawer = ""; return true
	if k == "lobby_prev_rot_l": preview_yaw -= 0.65; return true
	if k == "lobby_prev_rot_r": preview_yaw += 0.65; return true
	if k == "lobby_profile":
		drawer = "" if drawer == "profile" else "profile"
		if drawer=="profile":
			if not is_instance_valid(name_edit):
				name_edit=LineEdit.new()
				name_edit.max_length=20
				name_edit.placeholder_text="Type your name"
				name_edit.virtual_keyboard_enabled=true
				name_edit.add_theme_font_override("font",h.bn)
				name_edit.add_theme_font_size_override("font_size",20)
				h.add_child(name_edit)
			name_edit.text=str(_profile_data(g).get("name",""))
			name_edit.show()
		return true
	if k == "lobby_prof_av_prev" or k == "lobby_prof_av_next":
		var prof := _profile_data(g)
		var cur_av: int = int(prof.get("avatar", clampi(int(g.player.identity), 0, 11)))
		if cur_av<0:cur_av=int(g.player.identity)
		prof["avatar"] = posmod(cur_av + (1 if k == "lobby_prof_av_next" else -1), 29)
		_save_profile(g, prof)
		return true
	if k.begins_with("lobby_prof_ban_"):
		var bi := int(k.substr(15))
		var prof := _profile_data(g)
		prof["banner"] = clampi(bi, 0, PROFILE_BANNERS.size() - 1)
		_save_profile(g, prof)
		return true
	if k=="lobby_prof_photo":
		h.choose_cast_photo(int(_profile_data(g).get("avatar",-1)))
		return true
	if k=="lobby_prof_save" and is_instance_valid(name_edit):
		var proposed:=name_edit.text.strip_edges()
		var prof:=_profile_data(g)
		name_edit.release_focus()
		if proposed.is_empty() or proposed==str(prof.get("name","")):return true
		var renames:=int(prof.get("renames",0))
		if renames>0 and (g.economy_j==null or not g.economy_j.spend_lb(50,"profile_rename")):
			g.toast("নাম বদলাতে ৫০ LB লাগবে!")
			return true
		prof["name"]=proposed
		prof["renames"]=renames+1
		_save_profile(g,prof)
		g.toast("নাম সেভ হয়েছে")
		return true
	if k in ["lobby_dress", "lobby_inv", "lobby_weapons", "lobby_vehicles", "lobby_replay", "lobby_guide"]:
		var map := {"lobby_dress":"dress","lobby_inv":"inventory","lobby_weapons":"weapons","lobby_vehicles":"vehicles","lobby_replay":"replay","lobby_guide":"guide"}
		var target := str(map[k])
		drawer = "" if drawer == target else target
		return true
	# Dress Up Part-by-Part
	if k.begins_with("lobby_dslot_") and g.get("modular_rig_v") != null:
		g.modular_rig_v.active_slot = k.substr(12); dress_page = 0; return true
	if k == "lobby_dp_prev": dress_page -= 1; return true
	if k == "lobby_dp_next": dress_page += 1; return true
	if k.begins_with("lobby_deq_") and g.get("modular_rig_v") != null:
		g.modular_rig_v.equip_part(k.substr(10)); g.save(); return true
	if k.begins_with("lobby_dbuy_") and g.get("modular_rig_v") != null:
		var dr: Dictionary = g.modular_rig_v.buy_part(k.substr(11))
		if not bool(dr.get("ok", false)): g.toast(str(dr.get("reason", "Failed")))
		else: g.save()
		return true
	# Weapons
	if k.begins_with("lobby_wcat_") and g.get("arsenal_w") != null:
		g.arsenal_w.select_category(k.substr(11)); weapon_page = 0; return true
	if k == "lobby_wp_prev": weapon_page -= 1; return true
	if k == "lobby_wp_next": weapon_page += 1; return true
	if k.begins_with("lobby_weq_") and g.get("arsenal_w") != null:
		g.arsenal_w.equip(k.substr(10)); g.save(); return true
	if k.begins_with("lobby_wbuy_") and g.get("arsenal_w") != null:
		var wr: Dictionary = g.arsenal_w.buy(k.substr(11))
		if not bool(wr.get("ok", false)): g.toast(str(wr.get("reason", "Purchase failed")))
		else: g.save()
		return true
	if k.begins_with("lobby_wuse_") and g.get("arsenal_w") != null:
		var wu: Dictionary = g.arsenal_w.use_throwable(k.substr(11))
		if not bool(wu.get("ok", false)): g.toast(str(wu.get("reason", "No ammo")))
		else: g.save()
		return true
	if k == "lobby_scope_test" and g.get("arsenal_w") != null:
		g.arsenal_w.toggle_scope(true); return true
	# Vehicles & Workshop
	if k == "lobby_vmode_list": vehicle_mode = "list"; return true
	if k == "lobby_vmode_ws": vehicle_mode = "workshop"; return true
	if k.begins_with("lobby_vtype_") and g.get("vehicle_rig_v") != null:
		g.vehicle_rig_v.active_type = k.substr(12); vehicle_page = 0; return true
	if k == "lobby_vp_prev": vehicle_page -= 1; return true
	if k == "lobby_vp_next": vehicle_page += 1; return true
	if k.begins_with("lobby_vsel_") and g.get("vehicle_rig_v") != null:
		g.vehicle_rig_v.equip_vehicle(k.substr(11)); g.save(); return true
	if k.begins_with("lobby_vbuy_") and g.get("vehicle_rig_v") != null:
		var vr_r: Dictionary = g.vehicle_rig_v.buy_vehicle(k.substr(11))
		if not bool(vr_r.get("ok", false)): g.toast(str(vr_r.get("reason", "Failed")))
		else: g.save()
		return true
	if k.begins_with("lobby_vrep_") and g.get("vehicle_rig_v") != null:
		var rep_r: Dictionary = g.vehicle_rig_v.repair_part(g.vehicle_rig_v.selected_vehicle_id, k.substr(11))
		if not bool(rep_r.get("ok", false)): g.toast(str(rep_r.get("reason", "Repair failed")))
		else: g.save()
		return true
	if k.begins_with("lobby_vup_") and g.get("vehicle_rig_v") != null:
		var up_r: Dictionary = g.vehicle_rig_v.upgrade_part(g.vehicle_rig_v.selected_vehicle_id, k.substr(10))
		if not bool(up_r.get("ok", false)): g.toast(str(up_r.get("reason", "Upgrade failed")))
		else: g.save()
		return true
	# Replay playback
	if k.begins_with("lobby_rplay_"):
		var cid := k.substr(12)
		if cid.begins_with("chapter_") and g.get("film") != null:
			g.film.replay_chapter(int(cid.substr(8)))
		else:
			g.toast("▶ Replaying watched clip: " + cid)
		return true
	# Hero spin / Hair / Meds
	if k == "lobby_rot_l": hero_yaw_offset -= 0.45; return true
	if k == "lobby_rot_r": hero_yaw_offset += 0.45; return true
	if k.begins_with("lobby_hair_") and g.get("salon_j") != null:
		var ok: bool = g.salon_j.apply_style(g.player.identity, k.substr(11), true)
		g.toast(("Hairstyle applied: " + k.substr(11)) if ok else "Insufficient TAKA for hairstyle")
		if ok: g.save()
		return true
	if k == "lobby_use_med" and g.get("events_login_v") != null:
		g.events_login_v.use_item("medicine", g.player); return true
	if k == "lobby_use_vac" and g.get("events_login_v") != null:
		g.events_login_v.use_item("vaccine", g.player); return true
	if k == "lobby_social":
		drawer = ""; return_to_title = true
		g.open_phone(); return true
	if k in ["lobby_events", "lobby_missions", "lobby_open_armor", "lobby_open_lb"]:
		drawer = ""; return_to_title = true
		var page := "events"
		match k:
			"lobby_missions": page = "missions"
			"lobby_open_armor": page = "armor"
			"lobby_open_lb": page = "lb_store"
		g.plus.open(page); return true
	if k == "lobby_crew":
		drawer = ""; return_to_title = true
		g.character_f.page = int(g.player.identity / 6); g.character_f.note = ""
		g.switch("character_f"); return true
	if k == "lobby_settings":
		drawer = ""; return_to_title = true
		g.switch("settings"); return true
	return false
