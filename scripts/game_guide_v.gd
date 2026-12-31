extends RefCounted
## URBAN LEGACY — FF Journal Book Style Master Game Guide Encyclopedia.
## Open stitched-leather two-page parchment journal with side bookmark tabs,
## tactical map/portrait plates on the left page and full Bengali details/tips on the right.
## Covers all 10 categories: CHARS (12), BOSSES (17), MAP (12), MISSIONS (96+54),
## WEAPONS (34), ITEMS (8), HOTLINES (7), TK / LB (2), VEHICLES (24+126), SYSTEMS (13).

const CATALOG_PATH := "res://story/game_guide_catalog.json"
const VIDEO_DIR := "res://assets/guide_videos/"
const TABS := [
	["chars", "CHARS"],
	["bosses", "BOSSES"],
	["map", "MAP"],
	["missions", "MISSIONS"],
	["weapons", "WEAPONS"],
	["items", "ITEMS"],
	["services", "HOTLINES"],
	["currency", "TK / LB"],
	["vehicles", "VEHICLES"],
	["empire", "SYSTEMS"]
]

const LEATHER_DARK := Color("3b291c")
const LEATHER_RIM := Color("7c5c3e")
const PARCHMENT_L := Color("ede4cf")
const PARCHMENT_R := Color("e4dac2")
const INK_DARK := Color("241a12")
const INK_MUTED := Color("594736")
const INK_ACCENT := Color("9a3412")
const SPINE_SHADE := Color("4a352566")
const TAB_COLORS := [
	Color("d97706"), Color("dc2626"), Color("059669"), Color("2563eb"), Color("7c3aed"),
	Color("0891b2"), Color("be123c"), Color("ca8a04"), Color("4f46e5"), Color("0d9488")
]

var catalog: Dictionary = {}
var loaded := false
var tab := "chars"
var idx := 0
var video_status_msg := ""

func ensure_loaded() -> void:
	if loaded:
		return
	loaded = true
	if FileAccess.file_exists(CATALOG_PATH):
		var f := FileAccess.open(CATALOG_PATH, FileAccess.READ)
		if f != null:
			var parsed = JSON.parse_string(f.get_as_text())
			if typeof(parsed) == TYPE_DICTIONARY:
				catalog = parsed

func count_for(t_id: String, g) -> int:
	ensure_loaded()
	match t_id:
		"chars": return (catalog.get("blue_characters", []) as Array).size()
		"bosses": return (catalog.get("red_characters", []) as Array).size()
		"map": return (catalog.get("map_areas", []) as Array).size()
		"weapons": return (g.arsenal_w.WEAPONS as Array).size() if g != null and g.get("arsenal_w") != null else 0
		"items": return (catalog.get("items", []) as Array).size()
		"services": return (catalog.get("hotlines", []) as Array).size()
		"vehicles": return (g.Fleet.STOCK as Array).size() if g != null and g.get("Fleet") != null else 0
		"empire": return (catalog.get("empire_dressup", []) as Array).size()
		"missions": return 8
		"currency": return 2
	return 0

func total_entries(g) -> int:
	var sum := 0
	for tb in TABS:
		sum += count_for(str(tb[0]), g)
	return sum

func video_exists(slot_id: String) -> bool:
	if slot_id.is_empty():
		return false
	var p := VIDEO_DIR + slot_id + ".ogv"
	return ResourceLoader.exists(p) or FileAccess.file_exists(p)

func try_watch_slot(g, slot_id: String, title_text: String) -> bool:
	if slot_id.is_empty():
		return false
	if video_exists(slot_id):
		video_status_msg = "Playing: " + slot_id + ".ogv"
		if g != null and g.get("film") != null and g.film.has_method("play_guide_clip"):
			g.film.play_guide_clip(VIDEO_DIR + slot_id + ".ogv", title_text)
		elif g != null and g.has_method("toast"):
			g.toast("🎬 ভিডিও চালু হচ্ছে: " + slot_id + ".ogv")
		return true
	video_status_msg = "Slot ready: assets/guide_videos/" + slot_id + ".ogv"
	if g != null and g.has_method("toast"):
		g.toast("ভিডিও স্লট রেডি: " + slot_id + ".ogv")
	return false

