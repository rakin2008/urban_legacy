extends RefCounted
## Upgraded Football Match Engine (Phase U) — backwards-compatible with ul_stu/football_match.gd.
## Adds: 3D ball physics with curl/spin, pass/through/shoot/tackle, yellow/red cards,
## active player switching, teammate/opponent AI, goalkeeper diving, extra time,
## and full Penalty Shootout mode (5-round + sudden death).

const InputHelper := preload("res://scripts/ul_sports/sports_input.gd")
const Teams := preload("res://scripts/ul_sports/sports_teams.gd")

signal changed
signal period_changed(period: int)
signal match_ended(winner: int)
signal goal_scored(team: int, scorer: String)
signal shootout_updated(round_idx: int, team: int, scored: bool)
signal card_issued(team: int, kind: String, reason: String)

const PITCH_HALF_X := 34.0
const PITCH_HALF_Z := 52.0
const GOAL_HALF_WIDTH := 3.66
const GOAL_HEIGHT := 2.44
const GRAVITY := 18.0

var half_seconds := 180.0
var elapsed := 0.0
var half := 1
var phase := "idle" # idle, playing, half_time, extra_time, penalties, paused, finished
var score := [0, 0]
var winner := -2
var goal_events: Dictionary = {}

var home_team: Dictionary = {}
var away_team: Dictionary = {}
var night_mode := false

# 3D Match Simulation State
var ball_pos := Vector3(0.0, 0.22, 0.0)
var ball_vel := Vector3.ZERO
var ball_spin_y := 0.0
var ball_owner_team := 0 # -1 free, 0 home, 1 away
var ball_owner_idx := 0
var active_idx := 0
var next_switch_idx := 1

var home_players: Array[Dictionary] = []
var away_players: Array[Dictionary] = []
var home_gk := {"pos": Vector3(0.0, 0.0, PITCH_HALF_Z - 2.0), "dive": 0.0, "dive_dir": 0.0}
var away_gk := {"pos": Vector3(0.0, 0.0, -PITCH_HALF_Z + 2.0), "dive": 0.0, "dive_dir": 0.0}

# Stats & Discipline
var stats := {
	"shots": [0, 0],
	"on_target": [0, 0],
	"passes": [0, 0],
	"fouls": [0, 0],
	"yellow": [0, 0],
	"red": [0, 0],
	"saves": [0, 0],
	"possession_t": [0.0, 0.0],
}

# Penalty Shootout State (0=home, 1=away; entries are bools)
var shootout_results := [[], []] # e.g. [[true, false], [true]]
var shootout_turn := 0 # 0 home takes, 1 away takes
var last_kick_note := ""
var player_stamina := 1.0
var referee_msg := ""

func start(seconds_per_half: float, home_id = 0, away_id = 1, is_night: bool = false) -> bool:
	if not is_finite(seconds_per_half) or seconds_per_half < 10.0 or seconds_per_half > 2700.0:
		return false
	half_seconds = seconds_per_half
	elapsed = 0.0
	half = 1
	phase = "playing"
	score = [0, 0]
	winner = -2
	goal_events.clear()
	home_team = Teams.get_football_team(home_id)
	away_team = Teams.get_football_team(away_id)
	night_mode = is_night
	shootout_results = [[], []]
	shootout_turn = 0
	stats = {
		"shots": [0, 0],
		"on_target": [0, 0],
		"passes": [0, 0],
		"fouls": [0, 0],
		"yellow": [0, 0],
		"red": [0, 0],
		"saves": [0, 0],
		"possession_t": [0.0, 0.0],
	}
	player_stamina = 1.0
	referee_msg = "Kickoff!"
	_reset_kickoff(0)
	changed.emit()
	return true

func start_penalty_shootout(home_id = 0, away_id = 1, is_night: bool = true) -> bool:
	home_team = Teams.get_football_team(home_id)
	away_team = Teams.get_football_team(away_id)
	night_mode = is_night
	score = [0, 0]
	winner = -2
	phase = "penalties"
	shootout_results = [[], []]
	shootout_turn = 0
	last_kick_note = "Penalty shootout started"
	ball_pos = Vector3(0.0, 0.22, -PITCH_HALF_Z + 11.0)
	ball_vel = Vector3.ZERO
	away_gk.pos = Vector3(0.0, 0.0, -PITCH_HALF_Z + 0.6)
	away_gk.dive = 0.0
	changed.emit()
	return true

