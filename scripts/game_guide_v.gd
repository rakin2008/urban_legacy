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

func _draw_wrapped(h, text: String, x: float, y: float, w: float, px: int, col: Color, font: Font, max_lines: int = 5) -> float:
	var words := text.split(" ")
	var line := ""
	var cy := y
	var drawn := 0
	for wd in words:
		var cand := wd if line.is_empty() else (line + " " + wd)
		if font.get_string_size(cand, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x > w and not line.is_empty():
			h.draw_string(font, Vector2(roundf(x), roundf(cy)), line, HORIZONTAL_ALIGNMENT_LEFT, w, px, col)
			cy += float(px) + 5.0
			drawn += 1
			if drawn >= max_lines: return cy
			line = wd
		else:
			line = cand
	if not line.is_empty() and drawn < max_lines:
		h.draw_string(font, Vector2(roundf(x), roundf(cy)), line, HORIZONTAL_ALIGNMENT_LEFT, w, px, col)
		cy += float(px) + 5.0
	return cy

func _draw_weapon_preview(h, x: float, y: float, w: float, hh: float, cat: String, ang: float):
	h.panel(x, y, w, hh, Color("0d1622"), 6, Color("38bdf866"))
	var cx := x + w * 0.5
	var cy := y + hh * 0.52
	var sx := cos(ang)
	var flip := 1.0 if sx >= 0.0 else -1.0
	var width_scale := maxf(0.32, absf(sx))
	var col_m := Color("cbd5e1")
	var col_g := Color("92400e") if cat in ["AR", "SNIPER", "SHOTGUN"] else Color("334155")
	if cat == "TACTICAL":
		h.draw_circle(Vector2(cx, cy), 18.0, Color("f97316"))
		h.draw_arc(Vector2(cx, cy), 18.0, 0.0, TAU, 24, Color("fef08a"), 2.0, true)
		h.rect(cx - 5.0, cy - 24.0, 10.0, 8.0, col_m)
	else:
		var bl := (76.0 if cat in ["SNIPER", "MARKSMAN"] else (62.0 if cat in ["AR", "SHOTGUN"] else (44.0 if cat == "SMG" else 30.0))) * width_scale
		h.rect(cx - bl * 0.5, cy - 6.0, bl, 10.0, col_m)
		h.rect(cx + flip * bl * 0.25, cy - 8.0, flip * bl * 0.35, 5.0, Color("94a3b8"))
		h.rect(cx - flip * bl * 0.18, cy + 4.0, 9.0 * width_scale, 18.0, col_g)
		if cat in ["AR", "SMG", "MARKSMAN", "SNIPER"]:
			h.rect(cx + flip * 6.0 * width_scale, cy + 4.0, 8.0 * width_scale, 19.0, Color("475569"))
		if cat in ["MARKSMAN", "SNIPER"]:
			h.rect(cx - 14.0 * width_scale, cy - 16.0, 30.0 * width_scale, 7.0, Color("38bdf8"))
	h.txt("360° PREVIEW • %d°" % (posmod(roundi(rad_to_deg(ang)), 360)), cx, y + hh - 8.0, 9, h.SKY, h.FONT, 1)

func _draw_vehicle_preview(h, x: float, y: float, w: float, hh: float, vtype: String, ang: float, accent: Color = Color("38bdf8")):
	h.panel(x, y, w, hh, Color("0d1622"), 6, Color("f59e0b66"))
	var cx := x + w * 0.5
	var cy := y + hh * 0.56
	var sc := maxf(0.45, absf(cos(ang)))
	if vtype == "BOAT":
		var pts := PackedVector2Array([Vector2(cx - 56 * sc, cy), Vector2(cx + 62 * sc, cy - 4), Vector2(cx + 42 * sc, cy + 16), Vector2(cx - 46 * sc, cy + 16)])
		h.draw_colored_polygon(pts, accent)
		h.rect(cx - 18 * sc, cy - 14, 34 * sc, 14, Color("e2e8f0"))
	elif vtype == "BIKE":
		h.draw_circle(Vector2(cx - 32 * sc, cy + 10), 13.0, Color("0f172a"))
		h.draw_arc(Vector2(cx - 32 * sc, cy + 10), 13.0, 0.0, TAU, 20, Color("cbd5e1"), 2.5, true)
		h.draw_circle(Vector2(cx + 32 * sc, cy + 10), 13.0, Color("0f172a"))
		h.draw_arc(Vector2(cx + 32 * sc, cy + 10), 13.0, 0.0, TAU, 20, Color("cbd5e1"), 2.5, true)
		h.draw_line(Vector2(cx - 32 * sc, cy + 10), Vector2(cx, cy - 8), accent, 4.0)
		h.draw_line(Vector2(cx, cy - 8), Vector2(cx + 32 * sc, cy + 10), accent, 4.0)
	else:
		var bw := 98.0 * sc
		h.panel(cx - bw * 0.5, cy - 8.0, bw, 20.0, accent, 5)
		h.panel(cx - bw * 0.28, cy - 22.0, bw * 0.56, 16.0, Color("93c5fd"), 4)
		var wheels := 3 if vtype == "OFFROAD" else 2
		for wi in wheels:
			var wx := cx - bw * 0.34 + float(wi) * (bw * 0.68 / float(maxi(1, wheels - 1)))
			h.draw_circle(Vector2(wx, cy + 13.0), 10.0, Color("0f172a"))
			h.draw_arc(Vector2(wx, cy + 13.0), 10.0, 0.0, TAU, 18, Color("cbd5e1"), 2.2, true)
	h.txt("360° %s • %d°" % [vtype, posmod(roundi(rad_to_deg(ang)), 360)], cx, y + hh - 8.0, 9, h.SUN, h.FONT, 1)

func _draw_map_plate(h, x: float, y: float, w: float, hh: float, seed_i: int, danger: int):
	h.panel(x, y, w, hh, Color("0f1b26"), 4, Color("475569"))
	var inner := Rect2(x + 3.0, y + 3.0, w - 6.0, hh - 6.0)
	if h.OVERVIEW_H != null:
		var ts: Vector2 = h.OVERVIEW_H.get_size()
		var cell := ts * 0.42
		var ox := fposmod(float(seed_i) * 0.23, 0.55) * ts.x
		var oy := fposmod(float(seed_i) * 0.31, 0.55) * ts.y
		h.draw_texture_rect_region(h.OVERVIEW_H, inner, Rect2(Vector2(ox, oy), cell))
	var cx := x + w * 0.5
	var cy := y + hh * 0.5
	h.draw_arc(Vector2(cx, cy), 14.0, 0.0, TAU, 24, Color("ef4444") if danger >= 4 else Color("fbbf24"), 2.2, true)
	h.draw_circle(Vector2(cx, cy), 5.0, Color("ef4444") if danger >= 4 else Color("fbbf24"))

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
	h.rect(rx - 6.0, py0, 12.0, page_h, SPINE_SHADE)
	h.draw_line(Vector2(rx, py0), Vector2(rx, py0 + page_h), LEATHER_DARK, 2.0)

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
	h.txt(title_txt, x + w * 0.5, y + 14, 13, INK_DARK, h.FONT, 1, w)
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
	h.panel(lx + w * 0.5 - 48, y + 32, 96, 96, Color("1a2634"), 6, LEATHER_RIM)
	h.portrait(p_i, Rect2(lx + w * 0.5 - 44, y + 36, 88, 88))
	h.txt(str(c.get("role", "")), lx + w * 0.5, y + 144, 11, INK_ACCENT, h.FONT, 1, w)
	_draw_ink_bar(h, lx, y + 160, w, float(c.get("power", 80)), 100.0, Color("0284c7"), "POWER")
	_draw_wrapped(h, "SKILL: " + str(c.get("skill_name", "")), lx, y + 190, w, 11, INK_DARK, h.FONT, 2)

	_page_title(h, rx, y, w, "PROFILE & STORY")
	var ny := _draw_wrapped(h, "স্কিল: " + str(c.get("skill_how_bn", "")), rx, y + 42, w, 11, INK_DARK, h.bn, 4)
	ny = _draw_wrapped(h, "পরিচিতি: " + str(c.get("details_bn", "")), rx, ny + 6.0, w, 11, INK_MUTED, h.bn, 4)
	_draw_wrapped(h, "লাইফস্টাইল: " + str(c.get("lifestyle_bn", "")), rx, ny + 6.0, w, 11, INK_MUTED, h.bn, 3)
	_draw_video_btn(h, rx, y + ph - 34, w, str(c.get("video_slot", "")))

func _draw_red_spread(h, _g, lx: float, rx: float, y: float, w: float, ph: float):
	var arr: Array = catalog.get("red_characters", [])
	if arr.is_empty(): return
	var c: Dictionary = arr[idx % arr.size()]
	var badge_col := Color("0284c7") if str(c.get("id", "")) == "ULC_12" else (Color("b45309") if str(c.get("id", "")) == "ULC_17" else Color("b91c1c"))
	_page_title(h, lx, y, w, str(c.get("name", "")))
	h.panel(lx + w * 0.5 - 48, y + 32, 96, 96, Color("1e1114"), 8, badge_col)
	h.portrait(11 + clampi(int(str(c.id).trim_prefix("ULC_")),1,17), Rect2(lx + w * 0.5 - 44, y + 36, 88, 88))
	h.panel(lx + w * 0.5 - 44, y + 104, 88, 20, Color(badge_col.r, badge_col.g, badge_col.b, 0.88), 3)
	h.txt("BOSS " + str(c.get("id", "")).replace("ULC_", "#"), lx + w * 0.5, y + 115, 9, Color("ffffff"), h.FONT, 1)
	h.txt("%s • %s" % [str(c.get("faction", "")).to_upper(), str(c.get("area", ""))], lx + w * 0.5, y + 144, 10, INK_ACCENT, h.FONT, 1, w)
	_draw_ink_bar(h, lx, y + 158, w, float(c.get("power", 85)), 100.0, badge_col, "POWER")
	_draw_wrapped(h, "পোশাক: " + str(c.get("outfit_bn", "")), lx, y + 188, w, 10, INK_MUTED, h.bn, 3)

	_page_title(h, rx, y, w, "DOSSIER & BOUNTY")
	var ny := _draw_wrapped(h, "ব্যাকগ্রাউন্ড: " + str(c.get("background_bn", "")), rx, y + 42, w, 11, INK_DARK, h.bn, 4)
	ny = _draw_wrapped(h, "ব্যক্তিত্ব: " + str(c.get("personality_bn", "")), rx, ny + 6.0, w, 11, INK_MUTED, h.bn, 3)
	var sn := str(c.get("special_note_bn", ""))
	if not sn.is_empty():
		_draw_wrapped(h, sn, rx, ny + 6.0, w, 11, INK_ACCENT, h.bn, 3)
	_draw_video_btn(h, rx, y + ph - 34, w, str(c.get("video_slot", "")))

func _draw_map_spread(h, lx: float, rx: float, y: float, w: float, ph: float):
	var arr: Array = catalog.get("map_areas", [])
	if arr.is_empty(): return
	for side in 2:
		var m: Dictionary = arr[(idx + side) % arr.size()]
		var px := lx if side == 0 else rx
		var d := clampi(int(m.get("danger", 1)), 1, 5)
		_page_title(h, px, y, w, str(m.get("zone", "")))
		_draw_map_plate(h, px, y + 32, w, minf(120.0, ph * 0.44), idx + side, d)
		var ty := y + minf(166.0, ph * 0.44 + 46.0)
		var ny := _draw_wrapped(h, "স্টাইল: " + str(m.get("style", "")), px, ty, w, 10, INK_ACCENT, h.bn, 2)
		ny = _draw_wrapped(h, "নিয়ন্ত্রণ: %s (Danger %d/5)" % [str(m.get("gang", "")), d], px, ny + 2.0, w, 10, INK_DARK, h.bn, 2)
		_draw_wrapped(h, str(m.get("tasks_bn", "")), px, ny + 2.0, w, 10, INK_MUTED, h.bn, 3)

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
	h.panel(lx, y + 34, w, 80, Color("1e293b"), 6, LEATHER_RIM)
	h.txt("RED VS BLUE", lx + w * 0.5, y + 62, 16, h.SUN, h.ITALIC, 1)
	h.txt("MAIN %d/%d • SIDE %d/%d" % [mc, mt, sc, st], lx + w * 0.5, y + 90, 11, h.SEA, h.FONT, 1)
	var ny := _draw_wrapped(h, ch_title, lx, y + 134, w, 12, INK_DARK, h.bn, 2)
	_draw_wrapped(h, ch_sub, lx, ny + 4.0, w, 11, INK_MUTED, h.bn, 2)

	_page_title(h, rx, y, w, "MISSION RULES")
	var ry := _draw_wrapped(h, "• প্রতিটি অধ্যায়ে ১২টি অ্যাকশন মিশন ও বস ফাইট।", rx, y + 42, w, 11, INK_DARK, h.bn, 3)
	ry = _draw_wrapped(h, "• বস ফাইটে স্বয়ংক্রিয় বাংলা কথা কাটাকাটি ও ভয়েস চলে।", rx, ry + 6.0, w, 11, INK_DARK, h.bn, 3)
	ry = _draw_wrapped(h, "• ফ্রি গেমপ্লেতে বস বের হলে বাউন্টি আইকন ওঠে।", rx, ry + 6.0, w, 11, INK_MUTED, h.bn, 3)
	_draw_wrapped(h, "• মিশন ইন্ট্রো ভিডিও ও ন্যারেশন স্বয়ংক্রিয়ভাবে চলে।", rx, ry + 6.0, w, 11, INK_MUTED, h.bn, 3)

func _draw_weapon_spread(h, g, lx: float, rx: float, y: float, w: float, ph: float):
	if g == null or g.get("arsenal_w") == null: return
	var arr: Array = g.arsenal_w.WEAPONS
	var wp: Dictionary = arr[idx % arr.size()]
	var owned: bool = g.arsenal_w.is_owned(str(wp.id))
	_page_title(h, lx, y, w, str(wp.name))
	_draw_weapon_preview(h, lx, y + 32, w, 78.0, str(wp.cat), h.ui_t * 0.9)
	h.txt("%s • %s • %s" % [str(wp.cat), "UNLOCKED" if owned else "LOCKED", "FREE" if int(wp.price_tk) == 0 else ("TK %d" % int(wp.price_tk))], lx + w * 0.5, y + 122, 10, INK_ACCENT, h.FONT, 1, w)
	_draw_ink_bar(h, lx, y + 136, w, float(wp.damage), 100.0, Color("dc2626"), "DMG")
	_draw_ink_bar(h, lx, y + 158, w, float(wp.fire_rate), 100.0, Color("d97706"), "RATE")
	_draw_ink_bar(h, lx, y + 180, w, float(wp.range_m), 400.0, Color("0284c7"), "RANGE")
	_draw_ink_bar(h, lx, y + 202, w, float(wp.accuracy), 100.0, Color("16a34a"), "ACC")

	_page_title(h, rx, y, w, "TACTICAL NOTES")
	var ny := _draw_wrapped(h, str(wp.desc_bn), rx, y + 42, w, 11, INK_DARK, h.bn, 5)
	h.txt("MAG: %d • RELOAD: %.1fs" % [int(wp.mag), float(wp.reload_s)], rx, ny + 12.0, 11, INK_ACCENT, h.FONT, 0, w)
	if float(wp.scope_zoom) > 1.5:
		h.txt("OPTICAL SCOPE: %.0f× ZOOM" % float(wp.scope_zoom), rx, ny + 32.0, 11, INK_DARK, h.FONT, 0, w)
	_draw_video_btn(h, rx, y + ph - 34, w, str(wp.video_slot))

func _draw_item_spread(h, lx: float, rx: float, y: float, w: float, _ph: float):
	var arr: Array = catalog.get("items", [])
	if arr.is_empty(): return
	for side in 2:
		var it: Dictionary = arr[(idx + side) % arr.size()]
		var px := lx if side == 0 else rx
		var nm := str(it.get("name", ""))
		_page_title(h, px, y, w, nm)
		h.panel(px + w * 0.5 - 32, y + 32, 64, 54, Color("0f172a"), 8, Color("38bdf8"))
		var ic := "💊" if "med" in nm.to_lower() else ("💉" if "inj" in nm.to_lower() or "vac" in nm.to_lower() else ("🛡" if "arm" in nm.to_lower() else "🎒"))
		h.txt(ic, px + w * 0.5, y + 60, 24, h.SUN, h.FONT, 1)
		h.txt("মূল্য: " + str(it.get("price", "")), px, y + 104, 12, INK_ACCENT, h.bn, 0, w)
		_draw_wrapped(h, str(it.get("effect_bn", "")), px, y + 128, w, 11, INK_DARK, h.bn, 6)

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
	var ny := _draw_wrapped(h, str(hl.get("desc_bn", "")), rx, y + 44, w, 11, INK_DARK, h.bn, 5)
	_draw_wrapped(h, "সব নম্বর: 999 • 199 • 102 • 100 • 16163 • 109 • 16263", rx, ny + 8.0, w, 10, INK_MUTED, h.bn, 2)
	h.btn("guide_dial_" + num, "📞 CALL %s NOW" % num, rx, y + ph - 38, w, 34, true, 12)

func _draw_currency_spread(h, g, lx: float, rx: float, y: float, w: float, _ph: float):
	var cur: Dictionary = catalog.get("currency", {})
	for side in 2:
		var is_lb := (side == 1)
		var px := lx if side == 0 else rx
		var spec: Dictionary = cur.get("lb" if is_lb else "taka", {})
		_page_title(h, px, y, w, "LEGACY BOND (LB)" if is_lb else "TAKA (TK)")
		# Custom Currency Art Card (Taka Banknote vs Gold Legacy Bond Coin)
		if is_lb:
			h.panel(px + w * 0.5 - 48, y + 32, 96, 54, Color("422006"), 8, Color("fbbf24"))
			h.draw_circle(Vector2(px + w * 0.5, y + 59), 20.0, Color("f59e0b"))
			h.txt("♛", px + w * 0.5, y + 60, 18, Color("422006"), h.FONT, 1)
		else:
			h.panel(px + w * 0.5 - 56, y + 32, 112, 54, Color("064e3b"), 6, Color("34d399"))
			h.txt("৳ TAKA", px + w * 0.5, y + 60, 18, Color("a7f3d0"), h.FONT, 1)
		if g != null:
			var bal := "ব্যালান্স: %d LB" % int(g.economy_j.lb_balance()) if is_lb else "ব্যালান্স: %d TK" % int(g.coins)
			h.txt(bal, px, y + 104, 12, INK_ACCENT, h.bn, 0, w)
		var ny := _draw_wrapped(h, "ব্যবহার: " + str(spec.get("uses_bn", "")), px, y + 126, w, 10, INK_DARK, h.bn, 5)
		_draw_wrapped(h, "আয়ের উৎস: " + str(spec.get("income_bn", "")), px, ny + 6.0, w, 10, INK_MUTED, h.bn, 5)

func _draw_vehicle_spread(h, g, lx: float, rx: float, y: float, w: float, ph: float):
	if g == null or g.get("Fleet") == null: return
	var v: Array = g.Fleet.STOCK[idx % g.Fleet.STOCK.size()]
	var vname := str(v[0]).replace("   ", " ")
	var kmh := roundi(float(v[6]) * 3.6)
	var vtype := "BIKE" if str(v[10]).to_upper() == "BIKE" else "CAR"
	_page_title(h, lx, y, w, vname)
	_draw_vehicle_preview(h, lx, y + 32, w, 78.0, vtype, h.ui_t * 0.85, Color("38bdf8"))
	h.txt("GROUP: %s • %d kg" % [str(v[10]), int(v[5])], lx, y + 122, 10, INK_ACCENT, h.FONT, 0, w)
	_draw_ink_bar(h, lx, y + 138, w, float(kmh), 260.0, Color("0284c7"), "SPEED")
	_draw_ink_bar(h, lx, y + 160, w, float(v[7]), 20.0, Color("d97706"), "ACCEL")
	_draw_ink_bar(h, lx, y + 182, w, float(v[8]) * 35.0, 100.0, Color("16a34a"), "CTRL")

	_page_title(h, rx, y, w, "GARAGE & BOOST")
	var ny := _draw_wrapped(h, "• ৭ এরিয়ায় মোট ১২৬টি গাড়ি, SUV, ৬-চাকার রেঞ্জ, জিপ, ট্রাক, সাইকেল ও স্পিডবোট আছে।", rx, y + 42, w, 11, INK_DARK, h.bn, 4)
	ny = _draw_wrapped(h, "• Rare বা তার ওপরের টিয়ারের গাড়ি/বাইকে BOOST বাটন চালু হয়।", rx, ny + 6.0, w, 11, INK_DARK, h.bn, 3)
	_draw_wrapped(h, "• ওয়ার্কশপে রিপেয়ার, আপগ্রেড ও রেজিস্ট্রেশন করা যায়।", rx, ny + 6.0, w, 11, INK_MUTED, h.bn, 3)
	_draw_video_btn(h, rx, y + ph - 34, w, "guide_vehicle_%02d" % (idx % 24))

func _draw_systems_spread(h, lx: float, rx: float, y: float, w: float, ph: float):
	var arr: Array = catalog.get("empire_dressup", [])
	if arr.is_empty(): return
	for side in 2:
		var e: Dictionary = arr[(idx + side) % arr.size()]
		var px := lx if side == 0 else rx
		_page_title(h, px, y, w, str(e.get("title", "")))
		_draw_wrapped(h, str(e.get("desc_bn", "")), px, y + 44, w, 11, INK_DARK, h.bn, 8)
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