func _draw_ink_bar(h, x: float, y: float, w: float, val: float, max_val: float, col: Color, lbl: String):
	h.txt(lbl, x, y + 6, 10, INK_MUTED, h.FONT)
	h.rect(x + 70, y + 2, w - 104, 8, Color("c8bca4"))
	h.rect(x + 70, y + 2, maxf(4.0, (w - 104) * clampf(val / maxf(1.0, max_val), 0.0, 1.0)), 8, col)
	h.txt("%d" % roundi(val), x + w, y + 6, 10, INK_DARK, h.FONT, 2)

func _draw_map_plate(h, x: float, y: float, w: float, hh: float, seed_i: int, danger: int):
	# Dark tactical map plate with grid lines & procedural landmass silhouette (FF Journal Book style)
	h.panel(x, y, w, hh, Color("0f1b26"), 4, Color("475569"))
	var gx := 6
	var gy := 5
	for i in range(1, gx):
		var lx := x + w * float(i) / float(gx)
		h.draw_line(Vector2(lx, y + 2), Vector2(lx, y + hh - 2), Color("38bdf822"), 1.0)
	for j in range(1, gy):
		var ly := y + hh * float(j) / float(gy)
		h.draw_line(Vector2(x + 2, ly), Vector2(x + w - 2, ly), Color("38bdf822"), 1.0)
	var cx := x + w * 0.5
	var cy := y + hh * 0.5
	var pts := PackedVector2Array()
	var n := 10
	for k in n:
		var ang := float(k) * TAU / float(n)
		var r := minf(w, hh) * (0.28 + 0.11 * sin(ang * 3.0 + float(seed_i) * 1.3))
		pts.append(Vector2(cx + cos(ang) * r * 1.15, cy + sin(ang) * r))
	var land_col := Color("b45309") if danger >= 4 else (Color("15803d") if seed_i % 2 == 0 else Color("0f766e"))
	h.draw_colored_polygon(pts, land_col)
	h.draw_polyline(pts, Color("fde68a"), 1.8, true)
	h.draw_circle(Vector2(cx, cy), 4.5, Color("ef4444") if danger >= 4 else Color("fbbf24"))

