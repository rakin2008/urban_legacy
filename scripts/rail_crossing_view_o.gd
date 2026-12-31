extends Node3D
## Phase O — Physical 3D Railway Crossing Visuals & Barrier Arms.
## Builds lightweight instanced textured/weathered crossing geometry (gravel ballast bed,
## brushed steel I-profile rails, creosote sleepers with tie plates, bolted concrete/steel
## mast flanges, X crossbucks, reflective red/white striped barrier arms, hooded alternating
## red beacons, crossing bell dome, and a compact crossing watchman booth) for every
## intersection defined in `rail_crossing_o.gd`, distance-culled for Android ARM64.

const CULL_DIST := 260.0
const ROAD_HALF := 7.6
const ARM_LEN := 6.8

var world
var entries: Array = []

var mat_steel: StandardMaterial3D
var mat_steel_dark: StandardMaterial3D
var mat_wood: StandardMaterial3D
var mat_concrete: StandardMaterial3D
var mat_ballast: StandardMaterial3D
var mat_post: StandardMaterial3D
var mat_arm_stripe: StandardMaterial3D
var mat_black: StandardMaterial3D
var mat_bronze: StandardMaterial3D
var mat_sign: StandardMaterial3D
var mat_roof: StandardMaterial3D
var mat_glass: StandardMaterial3D
var mat_booth_glow: StandardMaterial3D

var _mesh_rail: ArrayMesh
var _mesh_ballast: ArrayMesh
var _mesh_hood: ArrayMesh

func _ready():
	name = "RailCrossingViewO"

func setup(game):
	world = game
	_build_shared_materials()
	_build_shared_meshes()
	for child in get_children():
		remove_child(child)
		child.queue_free()
	entries.clear()
	if not world or not world.rail_crossing_o:
		return
	for row in world.rail_crossing_o.crossings:
		var entry := _build_crossing(row)
		add_child(entry.root)
		entries.append(entry)
	sync(0.0)

func _hash2(x: int, y: int, seed_v: int) -> float:
	var n := (x * 374761393 + y * 668265263 + seed_v * 1442695041) & 0x7fffffff
	n = (n ^ (n >> 13)) * 1274126177
	n = n ^ (n >> 16)
	return float(n & 0xffff) / 65535.0

func _make_ballast_tex() -> ImageTexture:
	var img := Image.create(64, 64, false, Image.FORMAT_RGB8)
	for y in 64:
		for x in 64:
			var g := _hash2(x, y, 11)
			var c := _hash2(x / 2, y / 2, 23)
			var v := 0.28 + g * 0.22 + c * 0.14
			img.set_pixel(x, y, Color(v * 1.03, v * 0.99, v * 0.92))
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)

func _make_concrete_tex() -> ImageTexture:
	var img := Image.create(64, 64, false, Image.FORMAT_RGB8)
	for y in 64:
		for x in 64:
			var pit := _hash2(x, y, 37)
			var streak := _hash2(x, y / 8, 53)
			var grime := 1.0 - maxf(0.0, float(y) / 64.0 - 0.55) * 0.35
			var v := (0.58 + pit * 0.14 - streak * 0.08) * grime
			img.set_pixel(x, y, Color(v * 1.01, v * 1.0, v * 0.95))
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)

func _make_steel_tex() -> ImageTexture:
	var img := Image.create(64, 32, false, Image.FORMAT_RGB8)
	for y in 32:
		var band := _hash2(0, y, 71)
		for x in 64:
			var brush := _hash2(x / 4, y, 89)
			var rust := maxf(0.0, _hash2(x / 3, y / 3, 97) - 0.78) * 2.2
			var v := 0.54 + band * 0.12 + brush * 0.08
			var col := Color(v * 0.96, v * 1.0, v * 1.05).lerp(Color(0.38, 0.21, 0.14), clampf(rust, 0.0, 0.45))
			img.set_pixel(x, y, col)
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)

func _make_wood_tex() -> ImageTexture:
	var img := Image.create(64, 32, false, Image.FORMAT_RGB8)
	for y in 32:
		var grain := _hash2(0, y, 131)
		for x in 64:
			var fiber := _hash2(x / 6, y, 149)
			var v := 0.20 + grain * 0.11 + fiber * 0.07
			img.set_pixel(x, y, Color(v * 1.32, v * 0.96, v * 0.70))
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)

