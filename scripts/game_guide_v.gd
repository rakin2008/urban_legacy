extends RefCounted
## URBAN LEGACY — Expandable Master Game Guide Encyclopedia (Living Guidebook).
## Loads story/game_guide_catalog.json + live Fleet.STOCK + arsenal_w + red_vs_blue_w + civic_tv_v.
## Covers 10 categories: CHARS (12), BOSSES (17), MAP, MISSIONS, WEAPONS, ITEMS, SERVICES (Hotlines),
## CURRENCY (TK & LB), VEHICLES (24 + Showrooms/Workshop), and EMPIRE (Factories/HR/Dress Up).
## Every profile, weapon, vehicle & feature supports plug-and-play .ogv clips in res://assets/guide_videos/.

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
	["empire", "EMPIRE"]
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
	video_status_msg = "Slot ready: assets/guide_videos/" + slot_id + ".ogv (video pending)"
	if g != null and g.has_method("toast"):
		g.toast("ভিডিও স্লট রেডি: " + slot_id + ".ogv")
	return false

func _draw_bar(h, x: float, y: float, w: float, val: float, max_val: float, col: Color, lbl: String):
	h.txt(lbl, x, y + 6, 11, h.SKY, h.FONT)
	h.rect(x + 84, y + 2, w - 124, 9, Color("142736"))
	h.rect(x + 84, y + 2, maxf(4.0, (w - 124) * clampf(val / maxf(1.0, max_val), 0.0, 1.0)), 9, col)
	h.txt("%d" % roundi(val), x + w, y + 6, 11, h.PAPER, h.FONT, 2)

func draw(h, dx: float, dy: float, dw: float, dh: float):
	ensure_loaded()
	var g = h.g
	h.txt("GAME GUIDE  /  সম্পূর্ণ এনসাইক্লোপিডিয়া", dx + 18, dy + 25, 19, h.SUN, h.bn)
	h.txt("লাইভ ডেটা + অ্যানিমে ভিডিও স্লট (%d এন্ট্রি)" % total_entries(g), dx + 18, dy + 46, 12, h.SKY, h.bn, 0, dw - 76)

	# 2 rows × 5 tabs so all 10 categories stay readable and touch-friendly
	var cols := 5
	var gap := 5.0
	var tw := (dw - 36.0 - gap * float(cols - 1)) / float(cols)
	for i in TABS.size():
		var tb: Array = TABS[i]
		var r := int(i / cols)
		var c := i % cols
		var tx := dx + 18.0 + float(c) * (tw + gap)
		var ty := dy + 60.0 + float(r) * 34.0
		h.btn("guide_tab_" + str(tb[0]), str(tb[1]), tx, ty, tw, 29, tab == str(tb[0]), 11)

	var body_y := dy + 132.0
	var body_h := dh - 188.0
	var body_w := dw - 36.0
	h.panel(dx + 18, body_y, body_w, body_h, Color("081624"), 10, Color(0.32, 0.92, 0.84, 0.30))

	var cnt := maxi(1, count_for(tab, g))
	idx = posmod(idx, cnt)
	match tab:
		"chars": _draw_blue_char(h, g, dx + 28, body_y + 14, body_w - 20)
		"bosses": _draw_red_boss(h, g, dx + 28, body_y + 14, body_w - 20)
		"map": _draw_map_area(h, dx + 28, body_y + 14, body_w - 20)
		"missions": _draw_missions(h, g, dx + 28, body_y + 14, body_w - 20)
		"weapons": _draw_weapon(h, g, dx + 28, body_y + 14, body_w - 20)
		"items": _draw_item(h, dx + 28, body_y + 14, body_w - 20)
		"services": _draw_hotline(h, g, dx + 28, body_y + 14, body_w - 20)
		"currency": _draw_currency(h, g, dx + 28, body_y + 14, body_w - 20)
		"vehicles": _draw_vehicle(h, g, dx + 28, body_y + 14, body_w - 20)
		"empire": _draw_empire(h, g, dx + 28, body_y + 14, body_w - 20)

	# Bottom pager + video status
	var py := dy + dh - 48.0
	h.btn("guide_prev", "‹ PREV", dx + 18, py, 94, 34, false, 13)
	h.txt("%d / %d" % [idx + 1, cnt], dx + dw * 0.5, py + 17, 13, h.SEA, h.FONT, 1)
	h.btn("guide_next", "NEXT ›", dx + dw - 112, py, 94, 34, false, 13)
	if not video_status_msg.is_empty():
		h.txt(video_status_msg, dx + dw * 0.5, body_y + body_h - 14, 10, h.SUN, h.FONT, 1, body_w - 16)