func draw(h, dx: float, dy: float, dw: float, dh: float):
	ensure_loaded()
	var g = h.g

	# Journal Book Header Bar
	h.txt("URBAN LEGACY JOURNAL BOOK", dx + 18, dy + 22, 16, h.SUN, h.ITALIC)
	h.txt("সম্পূর্ণ গাইড বুক • %d এন্ট্রি" % total_entries(g), dx + 18, dy + 40, 11, h.SKY, h.bn, 0, dw - 80)

	# Leather Book Outer Cover
	var bx := dx + 16.0
	var by := dy + 54.0
	var bw := dw - 62.0
	var bh := dh - 108.0
	h.panel(bx, by, bw, bh, LEATHER_DARK, 10, LEATHER_RIM)

	# Side Bookmark Ribbon Tabs protruding on the right edge (FF Journal Book style!)
	var tab_h := clampf((bh - 18.0) / float(TABS.size()), 22.0, 32.0)
	for i in TABS.size():
		var tb: Array = TABS[i]
		var tid := str(tb[0])
		var active := (tab == tid)
		var ty := by + 8.0 + float(i) * tab_h
		var tw_tab := 46.0 if active else 38.0
		var tx_tab := bx + bw - 4.0
		var tcol: Color = TAB_COLORS[i % TAB_COLORS.size()]
		h.panel(tx_tab, ty, tw_tab, tab_h - 3.0, tcol if active else Color(tcol.r * 0.6, tcol.g * 0.6, tcol.b * 0.6, 0.92), 4, Color("fef08a") if active else LEATHER_RIM)
		h.txt(str(tb[1]).substr(0, 4), tx_tab + tw_tab * 0.5, ty + (tab_h - 3.0) * 0.5 + 3.0, 8, Color("ffffff"), h.FONT, 1)
		h.pieces["guide_tab_" + tid] = Rect2(tx_tab, ty, tw_tab, tab_h - 2.0)

	# Two Open Parchment Pages (Left & Right) + Page Stack Shadow + Center Spine
	var pad := 10.0
	var half_w := (bw - pad * 2.0) * 0.5
	var page_h := bh - pad * 2.0
	var lx := bx + pad
	var rx := lx + half_w
	var py0 := by + pad
	h.rect(lx, py0, half_w, page_h, PARCHMENT_L)
	h.rect(rx, py0, half_w, page_h, PARCHMENT_R)
	h.draw_rect(Rect2(lx, py0, half_w, page_h), Color("8c7355"), false, 1.4)
	h.draw_rect(Rect2(rx, py0, half_w, page_h), Color("8c7355"), false, 1.4)
	# Center binding crease
	h.rect(rx - 6.0, py0, 12.0, page_h, SPINE_SHADE)
	h.draw_line(Vector2(rx, py0), Vector2(rx, py0 + page_h), LEATHER_DARK, 2.0)

	# Draw Left & Right Page Content for Active Category
	var cnt := maxi(1, count_for(tab, g))
	idx = posmod(idx, cnt)
	var lp_x := lx + 12.0
	var rp_x := rx + 12.0
	var pw := half_w - 24.0
	var py_top := py0 + 10.0
	match tab:
		"chars": _draw_blue_spread(h, g, lp_x, rp_x, py_top, pw, page_h - 20.0)
		"bosses": _draw_red_spread(h, g, lp_x, rp_x, py_top, pw, page_h - 20.0)
		"map": _draw_map_spread(h, lp_x, rp_x, py_top, pw, page_h - 20.0)
		"missions": _draw_missions_spread(h, g, lp_x, rp_x, py_top, pw, page_h - 20.0)
		"weapons": _draw_weapon_spread(h, g, lp_x, rp_x, py_top, pw, page_h - 20.0)
		"items": _draw_item_spread(h, lp_x, rp_x, py_top, pw, page_h - 20.0)
		"services": _draw_hotline_spread(h, lp_x, rp_x, py_top, pw, page_h - 20.0)
		"currency": _draw_currency_spread(h, g, lp_x, rp_x, py_top, pw, page_h - 20.0)
		"vehicles": _draw_vehicle_spread(h, g, lp_x, rp_x, py_top, pw, page_h - 20.0)
		"empire": _draw_systems_spread(h, lp_x, rp_x, py_top, pw, page_h - 20.0)

	# Bottom Page-Flip Controls
	var nav_y := dy + dh - 44.0
	h.btn("guide_prev", "‹ PREV PAGE", dx + 16, nav_y, 118, 34, false, 12)
	h.txt("%s  •  PAGE %d / %d" % [tab.to_upper(), idx + 1, cnt], dx + bw * 0.5 + 16, nav_y + 18, 12, h.SUN, h.FONT, 1)
	h.btn("guide_next", "NEXT PAGE ›", bx + bw - 118, nav_y, 118, 34, false, 12)

func _page_title(h, x: float, y: float, w: float, title_txt: String):
	h.txt(title_txt, x + w * 0.5, y + 14, 14, INK_DARK, h.FONT, 1, w)
	h.draw_line(Vector2(x, y + 24), Vector2(x + w, y + 24), Color("7c6244"), 1.6)

func _draw_video_btn(h, x: float, y: float, w: float, slot_id: String):
	var ready_v := video_exists(slot_id)
	var lbl := "▶ WATCH ANIME" if ready_v else "🎬 SLOT: " + slot_id
	h.btn("guide_vid_" + slot_id, lbl, x, y, w, 30, ready_v, 10)