func _make_stripe_tex() -> ImageTexture:
	# Reflective red & white diagonal high-visibility barrier arm stripes
	var img := Image.create(64, 16, false, Image.FORMAT_RGB8)
	for y in 16:
		for x in 64:
			var diag := ((x + y) / 16) % 2
			var scuff := (_hash2(x, y, 173) - 0.5) * 0.08
			var col := Color(0.86, 0.14, 0.12) if diag == 0 else Color(0.95, 0.94, 0.90)
			img.set_pixel(x, y, Color(clampf(col.r + scuff, 0.0, 1.0), clampf(col.g + scuff, 0.0, 1.0), clampf(col.b + scuff, 0.0, 1.0)))
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)

func _build_shared_materials():
	var tex_ballast := _make_ballast_tex()
	var tex_concrete := _make_concrete_tex()
	var tex_steel := _make_steel_tex()
	var tex_wood := _make_wood_tex()
	var tex_stripe := _make_stripe_tex()

	mat_steel = StandardMaterial3D.new()
	mat_steel.albedo_texture = tex_steel
	mat_steel.albedo_color = Color("b6bec4")
	mat_steel.metallic = 0.84
	mat_steel.roughness = 0.30
	mat_steel.uv1_scale = Vector3(6.0, 1.0, 1.0)

	mat_steel_dark = StandardMaterial3D.new()
	mat_steel_dark.albedo_texture = tex_steel
	mat_steel_dark.albedo_color = Color("4a5158")
	mat_steel_dark.metallic = 0.72
	mat_steel_dark.roughness = 0.44

	mat_wood = StandardMaterial3D.new()
	mat_wood.albedo_texture = tex_wood
	mat_wood.roughness = 0.92

	mat_concrete = StandardMaterial3D.new()
	mat_concrete.albedo_texture = tex_concrete
	mat_concrete.roughness = 0.88
	mat_concrete.uv1_scale = Vector3(2.0, 2.0, 1.0)

	mat_ballast = StandardMaterial3D.new()
	mat_ballast.albedo_texture = tex_ballast
	mat_ballast.roughness = 0.96
	mat_ballast.uv1_scale = Vector3(12.0, 2.0, 1.0)

	mat_post = StandardMaterial3D.new()
	mat_post.albedo_texture = tex_steel
	mat_post.albedo_color = Color("e0e4e8")
	mat_post.metallic = 0.55
	mat_post.roughness = 0.38

	mat_arm_stripe = StandardMaterial3D.new()
	mat_arm_stripe.albedo_texture = tex_stripe
	mat_arm_stripe.roughness = 0.32
	mat_arm_stripe.metallic = 0.15
	mat_arm_stripe.uv1_scale = Vector3(4.0, 1.0, 1.0)

	mat_black = StandardMaterial3D.new()
	mat_black.albedo_color = Color("181b1f")
	mat_black.metallic = 0.35
	mat_black.roughness = 0.48

	mat_bronze = StandardMaterial3D.new()
	mat_bronze.albedo_color = Color("b28b46")
	mat_bronze.metallic = 0.82
	mat_bronze.roughness = 0.30

	mat_sign = StandardMaterial3D.new()
	mat_sign.albedo_color = Color("f6f4ec")
	mat_sign.roughness = 0.40

	mat_roof = StandardMaterial3D.new()
	mat_roof.albedo_texture = tex_steel
	mat_roof.albedo_color = Color("355e6a")
	mat_roof.metallic = 0.55
	mat_roof.roughness = 0.46

	mat_glass = StandardMaterial3D.new()
	mat_glass.albedo_color = Color(0.24, 0.38, 0.44, 0.82)
	mat_glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat_glass.roughness = 0.12
	mat_glass.metallic = 0.20

	mat_booth_glow = StandardMaterial3D.new()
	mat_booth_glow.albedo_color = Color("ffda8c")
	mat_booth_glow.emission_enabled = true
	mat_booth_glow.emission = Color("ffc460")
	mat_booth_glow.emission_energy_multiplier = 0.85
	mat_booth_glow.roughness = 0.5

