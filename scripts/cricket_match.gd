extends RefCounted
signal changed
signal match_ended(winner: int)
const MAX_OVERS := 20
var overs := 2
var innings := 0
var batting := 0
var totals: Array[Dictionary] = []
var finished := false
var winner := -2 # -1 draw, 0/1 team
var deliveries: Array[Dictionary] = []

func start(overs_per_side: int, first_batting: int) -> bool:
	if overs_per_side < 1 or overs_per_side > MAX_OVERS or first_batting not in [0,1]:
		return false
	overs = overs_per_side
	innings = 0
	batting = first_batting
	totals = [{"runs":0,"wickets":0,"balls":0},{"runs":0,"wickets":0,"balls":0}]
	deliveries.clear()
	finished = false
	winner = -2
	changed.emit()
	return true

# Authoritative scoring callback from future ball physics, not from player UI.
# outcome: legal, wicket, wide, no_ball. Wicket models a legal dot-ball dismissal.
func delivery(runs: int, outcome: String) -> bool:
	if totals.size() != 2 or finished or runs < 0 or runs > 6:
		return false
	if outcome not in ["legal","wicket","wide","no_ball"]:
		return false
	if outcome == "wicket" and runs != 0:
		return false
	var score: Dictionary = totals[batting]
	var extra := outcome in ["wide","no_ball"]
	score.runs += runs + (1 if extra else 0)
	if not extra:
		score.balls += 1
	if outcome == "wicket":
		score.wickets += 1
	deliveries.append({"team":batting,"runs":runs,"outcome":outcome})
	if innings == 1 and int(score.runs) > int(totals[1-batting].runs):
		_end(batting)
	elif int(score.balls) >= overs*6 or int(score.wickets) >= 10:
		if innings == 0:
			innings = 1
			batting = 1-batting
		else:
			var a := int(totals[0].runs)
			var b := int(totals[1].runs)
			_end(-1 if a == b else (0 if a > b else 1))
	changed.emit()
	return true

func _end(team: int) -> void:
	finished = true
	winner = team
	match_ended.emit(team)

func target() -> int:
	return int(totals[1-batting].runs)+1 if totals.size()==2 and innings==1 else 0

func over_label(team: int) -> String:
	if team not in [0,1] or totals.size()!=2:
		return "0.0"
	var balls := int(totals[team].balls)
	return "%d.%d" % [floori(float(balls)/6.0),balls%6]