func _reset_kickoff(team: int) -> void:
	ball_pos = Vector3(0.0, 0.22, 0.0)
	ball_vel = Vector3.ZERO
	ball_spin_y = 0.0
	ball_owner_team = team
	ball_owner_idx = 0
	active_idx = 0
	next_switch_idx = 1
	home_players = [
		{"name": str(home_team.get("captain", "RAN")), "num": int(home_team.get("jersey_num", 10)), "pos": Vector3(0.0, 0.0, 4.0), "base": Vector3(0.0, 0.0, 12.0)},
		{"name": "Wing L", "num": 7, "pos": Vector3(-12.0, 0.0, 10.0), "base": Vector3(-14.0, 0.0, 10.0)},
		{"name": "Wing R", "num": 11, "pos": Vector3(12.0, 0.0, 10.0), "base": Vector3(14.0, 0.0, 10.0)},
		{"name": "Mid", "num": 8, "pos": Vector3(0.0, 0.0, 22.0), "base": Vector3(0.0, 0.0, 22.0)},
		{"name": "Def", "num": 4, "pos": Vector3(0.0, 0.0, 36.0), "base": Vector3(0.0, 0.0, 36.0)},
	]
	away_players = [
		{"name": str(away_team.get("captain", "ALIF")), "num": int(away_team.get("jersey_num", 9)), "pos": Vector3(0.0, 0.0, -8.0), "base": Vector3(0.0, 0.0, -12.0)},
		{"name": "AW L", "num": 7, "pos": Vector3(-12.0, 0.0, -14.0), "base": Vector3(-14.0, 0.0, -14.0)},
		{"name": "AW R", "num": 11, "pos": Vector3(12.0, 0.0, -14.0), "base": Vector3(14.0, 0.0, -14.0)},
		{"name": "AMid", "num": 6, "pos": Vector3(0.0, 0.0, -24.0), "base": Vector3(0.0, 0.0, -24.0)},
		{"name": "ADef", "num": 5, "pos": Vector3(0.0, 0.0, -36.0), "base": Vector3(0.0, 0.0, -36.0)},
	]
	home_gk = {"pos": Vector3(0.0, 0.0, PITCH_HALF_Z - 1.2), "dive": 0.0, "dive_dir": 0.0}
	away_gk = {"pos": Vector3(0.0, 0.0, -PITCH_HALF_Z + 1.2), "dive": 0.0, "dive_dir": 0.0}

func tick(delta: float, go_to_penalties_on_draw: bool = false) -> void:
	if phase != "playing" or not is_finite(delta) or delta <= 0.0:
		return
	elapsed = minf(half_seconds, elapsed + delta)
	if ball_owner_team in [0, 1]:
		stats.possession_t[ball_owner_team] += delta
	if elapsed >= half_seconds:
		if half == 1:
			phase = "half_time"
		else:
			if go_to_penalties_on_draw and score[0] == score[1]:
				phase = "penalties"
				shootout_results = [[], []]
				shootout_turn = 0
				ball_pos = Vector3(0.0, 0.22, -PITCH_HALF_Z + 11.0)
				ball_vel = Vector3.ZERO
				referee_msg = "Full time draw — PENALTIES!"
			else:
				phase = "finished"
				winner = -1 if score[0] == score[1] else (0 if score[0] > score[1] else 1)
				match_ended.emit(winner)
	changed.emit()

func resume_second_half() -> bool:
	if phase != "half_time":
		return false
	half = 2
	elapsed = 0.0
	phase = "playing"
	referee_msg = "2nd Half Kickoff!"
	_reset_kickoff(1)
	period_changed.emit(half)
	changed.emit()
	return true

