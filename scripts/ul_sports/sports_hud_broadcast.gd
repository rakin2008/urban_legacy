extends Control
## Broadcast-Style Football & Cricket Match HUD (matches reference screenshots):
## - Top-left scoreboard: [Crest] HOM 0 - 0 AWY [Crest] | 03:35 | 1st half
## - Penalty shootout tracker: ● ○ ○ ○ ○  1 / ○ ○ ○ ○ ○  0 | PENALTIES
## - Cricket live scoreboard: MIR 42/2 (3.2) | TGT 55 | NEED 13 (10b)
## - Active player golden triangle & secondary switch marker helpers

var snapshot: Dictionary = {}
var accent_gold := Color("f5c542")
var bg_dark := Color(0.06, 0.09, 0.14, 0.88)

func update_state(snap: Dictionary) -> void:
	snapshot = snap.duplicate(true)
	queue_redraw()

func _draw() -> void:
	if snapshot.is_empty():
		return
	var sport := str(snapshot.get("sport", "football"))
	if sport == "football":
		_draw_football_scoreboard()
	else:
		_draw_cricket_scoreboard()

func _draw_football_scoreboard() -> void:
	var font := ThemeDB.fallback_font
	var phase := str(snapshot.get("phase", "idle"))
	var h_col: Color = snapshot.get("home_color", Color("1546a0"))
	var a_col: Color = snapshot.get("away_color", Color("f2f4f8"))
	var h_code := str(snapshot.get("home_code", "HOM"))
	var a_code := str(snapshot.get("away_code", "AWY"))
	var sc: Array = snapshot.get("score", [0, 0])

	if phase == "penalties":
		# Shootout dot tracker (matches screenshot 9)
		var rect := Rect2(20, 18, 258, 72)
		draw_rect(rect, bg_dark, true)
		var so: Array = snapshot.get("shootout", [[], []])
		var rows := [
			{"label": h_code, "col": h_col, "dots": so[0], "score": int(sc[0]), "y": 40.0},
			{"label": a_code, "col": a_col, "dots": so[1], "score": int(sc[1]), "y": 64.0},
		]
		for row in rows:
			draw_rect(Rect2(26, row.y - 11, 5, 16), row.col, true)
			draw_string(font, Vector2(36, row.y + 3), str(row.label), HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color.WHITE)
			var dots: Array = row.dots
			for i in 5:
				var cx := 94.0 + float(i) * 20.0
				var cy := float(row.y) - 2.0
				if i < dots.size():
					var dc := Color("3ddc84") if bool(dots[i]) else Color("ff5252")
					draw_circle(Vector2(cx, cy), 6.0, dc)
				else:
					draw_arc(Vector2(cx, cy), 6.0, 0.0, TAU, 16, Color(1, 1, 1, 0.55), 1.5)
			draw_string(font, Vector2(214, row.y + 3), str(row.score), HORIZONTAL_ALIGNMENT_LEFT, -1, 15, accent_gold)
		draw_string(font, Vector2(26, 86), "PENALTIES", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color(1, 1, 1, 0.78))
		return

	# Regular broadcast scoreboard (matches screenshot 3 & 7)
	var bar := Rect2(20, 18, 280, 34)
	draw_rect(bar, bg_dark, true)
	draw_rect(Rect2(20, 18, 5, 34), h_col, true)
	draw_string(font, Vector2(32, 41), h_code, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color.WHITE)
	var score_str := "%d - %d" % [int(sc[0]), int(sc[1])]
	draw_string(font, Vector2(82, 41), score_str, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, accent_gold)
	draw_string(font, Vector2(142, 41), a_code, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color.WHITE)
	draw_rect(Rect2(196, 18, 5, 34), a_col, true)
	draw_string(font, Vector2(216, 41), str(snapshot.get("clock_text", "00:00")), HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color.WHITE)

	var half_label := "1st half" if int(snapshot.get("half", 1)) == 1 else "2nd half"
	if phase == "half_time":
		half_label = "HALF TIME"
	elif phase == "finished":
		half_label = "FULL TIME"
	draw_string(font, Vector2(24, 68), half_label, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(1, 1, 1, 0.85))

func _draw_cricket_scoreboard() -> void:
	var font := ThemeDB.fallback_font
	var bar := Rect2(20, 18, 320, 52)
	draw_rect(bar, bg_dark, true)
	draw_rect(Rect2(20, 18, 5, 52), accent_gold, true)
	draw_string(font, Vector2(34, 41), str(snapshot.get("score_text", "MIR 0/0 (0.0)")), HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color.WHITE)
	var sub := "INNINGS %d" % int(snapshot.get("innings", 1))
	if bool(snapshot.get("super_over", false)):
		sub = "SUPER OVER"
	var tgt := int(snapshot.get("target", 0))
	if tgt > 0:
		sub = "TGT %d  •  NEED %d (%db)" % [tgt, int(snapshot.get("need_runs", 0)), int(snapshot.get("balls_left", 0))]
	draw_string(font, Vector2(34, 61), sub, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, accent_gold)

func draw_player_marker(screen_pos: Vector2, is_primary: bool) -> void:
	# Golden triangle above active player, subtle green marker above next switch target
	if is_primary:
		var pts := PackedVector2Array([
			screen_pos + Vector2(-9, -18),
			screen_pos + Vector2(9, -18),
			screen_pos + Vector2(0, -4),
		])
		draw_colored_polygon(pts, accent_gold)
		draw_polyline(PackedVector2Array([pts[0], pts[1], pts[2], pts[0]]), Color.BLACK, 1.4)
	else:
		var pts := PackedVector2Array([
			screen_pos + Vector2(-6, -13),
			screen_pos + Vector2(6, -13),
			screen_pos + Vector2(0, -4),
		])
		draw_colored_polygon(pts, Color("3ddc84"))

func draw_cricket_timing_ring(screen_pos: Vector2, timing_error: float, is_bowling: bool = false) -> void:
	var err := absf(timing_error)
	var col := Color("22c55e") if err < 0.11 else (accent_gold if err < 0.22 else Color("38bdf8"))
	var rad := clampf(14.0 + err * 54.0, 14.0, 44.0)
	draw_arc(screen_pos, 18.0, 0.0, TAU, 32, Color(0.96, 0.77, 0.26, 0.75), 2.5, true)
	draw_arc(screen_pos, rad, 0.0, TAU, 32, col, 3.2, true)
	if is_bowling:
		draw_line(screen_pos + Vector2(0, -42), screen_pos, Color(0.98, 0.85, 0.24, 0.80), 2.6, true)

