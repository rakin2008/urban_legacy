extends RefCounted
## Authored national-team spectator highlight resolver; does not schedule or simulate matches.
const CLIPS := [
	{"key": "stadium_cricket_01_ban_ind", "sport": "cricket", "venue_alias": "mirpur_sher_e_bangla", "home_code": "BAN", "away_code": "IND", "resource": "res://assets/stadium_matches/cricket/stadium_cricket_01_ban_ind.ogv", "duration_seconds": 72.0} ,
	{"key": "stadium_cricket_02_ban_sri", "sport": "cricket", "venue_alias": "mirpur_sher_e_bangla", "home_code": "BAN", "away_code": "SRI", "resource": "res://assets/stadium_matches/cricket/stadium_cricket_02_ban_sri.ogv", "duration_seconds": 72.0} ,
	{"key": "stadium_cricket_03_ban_pak", "sport": "cricket", "venue_alias": "mirpur_sher_e_bangla", "home_code": "BAN", "away_code": "PAK", "resource": "res://assets/stadium_matches/cricket/stadium_cricket_03_ban_pak.ogv", "duration_seconds": 72.0} ,
	{"key": "stadium_football_01_ban_nep", "sport": "football", "venue_alias": "gulistan_national_football", "home_code": "BAN", "away_code": "NEP", "resource": "res://assets/stadium_matches/football/stadium_football_01_ban_nep.ogv", "duration_seconds": 72.0} ,
	{"key": "stadium_football_02_ban_mdv", "sport": "football", "venue_alias": "gulistan_national_football", "home_code": "BAN", "away_code": "MDV", "resource": "res://assets/stadium_matches/football/stadium_football_02_ban_mdv.ogv", "duration_seconds": 72.0} ,
	{"key": "stadium_football_03_ban_bhu", "sport": "football", "venue_alias": "gulistan_national_football", "home_code": "BAN", "away_code": "BHU", "resource": "res://assets/stadium_matches/football/stadium_football_03_ban_bhu.ogv", "duration_seconds": 72.0} ,
 ]

static func options_for(venue_alias: String, sport: String) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for item in CLIPS:
		if item.venue_alias == venue_alias and item.sport == sport:
			result.append(item.duplicate(true))
	return result

static func by_fixture(venue_alias: String, sport: String, away_code: String) -> Dictionary:
	for item in CLIPS:
		if item.venue_alias == venue_alias and item.sport == sport and item.away_code == away_code.to_upper():
			return item.duplicate(true)
	return {}

static func rotation_choice(venue_alias: String, sport: String, completed_fixture_index: int) -> Dictionary:
	# Use only when generating a NEW supported in-game fixture; do not override an existing opponent.
	var choices := options_for(venue_alias, sport)
	if choices.is_empty() or completed_fixture_index < 0:
		return {}
	return choices[completed_fixture_index % choices.size()].duplicate(true)

static func stream_for(row: Dictionary) -> VideoStream:
	var path := str(row.get("resource", ""))
	var known := false
	for item in CLIPS:
		if item.resource == path and item.key == str(row.get("key", "")):
			known = true
			break
	if not known or not ResourceLoader.exists(path, "VideoStream"):
		return null
	return load(path) as VideoStream