func _draw_video_btn(h, x: float, y: float, w: float, slot_id: String):
	var ready_v := video_exists(slot_id)
	var lbl := "▶ WATCH ANIME VIDEO" if ready_v else "🎬 VIDEO SLOT (" + slot_id + ".ogv)"
	h.btn("guide_vid_" + slot_id, lbl, x, y, w, 34, ready_v, 11)

func _draw_blue_char(h, _g, x: float, y: float, w: float):
	var arr: Array = catalog.get("blue_characters", [])
	if arr.is_empty(): return
	var c: Dictionary = arr[idx % arr.size()]
	var p_i: int = clampi(int(c.get("index", 0)), 0, 11)
	h.portrait(p_i, Rect2(x, y, 74, 74))
	h.txt("%s  •  BLUE TEAM" % str(c.get("name", "")), x + 86, y + 16, 17, h.SUN, h.FONT, 0, w - 90)
	h.txt(str(c.get("role", "")), x + 86, y + 37, 13, h.SEA, h.FONT, 0, w - 90)
	h.txt("SKILL: " + str(c.get("skill_name", "")), x + 86, y + 58, 12, h.PAPER, h.FONT, 0, w - 90)
	_draw_bar(h, x, y + 86, w, float(c.get("power", 80)), 100.0, Color("38bdf8"), "POWER")
	h.txt("স্কিল কীভাবে কাজ করে: " + str(c.get("skill_how_bn", "")), x, y + 114, 13, h.PAPER, h.bn, 0, w)
	h.txt("পরিচিতি: " + str(c.get("details_bn", "")), x, y + 142, 12, h.SKY, h.bn, 0, w)
	h.txt("লাইফস্টাইল: " + str(c.get("lifestyle_bn", "")), x, y + 170, 12, h.SKY, h.bn, 0, w)
	_draw_video_btn(h, x, y + 202, w, str(c.get("video_slot", "")))

func _draw_red_boss(h, _g, x: float, y: float, w: float):
	var arr: Array = catalog.get("red_characters", [])
	if arr.is_empty(): return
	var c: Dictionary = arr[idx % arr.size()]
	var badge_col := Color("38bdf8") if str(c.get("id", "")) == "ULC_12" else (Color("facc15") if str(c.get("id", "")) == "ULC_17" else Color("ef4444"))
	h.panel(x, y, 64, 64, Color("1a2634"), 10, badge_col)
	h.txt(str(c.get("id", "")).replace("ULC_", "#"), x + 32, y + 32, 20, badge_col, h.FONT, 1)
	h.txt("%s  •  %s" % [str(c.get("name", "")), str(c.get("faction", "")).to_upper()], x + 76, y + 16, 16, badge_col, h.FONT, 0, w - 80)
	h.txt("%s  •  %s" % [str(c.get("role", "")), str(c.get("area", ""))], x + 76, y + 38, 12, h.PAPER, h.FONT, 0, w - 80)
	h.txt("পোশাক: " + str(c.get("outfit_bn", "")), x + 76, y + 57, 11, h.SKY, h.bn, 0, w - 80)
	_draw_bar(h, x, y + 80, w, float(c.get("power", 85)), 100.0, badge_col, "POWER")
	h.txt("অতীত ও ব্যাকগ্রাউন্ড: " + str(c.get("background_bn", "")), x, y + 108, 12, h.PAPER, h.bn, 0, w)
	h.txt("ব্যক্তিত্ব: " + str(c.get("personality_bn", "")), x, y + 138, 12, h.SKY, h.bn, 0, w)
	var sn := str(c.get("special_note_bn", ""))
	if not sn.is_empty():
		h.txt(sn, x, y + 168, 12, h.SUN, h.bn, 0, w)
	_draw_video_btn(h, x, y + 202, w, str(c.get("video_slot", "")))

