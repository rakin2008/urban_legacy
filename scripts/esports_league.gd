extends Node
class_name ULEsportsLeague
signal changed
signal announcement(message: String)
var teams: Array[String] = []
var fixtures: Array[Dictionary] = []
var standings: Dictionary = {}
var closed := false
var reward_claimed := false
const PRIZE := 5000
func register_team(team: String) -> bool:
	team = team.strip_edges()
	if closed or team.is_empty() or teams.has(team) or teams.size() >= 8:
		return false
	teams.append(team)
	standings[team] = {"points": 0, "played": 0, "wins": 0, "difference": 0}
	changed.emit()
	return true
func start_league() -> bool:
	if closed or teams.size() < 2:
		return false
	closed = true
	for i in range(teams.size()):
		for j in range(i + 1, teams.size()):
			fixtures.append({"home": teams[i], "away": teams[j], "done": false, "a": 0, "b": 0})
	announcement.emit("Esports tournament has started!")
	changed.emit()
	return true
func record_result(index: int, a: int, b: int) -> bool:
	if index < 0 or index >= fixtures.size() or a < 0 or b < 0 or a > 10000 or b > 10000:
		return false
	var f: Dictionary = fixtures[index]
	if f.done:
		return false
	f.done = true
	f.a = a
	f.b = b
	for team in [f.home, f.away]:
		standings[team].played += 1
	standings[f.home].difference += a - b
	standings[f.away].difference += b - a
	if a == b:
		standings[f.home].points += 1
		standings[f.away].points += 1
	else:
		var winner: String = f.home if a > b else f.away
		standings[winner].points += 3
		standings[winner].wins += 1
	changed.emit()
	return true
func ranking() -> Array[String]:
	var result: Array[String] = teams.duplicate()
	result.sort_custom(func(a, b):
		if standings[a].points == standings[b].points:
			if standings[a].difference == standings[b].difference:
				return a < b
			return standings[a].difference > standings[b].difference
		return standings[a].points > standings[b].points)
	return result
func finished() -> bool:
	if fixtures.is_empty():
		return false
	for f in fixtures:
		if not f.done:
			return false
	return true
func claim_prize(team: String, credit: Callable) -> bool:
	if reward_claimed or not finished() or not credit.is_valid() or ranking()[0] != team:
		return false
	if credit.call(PRIZE) != true:
		return false
	reward_claimed = true
	changed.emit()
	return true
func snapshot() -> Dictionary:
	return {"teams": teams.duplicate(), "fixtures": fixtures.duplicate(true), "standings": standings.duplicate(true), "closed": closed, "reward_claimed": reward_claimed}

# Rebuild standings from validated fixtures instead of trusting saved points.
func restore(data: Dictionary) -> bool:
	var tmp = get_script().new()
	if not data.has("teams") or not data.has("fixtures") or not data.get("teams") is Array or not data.get("fixtures") is Array:
		tmp.free()
		return false
	for team in data.teams:
		if not team is String or not tmp.register_team(team):
			tmp.free()
			return false
	if data.get("closed", false) == true:
		if not tmp.start_league() or tmp.fixtures.size() != data.fixtures.size():
			tmp.free()
			return false
		for i in range(tmp.fixtures.size()):
			var row = data.fixtures[i]
			if not row is Dictionary or row.get("home") != tmp.fixtures[i].home or row.get("away") != tmp.fixtures[i].away:
				tmp.free()
				return false
			if row.get("done", false) == true:
				if not row.get("a") is int or not row.get("b") is int or not tmp.record_result(i, row.a, row.b):
					tmp.free()
					return false
	elif not data.fixtures.is_empty():
		tmp.free()
		return false
	if data.get("reward_claimed", false) == true and not tmp.finished():
		tmp.free()
		return false
	teams = tmp.teams.duplicate()
	fixtures = tmp.fixtures.duplicate(true)
	standings = tmp.standings.duplicate(true)
	closed = tmp.closed
	reward_claimed = data.get("reward_claimed", false) == true
	tmp.free()
	changed.emit()
	return true
