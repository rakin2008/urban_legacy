extends Node3D
## Authentic Procedural 3D Models for Two Iconic Bangladesh Stadiums:
##   1) Sher-e-Bangla National Cricket Stadium (Mirpur, Dhaka)
##   2) National Stadium, Dhaka (Gulistan / Paltan)
##
## Lightweight Android ARM64 friendly geometry (shared materials, zero dynamic shadow casters,
## 420m distance culling) while preserving signature architectural silhouettes:
## oval pitch + stumps + red/green tiers + canopy + press tower + 4 floodlight pylons + sightscreens
## for Mirpur, and FIFA-marked turf + red 8-lane athletic track + goalposts + oval bowl +
## VIP gallery + 4 angled floodlight towers + Gulistan gate plaza for National Stadium.

const CULL_DIST := 420.0

var world
var stadium_nodes: Dictionary = {} # stadium_id -> {"node": Node3D, "pos": Vector3}
var _mats: Dictionary = {}

func _ready() -> void:
	name = "StadiumViewT"

func _mat(col: Color, rough: float = 0.78, metal: float = 0.0, emissive: bool = false) -> StandardMaterial3D:
	var key := "%s_%.2f_%.2f_%d" % [col.to_html(), rough, metal, 1 if emissive else 0]
	if not _mats.has(key):
		var m := StandardMaterial3D.new()
		m.albedo_color = col
		m.roughness = rough
		m.metallic = metal
		if emissive:
			m.emission_enabled = true
			m.emission = col
			m.emission_energy_multiplier = 1.6
		_mats[key] = m
	return _mats[key]

func _box(parent: Node3D, pos: Vector3, size: Vector3, mat: Material, rot_y: float = 0.0) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	mi.material_override = mat
	mi.position = pos
	mi.rotation.y = rot_y
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi

func _cyl(parent: Node3D, pos: Vector3, r_top: float, r_bot: float, h: float, segs: int, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = r_top
	cm.bottom_radius = r_bot
	cm.height = h
	cm.radial_segments = segs
	mi.mesh = cm
	mi.material_override = mat
	mi.position = pos
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi

func _add_floodlight(parent: Node3D, pos: Vector3, face_angle: float, height: float = 34.0) -> void:
	var pole_m := _mat(Color("cbd5e1"), 0.45, 0.55)
	var steel_m := _mat(Color("334155"), 0.55, 0.5)
	var bulb_m := _mat(Color("fffbeb"), 0.2, 0.0, true)
	var tower := Node3D.new()
	tower.position = pos
	tower.rotation.y = face_angle
	_cyl(tower, Vector3(0.0, height * 0.5, 0.0), 0.55, 1.35, height, 8, pole_m)
	# Steel cross head frame angled slightly downward toward the pitch
	var head := _box(tower, Vector3(0.0, height + 1.2, 0.9), Vector3(8.6, 4.6, 1.0), steel_m)
	head.rotation.x = 0.22
	var bank := _box(tower, Vector3(0.0, height + 1.2, 1.48), Vector3(7.6, 3.8, 0.25), bulb_m)
	bank.rotation.x = 0.22
	parent.add_child(tower)

func _add_scoreboard(parent: Node3D, pos: Vector3, rot_y: float, accent_hex: String) -> void:
	var frame_m := _mat(Color("0f172a"), 0.5, 0.35)
	var screen_m := _mat(Color("06283d"), 0.25, 0.1, true)
	var trim_m := _mat(Color(accent_hex), 0.4, 0.0, true)
	var sb := Node3D.new()
	sb.position = pos
	sb.rotation.y = rot_y
	_box(sb, Vector3(-5.0, 5.5, 0.0), Vector3(1.1, 11.0, 1.1), frame_m)
	_box(sb, Vector3(5.0, 5.5, 0.0), Vector3(1.1, 11.0, 1.1), frame_m)
	_box(sb, Vector3(0.0, 14.5, 0.0), Vector3(16.0, 7.6, 1.4), frame_m)
	_box(sb, Vector3(0.0, 14.5, 0.78), Vector3(14.6, 6.2, 0.2), screen_m)
	_box(sb, Vector3(0.0, 17.8, 0.85), Vector3(15.2, 0.55, 0.25), trim_m)
	parent.add_child(sb)

func _add_gate_and_booths(parent: Node3D, z_pos: float, primary_hex: String, secondary_hex: String) -> void:
	var conc_m := _mat(Color("e2e8f0"), 0.82)
	var prim_m := _mat(Color(primary_hex), 0.55)
	var sec_m := _mat(Color(secondary_hex), 0.55)
	var dark_m := _mat(Color("1e293b"), 0.7)
	# Paved entrance plaza
	_box(parent, Vector3(0.0, 0.08, z_pos + 3.0), Vector3(36.0, 0.16, 14.0), conc_m)
	# Iconic arched gate pillars & signboard beam
	_box(parent, Vector3(-8.5, 4.8, z_pos), Vector3(2.2, 9.6, 2.2), prim_m)
	_box(parent, Vector3(8.5, 4.8, z_pos), Vector3(2.2, 9.6, 2.2), prim_m)
	_box(parent, Vector3(0.0, 8.8, z_pos), Vector3(20.6, 2.4, 2.8), prim_m)
	_box(parent, Vector3(0.0, 8.8, z_pos + 1.48), Vector3(17.5, 1.3, 0.25), sec_m)
	# Ticket booths flanking entrance
	for sx in [-12.5, 12.5]:
		_box(parent, Vector3(sx, 1.7, z_pos + 3.0), Vector3(4.8, 3.4, 3.2), conc_m)
		_box(parent, Vector3(sx, 3.55, z_pos + 3.0), Vector3(5.4, 0.45, 3.8), sec_m)
		_box(parent, Vector3(sx, 1.7, z_pos + 4.65), Vector3(3.2, 1.1, 0.2), dark_m)

func build_sher_e_bangla_cricket(origin: Vector3) -> Node3D:
	var root := Node3D.new()
	root.name = "SherEBanglaCricketStadium"
	root.position = origin
	root.visible = false

	var grass_a := _mat(Color("2e7d32"), 0.90)
	var grass_b := _mat(Color("388e3c"), 0.90)
	var clay_m := _mat(Color("c9ab78"), 0.88)
	var white_m := _mat(Color("f8fafc"), 0.72)
	var bd_green := _mat(Color("0f6b3a"), 0.70)
	var bd_red := _mat(Color("c81e1e"), 0.68)
	var teal_m := _mat(Color("0f766e"), 0.72)
	var conc_m := _mat(Color("cbd5e1"), 0.84)
	var glass_m := _mat(Color("38bdf8"), 0.22, 0.35)
	var wood_m := _mat(Color("e6c78d"), 0.65)

	# Concrete base apron
	_cyl(root, Vector3(0.0, 0.05, 0.0), 66.0, 67.0, 0.1, 32, conc_m)
	# Oval lush outfield (two-tone grass mowing rings)
	_cyl(root, Vector3(0.0, 0.12, 0.0), 50.0, 50.0, 0.12, 32, grass_a)
	_cyl(root, Vector3(0.0, 0.15, 0.0), 38.0, 38.0, 0.12, 32, grass_b)
	_cyl(root, Vector3(0.0, 0.18, 0.0), 25.0, 25.0, 0.12, 32, grass_a)

	# 30-yard inner circle marker dashes
	for i in 24:
		var ang := float(i) * TAU / 24.0
		_box(root, Vector3(cos(ang) * 26.0, 0.25, sin(ang) * 26.0), Vector3(1.8, 0.05, 0.25), white_m, -ang)
	# Boundary rope & perimeter sponsor boards
	for i in 32:
		var ang := float(i) * TAU / 32.0
		_box(root, Vector3(cos(ang) * 47.0, 0.28, sin(ang) * 47.0), Vector3(8.8, 0.18, 0.3), white_m, -ang + PI * 0.5)
		_box(root, Vector3(cos(ang) * 49.4, 0.72, sin(ang) * 49.4), Vector3(9.4, 1.15, 0.4), bd_green if i % 2 == 0 else bd_red, -ang + PI * 0.5)

	# Central 22-yard cricket pitch + creases + 2 sets of stumps & bails
	_box(root, Vector3(0.0, 0.26, 0.0), Vector3(3.05, 0.06, 20.12), clay_m)
	for sz in [-8.84, 8.84]:
		_box(root, Vector3(0.0, 0.30, sz), Vector3(3.6, 0.04, 0.10), white_m)
		_box(root, Vector3(0.0, 0.30, sz + (1.22 if sz < 0.0 else -1.22)), Vector3(2.8, 0.04, 0.10), white_m)
		for sx in [-0.11, 0.0, 0.11]:
			_cyl(root, Vector3(sx, 0.66, sz), 0.025, 0.028, 0.72, 6, wood_m)
		_box(root, Vector3(0.0, 1.04, sz), Vector3(0.24, 0.04, 0.04), wood_m)

	# Sightscreens behind both bowler ends
	for sz in [-48.2, 48.2]:
		_box(root, Vector3(0.0, 2.8, sz), Vector3(11.0, 4.8, 0.6), white_m)

	# 16-segment curved 2-tier bowl grandstand (distinctive SBNCS red/green/teal + white roof)
	for i in 16:
		var ang := float(i) * TAU / 16.0
		var r_lo := 53.5
		var r_hi := 59.5
		var seg_w := 21.8
		var rot := -ang + PI * 0.5
		# Lower gallery tier
		_box(root, Vector3(cos(ang) * r_lo, 2.6, sin(ang) * r_lo), Vector3(seg_w, 4.8, 6.2), bd_green if i % 3 != 0 else teal_m, rot)
		# Upper gallery tier (skip small south entrance gap)
		if i != 4:
			_box(root, Vector3(cos(ang) * r_hi, 7.6, sin(ang) * r_hi), Vector3(seg_w + 1.8, 5.4, 7.0), bd_red if i % 2 == 0 else bd_green, rot)
			# White cantilevered canopy roof
			_box(root, Vector3(cos(ang) * (r_hi - 0.8), 11.4, sin(ang) * (r_hi - 0.8)), Vector3(seg_w + 2.2, 0.65, 9.2), white_m, rot)

	# Iconic West Grandstand / Press Box / Media Center Tower
	var press := Node3D.new()
	press.position = Vector3(-63.0, 0.0, 0.0)
	_box(press, Vector3(0.0, 10.5, 0.0), Vector3(12.0, 21.0, 34.0), conc_m)
	_box(press, Vector3(6.2, 13.5, 0.0), Vector3(0.5, 6.8, 30.0), glass_m)
	_box(press, Vector3(0.0, 21.6, 0.0), Vector3(14.0, 1.2, 36.0), bd_green)
	_box(press, Vector3(6.4, 18.2, 0.0), Vector3(0.6, 1.2, 32.0), bd_red)
	root.add_child(press)

	# 4 iconic high-mast floodlight pylons
	for corner in [Vector2(-46, -46), Vector2(46, -46), Vector2(-46, 46), Vector2(46, 46)]:
		var face := atan2(-corner.x, -corner.y)
		_add_floodlight(root, Vector3(corner.x, 0.0, corner.y), face, 36.0)

	# Giant electronic scoreboard (North End)
	_add_scoreboard(root, Vector3(0.0, 0.0, -61.5), 0.0, "16a34a")
	# Mirpur Main Gate Arch & Ticket Booths (South Plaza)
	_add_gate_and_booths(root, 69.0, "0f6b3a", "c81e1e")
	return root

func build_national_football_stadium(origin: Vector3) -> Node3D:
	var root := Node3D.new()
	root.name = "DhakaNationalFootballStadium"
	root.position = origin
	root.visible = false

	var track_m := _mat(Color("b44c33"), 0.88) # Iconic terracotta-red 8-lane athletic track
	var turf_a := _mat(Color("1e7e34"), 0.88)
	var turf_b := _mat(Color("289643"), 0.88)
	var white_m := _mat(Color("f8fafc"), 0.72)
	var bowl_blue := _mat(Color("1d4ed8"), 0.72)
	var bowl_gold := _mat(Color("eab308"), 0.72)
	var bowl_green := _mat(Color("15803d"), 0.74)
	var conc_m := _mat(Color("cbd5e1"), 0.84)
	var net_m := _mat(Color("e2e8f0"), 0.60)
	var glass_m := _mat(Color("38bdf8"), 0.22, 0.35)

	# Concrete outer apron
	var apron := _cyl(root, Vector3(0.0, 0.05, 0.0), 62.0, 63.0, 0.1, 32, conc_m)
	apron.scale = Vector3(1.16, 1.0, 0.90)

	# Iconic red 8-lane athletic running track oval
	var track := _cyl(root, Vector3(0.0, 0.12, 0.0), 50.0, 50.0, 0.12, 32, track_m)
	track.scale = Vector3(1.12, 1.0, 0.80)
	# Outer & inner white track lane border markers
	for lane_r in [41.5, 45.5, 49.0]:
		for i in 24:
			var ang := float(i) * TAU / 24.0
			_box(root, Vector3(cos(ang) * lane_r * 1.12, 0.20, sin(ang) * lane_r * 0.80), Vector3(3.2, 0.04, 0.18), white_m, -ang + PI * 0.5)

	# FIFA-proportioned rectangular turf pitch (68m x 44m) with alternating mowing stripes
	for s in 10:
		var sx := -30.6 + float(s) * 6.8
		_box(root, Vector3(sx, 0.22, 0.0), Vector3(6.8, 0.08, 44.0), turf_a if s % 2 == 0 else turf_b)

	# Crisp white pitch markings
	_box(root, Vector3(0.0, 0.28, -22.0), Vector3(68.2, 0.04, 0.22), white_m)
	_box(root, Vector3(0.0, 0.28, 22.0), Vector3(68.2, 0.04, 0.22), white_m)
	_box(root, Vector3(-34.0, 0.28, 0.0), Vector3(0.22, 0.04, 44.2), white_m)
	_box(root, Vector3(34.0, 0.28, 0.0), Vector3(0.22, 0.04, 44.2), white_m)
	_box(root, Vector3(0.0, 0.28, 0.0), Vector3(0.22, 0.04, 44.0), white_m) # Halfway line
	# Center circle
	for i in 20:
		var ang := float(i) * TAU / 20.0
		_box(root, Vector3(cos(ang) * 7.2, 0.28, sin(ang) * 7.2), Vector3(2.3, 0.04, 0.18), white_m, -ang + PI * 0.5)
	_cyl(root, Vector3(0.0, 0.29, 0.0), 0.35, 0.35, 0.04, 8, white_m)

	# Both penalty boxes, 6-yard boxes, penalty spots, and realistic Goalposts + Nets
	for side in [-1.0, 1.0]:
		var goal_x: float = side * 34.0
		var box_x: float = side * (34.0 - 11.5)
		var six_x: float = side * (34.0 - 4.2)
		# Penalty box
		_box(root, Vector3(box_x, 0.28, 0.0), Vector3(0.20, 0.04, 24.0), white_m)
		_box(root, Vector3(side * 28.25, 0.28, -12.0), Vector3(11.5, 0.04, 0.20), white_m)
		_box(root, Vector3(side * 28.25, 0.28, 12.0), Vector3(11.5, 0.04, 0.20), white_m)
		# 6-yard box
		_box(root, Vector3(six_x, 0.28, 0.0), Vector3(0.18, 0.04, 12.0), white_m)
		_box(root, Vector3(side * 31.9, 0.28, -6.0), Vector3(4.2, 0.04, 0.18), white_m)
		_box(root, Vector3(side * 31.9, 0.28, 6.0), Vector3(4.2, 0.04, 0.18), white_m)
		# Penalty spot
		_cyl(root, Vector3(side * 25.5, 0.29, 0.0), 0.28, 0.28, 0.04, 8, white_m)
		# Goalpost frame (7.32m wide x 2.44m tall) + net backframe
		_cyl(root, Vector3(goal_x, 1.28, -3.66), 0.10, 0.10, 2.50, 8, white_m)
		_cyl(root, Vector3(goal_x, 1.28, 3.66), 0.10, 0.10, 2.50, 8, white_m)
		_box(root, Vector3(goal_x, 2.52, 0.0), Vector3(0.18, 0.18, 7.52), white_m)
		_box(root, Vector3(goal_x + side * 1.4, 1.32, 0.0), Vector3(0.12, 2.40, 7.32), net_m)
		_box(root, Vector3(goal_x + side * 0.7, 2.48, 0.0), Vector3(1.4, 0.10, 7.32), net_m)

	# 4 corner flags
	for cx in [-34.0, 34.0]:
		for cz in [-22.0, 22.0]:
			_cyl(root, Vector3(cx, 0.9, cz), 0.04, 0.04, 1.6, 6, white_m)
			_box(root, Vector3(cx, 1.55, cz + 0.25), Vector3(0.05, 0.35, 0.5), bowl_gold)

	# Continuous 16-segment oval 2-tier grandstand bowl (signature Dhaka National Stadium profile)
	for i in 16:
		var ang := float(i) * TAU / 16.0
		var rx := 60.5
		var rz := 46.5
		var seg_x := cos(ang) * rx
		var seg_z := sin(ang) * rz
		var rot := atan2(-(sin(ang) * rz), cos(ang) * rx) + PI * 0.5
		_box(root, Vector3(seg_x, 2.8, seg_z), Vector3(23.2, 5.2, 6.8), bowl_green if i % 2 == 0 else bowl_blue, -rot)
		if i != 4: # Leave Gulistan main entrance arch opening
			_box(root, Vector3(cos(ang) * (rx + 5.2), 7.8, sin(ang) * (rz + 5.2)), Vector3(24.6, 5.4, 7.4), bowl_gold if i % 3 == 0 else bowl_blue, -rot)
			# Roofed upper canopy over main galleries (North/South flanks)
			if i in [1, 2, 3, 5, 6, 7, 9, 10, 11, 12, 13, 14]:
				_box(root, Vector3(cos(ang) * (rx + 4.0), 11.4, sin(ang) * (rz + 4.0)), Vector3(25.2, 0.65, 9.6), white_m, -rot)

	# Roofed West/North VIP Gallery & Press Box (Dhaka National Stadium iconic grandstand)
	var vip := Node3D.new()
	vip.position = Vector3(0.0, 0.0, -54.0)
	_box(vip, Vector3(0.0, 9.8, 0.0), Vector3(44.0, 19.6, 11.0), conc_m)
	_box(vip, Vector3(0.0, 12.6, 5.6), Vector3(38.0, 5.4, 0.45), glass_m)
	_box(vip, Vector3(0.0, 20.1, 0.0), Vector3(47.0, 1.3, 13.5), bowl_blue)
	_box(vip, Vector3(0.0, 16.5, 5.8), Vector3(42.0, 1.0, 0.4), bowl_gold)
	root.add_child(vip)

	# 4 iconic high-mast angled floodlight towers
	for corner in [Vector2(-58, -42), Vector2(58, -42), Vector2(-58, 42), Vector2(58, 42)]:
		var face := atan2(-corner.x, -corner.y)
		_add_floodlight(root, Vector3(corner.x, 0.0, corner.y), face, 38.0)

	# Giant electronic LED scoreboard (East end)
	_add_scoreboard(root, Vector3(68.0, 0.0, 0.0), -PI * 0.5, "0284c7")
	# Gulistan Main Gate Arch & Ticket Booths (South Plaza)
	_add_gate_and_booths(root, 64.0, "1d4ed8", "eab308")
	return root

func setup(game) -> void:
	world = game
	for ch in get_children():
		remove_child(ch)
		ch.queue_free()
	stadium_nodes.clear()
	if world == null or world.get("stadium_sports_t") == null:
		return
	var sys = world.stadium_sports_t
	var sbn_pos: Vector3 = sys.STADIUMS["sbn_cricket"].pos
	var nfs_pos: Vector3 = sys.STADIUMS["dhaka_national_football"].pos

	var sbn := build_sher_e_bangla_cricket(sbn_pos)
	add_child(sbn)
	stadium_nodes["sbn_cricket"] = {"node": sbn, "pos": sbn_pos}

	var nfs := build_national_football_stadium(nfs_pos)
	add_child(nfs)
	stadium_nodes["dhaka_national_football"] = {"node": nfs, "pos": nfs_pos}

func stadium_count() -> int:
	return stadium_nodes.size()

func sync() -> void:
	if world == null or world.player == null:
		return
	var p: Vector3 = world.player.position
	var hide_all: bool = world.indoor >= 0
	for sid in stadium_nodes.keys():
		var rec: Dictionary = stadium_nodes[sid]
		var n: Node3D = rec.node
		if is_instance_valid(n):
			n.visible = (not hide_all) and p.distance_to(rec.pos) <= CULL_DIST