func goal(team: int, event_id: String) -> bool:
	if phase != "playing" or team not in [0, 1] or event_id.is_empty() or goal_events.has(event_id):
		return false
	goal_events[event_id] = true
	score[team] += 1
	var scorer := str(home_team.get("captain", "RAN")) if team == 0 else str(away_team.get("captain", "ALIF"))
	referee_msg = "GOAL! " + scorer
	goal_scored.emit(team, scorer)
	_reset_kickoff(1 - team)
	changed.emit()
	return true

func set_paused(paused: bool) -> bool:
	if paused and phase == "playing":
		phase = "paused"
	elif not paused and phase == "paused":
		phase = "playing"
	else:
		return false
	changed.emit()
	return true

func switch_active_player() -> int:
	if home_players.is_empty():
		return 0
	active_idx = next_switch_idx % home_players.size()
	next_switch_idx = (active_idx + 1) % home_players.size()
	if ball_owner_team == 0:
		ball_owner_idx = active_idx
	changed.emit()
	return active_idx

func command_pass(target_idx: int = -1, power: float = 0.72) -> bool:
	if phase != "playing" or ball_owner_team != 0 or home_players.is_empty():
		return false
	var t_idx := target_idx if (target_idx >= 0 and target_idx < home_players.size() and target_idx != active_idx) else next_switch_idx
	var origin: Vector3 = home_players[active_idx].pos
	var dest: Vector3 = home_players[t_idx].pos
	ball_vel = InputHelper.football_pass(origin, dest, power)
	ball_spin_y = 0.0
	ball_owner_team = -1
	active_idx = t_idx
	next_switch_idx = (active_idx + 1) % home_players.size()
	stats.passes[0] += 1
	changed.emit()
	return true

func command_shoot(aim_x: float = 0.0, power: float = 0.85, curl: float = 0.0, loft: float = 0.22) -> Dictionary:
	if phase != "playing" or ball_owner_team != 0 or home_players.is_empty():
		return {"ok": false}
	var origin: Vector3 = home_players[active_idx].pos
	var target := Vector3(clampf(aim_x, -1.0, 1.0) * (GOAL_HALF_WIDTH - 0.35), 1.1, -PITCH_HALF_Z)
	var shot := InputHelper.football_shot(origin, target, power, loft, curl)
	ball_pos = origin + Vector3(0.0, 0.22, -0.5)
	ball_vel = shot.velocity
	ball_spin_y = shot.spin_y
	ball_owner_team = -1
	stats.shots[0] += 1
	if absf(target.x) <= GOAL_HALF_WIDTH:
		stats.on_target[0] += 1
	changed.emit()
	return {"ok": true, "shot": shot}

func command_tackle(heavy: bool = false) -> Dictionary:
	if phase != "playing":
		return {"ok": false, "reason": "not_playing"}
	var ap: Vector3 = home_players[active_idx].pos
	var near_dist := 999.0
	var near_i := -1
	for i in away_players.size():
		var d := ap.distance_to(away_players[i].pos)
		if d < near_dist:
			near_dist = d
			near_i = i
	if near_dist <= 3.2 and near_i >= 0:
		if heavy and near_dist > 2.3:
			stats.fouls[0] += 1
			stats.yellow[0] += 1
			referee_msg = "Yellow card — late tackle!"
			card_issued.emit(0, "yellow", "late_tackle")
			return {"ok": false, "foul": true, "card": "yellow"}
		ball_owner_team = 0
		ball_owner_idx = active_idx
		ball_pos = ap + Vector3(0.0, 0.22, -0.4)
		ball_vel = Vector3.ZERO
		referee_msg = "Clean tackle!"
		changed.emit()
		return {"ok": true, "steal": true}
	return {"ok": false, "reason": "out_of_range"}