func _extrude_profile_x(profile: PackedVector2Array, half_len: float, closed: bool = true) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var count := profile.size()
	var segs := count if closed else count - 1
	for i in segs:
		var a := profile[i]
		var b := profile[(i + 1) % count]
		var v0 := Vector3(-half_len, a.y, a.x)
		var v1 := Vector3(half_len, a.y, a.x)
		var v2 := Vector3(half_len, b.y, b.x)
		var v3 := Vector3(-half_len, b.y, b.x)
		var n := Vector3(0.0, -(b.x - a.x), b.y - a.y).normalized()
		st.set_normal(n); st.set_uv(Vector2(0.0, 0.0)); st.add_vertex(v0)
		st.set_normal(n); st.set_uv(Vector2(1.0, 1.0)); st.add_vertex(v2)
		st.set_normal(n); st.set_uv(Vector2(1.0, 0.0)); st.add_vertex(v1)
		st.set_normal(n); st.set_uv(Vector2(0.0, 0.0)); st.add_vertex(v0)
		st.set_normal(n); st.set_uv(Vector2(0.0, 1.0)); st.add_vertex(v3)
		st.set_normal(n); st.set_uv(Vector2(1.0, 1.0)); st.add_vertex(v2)
	st.index()
	return st.commit()

func _build_shared_meshes():
	# Authentic extruded steel I-profile rail (wide foot, slim web, rounded head)
	var rail_prof := PackedVector2Array([
		Vector2(-0.075, 0.00),
		Vector2(0.075, 0.00),
		Vector2(0.075, 0.022),
		Vector2(0.020, 0.036),
		Vector2(0.018, 0.105),
		Vector2(0.044, 0.118),
		Vector2(0.042, 0.145),
		Vector2(0.022, 0.155),
		Vector2(-0.022, 0.155),
		Vector2(-0.042, 0.145),
		Vector2(-0.044, 0.118),
		Vector2(-0.018, 0.105),
		Vector2(-0.020, 0.036),
		Vector2(-0.075, 0.022),
	])
	_mesh_rail = _extrude_profile_x(rail_prof, 17.5, true)

	# Beveled trapezoidal crushed-granite gravel ballast embankment
	var bal_prof := PackedVector2Array([
		Vector2(-2.15, -0.02),
		Vector2(2.15, -0.02),
		Vector2(1.50, 0.045),
		Vector2(-1.50, 0.045),
	])
	_mesh_ballast = _extrude_profile_x(bal_prof, 17.8, true)

	# Half-cylinder hooded visor overhanging each beacon lamp
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var segs := 8
	var r := 0.21
	var depth := 0.26
	for i in segs:
		var a0 := PI * float(i) / float(segs)
		var a1 := PI * float(i + 1) / float(segs)
		var p0 := Vector3(cos(a0) * r, sin(a0) * r, -0.04)
		var p1 := Vector3(cos(a1) * r, sin(a1) * r, -0.04)
		var q0 := Vector3(cos(a0) * r, sin(a0) * r, depth)
		var q1 := Vector3(cos(a1) * r, sin(a1) * r, depth)
		var n0 := Vector3(cos(a0), sin(a0), 0.0)
		var n1 := Vector3(cos(a1), sin(a1), 0.0)
		# Outer & inner faces (cull-safe double sided hood)
		for side_sign in [1.0, -1.0]:
			var nn0: Vector3 = n0 * float(side_sign)
			var nn1: Vector3 = n1 * float(side_sign)
			if float(side_sign) > 0.0:
				st.set_normal(nn0); st.add_vertex(p0)
				st.set_normal(nn1); st.add_vertex(q1)
				st.set_normal(nn1); st.add_vertex(p1)
				st.set_normal(nn0); st.add_vertex(p0)
				st.set_normal(nn0); st.add_vertex(q0)
				st.set_normal(nn1); st.add_vertex(q1)
			else:
				st.set_normal(nn0); st.add_vertex(p0)
				st.set_normal(nn1); st.add_vertex(p1)
				st.set_normal(nn1); st.add_vertex(q1)
				st.set_normal(nn0); st.add_vertex(p0)
				st.set_normal(nn1); st.add_vertex(q1)
				st.set_normal(nn0); st.add_vertex(q0)
	_mesh_hood = st.commit()

func _make_box(size: Vector3, mat: Material, pos: Vector3, rot := Vector3.ZERO) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = size
	mi.mesh = box
	mi.material_override = mat
	mi.position = pos
	mi.rotation = rot
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mi

