extends RefCounted
## Standalone resolver for verified International Football Exhibition Matches at Gulistan National Stadium.
## Only resolves clips actually present on disk (all 6 matches 01–06 verified and installed from clean pack_2_new.zip).
## Does NOT replace live 3D simulation, match results, money, or career progression.

const ENTRIES := [
	{"key": "world_match_01_arg_bra", "home_code": "ARG", "away_code": "BRA", "home_name": "Argentina", "away_name": "Brazil", "venue_alias": "gulistan_national_football", "duration_sec": 72.0, "resource": "res://assets/world_matches/world_match_01_arg_bra.ogv"},
	{"key": "world_match_02_por_esp", "home_code": "POR", "away_code": "ESP", "home_name": "Portugal", "away_name": "Spain", "venue_alias": "gulistan_national_football", "duration_sec": 72.0, "resource": "res://assets/world_matches/world_match_02_por_esp.ogv"},
	{"key": "world_match_03_fra_ger", "home_code": "FRA", "away_code": "GER", "home_name": "France", "away_name": "Germany", "venue_alias": "gulistan_national_football", "duration_sec": 72.0, "resource": "res://assets/world_matches/world_match_03_fra_ger.ogv"},
	{"key": "world_match_04_eng_ned", "home_code": "ENG", "away_code": "NED", "home_name": "England", "away_name": "Netherlands", "venue_alias": "gulistan_national_football", "duration_sec": 72.0, "resource": "res://assets/world_matches/world_match_04_eng_ned.ogv"},
	{"key": "world_match_05_bra_fra", "home_code": "BRA", "away_code": "FRA", "home_name": "Brazil", "away_name": "France", "venue_alias": "gulistan_national_football", "duration_sec": 72.0, "resource": "res://assets/world_matches/world_match_05_bra_fra.ogv"},
	{"key": "world_match_06_arg_esp", "home_code": "ARG", "away_code": "ESP", "home_name": "Argentina", "away_name": "Spain", "venue_alias": "gulistan_national_football", "duration_sec": 72.0, "resource": "res://assets/world_matches/world_match_06_arg_esp.ogv"},
]

static func available_entries() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for item in ENTRIES:
		if FileAccess.file_exists(str(item.resource)):
			out.append(item.duplicate(true))
	return out

static func by_key(key: String) -> Dictionary:
	for item in ENTRIES:
		if item.key == key and FileAccess.file_exists(str(item.resource)):
			return item.duplicate(true)
	return {}

static func by_fixture(venue_alias: String, home_code: String, away_code: String) -> Dictionary:
	var hc := home_code.to_upper()
	var ac := away_code.to_upper()
	for item in ENTRIES:
		if item.venue_alias == venue_alias and FileAccess.file_exists(str(item.resource)):
			if (item.home_code == hc and item.away_code == ac) or (item.home_code == ac and item.away_code == hc):
				return item.duplicate(true)
	return {}

static func stream_for(row: Dictionary) -> VideoStream:
	var path := str(row.get("resource", ""))
	if path.is_empty() or not FileAccess.file_exists(path) or not ResourceLoader.exists(path, "VideoStream"):
		return null
	return load(path) as VideoStream
