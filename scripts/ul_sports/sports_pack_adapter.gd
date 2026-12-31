extends RefCounted
## Zero-risk Drop-In Integration Adapter for URBAN LEGACY Sports Stadium Pack.
## Connects Football (Phase U), Cricket (Phase T), Tournaments, 12 Bengali Missions,
## Broadcast HUD, and 3D Stadium to ANY version of urban_legacy (including upgraded graphics IDs)
## using safe duck-typing so nothing crashes if host scripts differ.

const Teams := preload("res://scripts/ul_sports/sports_teams.gd")
const Football := preload("res://scripts/ul_sports/football_match.gd")
const Cricket := preload("res://scripts/ul_sports/cricket_match.gd")
const Tournament := preload("res://scripts/ul_sports/sports_tournament.gd")
const Career := preload("res://scripts/ul_sports/sports_career.gd")
const Stadium3D := preload("res://scripts/ul_sports/sports_stadium_3d.gd")
const BroadcastHUD := preload("res://scripts/ul_sports/sports_hud_broadcast.gd")

var football := Football.new()
var cricket := Cricket.new()
var tournament := Tournament.new()
var career := Career.new()
var stadium: Node3D
var hud: Control
var active_sport := "" # "" | football | cricket

func attach_to_world(world_node: Node, ui_parent: Control = null) -> void:
	if stadium == null and world_node != null:
		stadium = Stadium3D.new()
		world_node.add_child(stadium)
		stadium.visible = false
	if hud == null and ui_parent != null:
		hud = BroadcastHUD.new()
		ui_parent.add_child(hud)
		hud.visible = false

func load_from_services(services11) -> void:
	if services11 != null and services11.has_method("read_flag"):
		var raw = services11.read_flag("ul_sports_pack_v1", {})
		if raw is Dictionary:
			tournament.from_dict(raw)
		var raw_c = services11.read_flag("ul_sports_career_v1", {})
		if raw_c is Dictionary:
			career.from_dict(raw_c)

func save_to_services(services11) -> void:
	if services11 != null and services11.has_method("set_flag"):
		services11.set_flag("ul_sports_pack_v1", tournament.to_dict())
		services11.set_flag("ul_sports_career_v1", career.to_dict())

func launch_football_match(home_id = 0, away_id = 1, half_sec: float = 180.0, is_night: bool = false, spawn_cb: Callable = Callable(), stadium_id: String = "gulistan_national_football") -> void:
	active_sport = "football"
	football.start(half_sec, home_id, away_id, is_night)
	if stadium:
		stadium.visible = true
		stadium.build_stadium("football", home_id, away_id, is_night, spawn_cb, stadium_id)
	if hud:
		hud.visible = true
		hud.update_state(football.hud_snapshot())

func launch_penalty_shootout(home_id = 0, away_id = 1, is_night: bool = true, stadium_id: String = "gulistan_national_football") -> void:
	active_sport = "football"
	football.start_penalty_shootout(home_id, away_id, is_night)
	if stadium:
		stadium.visible = true
		stadium.build_stadium("football", home_id, away_id, is_night, Callable(), stadium_id)
	if hud:
		hud.visible = true
		hud.update_state(football.hud_snapshot())

func launch_cricket_match(home_id = 0, away_id = 1, overs: int = 2, is_night: bool = false, spawn_cb: Callable = Callable(), stadium_id: String = "mirpur_shere_bangla") -> void:
	active_sport = "cricket"
	cricket.start(overs, 0, home_id, away_id, is_night)
	if stadium:
		stadium.visible = true
		stadium.build_stadium("cricket", home_id, away_id, is_night, spawn_cb, stadium_id)
	if hud:
		hud.visible = true
		hud.update_state(cricket.hud_snapshot())

func grant_reward(world_node, tk: int, lb: int) -> void:
	if world_node == null:
		return
	if tk > 0 and "coins" in world_node:
		world_node.coins += tk
	if lb > 0 and "economy_j" in world_node and world_node.economy_j != null and world_node.economy_j.has_method("grant_lb"):
		world_node.economy_j.grant_lb(lb, "sports_pack")

func tick(dt: float, move_input: Vector2 = Vector2.ZERO, sprinting: bool = false) -> void:
	if active_sport == "football":
		football.step_match_3d(dt, move_input, sprinting)
		if stadium:
			stadium.set_ball_position(football.ball_pos)
			stadium.animate_crowd(dt, 0.9 if football.phase == "penalties" else 0.35)
		if hud:
			hud.update_state(football.hud_snapshot())
	elif active_sport == "cricket":
		if stadium:
			stadium.animate_crowd(dt, 0.45)
		if hud:
			hud.update_state(cricket.hud_snapshot())

func close_match() -> void:
	active_sport = ""
	if stadium:
		stadium.visible = false
	if hud:
		hud.visible = false