func _draw_map_area(h, x: float, y: float, w: float):
	var arr: Array = catalog.get("map_areas", [])
	if arr.is_empty(): return
	var m: Dictionary = arr[idx % arr.size()]
	var d := clampi(int(m.get("danger", 1)), 1, 5)
	var stars := ""
	for s in 5:
		stars += "★" if s < d else "☆"
	h.txt(str(m.get("zone", "")), x, y + 20, 18, h.SUN, h.FONT, 0, w)
	h.txt("স্টাইল: " + str(m.get("style", "")), x, y + 46, 13, h.SEA, h.bn, 0, w)
	h.txt("নিয়ন্ত্রণ: " + str(m.get("gang", "")), x, y + 72, 13, h.PAPER, h.bn, 0, w)
	h.txt("ডেঞ্জার লেভেল: " + stars + " (%d/5)" % d, x, y + 98, 14, Color("ef4444") if d >= 4 else h.SUN, h.bn)
	h.txt("কাজ ও আকর্ষণ:", x, y + 132, 13, h.SEA, h.bn)
	h.txt(str(m.get("tasks_bn", "")), x, y + 158, 13, h.PAPER, h.bn, 0, w)

func _draw_missions(h, g, x: float, y: float, w: float):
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
			ch_sub = "মিশন সংখ্যা: %dটি (কোনো পাজল নেই!)" % (ch.get("missions", []) as Array).size()
	h.txt("RED VS BLUE CAMPAIGN", x, y + 18, 18, h.SUN, h.ITALIC)
	h.txt("MAIN %d/%d  •  SIDE %d/%d (২৭টি এলাকা)" % [mc, mt, sc, st], x, y + 44, 13, h.SEA, h.bn)
	h.panel(x, y + 66, w, 90, Color("102436"), 8, Color(0.32, 0.92, 0.84, 0.3))
	h.txt("অধ্যায় %d: %s" % [idx + 1, ch_title], x + 12, y + 96, 15, h.PAPER, h.bn, 0, w - 24)
	h.txt(ch_sub, x + 12, y + 126, 12, h.SKY, h.bn, 0, w - 24)
	h.txt("প্রতিটি মিশনের শুরুতে অ্যানিমে ইন্ট্রো ও বড় অ্যাকশন ফাইট সাপোর্ট যুক্ত আছে।", x, y + 184, 12, h.SKY, h.bn, 0, w)

func _draw_weapon(h, g, x: float, y: float, w: float):
	if g == null or g.get("arsenal_w") == null: return
	var arr: Array = g.arsenal_w.WEAPONS
	var wp: Dictionary = arr[idx % arr.size()]
	var zoom_txt := "  •  SCOPE %.0f×" % float(wp.scope_zoom) if float(wp.scope_zoom) > 1.5 else ""
	h.txt("%s  [%s%s]" % [str(wp.name), str(wp.cat), zoom_txt], x, y + 18, 16, h.SUN, h.FONT, 0, w)
	h.txt(str(wp.desc_bn), x, y + 40, 12, h.PAPER, h.bn, 0, w)
	_draw_bar(h, x, y + 62, w, float(wp.damage), 100.0, Color("ef4444"), "DAMAGE")
	_draw_bar(h, x, y + 84, w, float(wp.fire_rate), 100.0, Color("f59e0b"), "FIRE RATE")
	_draw_bar(h, x, y + 106, w, float(wp.range_m), 400.0, Color("38bdf8"), "RANGE (m)")
	_draw_bar(h, x, y + 128, w, float(wp.accuracy), 100.0, Color("4ade80"), "ACCURACY")
	h.txt("MAG: %d  •  RELOAD: %.1fs  •  PRICE: %s" % [int(wp.mag), float(wp.reload_s), "FREE STARTER" if int(wp.price_tk) == 0 else ("TK %d" % int(wp.price_tk))], x, y + 162, 12, h.SEA, h.FONT)
	_draw_video_btn(h, x, y + 196, w, str(wp.video_slot))

func _draw_item(h, x: float, y: float, w: float):
	var arr: Array = catalog.get("items", [])
	if arr.is_empty(): return
	var it: Dictionary = arr[idx % arr.size()]
	h.txt(str(it.get("name", "")), x, y + 22, 20, h.SUN, h.FONT)
	h.txt("মূল্য: " + str(it.get("price", "")), x, y + 52, 14, h.SEA, h.bn)
	h.txt("কাজ ও প্রভাব:", x, y + 86, 13, h.SKY, h.bn)
	h.txt(str(it.get("effect_bn", "")), x, y + 114, 14, h.PAPER, h.bn, 0, w)
	h.txt("টিপ: মেডিসিন ও ভ্যাকসিন লবির INVENTORY এবং ম্যাপের পাশের MED/VAC বাটনে পাওয়া যায়।", x, y + 168, 12, h.SKY, h.bn, 0, w)

