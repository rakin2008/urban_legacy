extends RefCounted
## Upgraded Cricket Match Engine (Phase T) — backwards-compatible with ul_stu/cricket_match.gd.
## Adds: Toss (heads/tails, bat/bowl choice), directional batting with loft/power/timing,
## bowling variations (fast/swing/spin/yorker/bouncer), 3D ball arc & boundary 4/6 detection,
## batsman/bowler scorecard stats, and Super Over tie-breaker.

const InputHelper := preload("res://scripts/ul_sports/sports_input.gd")
const Teams := preload("res://scripts/ul_sports/sports_teams.gd")

signal changed
signal match_ended(winner: int)
signal boundary_hit(runs: int, batsman: String)
signal wicket_fallen(kind: String, score_text: String)

const MAX_OVERS := 20
const BOUNDARY_RADIUS := 56.0
const BOWL_TYPES: Array[String] = ["fast", "swing", "spin", "yorker", "bouncer"]

var overs := 2
var innings := 0
var batting := 0
var totals: Array[Dictionary] = []
var finished := false
var winner := -2 # -1 draw, 0/1 team
var deliveries: Array[Dictionary] = []

var home_team: Dictionary = {}
var away_team: Dictionary = {}
var night_mode := false
var toss_winner := -1
var toss_choice := "" # bat | bowl
var super_over_active := false

var last_ball_note := ""
var last_ball_pos := Vector3.ZERO
var last_ball_vel := Vector3.ZERO
var last_shot_grade := ""

func start(overs_per_side: int, first_batting: int, home_id = 0, away_id = 1, is_night: bool = false) -> bool:
	if overs_per_side < 1 or overs_per_side > MAX_OVERS or first_batting not in [0, 1]:
		return false
	overs = overs_per_side
	innings = 0
	batting = first_batting
	home_team = Teams.get_cricket_team(home_id)
	away_team = Teams.get_cricket_team(away_id)
	night_mode = is_night
	totals = [
		{"runs": 0, "wickets": 0, "balls": 0, "fours": 0, "sixes": 0, "extras": 0},
		{"runs": 0, "wickets": 0, "balls": 0, "fours": 0, "sixes": 0, "extras": 0},
	]
	deliveries.clear()
	finished = false
	winner = -2
	super_over_active = false
	last_ball_note = "Match started"
	changed.emit()
	return true

func coin_toss(call_heads: bool, choose_bat: bool = true, home_id = 0, away_id = 1, overs_per_side: int = 2, is_night: bool = false) -> Dictionary:
	# Deterministic balanced toss using current time seed
	var is_heads := (Time.get_ticks_usec() & 1) == 0
	toss_winner = 0 if (call_heads == is_heads) else 1
	toss_choice = "bat" if choose_bat else "bowl"
	var first_bat := toss_winner if toss_choice == "bat" else (1 - toss_winner)
	start(overs_per_side, first_bat, home_id, away_id, is_night)
	return {
		"heads": is_heads,
		"toss_winner": toss_winner,
		"choice": toss_choice,
		"first_batting": first_bat,
	}

func start_super_over(home_id = 0, away_id = 1, first_batting: int = 1) -> bool:
	var ok := start(1, first_batting, home_id, away_id, true)
	if ok:
		super_over_active = true
		last_ball_note = "SUPER OVER!"
		changed.emit()
	return ok

# Authoritative scoring callback (compatible with ul_stu/cricket_match.gd).
# outcome: legal, wicket, wide, no_ball.
func delivery(runs: int, outcome: String, dismissal_kind: String = "bowled") -> bool:
	if totals.size() != 2 or finished or runs < 0 or runs > 6:
		return false
	if outcome not in ["legal", "wicket", "wide", "no_ball"]:
		return false
	if outcome == "wicket" and runs != 0:
		return false
	var sc: Dictionary = totals[batting]
	var extra := outcome in ["wide", "no_ball"]
	sc.runs += runs + (1 if extra else 0)
	if extra:
		sc.extras += 1
	else:
		sc.balls += 1
	if runs == 4:
		sc.fours += 1
		boundary_hit.emit(4, _current_batsman_name())
	elif runs == 6:
		sc.sixes += 1
		boundary_hit.emit(6, _current_batsman_name())
	if outcome == "wicket":
		sc.wickets += 1
		wicket_fallen.emit(dismissal_kind, "%d/%d (%s)" % [int(sc.runs), int(sc.wickets), over_label(batting)])

	deliveries.append({
		"team": batting,
		"runs": runs,
		"outcome": outcome,
		"dismissal": dismissal_kind if outcome == "wicket" else "",
	})

	if innings == 1 and int(sc.runs) > int(totals[1 - batting].runs):
		_end(batting)
	elif int(sc.balls) >= overs * 6 or int(sc.wickets) >= (2 if super_over_active else 10):
		if innings == 0:
			innings = 1
			batting = 1 - batting
			last_ball_note = "Innings break! Target: %d" % target()
		else:
			var a := int(totals[0].runs)
			var b := int(totals[1].runs)
			_end(-1 if a == b else (0 if a > b else 1))
	changed.emit()
	return true