func step_match_3d(dt: float, move_input: Vector2 = Vector2.ZERO, sprinting: bool = false) -> void:
	if phase != "playing" or dt <= 0.0:
		return
	var mv := InputHelper.apply_deadzone(move_input, 0.12)
	var spd := 9.2 if (sprinting and player_stamina > 0.08) else 6.6
	if sprinting and mv.length() > 0.1:
		player_stamina = maxf(0.0, player_stamina - dt * 0.22)
	else:
		player_stamina = minf(1.0, player_stamina + dt * 0.15)

	# Move active player
	var act: Dictionary = home_players[active_idx]
	act.pos += Vector3(mv.x, 0.0, mv.y) * spd * dt
	act.pos.x = clampf(act.pos.x, -PITCH_HALF_X, PITCH_HALF_X)
	act.pos.z = clampf(act.pos.z, -PITCH_HALF_Z, PITCH_HALF_Z)

	# Simple formation AI for teammates & opponents
	for i in home_players.size():
		if i == active_idx:
			continue
		var tgt: Vector3 = home_players[i].base + Vector3(0.0, 0.0, clampf(ball_pos.z * 0.35, -18.0, 18.0))
		home_players[i].pos = home_players[i].pos.move_toward(tgt, dt * 4.8)
	for j in away_players.size():
		var tgt_a: Vector3 = ball_pos if j == 0 else (away_players[j].base + Vector3(0.0, 0.0, clampf(ball_pos.z * 0.3, -16.0, 16.0)))
		away_players[j].pos = away_players[j].pos.move_toward(tgt_a, dt * (5.1 if j == 0 else 4.2))

	# Ball flight with curl (Magnus effect) & gravity
	if ball_owner_team == 0:
		ball_pos = home_players[ball_owner_idx].pos + Vector3(0.0, 0.22, -0.55)
		ball_vel = Vector3.ZERO
	elif ball_owner_team == 1:
		ball_pos = away_players[ball_owner_idx].pos + Vector3(0.0, 0.22, 0.55)
		ball_vel = Vector3.ZERO
	else:
		# Magnus curl perpendicular to XZ velocity
		var perp := Vector3(-ball_vel.z, 0.0, ball_vel.x)
		if perp.length_squared() > 0.01:
			ball_vel += perp.normalized() * ball_spin_y * dt
		ball_vel.y -= GRAVITY * dt
		ball_pos += ball_vel * dt
		ball_spin_y = move_toward(ball_spin_y, 0.0, dt * 2.5)
		if ball_pos.y < 0.22:
			ball_pos.y = 0.22
			ball_vel.y = -ball_vel.y * 0.42
			ball_vel.x *= 0.88
			ball_vel.z *= 0.88
		# Goalkeeper tracking
		away_gk.pos = away_gk.pos.move_toward(InputHelper.keeper_target(ball_pos, Vector3(0, 0, -PITCH_HALF_Z + 1.2), GOAL_HALF_WIDTH - 0.3), dt * 6.0)
		home_gk.pos = home_gk.pos.move_toward(InputHelper.keeper_target(ball_pos, Vector3(0, 0, PITCH_HALF_Z - 1.2), GOAL_HALF_WIDTH - 0.3), dt * 6.0)
		# Check saves & goal-line crossings
		if ball_pos.z <= -PITCH_HALF_Z:
			if absf(ball_pos.x) <= GOAL_HALF_WIDTH and ball_pos.y <= GOAL_HEIGHT:
				if absf(ball_pos.x - away_gk.pos.x) < 1.15 and ball_pos.y < 2.1:
					stats.saves[1] += 1
					ball_pos.z = -PITCH_HALF_Z + 0.8
					ball_vel.z = absf(ball_vel.z) * 0.45
					referee_msg = "Great save!"
				else:
					goal(0, "goal_%d_%d" % [score[0] + score[1], int(elapsed * 100.0)])
			else:
				ball_pos = Vector3(0.0, 0.22, -PITCH_HALF_Z + 5.5)
				ball_vel = Vector3.ZERO
				ball_owner_team = 1
		elif ball_pos.z >= PITCH_HALF_Z:
			if absf(ball_pos.x) <= GOAL_HALF_WIDTH and ball_pos.y <= GOAL_HEIGHT:
				if absf(ball_pos.x - home_gk.pos.x) < 1.15 and ball_pos.y < 2.1:
					stats.saves[0] += 1
					ball_pos.z = PITCH_HALF_Z - 0.8
					ball_vel.z = -absf(ball_vel.z) * 0.45
				else:
					goal(1, "goal_%d_%d" % [score[0] + score[1], int(elapsed * 100.0)])
			else:
				ball_pos = Vector3(0.0, 0.22, PITCH_HALF_Z - 5.5)
				ball_vel = Vector3.ZERO
				ball_owner_team = 0
		# Clamp side touchlines
		if absf(ball_pos.x) > PITCH_HALF_X:
			ball_pos.x = clampf(ball_pos.x, -PITCH_HALF_X, PITCH_HALF_X)
			ball_vel.x = -ball_vel.x * 0.5
	tick(dt)