func _make_cyl(r_top: float, r_bot: float, h: float, mat: Material, pos: Vector3, sides: int = 10, rot := Vector3.ZERO) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.top_radius = r_top
	cyl.bottom_radius = r_bot
	cyl.height = h
	cyl.radial_segments = sides
	mi.mesh = cyl
	mi.material_override = mat
	mi.position = pos
	mi.rotation = rot
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mi

func _build_arm(side: float) -> Node3D:
	var pivot := Node3D.new()
	pivot.name = "BarrierArmL" if side < 0.0 else "BarrierArmR"
	pivot.position = Vector3(side * 0.25, 1.32, 0.0)
	var dir: float = -side
	# Reflective red/white striped barrier boom extending toward the road center when lowered.
	var boom := _make_box(Vector3(ARM_LEN, 0.145, 0.075), mat_arm_stripe, Vector3(dir * ARM_LEN * 0.5, 0.0, 0.0))
	pivot.add_child(boom)
	# Steel clamp sleeve near pivot + red tip warning reflector
	pivot.add_child(_make_box(Vector3(0.45, 0.19, 0.12), mat_steel_dark, Vector3(dir * 0.22, 0.0, 0.0)))
	var tip_mat := StandardMaterial3D.new()
	tip_mat.albedo_color = Color("ff3b30")
	tip_mat.emission_enabled = true
	tip_mat.emission = Color("ff2828")
	tip_mat.emission_energy_multiplier = 0.7
	pivot.add_child(_make_box(Vector3(0.14, 0.16, 0.10), tip_mat, Vector3(dir * (ARM_LEN - 0.05), 0.0, 0.0)))
	# Heavy cast-iron counterweight housing behind the pivot.
	pivot.add_child(_make_box(Vector3(0.72, 0.30, 0.24), mat_black, Vector3(-dir * 0.50, 0.0, 0.0)))
	pivot.add_child(_make_cyl(0.085, 0.085, 0.28, mat_steel_dark, Vector3.ZERO, 8, Vector3(PI * 0.5, 0.0, 0.0)))
	# Start raised upright (~82 deg) for state OPEN.
	pivot.rotation.z = side * (-1.43)
	return pivot

func _make_lamp(pos: Vector3) -> Dictionary:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color("5a1010")
	mat.emission_enabled = false
	mat.emission = Color("ff2828")
	mat.emission_energy_multiplier = 0.0
	mat.roughness = 0.20
	var mi := MeshInstance3D.new()
	var sph := SphereMesh.new()
	sph.radius = 0.165
	sph.height = 0.33
	sph.radial_segments = 10
	sph.rings = 6
	mi.mesh = sph
	mi.material_override = mat
	mi.position = pos
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return {"mesh": mi, "mat": mat}

func _build_watchman_booth(pos: Vector3) -> Node3D:
	var booth := Node3D.new()
	booth.name = "WatchmanBooth"
	booth.position = pos
	# Concrete foundation plinth
	booth.add_child(_make_box(Vector3(2.45, 0.20, 2.35), mat_concrete, Vector3(0.0, 0.10, 0.0)))
	# Weathered concrete walls
	booth.add_child(_make_box(Vector3(2.15, 2.35, 2.05), mat_concrete, Vector3(0.0, 1.37, 0.0)))
	# Steel corner trims
	for sx in [-1.06, 1.06]:
		for sz in [-1.01, 1.01]:
			booth.add_child(_make_box(Vector3(0.10, 2.38, 0.10), mat_steel_dark, Vector3(sx, 1.37, sz)))
	# Corrugated overhanging roof + vent pipe
	booth.add_child(_make_box(Vector3(2.65, 0.14, 2.55), mat_roof, Vector3(0.0, 2.62, 0.0)))
	booth.add_child(_make_cyl(0.075, 0.085, 0.55, mat_steel_dark, Vector3(-0.65, 2.95, -0.55), 8))
	# Framed glass lookout window facing the track/road + warm interior panel
	booth.add_child(_make_box(Vector3(1.42, 0.94, 0.08), mat_steel_dark, Vector3(0.0, 1.62, 1.03)))
	booth.add_child(_make_box(Vector3(1.26, 0.78, 0.04), mat_booth_glow, Vector3(0.0, 1.62, 1.04)))
	booth.add_child(_make_box(Vector3(1.30, 0.82, 0.03), mat_glass, Vector3(0.0, 1.62, 1.07)))
	# Side door facing road shoulder
	booth.add_child(_make_box(Vector3(0.08, 1.92, 0.86), mat_steel_dark, Vector3(1.08, 1.16, 0.0)))
	booth.add_child(_make_box(Vector3(0.04, 1.76, 0.72), mat_wood, Vector3(1.11, 1.16, 0.0)))
	# Warning stripe accent band around cabin
	booth.add_child(_make_box(Vector3(2.20, 0.18, 2.10), mat_arm_stripe, Vector3(0.0, 0.65, 0.0)))
	return booth