func _draw_blue_spread(h, _g, lx: float, rx: float, y: float, w: float, ph: float):
	var arr: Array = catalog.get("blue_characters", [])
	if arr.is_empty(): return
	var c: Dictionary = arr[idx % arr.size()]
	_page_title(h, lx, y, w, str(c.get("name", "")) + " • BLUE")
	var p_i: int = clampi(int(c.get("index", 0)), 0, 11)
	h.panel(lx + w * 0.5 - 48, y + 34, 96, 96, Color("1a2634"), 6, LEATHER_RIM)
	h.portrait(p_i, Rect2(lx + w * 0.5 - 44, y + 38, 88, 88))
	h.txt(str(c.get("role", "")), lx + w * 0.5, y + 148, 12, INK_ACCENT, h.FONT, 1, w)
	_draw_ink_bar(h, lx, y + 164, w, float(c.get("power", 80)), 100.0, Color("0284c7"), "POWER")
	h.txt("SKILL: " + str(c.get("skill_name", "")), lx, y + 190, 11, INK_DARK, h.FONT, 0, w)

	_page_title(h, rx, y, w, "PROFILE & STORY")
	h.txt("স্কিল: " + str(c.get("skill_how_bn", "")), rx, y + 42, 11, INK_DARK, h.bn, 0, w)
	h.txt("পরিচিতি: " + str(c.get("details_bn", "")), rx, y + 88, 11, INK_MUTED, h.bn, 0, w)
	h.txt("লাইফস্টাইল: " + str(c.get("lifestyle_bn", "")), rx, y + 134, 11, INK_MUTED, h.bn, 0, w)
	_draw_video_btn(h, rx, y + ph - 34, w, str(c.get("video_slot", "")))

func _draw_red_spread(h, _g, lx: float, rx: float, y: float, w: float, ph: float):
	var arr: Array = catalog.get("red_characters", [])
	if arr.is_empty(): return
	var c: Dictionary = arr[idx % arr.size()]
	var badge_col := Color("0284c7") if str(c.get("id", "")) == "ULC_12" else (Color("b45309") if str(c.get("id", "")) == "ULC_17" else Color("b91c1c"))
	_page_title(h, lx, y, w, str(c.get("name", "")))
	h.panel(lx + w * 0.5 - 42, y + 36, 84, 84, Color("1e293b"), 8, badge_col)
	h.txt(str(c.get("id", "")).replace("ULC_", "#"), lx + w * 0.5, y + 84, 24, badge_col, h.FONT, 1)
	h.txt("%s • %s" % [str(c.get("faction", "")).to_upper(), str(c.get("area", ""))], lx + w * 0.5, y + 138, 11, INK_ACCENT, h.FONT, 1, w)
	_draw_ink_bar(h, lx, y + 154, w, float(c.get("power", 85)), 100.0, badge_col, "POWER")
	h.txt("পোশাক: " + str(c.get("outfit_bn", "")), lx, y + 180, 10, INK_MUTED, h.bn, 0, w)

	_page_title(h, rx, y, w, "DOSSIER & BOUNTY")
	h.txt("ব্যাকগ্রাউন্ড: " + str(c.get("background_bn", "")), rx, y + 42, 11, INK_DARK, h.bn, 0, w)
	h.txt("ব্যক্তিত্ব: " + str(c.get("personality_bn", "")), rx, y + 96, 11, INK_MUTED, h.bn, 0, w)
	var sn := str(c.get("special_note_bn", ""))
	if not sn.is_empty():
		h.txt(sn, rx, y + 144, 11, INK_ACCENT, h.bn, 0, w)
	_draw_video_btn(h, rx, y + ph - 34, w, str(c.get("video_slot", "")))