func _draw_hotline(h, _g, x: float, y: float, w: float):
	var arr: Array = catalog.get("hotlines", [])
	if arr.is_empty(): return
	var hl: Dictionary = arr[idx % arr.size()]
	var num := str(hl.get("num", "999"))
	h.panel(x, y, 108, 64, Color("7f1d1d"), 10, h.SUN)
	h.txt("☎ " + num, x + 54, y + 32, 24, h.PAPER, h.FONT, 1)
	h.txt(str(hl.get("name", "")), x + 120, y + 20, 17, h.SUN, h.FONT, 0, w - 122)
	h.txt("ডায়াল করলে যা আসবে:", x + 120, y + 46, 12, h.SEA, h.bn)
	h.txt(str(hl.get("desc_bn", "")), x, y + 92, 13, h.PAPER, h.bn, 0, w)
	h.btn("guide_dial_" + num, "📞 CALL %s NOW" % num, x, y + 136, w, 40, true, 15)
	h.txt("সকল জরুরি নম্বর: 999 • 199 • 102 • 100 • 16163 • 109 • 16263", x, y + 196, 11, h.SKY, h.bn, 0, w)

func _draw_currency(h, g, x: float, y: float, w: float):
	var cur: Dictionary = catalog.get("currency", {})
	var is_lb := (idx % 2) == 1
	var spec: Dictionary = cur.get("lb" if is_lb else "taka", {})
	var bal_txt := ""
	if g != null:
		bal_txt = "তোমার ব্যালান্স: %d LB" % int(g.economy_j.lb_balance()) if is_lb else "তোমার ব্যালান্স: %d TK" % int(g.coins)
	h.txt("LEGACY BOND (LB)" if is_lb else "BANGLADESHI TAKA (TK)", x, y + 20, 19, h.SEA if is_lb else h.SUN, h.ITALIC)
	h.txt(bal_txt, x, y + 46, 14, h.PAPER, h.bn)
	h.txt("কেমন দেখতে: " + str(spec.get("look_bn", "")), x, y + 78, 12, h.SKY, h.bn, 0, w)
	h.txt("কোথায় কাজ করে: " + str(spec.get("uses_bn", "")), x, y + 114, 12, h.PAPER, h.bn, 0, w)
	h.txt("আয়ের উৎস (Income): " + str(spec.get("income_bn", "")), x, y + 150, 12, h.SUN, h.bn, 0, w)

func _draw_vehicle(h, g, x: float, y: float, w: float):
	if g == null or g.get("Fleet") == null: return
	var v: Array = g.Fleet.STOCK[idx % g.Fleet.STOCK.size()]
	var vname := str(v[0]).replace("   ", " ")
	var vgroup := str(v[10])
	var kmh := roundi(float(v[6]) * 3.6)
	h.txt("%s  •  [%s]" % [vname, vgroup], x, y + 20, 18, h.SUN, h.FONT, 0, w)
	h.txt("ওজন: %d kg  •  দৈর্ঘ্য: %.2fm  •  সর্বোচ্চ গতি: ~%d KM/H" % [int(v[5]), float(v[3]), kmh], x, y + 46, 12, h.SEA, h.bn)
	_draw_bar(h, x, y + 72, w, float(kmh), 260.0, Color("38bdf8"), "TOP SPEED")
	_draw_bar(h, x, y + 96, w, float(v[7]), 20.0, Color("f59e0b"), "ACCEL")
	_draw_bar(h, x, y + 120, w, float(v[8]) * 35.0, 100.0, Color("4ade80"), "HANDLING")
	h.txt("শোরুম, ওয়ার্কশপ ও গ্যারেজে গিয়ে টেস্ট ড্রাইভ, কাস্টমাইজ ও মেরামত করা যায়।", x, y + 158, 12, h.SKY, h.bn, 0, w)
	_draw_video_btn(h, x, y + 196, w, "guide_vehicle_%02d" % (idx % 24))

func _draw_empire(h, _g, x: float, y: float, w: float):
	var arr: Array = catalog.get("empire_dressup", [])
	if arr.is_empty(): return
	var e: Dictionary = arr[idx % arr.size()]
	h.txt(str(e.get("title", "")), x, y + 22, 19, h.SUN, h.FONT, 0, w)
	h.txt(str(e.get("desc_bn", "")), x, y + 58, 13, h.PAPER, h.bn, 0, w)
	h.txt("প্রতিটি ফ্যাক্টরি, শোরুম, ওয়ার্কশপ, গ্যারেজ ও ড্রেস-আপের আলাদা ভিডিও স্লট রেডি আছে!", x, y + 128, 12, h.SEA, h.bn, 0, w)
	_draw_video_btn(h, x, y + 196, w, str(e.get("video_slot", "")))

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