func _build_crossing(row: Dictionary) -> Dictionary:
	var root := Node3D.new()
	root.name = "Crossing_" + str(row.id)
	root.position = row.pos
	# Align local X track axis with rail_crossing_o timetable direction vector.
	var rail_dir := Vector3.RIGHT
	if row.has("dir") and row.dir is Vector3 and row.dir.is_finite():
		var flat_r := Vector3(row.dir.x, 0.0, row.dir.z)
		if flat_r.length_squared() > 1e-6:
			rail_dir = flat_r.normalized()
	elif world and world.rail_crossing_o and "timetable" in world.rail_crossing_o:
		var sched: Dictionary = world.rail_crossing_o.timetable.get(str(row.id), {})
		if sched.has("dir") and sched.dir is Vector3 and sched.dir.is_finite():
			var flat_s := Vector3(sched.dir.x, 0.0, sched.dir.z)
			if flat_s.length_squared() > 1e-6:
				rail_dir = flat_s.normalized()
	root.rotation.y = atan2(-rail_dir.z, rail_dir.x)

	# Gravel ballast embankment bed
	var ballast := MeshInstance3D.new()
	ballast.mesh = _mesh_ballast
	ballast.material_override = mat_ballast
	ballast.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(ballast)

	# Extruded brushed steel I-profile rails (east-west track crossing north-south road)
	for rz in [-0.72, 0.72]:
		var rail := MeshInstance3D.new()
		rail.mesh = _mesh_rail
		rail.material_override = mat_steel
		rail.position = Vector3(0.0, 0.045, rz)
		rail.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(rail)

	# Creosote timber sleepers + steel tie-plates along the crossing
	for s in range(-12, 13):
		var sx := float(s) * 1.35
		root.add_child(_make_box(Vector3(0.24, 0.075, 2.32), mat_wood, Vector3(sx, 0.028, 0.0)))
		for rz in [-0.72, 0.72]:
			root.add_child(_make_box(Vector3(0.28, 0.02, 0.24), mat_steel_dark, Vector3(sx, 0.068, rz)))

	var arms: Array = []
	var lamps_a: Array = []
	var lamps_b: Array = []
	var bell_active := false

	for cfg in [
		{"side": -1.0, "z": 2.9},
		{"side": 1.0, "z": -2.9},
	]:
		var side: float = cfg.side
		var cz: float = cfg.z
		var post := Node3D.new()
		post.position = Vector3(side * ROAD_HALF, 0.0, cz)

		# Weathered concrete plinth + bolted steel flange plate + 4 corner hex anchor bolts
		post.add_child(_make_box(Vector3(0.66, 0.36, 0.66), mat_concrete, Vector3(0.0, 0.18, 0.0)))
		post.add_child(_make_box(Vector3(0.46, 0.06, 0.46), mat_steel_dark, Vector3(0.0, 0.39, 0.0)))
		for bx in [-0.16, 0.16]:
			for bz in [-0.16, 0.16]:
				post.add_child(_make_cyl(0.025, 0.025, 0.07, mat_steel, Vector3(bx, 0.44, bz), 6))

		# Tapered cylindrical steel mast + base collar + top cap
		post.add_child(_make_cyl(0.082, 0.105, 3.55, mat_post, Vector3(0.0, 2.15, 0.0), 10))
		post.add_child(_make_cyl(0.115, 0.125, 0.18, mat_black, Vector3(0.0, 0.50, 0.0), 10))
		post.add_child(_make_cyl(0.095, 0.095, 0.08, mat_steel_dark, Vector3(0.0, 3.94, 0.0), 10))

		# Cast-bronze crossing bell dome mounted below finial
		post.add_child(_make_cyl(0.12, 0.19, 0.16, mat_bronze, Vector3(0.0, 3.68, 0.0), 10))

		# Crossbuck X warning boards with red reflective edge backing
		for zdir in [0.13, -0.13]:
			for tilt in [0.72, -0.72]:
				post.add_child(_make_box(Vector3(1.22, 0.21, 0.05), mat_arm_stripe, Vector3(0.0, 3.16, zdir), Vector3(0.0, 0.0, tilt)))
				post.add_child(_make_box(Vector3(1.14, 0.14, 0.062), mat_sign, Vector3(0.0, 3.16, zdir), Vector3(0.0, 0.0, tilt)))

		# Warning light crossbar + backing target plates + twin alternating red beacons + hooded visors
		post.add_child(_make_box(Vector3(1.08, 0.12, 0.12), mat_black, Vector3(0.0, 2.55, 0.0)))
		var la := _make_lamp(Vector3(-0.36, 2.55, 0.0))
		var lb := _make_lamp(Vector3(0.36, 2.55, 0.0))
		post.add_child(la.mesh)
		post.add_child(lb.mesh)
		for lx in [-0.36, 0.36]:
			post.add_child(_make_cyl(0.24, 0.24, 0.04, mat_black, Vector3(lx, 2.55, 0.0), 10, Vector3(PI * 0.5, 0.0, 0.0)))
			for hz in [1.0, -1.0]:
				var hood := MeshInstance3D.new()
				hood.mesh = _mesh_hood
				hood.material_override = mat_black
				hood.position = Vector3(lx, 2.55, 0.0)
				hood.rotation.y = 0.0 if hz > 0.0 else PI
				hood.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				post.add_child(hood)
		lamps_a.append(la.mat)
		lamps_b.append(lb.mat)

		# Hinged barrier arm
		var arm := _build_arm(side)
		post.add_child(arm)
		arms.append({"node": arm, "side": side})
		root.add_child(post)

	# Compact crossing watchman booth positioned cleanly off the road shoulder
	root.add_child(_build_watchman_booth(Vector3(-ROAD_HALF - 2.6, 0.0, 4.6)))

	return {
		"id": str(row.id),
		"root": root,
		"pos": row.pos,
		"arms": arms,
		"lamps_a": lamps_a,
		"lamps_b": lamps_b,
		"bell_active": bell_active,
	}