func _draw_map_spread(h, lx: float, rx: float, y: float, w: float, ph: float):
	var arr: Array = catalog.get("map_areas", [])
	if arr.is_empty(): return
	# Show TWO map areas side by side — just like Bermuda (left) and Kalahari (right) in FF Journal Book!
	for side in 2:
		var m: Dictionary = arr[(idx + side) % arr.size()]
		var px := lx if side == 0 else rx
		var d := clampi(int(m.get("danger", 1)), 1, 5)
		_page_title(h, px, y, w, str(m.get("zone", "")))
		_draw_map_plate(h, px, y + 32, w, minf(126.0, ph * 0.48), idx + side, d)
		var ty := y + minf(166.0, ph * 0.48 + 42.0)
		h.txt("স্টাইল: " + str(m.get("style", "")), px, ty, 10, INK_ACCENT, h.bn, 0, w)
		h.txt("নিয়ন্ত্রণ: %s  (Danger %d/5)" % [str(m.get("gang", "")), d], px, ty + 18, 10, INK_DARK, h.bn, 0, w)
		h.txt(str(m.get("tasks_bn", "")), px, ty + 38, 10, INK_MUTED, h.bn, 0, w)

func _draw_missions_spread(h, g, lx: float, rx: float, y: float, w: float, _ph: float):
	var mc := 0; var mt := 96; var sc := 0; var st := 54
	var ch_title := "Chapter %d" % (idx + 1)
	var ch_sub := "12 Main Action Missions (0 Puzzles)"
	if g != null and g.get("red_vs_blue_w") != null:
		var prog: Dictionary = g.red_vs_blue_w.progress_summary()
		mc = int(prog.get("main_cleared", 0)); mt = int(prog.get("main_total", 96))
		sc = int(prog.get("side_cleared", 0)); st = int(prog.get("side_total", 54))
		var chs: Array = g.red_vs_blue_w.chapters()
		if not chs.is_empty():
			var ch: Dictionary = chs[idx % chs.size()]
			ch_title = str(ch.get("title_bn", ch.get("title", ch_title)))
			ch_sub = "মিশন: %dটি (কোনো পাজল নেই)" % (ch.get("missions", []) as Array).size()
	_page_title(h, lx, y, w, "CHAPTER %d" % (idx + 1))
	h.panel(lx, y + 36, w, 86, Color("1e293b"), 6, LEATHER_RIM)
	h.txt("RED VS BLUE", lx + w * 0.5, y + 66, 16, h.SUN, h.ITALIC, 1)
	h.txt("MAIN %d/%d • SIDE %d/%d" % [mc, mt, sc, st], lx + w * 0.5, y + 96, 11, h.SEA, h.FONT, 1)
	h.txt(ch_title, lx, y + 144, 12, INK_DARK, h.bn, 0, w)
	h.txt(ch_sub, lx, y + 168, 11, INK_MUTED, h.bn, 0, w)

	_page_title(h, rx, y, w, "MISSION RULES")
	h.txt("• প্রতিটি অধ্যায়ে ১২টি অ্যাকশন মিশন ও বস ফাইট।", rx, y + 44, 11, INK_DARK, h.bn, 0, w)
	h.txt("• বস ফাইটে স্বয়ংক্রিয় বাংলা কথা কাটাকাটি ও ভয়েস চলে।", rx, y + 74, 11, INK_DARK, h.bn, 0, w)
	h.txt("• ফ্রি গেমপ্লেতে বস বের হলে বাউন্টি আইকন ওঠে।", rx, y + 104, 11, INK_MUTED, h.bn, 0, w)
	h.txt("• মিশন ইন্ট্রো ভিডিও ও ন্যারেশন স্বয়ংক্রিয়ভাবে চলে।", rx, y + 134, 11, INK_MUTED, h.bn, 0, w)