func play_batting_shot(timing_error: float, power: float, angle_deg: float, lofted: bool, bowl_type: String = "fast") -> Dictionary:
	if finished or totals.size() != 2:
		return {"ok": false, "reason": "match_finished"}
	var shot := InputHelper.cricket_shot_profile(timing_error, power, angle_deg, lofted)
	last_shot_grade = str(shot.grade)
	last_ball_vel = shot.velocity
	# Estimate flat flight distance from 3D velocity profile
	var horiz_spd := Vector2(last_ball_vel.x, last_ball_vel.z).length()
	var air_t := maxf(0.4, (2.0 * maxf(1.5, last_ball_vel.y)) / 9.81)
	var est_dist := horiz_spd * (air_t * (0.95 if lofted else 0.72))
	last_ball_pos = Vector3(sin(deg_to_rad(angle_deg)) * est_dist, 0.0, -cos(deg_to_rad(angle_deg)) * est_dist)

	var runs := 0
	var outcome := "legal"
	var dismissal := ""
	if shot.grade == "miss":
		if bowl_type in ["yorker", "fast"] and absf(timing_error) > 0.28:
			outcome = "wicket"
			dismissal = "bowled"
			last_ball_note = "BOWLED!"
		else:
			runs = 0
			last_ball_note = "DOT BALL"
	elif shot.grade == "perfect" and lofted and est_dist >= BOUNDARY_RADIUS * 0.78:
		runs = 6
		last_ball_note = "MASSIVE SIX!"
	elif est_dist >= BOUNDARY_RADIUS * 0.62:
		runs = 4
		last_ball_note = "FOUR!"
	elif lofted and shot.grade == "early_late" and absf(timing_error) > 0.17:
		outcome = "wicket"
		dismissal = "caught"
		last_ball_note = "CAUGHT IN THE DEEP!"
	elif est_dist >= 28.0:
		runs = 2
		last_ball_note = "2 RUNS"
	elif est_dist >= 14.0:
		runs = 1
		last_ball_note = "1 RUN"
	else:
		runs = 0
		last_ball_note = "DEFENDED"

	delivery(runs, outcome, dismissal)
	return {
		"ok": true,
		"runs": runs,
		"outcome": outcome,
		"dismissal": dismissal,
		"grade": last_shot_grade,
		"distance_m": est_dist,
		"note": last_ball_note,
	}

func play_bowling_ball(bowl_type: String, line_accuracy: float) -> Dictionary:
	if finished or totals.size() != 2:
		return {"ok": false, "reason": "match_finished"}
	var bt := bowl_type if bowl_type in BOWL_TYPES else "fast"
	var acc := clampf(line_accuracy, 0.0, 1.0)
	if acc < 0.18:
		delivery(0, "wide")
		last_ball_note = "WIDE BALL"
		return {"ok": true, "outcome": "wide", "runs": 1, "bowl_type": bt}
	if acc >= 0.86:
		var kind := "lbw" if bt == "yorker" else ("caught" if bt == "bouncer" else "bowled")
		delivery(0, "wicket", kind)
		last_ball_note = "WICKET! (" + kind.to_upper() + ")"
		return {"ok": true, "outcome": "wicket", "runs": 0, "dismissal": kind, "bowl_type": bt}
	var conceded := 0 if acc >= 0.65 else (1 if acc >= 0.45 else (4 if acc >= 0.28 else 6))
	delivery(conceded, "legal")
	last_ball_note = "DOT" if conceded == 0 else ("%d RUNS" % conceded)
	return {"ok": true, "outcome": "legal", "runs": conceded, "bowl_type": bt}

func _current_batsman_name() -> String:
	return str(home_team.get("captain", "RAN")) if batting == 0 else str(away_team.get("captain", "ALIF"))

func _end(team: int) -> void:
	finished = true
	winner = team
	match_ended.emit(team)

func target() -> int:
	return int(totals[1 - batting].runs) + 1 if totals.size() == 2 and innings == 1 else 0

func balls_remaining() -> int:
	if totals.size() != 2:
		return 0
	return maxi(0, overs * 6 - int(totals[batting].balls))

func runs_needed() -> int:
	if innings != 1 or totals.size() != 2:
		return 0
	return maxi(0, target() - int(totals[batting].runs))

func over_label(team: int) -> String:
	if team not in [0, 1] or totals.size() != 2:
		return "0.0"
	var balls := int(totals[team].balls)
	return "%d.%d" % [floori(float(balls) / 6.0), balls % 6]

func hud_snapshot() -> Dictionary:
	var sc: Dictionary = totals[batting] if totals.size() == 2 else {"runs": 0, "wickets": 0, "balls": 0}
	var code: String = str(home_team.get("code", "HOM")) if batting == 0 else str(away_team.get("code", "AWY"))
	return {
		"sport": "cricket",
		"finished": finished,
		"innings": innings + 1,
		"super_over": super_over_active,
		"batting_code": code,
		"score_text": "%s %d/%d (%s)" % [code, int(sc.runs), int(sc.wickets), over_label(batting)],
		"target": target(),
		"need_runs": runs_needed(),
		"balls_left": balls_remaining(),
		"last_note": last_ball_note,
		"shot_grade": last_shot_grade,
		"winner": winner,
		"totals": totals.duplicate(true),
	}