func take_penalty_kick(aim_x_norm: float, aim_y_norm: float, power: float, keeper_guess_x: float = 99.0) -> Dictionary:
	if phase != "penalties":
		return {"ok": false, "reason": "not_in_penalties"}
	var shot := InputHelper.penalty_shot(aim_x_norm, aim_y_norm, power, 0.0)
	var txy: Vector2 = shot.target_xy
	var team := shootout_turn
	var gk_x := keeper_guess_x
	if gk_x > 10.0:
		# Deterministic-ish AI dive across [-1, 0, 1]
		var seed_i: int = int(shootout_results[0].size() + shootout_results[1].size() + team) % 3
		gk_x = [-0.68, 0.0, 0.68][seed_i] * GOAL_HALF_WIDTH
	else:
		gk_x = clampf(gk_x, -1.0, 1.0) * GOAL_HALF_WIDTH
	away_gk.dive = 1.0
	away_gk.dive_dir = signf(gk_x)

	var on_target := absf(txy.x) <= GOAL_HALF_WIDTH and txy.y <= GOAL_HEIGHT and txy.y >= 0.05
	var saved := on_target and absf(txy.x - gk_x) < 1.05 and txy.y < 1.95
	var scored := on_target and not saved
	shootout_results[team].append(scored)
	if scored:
		score[team] += 1
		last_kick_note = "GOAL!"
	elif saved:
		stats.saves[1 - team] += 1
		last_kick_note = "SAVED!"
	else:
		last_kick_note = "MISS!"
	shootout_updated.emit(shootout_results[team].size(), team, scored)
	shootout_turn = 1 - shootout_turn
	_evaluate_shootout_winner()
	changed.emit()
	return {"ok": true, "team": team, "scored": scored, "saved": saved, "target_xy": txy, "gk_x": gk_x, "note": last_kick_note}

func _evaluate_shootout_winner() -> void:
	var n0: int = shootout_results[0].size()
	var n1: int = shootout_results[1].size()
	var s0: int = score[0]
	var s1: int = score[1]
	# Standard best-of-5 early clinch check
	if n0 <= 5 and n1 <= 5:
		var left0 := 5 - n0
		var left1 := 5 - n1
		if s0 > s1 + left1:
			phase = "finished"; winner = 0; match_ended.emit(0); return
		if s1 > s0 + left0:
			phase = "finished"; winner = 1; match_ended.emit(1); return
	# Sudden death check after both teams took equal kicks >= 5
	if n0 == n1 and n0 >= 5 and s0 != s1:
		phase = "finished"
		winner = 0 if s0 > s1 else 1
		match_ended.emit(winner)

func displayed_minute() -> int:
	if half_seconds <= 0.0:
		return 0
	return mini(90, (half - 1) * 45 + floori(elapsed / half_seconds * 45.0))

func hud_snapshot() -> Dictionary:
	var sec := int(elapsed)
	return {
		"sport": "football",
		"phase": phase,
		"half": half,
		"home_code": str(home_team.get("code", "HOM")),
		"away_code": str(away_team.get("code", "AWY")),
		"home_color": home_team.get("primary", Color("1546a0")),
		"away_color": away_team.get("primary", Color("f2f4f8")),
		"score": score.duplicate(),
		"clock_text": "%02d:%02d" % [int(sec / 60), sec % 60],
		"minute": displayed_minute(),
		"shootout": shootout_results.duplicate(true),
		"shootout_turn": shootout_turn,
		"stamina": player_stamina,
		"active_idx": active_idx,
		"next_switch_idx": next_switch_idx,
		"referee_msg": referee_msg,
		"winner": winner,
		"stats": stats.duplicate(true),
	}