func _draw_weapon_spread(h, g, lx: float, rx: float, y: float, w: float, ph: float):
	if g == null or g.get("arsenal_w") == null: return
	var arr: Array = g.arsenal_w.WEAPONS
	var wp: Dictionary = arr[idx % arr.size()]
	var owned: bool = g.arsenal_w.is_owned(str(wp.id))
	_page_title(h, lx, y, w, str(wp.name))
	h.panel(lx, y + 34, w, 66, Color("111827"), 6, Color("4ade80") if owned else Color("64748b"))
	h.txt("%s • %s" % [str(wp.cat), "UNLOCKED" if owned else "LOCKED"], lx + w * 0.5, y + 62, 13, Color("4ade80") if owned else Color("cbd5e1"), h.FONT, 1)
	h.txt("PRICE: %s" % ("FREE" if int(wp.price_tk) == 0 else ("TK %d" % int(wp.price_tk))), lx + w * 0.5, y + 84, 11, h.SUN, h.FONT, 1)
	_draw_ink_bar(h, lx, y + 112, w, float(wp.damage), 100.0, Color("dc2626"), "DMG")
	_draw_ink_bar(h, lx, y + 134, w, float(wp.fire_rate), 100.0, Color("d97706"), "RATE")
	_draw_ink_bar(h, lx, y + 156, w, float(wp.range_m), 400.0, Color("0284c7"), "RANGE")
	_draw_ink_bar(h, lx, y + 178, w, float(wp.accuracy), 100.0, Color("16a34a"), "ACC")

	_page_title(h, rx, y, w, "TACTICAL NOTES")
	h.txt(str(wp.desc_bn), rx, y + 42, 11, INK_DARK, h.bn, 0, w)
	h.txt("MAG: %d • RELOAD: %.1fs" % [int(wp.mag), float(wp.reload_s)], rx, y + 104, 11, INK_ACCENT, h.FONT, 0, w)
	if float(wp.scope_zoom) > 1.5:
		h.txt("OPTICAL SCOPE: %.0f× ZOOM" % float(wp.scope_zoom), rx, y + 126, 11, INK_DARK, h.FONT, 0, w)
	_draw_video_btn(h, rx, y + ph - 34, w, str(wp.video_slot))

func _draw_item_spread(h, lx: float, rx: float, y: float, w: float, _ph: float):
	var arr: Array = catalog.get("items", [])
	if arr.is_empty(): return
	for side in 2:
		var it: Dictionary = arr[(idx + side) % arr.size()]
		var px := lx if side == 0 else rx
		_page_title(h, px, y, w, str(it.get("name", "")))
		h.txt("মূল্য: " + str(it.get("price", "")), px, y + 44, 12, INK_ACCENT, h.bn, 0, w)
		h.txt(str(it.get("effect_bn", "")), px, y + 76, 11, INK_DARK, h.bn, 0, w)

func _draw_hotline_spread(h, lx: float, rx: float, y: float, w: float, ph: float):
	var arr: Array = catalog.get("hotlines", [])
	if arr.is_empty(): return
	var hl: Dictionary = arr[idx % arr.size()]
	var num := str(hl.get("num", "999"))
	_page_title(h, lx, y, w, "EMERGENCY " + num)
	h.panel(lx + w * 0.5 - 56, y + 44, 112, 68, Color("7f1d1d"), 8, h.SUN)
	h.txt("☎ " + num, lx + w * 0.5, y + 86, 22, h.PAPER, h.FONT, 1)
	h.txt(str(hl.get("name", "")), lx + w * 0.5, y + 132, 13, INK_DARK, h.FONT, 1, w)

	_page_title(h, rx, y, w, "HOW IT WORKS")
	h.txt(str(hl.get("desc_bn", "")), rx, y + 44, 11, INK_DARK, h.bn, 0, w)
	h.txt("সব নম্বর: 999 • 199 • 102 • 100 • 16163 • 109 • 16263", rx, y + 114, 10, INK_MUTED, h.bn, 0, w)
	h.btn("guide_dial_" + num, "📞 CALL %s NOW" % num, rx, y + ph - 38, w, 34, true, 12)

