extends RefCounted
## Standalone media catalog, no automatic gameplay or account changes.
const ENTRIES := [
	{"key": "fs_lionel_messi_01_close_dribble", "resource": "res://assets/football_stars/fs_lionel_messi_01_close_dribble.ogv", "duration_sec": 10, "player": "Messi-inspired No.10", "player_id": "lionel_messi", "action": "close_dribble"},
	{"key": "fs_lionel_messi_02_free_kick", "resource": "res://assets/football_stars/fs_lionel_messi_02_free_kick.ogv", "duration_sec": 10, "player": "Messi-inspired No.10", "player_id": "lionel_messi", "action": "free_kick"},
	{"key": "fs_lionel_messi_03_solo_run", "resource": "res://assets/football_stars/fs_lionel_messi_03_solo_run.ogv", "duration_sec": 10, "player": "Messi-inspired No.10", "player_id": "lionel_messi", "action": "solo_run"},
	{"key": "fs_lionel_messi_04_through_pass", "resource": "res://assets/football_stars/fs_lionel_messi_04_through_pass.ogv", "duration_sec": 10, "player": "Messi-inspired No.10", "player_id": "lionel_messi", "action": "through_pass"},
	{"key": "fs_lionel_messi_05_volley", "resource": "res://assets/football_stars/fs_lionel_messi_05_volley.ogv", "duration_sec": 10, "player": "Messi-inspired No.10", "player_id": "lionel_messi", "action": "volley"},
	{"key": "fs_lionel_messi_06_precision_finish", "resource": "res://assets/football_stars/fs_lionel_messi_06_precision_finish.ogv", "duration_sec": 10, "player": "Messi-inspired No.10", "player_id": "lionel_messi", "action": "precision_finish"},
	{"key": "fs_lionel_messi_07_touchline_control", "resource": "res://assets/football_stars/fs_lionel_messi_07_touchline_control.ogv", "duration_sec": 10, "player": "Messi-inspired No.10", "player_id": "lionel_messi", "action": "touchline_control"},
	{"key": "fs_lionel_messi_08_chip_finish", "resource": "res://assets/football_stars/fs_lionel_messi_08_chip_finish.ogv", "duration_sec": 10, "player": "Messi-inspired No.10", "player_id": "lionel_messi", "action": "chip_finish"},
	{"key": "fs_lionel_messi_09_corner_delivery", "resource": "res://assets/football_stars/fs_lionel_messi_09_corner_delivery.ogv", "duration_sec": 10, "player": "Messi-inspired No.10", "player_id": "lionel_messi", "action": "corner_delivery"},
	{"key": "fs_lionel_messi_10_celebration", "resource": "res://assets/football_stars/fs_lionel_messi_10_celebration.ogv", "duration_sec": 10, "player": "Messi-inspired No.10", "player_id": "lionel_messi", "action": "celebration"},
	{"key": "fs_neymar_jr_01_stepovers", "resource": "res://assets/football_stars/fs_neymar_jr_01_stepovers.ogv", "duration_sec": 10, "player": "Neymar Jr", "player_id": "neymar_jr", "action": "stepovers"},
	{"key": "fs_neymar_jr_02_rainbow_flick", "resource": "res://assets/football_stars/fs_neymar_jr_02_rainbow_flick.ogv", "duration_sec": 10, "player": "Neymar Jr", "player_id": "neymar_jr", "action": "rainbow_flick"},
	{"key": "fs_neymar_jr_03_elastico", "resource": "res://assets/football_stars/fs_neymar_jr_03_elastico.ogv", "duration_sec": 10, "player": "Neymar Jr", "player_id": "neymar_jr", "action": "elastico"},
	{"key": "fs_neymar_jr_04_heel_pass", "resource": "res://assets/football_stars/fs_neymar_jr_04_heel_pass.ogv", "duration_sec": 10, "player": "Neymar Jr", "player_id": "neymar_jr", "action": "heel_pass"},
	{"key": "fs_neymar_jr_05_curling_shot", "resource": "res://assets/football_stars/fs_neymar_jr_05_curling_shot.ogv", "duration_sec": 10, "player": "Neymar Jr", "player_id": "neymar_jr", "action": "curling_shot"},
	{"key": "fs_neymar_jr_06_free_kick", "resource": "res://assets/football_stars/fs_neymar_jr_06_free_kick.ogv", "duration_sec": 10, "player": "Neymar Jr", "player_id": "neymar_jr", "action": "free_kick"},
	{"key": "fs_neymar_jr_07_juggling", "resource": "res://assets/football_stars/fs_neymar_jr_07_juggling.ogv", "duration_sec": 10, "player": "Neymar Jr", "player_id": "neymar_jr", "action": "juggling"},
	{"key": "fs_neymar_jr_08_one_on_one", "resource": "res://assets/football_stars/fs_neymar_jr_08_one_on_one.ogv", "duration_sec": 10, "player": "Neymar Jr", "player_id": "neymar_jr", "action": "one_on_one"},
	{"key": "fs_neymar_jr_09_assist", "resource": "res://assets/football_stars/fs_neymar_jr_09_assist.ogv", "duration_sec": 10, "player": "Neymar Jr", "player_id": "neymar_jr", "action": "assist"},
	{"key": "fs_neymar_jr_10_celebration", "resource": "res://assets/football_stars/fs_neymar_jr_10_celebration.ogv", "duration_sec": 10, "player": "Neymar Jr", "player_id": "neymar_jr", "action": "celebration"},
	{"key": "fs_cristiano_ronaldo_01_power_shot", "resource": "res://assets/football_stars/fs_cristiano_ronaldo_01_power_shot.ogv", "duration_sec": 10, "player": "Cristiano Ronaldo", "player_id": "cristiano_ronaldo", "action": "power_shot"},
	{"key": "fs_cristiano_ronaldo_02_header", "resource": "res://assets/football_stars/fs_cristiano_ronaldo_02_header.ogv", "duration_sec": 10, "player": "Cristiano Ronaldo", "player_id": "cristiano_ronaldo", "action": "header"},
	{"key": "fs_cristiano_ronaldo_03_free_kick", "resource": "res://assets/football_stars/fs_cristiano_ronaldo_03_free_kick.ogv", "duration_sec": 10, "player": "Cristiano Ronaldo", "player_id": "cristiano_ronaldo", "action": "free_kick"},
	{"key": "fs_cristiano_ronaldo_04_sprint", "resource": "res://assets/football_stars/fs_cristiano_ronaldo_04_sprint.ogv", "duration_sec": 10, "player": "Cristiano Ronaldo", "player_id": "cristiano_ronaldo", "action": "sprint"},
	{"key": "fs_cristiano_ronaldo_05_stepovers", "resource": "res://assets/football_stars/fs_cristiano_ronaldo_05_stepovers.ogv", "duration_sec": 10, "player": "Cristiano Ronaldo", "player_id": "cristiano_ronaldo", "action": "stepovers"},
	{"key": "fs_cristiano_ronaldo_06_volley", "resource": "res://assets/football_stars/fs_cristiano_ronaldo_06_volley.ogv", "duration_sec": 10, "player": "Cristiano Ronaldo", "player_id": "cristiano_ronaldo", "action": "volley"},
	{"key": "fs_cristiano_ronaldo_07_penalty", "resource": "res://assets/football_stars/fs_cristiano_ronaldo_07_penalty.ogv", "duration_sec": 10, "player": "Cristiano Ronaldo", "player_id": "cristiano_ronaldo", "action": "penalty"},
	{"key": "fs_cristiano_ronaldo_08_close_finish", "resource": "res://assets/football_stars/fs_cristiano_ronaldo_08_close_finish.ogv", "duration_sec": 10, "player": "Cristiano Ronaldo", "player_id": "cristiano_ronaldo", "action": "close_finish"},
	{"key": "fs_cristiano_ronaldo_09_long_range", "resource": "res://assets/football_stars/fs_cristiano_ronaldo_09_long_range.ogv", "duration_sec": 10, "player": "Cristiano Ronaldo", "player_id": "cristiano_ronaldo", "action": "long_range"},
	{"key": "fs_cristiano_ronaldo_10_celebration", "resource": "res://assets/football_stars/fs_cristiano_ronaldo_10_celebration.ogv", "duration_sec": 10, "player": "Cristiano Ronaldo", "player_id": "cristiano_ronaldo", "action": "celebration"},
	{"key": "fs_kylian_mbappe_01_ball_control", "resource": "res://assets/football_stars/fs_kylian_mbappe_01_ball_control.ogv", "duration_sec": 10, "player": "Kylian Mbappé", "player_id": "kylian_mbappe", "action": "ball_control"},
	{"key": "fs_kylian_mbappe_02_match_play", "resource": "res://assets/football_stars/fs_kylian_mbappe_02_match_play.ogv", "duration_sec": 10, "player": "Kylian Mbappé", "player_id": "kylian_mbappe", "action": "match_play"},
	{"key": "fs_kylian_mbappe_03_team_moment", "resource": "res://assets/football_stars/fs_kylian_mbappe_03_team_moment.ogv", "duration_sec": 10, "player": "Kylian Mbappé", "player_id": "kylian_mbappe", "action": "team_moment"},
	{"key": "fs_erling_haaland_01_ball_control", "resource": "res://assets/football_stars/fs_erling_haaland_01_ball_control.ogv", "duration_sec": 10, "player": "Erling Haaland", "player_id": "erling_haaland", "action": "ball_control"},
	{"key": "fs_erling_haaland_02_match_play", "resource": "res://assets/football_stars/fs_erling_haaland_02_match_play.ogv", "duration_sec": 10, "player": "Erling Haaland", "player_id": "erling_haaland", "action": "match_play"},
	{"key": "fs_erling_haaland_03_team_moment", "resource": "res://assets/football_stars/fs_erling_haaland_03_team_moment.ogv", "duration_sec": 10, "player": "Erling Haaland", "player_id": "erling_haaland", "action": "team_moment"},
	{"key": "fs_vinicius_j_nior_01_ball_control", "resource": "res://assets/football_stars/fs_vinicius_j_nior_01_ball_control.ogv", "duration_sec": 10, "player": "Vinícius Júnior", "player_id": "vinicius_j_nior", "action": "ball_control"},
	{"key": "fs_vinicius_j_nior_02_match_play", "resource": "res://assets/football_stars/fs_vinicius_j_nior_02_match_play.ogv", "duration_sec": 10, "player": "Vinícius Júnior", "player_id": "vinicius_j_nior", "action": "match_play"},
	{"key": "fs_vinicius_j_nior_03_team_moment", "resource": "res://assets/football_stars/fs_vinicius_j_nior_03_team_moment.ogv", "duration_sec": 10, "player": "Vinícius Júnior", "player_id": "vinicius_j_nior", "action": "team_moment"},
	{"key": "fs_jude_bellingham_01_ball_control", "resource": "res://assets/football_stars/fs_jude_bellingham_01_ball_control.ogv", "duration_sec": 10, "player": "Jude Bellingham", "player_id": "jude_bellingham", "action": "ball_control"},
	{"key": "fs_jude_bellingham_02_match_play", "resource": "res://assets/football_stars/fs_jude_bellingham_02_match_play.ogv", "duration_sec": 10, "player": "Jude Bellingham", "player_id": "jude_bellingham", "action": "match_play"},
	{"key": "fs_jude_bellingham_03_team_moment", "resource": "res://assets/football_stars/fs_jude_bellingham_03_team_moment.ogv", "duration_sec": 10, "player": "Jude Bellingham", "player_id": "jude_bellingham", "action": "team_moment"},
	{"key": "fs_mohamed_salah_01_ball_control", "resource": "res://assets/football_stars/fs_mohamed_salah_01_ball_control.ogv", "duration_sec": 10, "player": "Mohamed Salah", "player_id": "mohamed_salah", "action": "ball_control"},
	{"key": "fs_mohamed_salah_02_match_play", "resource": "res://assets/football_stars/fs_mohamed_salah_02_match_play.ogv", "duration_sec": 10, "player": "Mohamed Salah", "player_id": "mohamed_salah", "action": "match_play"},
	{"key": "fs_mohamed_salah_03_team_moment", "resource": "res://assets/football_stars/fs_mohamed_salah_03_team_moment.ogv", "duration_sec": 10, "player": "Mohamed Salah", "player_id": "mohamed_salah", "action": "team_moment"},
	{"key": "fs_harry_kane_01_ball_control", "resource": "res://assets/football_stars/fs_harry_kane_01_ball_control.ogv", "duration_sec": 10, "player": "Harry Kane", "player_id": "harry_kane", "action": "ball_control"},
	{"key": "fs_harry_kane_02_match_play", "resource": "res://assets/football_stars/fs_harry_kane_02_match_play.ogv", "duration_sec": 10, "player": "Harry Kane", "player_id": "harry_kane", "action": "match_play"},
	{"key": "fs_harry_kane_03_team_moment", "resource": "res://assets/football_stars/fs_harry_kane_03_team_moment.ogv", "duration_sec": 10, "player": "Harry Kane", "player_id": "harry_kane", "action": "team_moment"},
	{"key": "fs_kevin_de_bruyne_01_ball_control", "resource": "res://assets/football_stars/fs_kevin_de_bruyne_01_ball_control.ogv", "duration_sec": 10, "player": "Kevin De Bruyne", "player_id": "kevin_de_bruyne", "action": "ball_control"},
	{"key": "fs_kevin_de_bruyne_02_match_play", "resource": "res://assets/football_stars/fs_kevin_de_bruyne_02_match_play.ogv", "duration_sec": 10, "player": "Kevin De Bruyne", "player_id": "kevin_de_bruyne", "action": "match_play"},
	{"key": "fs_kevin_de_bruyne_03_team_moment", "resource": "res://assets/football_stars/fs_kevin_de_bruyne_03_team_moment.ogv", "duration_sec": 10, "player": "Kevin De Bruyne", "player_id": "kevin_de_bruyne", "action": "team_moment"},
	{"key": "fs_luka_modric_01_ball_control", "resource": "res://assets/football_stars/fs_luka_modric_01_ball_control.ogv", "duration_sec": 10, "player": "Luka Modrić", "player_id": "luka_modric", "action": "ball_control"},
	{"key": "fs_luka_modric_02_match_play", "resource": "res://assets/football_stars/fs_luka_modric_02_match_play.ogv", "duration_sec": 10, "player": "Luka Modrić", "player_id": "luka_modric", "action": "match_play"},
	{"key": "fs_luka_modric_03_team_moment", "resource": "res://assets/football_stars/fs_luka_modric_03_team_moment.ogv", "duration_sec": 10, "player": "Luka Modrić", "player_id": "luka_modric", "action": "team_moment"},
	{"key": "fs_robert_lewandowski_01_ball_control", "resource": "res://assets/football_stars/fs_robert_lewandowski_01_ball_control.ogv", "duration_sec": 10, "player": "Robert Lewandowski", "player_id": "robert_lewandowski", "action": "ball_control"},
	{"key": "fs_robert_lewandowski_02_match_play", "resource": "res://assets/football_stars/fs_robert_lewandowski_02_match_play.ogv", "duration_sec": 10, "player": "Robert Lewandowski", "player_id": "robert_lewandowski", "action": "match_play"},
	{"key": "fs_robert_lewandowski_03_team_moment", "resource": "res://assets/football_stars/fs_robert_lewandowski_03_team_moment.ogv", "duration_sec": 10, "player": "Robert Lewandowski", "player_id": "robert_lewandowski", "action": "team_moment"},
	{"key": "fs_rodri_01_ball_control", "resource": "res://assets/football_stars/fs_rodri_01_ball_control.ogv", "duration_sec": 10, "player": "Rodri", "player_id": "rodri", "action": "ball_control"},
	{"key": "fs_rodri_02_match_play", "resource": "res://assets/football_stars/fs_rodri_02_match_play.ogv", "duration_sec": 10, "player": "Rodri", "player_id": "rodri", "action": "match_play"},
	{"key": "fs_rodri_03_team_moment", "resource": "res://assets/football_stars/fs_rodri_03_team_moment.ogv", "duration_sec": 10, "player": "Rodri", "player_id": "rodri", "action": "team_moment"},
	{"key": "fs_jamal_musiala_01_ball_control", "resource": "res://assets/football_stars/fs_jamal_musiala_01_ball_control.ogv", "duration_sec": 10, "player": "Jamal Musiala", "player_id": "jamal_musiala", "action": "ball_control"},
	{"key": "fs_jamal_musiala_02_match_play", "resource": "res://assets/football_stars/fs_jamal_musiala_02_match_play.ogv", "duration_sec": 10, "player": "Jamal Musiala", "player_id": "jamal_musiala", "action": "match_play"},
	{"key": "fs_jamal_musiala_03_team_moment", "resource": "res://assets/football_stars/fs_jamal_musiala_03_team_moment.ogv", "duration_sec": 10, "player": "Jamal Musiala", "player_id": "jamal_musiala", "action": "team_moment"},
	{"key": "fs_florian_wirtz_01_ball_control", "resource": "res://assets/football_stars/fs_florian_wirtz_01_ball_control.ogv", "duration_sec": 10, "player": "Florian Wirtz", "player_id": "florian_wirtz", "action": "ball_control"},
	{"key": "fs_florian_wirtz_02_match_play", "resource": "res://assets/football_stars/fs_florian_wirtz_02_match_play.ogv", "duration_sec": 10, "player": "Florian Wirtz", "player_id": "florian_wirtz", "action": "match_play"},
	{"key": "fs_florian_wirtz_03_team_moment", "resource": "res://assets/football_stars/fs_florian_wirtz_03_team_moment.ogv", "duration_sec": 10, "player": "Florian Wirtz", "player_id": "florian_wirtz", "action": "team_moment"},
	{"key": "fs_bukayo_saka_01_ball_control", "resource": "res://assets/football_stars/fs_bukayo_saka_01_ball_control.ogv", "duration_sec": 10, "player": "Bukayo Saka", "player_id": "bukayo_saka", "action": "ball_control"},
	{"key": "fs_bukayo_saka_02_match_play", "resource": "res://assets/football_stars/fs_bukayo_saka_02_match_play.ogv", "duration_sec": 10, "player": "Bukayo Saka", "player_id": "bukayo_saka", "action": "match_play"},
	{"key": "fs_bukayo_saka_03_team_moment", "resource": "res://assets/football_stars/fs_bukayo_saka_03_team_moment.ogv", "duration_sec": 10, "player": "Bukayo Saka", "player_id": "bukayo_saka", "action": "team_moment"},
	{"key": "fs_phil_foden_01_ball_control", "resource": "res://assets/football_stars/fs_phil_foden_01_ball_control.ogv", "duration_sec": 10, "player": "Phil Foden", "player_id": "phil_foden", "action": "ball_control"},
	{"key": "fs_phil_foden_02_match_play", "resource": "res://assets/football_stars/fs_phil_foden_02_match_play.ogv", "duration_sec": 10, "player": "Phil Foden", "player_id": "phil_foden", "action": "match_play"},
	{"key": "fs_phil_foden_03_team_moment", "resource": "res://assets/football_stars/fs_phil_foden_03_team_moment.ogv", "duration_sec": 10, "player": "Phil Foden", "player_id": "phil_foden", "action": "team_moment"},
	{"key": "fs_cole_palmer_01_ball_control", "resource": "res://assets/football_stars/fs_cole_palmer_01_ball_control.ogv", "duration_sec": 10, "player": "Cole Palmer", "player_id": "cole_palmer", "action": "ball_control"},
	{"key": "fs_cole_palmer_02_match_play", "resource": "res://assets/football_stars/fs_cole_palmer_02_match_play.ogv", "duration_sec": 10, "player": "Cole Palmer", "player_id": "cole_palmer", "action": "match_play"},
	{"key": "fs_cole_palmer_03_team_moment", "resource": "res://assets/football_stars/fs_cole_palmer_03_team_moment.ogv", "duration_sec": 10, "player": "Cole Palmer", "player_id": "cole_palmer", "action": "team_moment"},
	{"key": "fs_lamine_yamal_01_ball_control", "resource": "res://assets/football_stars/fs_lamine_yamal_01_ball_control.ogv", "duration_sec": 10, "player": "Lamine Yamal", "player_id": "lamine_yamal", "action": "ball_control"},
	{"key": "fs_lamine_yamal_02_match_play", "resource": "res://assets/football_stars/fs_lamine_yamal_02_match_play.ogv", "duration_sec": 10, "player": "Lamine Yamal", "player_id": "lamine_yamal", "action": "match_play"},
	{"key": "fs_lamine_yamal_03_team_moment", "resource": "res://assets/football_stars/fs_lamine_yamal_03_team_moment.ogv", "duration_sec": 10, "player": "Lamine Yamal", "player_id": "lamine_yamal", "action": "team_moment"},
	{"key": "fs_raphinha_01_ball_control", "resource": "res://assets/football_stars/fs_raphinha_01_ball_control.ogv", "duration_sec": 10, "player": "Raphinha", "player_id": "raphinha", "action": "ball_control"},
	{"key": "fs_raphinha_02_match_play", "resource": "res://assets/football_stars/fs_raphinha_02_match_play.ogv", "duration_sec": 10, "player": "Raphinha", "player_id": "raphinha", "action": "match_play"},
	{"key": "fs_raphinha_03_team_moment", "resource": "res://assets/football_stars/fs_raphinha_03_team_moment.ogv", "duration_sec": 10, "player": "Raphinha", "player_id": "raphinha", "action": "team_moment"},
	{"key": "fs_lautaro_martinez_01_ball_control", "resource": "res://assets/football_stars/fs_lautaro_martinez_01_ball_control.ogv", "duration_sec": 10, "player": "Lautaro Martínez", "player_id": "lautaro_martinez", "action": "ball_control"},
	{"key": "fs_lautaro_martinez_02_match_play", "resource": "res://assets/football_stars/fs_lautaro_martinez_02_match_play.ogv", "duration_sec": 10, "player": "Lautaro Martínez", "player_id": "lautaro_martinez", "action": "match_play"},
	{"key": "fs_lautaro_martinez_03_team_moment", "resource": "res://assets/football_stars/fs_lautaro_martinez_03_team_moment.ogv", "duration_sec": 10, "player": "Lautaro Martínez", "player_id": "lautaro_martinez", "action": "team_moment"},
	{"key": "fs_pedri_01_ball_control", "resource": "res://assets/football_stars/fs_pedri_01_ball_control.ogv", "duration_sec": 10, "player": "Pedri", "player_id": "pedri", "action": "ball_control"},
	{"key": "fs_pedri_02_match_play", "resource": "res://assets/football_stars/fs_pedri_02_match_play.ogv", "duration_sec": 10, "player": "Pedri", "player_id": "pedri", "action": "match_play"},
	{"key": "fs_pedri_03_team_moment", "resource": "res://assets/football_stars/fs_pedri_03_team_moment.ogv", "duration_sec": 10, "player": "Pedri", "player_id": "pedri", "action": "team_moment"},
	{"key": "fs_federico_valverde_01_ball_control", "resource": "res://assets/football_stars/fs_federico_valverde_01_ball_control.ogv", "duration_sec": 10, "player": "Federico Valverde", "player_id": "federico_valverde", "action": "ball_control"},
	{"key": "fs_federico_valverde_02_match_play", "resource": "res://assets/football_stars/fs_federico_valverde_02_match_play.ogv", "duration_sec": 10, "player": "Federico Valverde", "player_id": "federico_valverde", "action": "match_play"},
	{"key": "fs_federico_valverde_03_team_moment", "resource": "res://assets/football_stars/fs_federico_valverde_03_team_moment.ogv", "duration_sec": 10, "player": "Federico Valverde", "player_id": "federico_valverde", "action": "team_moment"},
]

static func by_key(key: String) -> Dictionary:
	for row in ENTRIES:
		if row.key == key:
			return row.duplicate(true)
	return {}

static func stream_for(key: String) -> VideoStream:
	var path := str(by_key(key).get("resource", ""))
	if path.is_empty() or not ResourceLoader.exists(path, "VideoStream"):
		return null
	return load(path) as VideoStream

static func for_player(player_id: String) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for row in ENTRIES:
		if row.player_id == player_id:
			result.append(row.duplicate(true))
	return result