func sync(_dt: float):
	if not world or not world.rail_crossing_o:
		return
	var p: Vector3 = world.player.position if world.player else Vector3.ZERO
	var indoor_hide: bool = world.indoor >= 0
	for entry in entries:
		var row: Dictionary = world.rail_crossing_o.get_crossing(entry.id)
		if row.is_empty():
			continue
		var raw_gate: float = float(row.gate)
		var gate: float = clampf(raw_gate, 0.0, 1.0) if is_finite(raw_gate) else 0.0
		var warning: bool = bool(row.warning)
		var raw_blink: float = float(row.blink)
		var blink_phase: bool = warning and is_finite(raw_blink) and raw_blink < 0.4
		entry.bell_active = bool(row.bell)
		# Update arm angle and beacon emission even when culled so state tests stay truthful.
		for a in entry.arms:
			var side: float = a.side
			# gate=0 -> raised (+82 deg outward); gate=1 -> lowered horizontal (0 deg across road)
			a.node.rotation.z = side * lerpf(-1.43, 0.0, gate)
		for mat in entry.lamps_a:
			mat.emission_enabled = warning and blink_phase
			mat.emission_energy_multiplier = 3.6 if (warning and blink_phase) else 0.0
			mat.albedo_color = Color("ff3b30") if (warning and blink_phase) else Color("5a1010")
		for mat in entry.lamps_b:
			mat.emission_enabled = warning and not blink_phase
			mat.emission_energy_multiplier = 3.6 if (warning and not blink_phase) else 0.0
			mat.albedo_color = Color("ff3b30") if (warning and not blink_phase) else Color("5a1010")
		# Distance cull visual rendering on Android for FPS preservation.
		entry.root.visible = (not indoor_hide) and p.distance_to(entry.pos) <= CULL_DIST