func _draw_currency_spread(h, g, lx: float, rx: float, y: float, w: float, _ph: float):
	var cur: Dictionary = catalog.get("currency", {})
	for side in 2:
		var is_lb := (side == 1)
		var px := lx if side == 0 else rx
		var spec: Dictionary = cur.get("lb" if is_lb else "taka", {})
		_page_title(h, px, y, w, "LEGACY BOND (LB)" if is_lb else "TAKA (TK)")
		if g != null:
			var bal := "ব্যালান্স: %d LB" % int(g.economy_j.lb_balance()) if is_lb else "ব্যালান্স: %d TK" % int(g.coins)
			h.txt(bal, px, y + 42, 12, INK_ACCENT, h.bn, 0, w)
		h.txt("ব্যবহার: " + str(spec.get("uses_bn", "")), px, y + 72, 10, INK_DARK, h.bn, 0, w)
		h.txt("আয়ের উৎস: " + str(spec.get("income_bn", "")), px, y + 128, 10, INK_MUTED, h.bn, 0, w)

func _draw_vehicle_spread(h, g, lx: float, rx: float, y: float, w: float, ph: float):
	if g == null or g.get("Fleet") == null: return
	var v: Array = g.Fleet.STOCK[idx % g.Fleet.STOCK.size()]
	var vname := str(v[0]).replace("   ", " ")
	var kmh := roundi(float(v[6]) * 3.6)
	_page_title(h, lx, y, w, vname)
	h.txt("GROUP: %s • %d kg" % [str(v[10]), int(v[5])], lx, y + 42, 11, INK_ACCENT, h.FONT, 0, w)
	_draw_ink_bar(h, lx, y + 66, w, float(kmh), 260.0, Color("0284c7"), "SPEED")
	_draw_ink_bar(h, lx, y + 90, w, float(v[7]), 20.0, Color("d97706"), "ACCEL")
	_draw_ink_bar(h, lx, y + 114, w, float(v[8]) * 35.0, 100.0, Color("16a34a"), "CTRL")

	_page_title(h, rx, y, w, "GARAGE & BOOST")
	h.txt("• ৭ এরিয়ায় মোট ১২৬টি গাড়ি ও বাইক শোরুমে পাওয়া যায়।", rx, y + 42, 11, INK_DARK, h.bn, 0, w)
	h.txt("• Rare বা তার ওপরের টিয়ারের গাড়ি/বাইকে BOOST বাটন চালু হয়।", rx, y + 82, 11, INK_DARK, h.bn, 0, w)
	h.txt("• ওয়ার্কশপে রিপেয়ার, আপগ্রেড ও রেজিস্ট্রেশন করা যায়।", rx, y + 122, 11, INK_MUTED, h.bn, 0, w)
	_draw_video_btn(h, rx, y + ph - 34, w, "guide_vehicle_%02d" % (idx % 24))

func _draw_systems_spread(h, lx: float, rx: float, y: float, w: float, ph: float):
	var arr: Array = catalog.get("empire_dressup", [])
	if arr.is_empty(): return
	for side in 2:
		var e: Dictionary = arr[(idx + side) % arr.size()]
		var px := lx if side == 0 else rx
		_page_title(h, px, y, w, str(e.get("title", "")))
		h.txt(str(e.get("desc_bn", "")), px, y + 44, 11, INK_DARK, h.bn, 0, w)
		_draw_video_btn(h, px, y + ph - 34, w, str(e.get("video_slot", "")))

func handle_command(h, k: String) -> bool:
	if not k.begins_with("guide_"):
		return false
	var g = h.g
	if k.begins_with("guide_tab_"):
		tab = k.substr(10)
		idx = 0
		video_status_msg = ""
		return true
	if k == "guide_prev":
		idx = posmod(idx - 1, maxi(1, count_for(tab, g)))
		video_status_msg = ""
		return true
	if k == "guide_next":
		idx = posmod(idx + 1, maxi(1, count_for(tab, g)))
		video_status_msg = ""
		return true
	if k.begins_with("guide_vid_"):
		try_watch_slot(g, k.substr(10), tab.to_upper())
		return true
	if k.begins_with("guide_dial_"):
		var num := k.substr(11)
		if g != null and g.get("civic_tv_v") != null:
			g.civic_tv_v.dial_emergency(num)
		return true
	return false
