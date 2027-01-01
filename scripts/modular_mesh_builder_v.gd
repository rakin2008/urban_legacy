extends RefCounted
## Procedural Skinned Garment & Proper 3D Headgear Builder for cast_rig.gd (17-bone Skeleton3D).
## - Supports drop-in .glb models under res://assets/cast/modular/<prefix>_<style>.glb
## - Falls back to lightweight, distinct procedural skinned ArrayMeshes (shirt/pants/shoes)
##   weighted directly to cast_rig's exact 17 bone indices (Pelvis..Foot.R)
## - Builds proper multi-part 3D cap/hat/helmet & glasses/goggles/visor nodes for Head BoneAttachment3D
##   (zero raw BoxMesh cubes!). Optimized for Android gl_compatibility / Vivo Y17s.

const MODULAR_DIR := "res://assets/cast/modular/"

# Exact rest joint positions matching scripts/cast_rig.gd (indices 0..16)
const B_PELVIS := 0
const B_SPINE := 1
const B_CHEST := 2
const B_NECK := 3
const B_HEAD := 4
const B_ARM_L := 5
const B_FOREARM_L := 6
const B_HAND_L := 7
const B_THIGH_L := 8
const B_SHIN_L := 9
const B_FOOT_L := 10
const B_ARM_R := 11
const B_FOREARM_R := 12
const B_HAND_R := 13
const B_THIGH_R := 14
const B_SHIN_R := 15
const B_FOOT_R := 16

const REST := [
	Vector3(0, 0.894, 0), Vector3(0, 1.052, 0), Vector3(0, 1.238, 0), Vector3(0, 1.49, 0.009), Vector3(0, 1.557, 0.009),
	Vector3(-0.19, 1.386, 0), Vector3(-0.22, 1.077, 0.006), Vector3(-0.232, 0.81, -0.036),
	Vector3(-0.097, 0.88, 0.004), Vector3(-0.103, 0.461, -0.009), Vector3(-0.106, 0.106, 0.005),
	Vector3(0.19, 1.386, 0), Vector3(0.22, 1.077, 0.006), Vector3(0.232, 0.81, -0.036),
	Vector3(0.097, 0.88, 0.004), Vector3(0.103, 0.461, -0.009), Vector3(0.106, 0.106, 0.005),
]

static var _mesh_cache: Dictionary = {}

static func _try_load_glb_mesh(prefix: String, style: String) -> Mesh:
	var path := "%s%s_%s.glb" % [MODULAR_DIR, prefix, style]
	if not ResourceLoader.exists(path):
		return null
	var packed = load(path)
	if packed is PackedScene:
		var inst = packed.instantiate()
		var found := _find_first_mesh(inst)
		inst.free()
		return found
	return null

static func _try_load_glb_scene(prefix: String, style: String) -> Node3D:
	var path := "%s%s_%s.glb" % [MODULAR_DIR, prefix, style]
	if not ResourceLoader.exists(path):
		return null
	var packed = load(path)
	if packed is PackedScene:
		var inst = packed.instantiate()
		if inst is Node3D:
			return inst
		inst.free()
	return null

static func _find_first_mesh(node: Node) -> Mesh:
	if node is MeshInstance3D and node.mesh != null:
		return node.mesh
	for ch in node.get_children():
		var m := _find_first_mesh(ch)
		if m != null:
			return m
	return null

# Adds a skinned elliptical tube ring-stack to SurfaceTool with smooth 2-bone weights.
static func _add_skinned_tube(st: SurfaceTool, rings: Array, segs: int = 12) -> void:
	# Each ring: {c: Vector3, rx: float, rz: float, b0: int, b1: int, w0: float, v: float}
	for ri in range(rings.size() - 1):
		var r0: Dictionary = rings[ri]
		var r1: Dictionary = rings[ri + 1]
		var c0: Vector3 = r0.c
		var c1: Vector3 = r1.c
		for si in segs:
			var a0 := float(si) / float(segs) * TAU
			var a1 := float(si + 1) / float(segs) * TAU
			var u0 := float(si) / float(segs)
			var u1 := float(si + 1) / float(segs)

			var p00 := c0 + Vector3(cos(a0) * float(r0.rx), 0.0, sin(a0) * float(r0.rz))
			var p10 := c0 + Vector3(cos(a1) * float(r0.rx), 0.0, sin(a1) * float(r0.rz))
			var p01 := c1 + Vector3(cos(a0) * float(r1.rx), 0.0, sin(a0) * float(r1.rz))
			var p11 := c1 + Vector3(cos(a1) * float(r1.rx), 0.0, sin(a1) * float(r1.rz))

			var n00 := Vector3(cos(a0) / maxf(0.01, float(r0.rx)), 0.0, sin(a0) / maxf(0.01, float(r0.rz))).normalized()
			var n10 := Vector3(cos(a1) / maxf(0.01, float(r0.rx)), 0.0, sin(a1) / maxf(0.01, float(r0.rz))).normalized()
			var n01 := Vector3(cos(a0) / maxf(0.01, float(r1.rx)), 0.0, sin(a0) / maxf(0.01, float(r1.rz))).normalized()
			var n11 := Vector3(cos(a1) / maxf(0.01, float(r1.rx)), 0.0, sin(a1) / maxf(0.01, float(r1.rz))).normalized()

			_emit_v(st, p00, n00, Vector2(u0, float(r0.v)), int(r0.b0), int(r0.b1), float(r0.w0))
			_emit_v(st, p01, n01, Vector2(u0, float(r1.v)), int(r1.b0), int(r1.b1), float(r1.w0))
			_emit_v(st, p11, n11, Vector2(u1, float(r1.v)), int(r1.b0), int(r1.b1), float(r1.w0))

			_emit_v(st, p00, n00, Vector2(u0, float(r0.v)), int(r0.b0), int(r0.b1), float(r0.w0))
			_emit_v(st, p11, n11, Vector2(u1, float(r1.v)), int(r1.b0), int(r1.b1), float(r1.w0))
			_emit_v(st, p10, n10, Vector2(u1, float(r0.v)), int(r0.b0), int(r0.b1), float(r0.w0))

# Adds a skinned closed box/pocket/sole volume attached to a single bone.
static func _add_skinned_prism(st: SurfaceTool, center: Vector3, half: Vector3, bone_i: int) -> void:
	var c := center
	var h := half
	var verts := [
		c + Vector3(-h.x, -h.y, h.z), c + Vector3(h.x, -h.y, h.z), c + Vector3(h.x, h.y, h.z), c + Vector3(-h.x, h.y, h.z),
		c + Vector3(-h.x, -h.y, -h.z), c + Vector3(h.x, -h.y, -h.z), c + Vector3(h.x, h.y, -h.z), c + Vector3(-h.x, h.y, -h.z),
	]
	var faces := [
		[0, 1, 2, 3, Vector3(0, 0, 1)],
		[5, 4, 7, 6, Vector3(0, 0, -1)],
		[4, 0, 3, 7, Vector3(-1, 0, 0)],
		[1, 5, 6, 2, Vector3(1, 0, 0)],
		[3, 2, 6, 7, Vector3(0, 1, 0)],
		[4, 5, 1, 0, Vector3(0, -1, 0)],
	]
	for f in faces:
		var n: Vector3 = f[4]
		_emit_v(st, verts[f[0]], n, Vector2(0, 0), bone_i, bone_i, 1.0)
		_emit_v(st, verts[f[1]], n, Vector2(1, 0), bone_i, bone_i, 1.0)
		_emit_v(st, verts[f[2]], n, Vector2(1, 1), bone_i, bone_i, 1.0)
		_emit_v(st, verts[f[0]], n, Vector2(0, 0), bone_i, bone_i, 1.0)
		_emit_v(st, verts[f[2]], n, Vector2(1, 1), bone_i, bone_i, 1.0)
		_emit_v(st, verts[f[3]], n, Vector2(0, 1), bone_i, bone_i, 1.0)

static func _emit_v(st: SurfaceTool, pos: Vector3, norm: Vector3, uv: Vector2, b0: int, b1: int, w0: float) -> void:
	var w1 := clampf(1.0 - w0, 0.0, 1.0)
	st.set_normal(norm)
	st.set_uv(uv)
	st.set_bones(PackedInt32Array([b0, b1, 0, 0]))
	st.set_weights(PackedFloat32Array([w0, w1, 0.0, 0.0]))
	st.add_vertex(pos)

static func get_shirt_mesh(style_tag: String) -> Mesh:
	var st_key := style_tag if style_tag in ["tee", "panjabi", "jacket", "coat"] else "tee"
	var ckey := "shirt_" + st_key
	if _mesh_cache.has(ckey):
		return _mesh_cache[ckey]
	var glb := _try_load_glb_mesh("shirt", st_key)
	if glb != null:
		_mesh_cache[ckey] = glb
		return glb

	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)

	# Torso silhouette varies cleanly by garment style
	var widen := 1.0 if st_key == "tee" else (1.06 if st_key == "panjabi" else (1.13 if st_key == "jacket" else 1.18))
	var torso_rings: Array = []
	if st_key == "panjabi":
		# Elongated traditional kurta/panjabi hem down to mid-thigh
		torso_rings.append({"c": Vector3(0, 0.68, 0.0), "rx": 0.195 * widen, "rz": 0.135 * widen, "b0": B_PELVIS, "b1": B_PELVIS, "w0": 1.0, "v": 0.0})
		torso_rings.append({"c": Vector3(0, 0.88, 0.0), "rx": 0.185 * widen, "rz": 0.128 * widen, "b0": B_PELVIS, "b1": B_SPINE, "w0": 0.65, "v": 0.25})
	elif st_key == "coat":
		# Longer flared tactical coat hem
		torso_rings.append({"c": Vector3(0, 0.62, 0.0), "rx": 0.215 * widen, "rz": 0.148 * widen, "b0": B_PELVIS, "b1": B_PELVIS, "w0": 1.0, "v": 0.0})
		torso_rings.append({"c": Vector3(0, 0.86, 0.0), "rx": 0.188 * widen, "rz": 0.132 * widen, "b0": B_PELVIS, "b1": B_SPINE, "w0": 0.60, "v": 0.25})
	else:
		torso_rings.append({"c": Vector3(0, 0.89, 0.0), "rx": 0.176 * widen, "rz": 0.122 * widen, "b0": B_PELVIS, "b1": B_SPINE, "w0": 0.70, "v": 0.0})

	torso_rings.append({"c": Vector3(0, 1.06, 0.004), "rx": 0.172 * widen, "rz": 0.120 * widen, "b0": B_SPINE, "b1": B_CHEST, "w0": 0.60, "v": 0.45})
	torso_rings.append({"c": Vector3(0, 1.25, 0.006), "rx": 0.205 * widen, "rz": 0.134 * widen, "b0": B_CHEST, "b1": B_SPINE, "w0": 0.85, "v": 0.75})
	torso_rings.append({"c": Vector3(0, 1.43, 0.008), "rx": 0.188 * widen, "rz": 0.114 * widen, "b0": B_CHEST, "b1": B_NECK, "w0": 0.80, "v": 0.94})
	# Collar height differs (high stand collar for panjabi/coat/jacket, low crew for tee)
	var collar_y := 1.465 if st_key == "tee" else (1.515 if st_key in ["panjabi", "coat"] else 1.495)
	torso_rings.append({"c": Vector3(0, collar_y, 0.009), "rx": 0.088 * widen, "rz": 0.082 * widen, "b0": B_NECK, "b1": B_CHEST, "w0": 0.75, "v": 1.0})
	_add_skinned_tube(st, torso_rings, 14)

	# Sleeves (short for tee, full-length with cuffs for panjabi/jacket/coat)
	var full_sleeve := (st_key != "tee")
	for side in [-1, 1]:
		var b_arm := B_ARM_L if side < 0 else B_ARM_R
		var b_fore := B_FOREARM_L if side < 0 else B_FOREARM_R
		var s_r := 0.072 * widen
		var sx := float(side)
		var arm_rings: Array = [
			{"c": Vector3(sx * 0.185, 1.40, 0.0), "rx": s_r * 1.12, "rz": s_r * 1.12, "b0": b_arm, "b1": B_CHEST, "w0": 0.65, "v": 0.0},
			{"c": Vector3(sx * 0.210, 1.22, 0.003), "rx": s_r * 0.98, "rz": s_r * 0.98, "b0": b_arm, "b1": b_fore, "w0": 0.85, "v": 0.45},
		]
		if full_sleeve:
			arm_rings.append({"c": Vector3(sx * 0.222, 1.05, 0.006), "rx": s_r * 0.86, "rz": s_r * 0.86, "b0": b_fore, "b1": b_arm, "w0": 0.75, "v": 0.72})
			arm_rings.append({"c": Vector3(sx * 0.230, 0.88, -0.020), "rx": s_r * 0.72, "rz": s_r * 0.72, "b0": b_fore, "b1": b_fore, "w0": 1.0, "v": 1.0})
		_add_skinned_tube(st, arm_rings, 10)

	# Extra silhouette details (front placket on panjabi, lapels/belt on jacket & coat)
	if st_key == "panjabi":
		_add_skinned_prism(st, Vector3(0.0, 1.24, 0.145), Vector3(0.024, 0.20, 0.014), B_CHEST)
	elif st_key in ["jacket", "coat"]:
		_add_skinned_prism(st, Vector3(-0.075, 1.33, 0.145), Vector3(0.036, 0.11, 0.016), B_CHEST)
		_add_skinned_prism(st, Vector3(0.075, 1.33, 0.145), Vector3(0.036, 0.11, 0.016), B_CHEST)
		if st_key == "coat":
			_add_skinned_prism(st, Vector3(0.0, 0.98, 0.0), Vector3(0.215, 0.026, 0.155), B_SPINE)

	var mesh := st.commit()
	_mesh_cache[ckey] = mesh
	return mesh

static func get_pants_mesh(style_tag: String) -> Mesh:
	var st_key := style_tag if style_tag in ["jeans", "cargo", "joggers"] else "jeans"
	var ckey := "pants_" + st_key
	if _mesh_cache.has(ckey):
		return _mesh_cache[ckey]
	var glb := _try_load_glb_mesh("pants", st_key)
	if glb != null:
		_mesh_cache[ckey] = glb
		return glb

	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)

	# Pelvis / waist shorts section
	var hip_w := 1.0 if st_key == "jeans" else (1.08 if st_key == "cargo" else 1.04)
	_add_skinned_tube(st, [
		{"c": Vector3(0, 0.78, 0.002), "rx": 0.180 * hip_w, "rz": 0.128 * hip_w, "b0": B_PELVIS, "b1": B_PELVIS, "w0": 1.0, "v": 0.0},
		{"c": Vector3(0, 0.92, 0.002), "rx": 0.175 * hip_w, "rz": 0.124 * hip_w, "b0": B_PELVIS, "b1": B_SPINE, "w0": 0.85, "v": 1.0},
	], 14)

	# Left & right legs weighted to Thigh & Shin
	for side in [-1, 1]:
		var b_th := B_THIGH_L if side < 0 else B_THIGH_R
		var b_sh := B_SHIN_L if side < 0 else B_SHIN_R
		var sx := float(side)
		var r_th := 0.095 if st_key == "jeans" else (0.106 if st_key == "cargo" else 0.098)
		var r_kn := 0.078 if st_key == "jeans" else (0.090 if st_key == "cargo" else 0.074)
		var r_an := 0.068 if st_key == "jeans" else (0.078 if st_key == "cargo" else 0.056)
		_add_skinned_tube(st, [
			{"c": Vector3(sx * 0.098, 0.84, 0.004), "rx": r_th, "rz": r_th, "b0": b_th, "b1": B_PELVIS, "w0": 0.75, "v": 0.0},
			{"c": Vector3(sx * 0.101, 0.64, 0.0), "rx": r_th * 0.92, "rz": r_th * 0.92, "b0": b_th, "b1": b_sh, "w0": 0.85, "v": 0.35},
			{"c": Vector3(sx * 0.103, 0.45, -0.008), "rx": r_kn, "rz": r_kn, "b0": b_sh, "b1": b_th, "w0": 0.60, "v": 0.65},
			{"c": Vector3(sx * 0.106, 0.16, 0.002), "rx": r_an, "rz": r_an, "b0": b_sh, "b1": b_sh, "w0": 1.0, "v": 1.0},
		], 10)
		if st_key == "cargo":
			# Distinct 3D side cargo pockets on outer thighs
			_add_skinned_prism(st, Vector3(sx * 0.195, 0.62, 0.005), Vector3(0.026, 0.072, 0.058), b_th)

	var mesh := st.commit()
	_mesh_cache[ckey] = mesh
	return mesh

static func get_shoes_mesh(style_tag: String) -> Mesh:
	var st_key := style_tag if style_tag in ["sneaker", "sandal", "boot"] else "sneaker"
	var ckey := "shoes_" + st_key
	if _mesh_cache.has(ckey):
		return _mesh_cache[ckey]
	var glb := _try_load_glb_mesh("shoes", st_key)
	if glb != null:
		_mesh_cache[ckey] = glb
		return glb

	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)

	for side in [-1, 1]:
		var b_ft := B_FOOT_L if side < 0 else B_FOOT_R
		var b_sh := B_SHIN_L if side < 0 else B_SHIN_R
		var sx := float(side)
		var fx := sx * 0.106
		if st_key == "sandal":
			# Low flat sole + front strap + ankle strap
			_add_skinned_prism(st, Vector3(fx, 0.022, 0.045), Vector3(0.056, 0.016, 0.125), b_ft)
			_add_skinned_prism(st, Vector3(fx, 0.058, 0.088), Vector3(0.058, 0.016, 0.032), b_ft)
			_add_skinned_prism(st, Vector3(fx, 0.078, -0.010), Vector3(0.056, 0.018, 0.026), b_ft)
		elif st_key == "boot":
			# Heavy lugged sole + rugged toe + high ankle boot shaft
			_add_skinned_prism(st, Vector3(fx, 0.032, 0.048), Vector3(0.064, 0.030, 0.138), b_ft)
			_add_skinned_prism(st, Vector3(fx, 0.082, 0.055), Vector3(0.058, 0.038, 0.115), b_ft)
			_add_skinned_tube(st, [
				{"c": Vector3(fx, 0.095, 0.002), "rx": 0.068, "rz": 0.072, "b0": b_ft, "b1": b_sh, "w0": 0.65, "v": 0.0},
				{"c": Vector3(fx, 0.245, 0.002), "rx": 0.072, "rz": 0.074, "b0": b_sh, "b1": b_ft, "w0": 0.85, "v": 1.0},
			], 10)
		else:
			# Athletic sneaker: contoured sole + upper + padded heel collar
			_add_skinned_prism(st, Vector3(fx, 0.024, 0.046), Vector3(0.060, 0.022, 0.132), b_ft)
			_add_skinned_prism(st, Vector3(fx, 0.068, 0.052), Vector3(0.054, 0.032, 0.108), b_ft)
			_add_skinned_prism(st, Vector3(fx, 0.096, -0.015), Vector3(0.052, 0.028, 0.044), b_ft)

	var mesh := st.commit()
	_mesh_cache[ckey] = mesh
	return mesh

static func _make_std_mat(col: Color, rough: float, metal: float, alpha: float = 1.0, emission_strength: float = 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(col.r, col.g, col.b, alpha)
	m.roughness = rough
	m.metallic = metal
	if alpha < 0.99:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	if emission_strength > 0.0:
		m.emission_enabled = true
		m.emission = col
		m.emission_energy_multiplier = emission_strength
	return m

# Proper multi-part 3D Cap / Hat / Helmet node mounted at Head BoneAttachment3D origin!
static func build_cap_node(style_tag: String, col: Color) -> Node3D:
	var st_key := style_tag if style_tag in ["cap", "hat", "helmet"] else "cap"
	var glb_n := _try_load_glb_scene("cap", "baseball" if st_key == "cap" else st_key)
	if glb_n == null and st_key == "cap":
		glb_n = _try_load_glb_scene("cap", "cap") # legacy filename
	if glb_n != null:
		return glb_n

	var root := Node3D.new()
	root.name = "CapModel_" + st_key
	var main_mat := _make_std_mat(col, 0.62 if st_key != "helmet" else 0.28, 0.08 if st_key != "helmet" else 0.35)
	var trim_mat := _make_std_mat(col.darkened(0.32), 0.55, 0.15)

	if st_key == "hat":
		# Sun / Trek Hat: tapered rounded crown + wide circular brim + hatband
		var crown := MeshInstance3D.new()
		var cm := CylinderMesh.new()
		cm.top_radius = 0.095; cm.bottom_radius = 0.118; cm.height = 0.095; cm.radial_segments = 16
		crown.mesh = cm; crown.material_override = main_mat
		crown.position = Vector3(0.0, 0.165, 0.0)
		root.add_child(crown)

		var brim := MeshInstance3D.new()
		var bm := CylinderMesh.new()
		bm.top_radius = 0.195; bm.bottom_radius = 0.205; bm.height = 0.014; bm.radial_segments = 20
		brim.mesh = bm; brim.material_override = main_mat
		brim.position = Vector3(0.0, 0.122, 0.005)
		root.add_child(brim)

		var band := MeshInstance3D.new()
		var bdm := CylinderMesh.new()
		bdm.top_radius = 0.120; bdm.bottom_radius = 0.122; bdm.height = 0.022; bdm.radial_segments = 16
		band.mesh = bdm; band.material_override = trim_mat
		band.position = Vector3(0.0, 0.136, 0.0)
		root.add_child(band)
	elif st_key == "helmet":
		# Sport / Tactical Helmet: rounded dome shell + tinted visor shield
		var shell := MeshInstance3D.new()
		var sm := SphereMesh.new()
		sm.radius = 0.138; sm.height = 0.22; sm.radial_segments = 16; sm.rings = 10
		shell.mesh = sm; shell.material_override = main_mat
		shell.position = Vector3(0.0, 0.105, -0.005)
		root.add_child(shell)

		var visor := MeshInstance3D.new()
		var vm := CylinderMesh.new()
		vm.top_radius = 0.132; vm.bottom_radius = 0.136; vm.height = 0.072; vm.radial_segments = 16
		visor.mesh = vm
		visor.material_override = _make_std_mat(Color("0f172a"), 0.12, 0.80, 0.82)
		visor.position = Vector3(0.0, 0.075, 0.028)
		visor.scale = Vector3(0.95, 1.0, 0.72)
		root.add_child(visor)
	else:
		# Street / Field Baseball Cap: curved hemisphere dome + angled visor peak + top button
		var dome := MeshInstance3D.new()
		var dm := SphereMesh.new()
		dm.radius = 0.124; dm.height = 0.165; dm.radial_segments = 16; dm.rings = 10
		dome.mesh = dm; dome.material_override = main_mat
		dome.position = Vector3(0.0, 0.125, -0.004)
		root.add_child(dome)

		var peak := MeshInstance3D.new()
		var pm := CylinderMesh.new()
		pm.top_radius = 0.105; pm.bottom_radius = 0.112; pm.height = 0.012; pm.radial_segments = 16
		peak.mesh = pm; peak.material_override = trim_mat
		peak.position = Vector3(0.0, 0.112, 0.092)
		peak.rotation_degrees = Vector3(11.0, 0.0, 0.0)
		peak.scale = Vector3(1.0, 1.0, 0.86)
		root.add_child(peak)

		var btn_top := MeshInstance3D.new()
		var btm := SphereMesh.new()
		btm.radius = 0.014; btm.height = 0.016; btm.radial_segments = 8; btm.rings = 6
		btn_top.mesh = btm; btn_top.material_override = trim_mat
		btn_top.position = Vector3(0.0, 0.208, -0.004)
		root.add_child(btn_top)

	return root

# Proper multi-part 3D Glasses / Goggles / AR Visor node mounted at Head BoneAttachment3D origin!
static func build_glasses_node(style_tag: String, col: Color) -> Node3D:
	var st_key := style_tag if style_tag in ["shades", "goggles", "visor"] else "shades"
	var glb_n := _try_load_glb_scene("glasses", st_key)
	if glb_n != null:
		return glb_n

	var root := Node3D.new()
	root.name = "GlassesModel_" + st_key
	var frame_mat := _make_std_mat(col.darkened(0.25), 0.30, 0.72)
	var lens_mat := _make_std_mat(col, 0.10, 0.65, 0.78, 0.35 if st_key == "visor" else 0.0)

	if st_key == "visor":
		# Sleek curved AR Visor arc + side arms
		var arc := MeshInstance3D.new()
		var am := CylinderMesh.new()
		am.top_radius = 0.116; am.bottom_radius = 0.116; am.height = 0.044; am.radial_segments = 16
		arc.mesh = am; arc.material_override = lens_mat
		arc.position = Vector3(0.0, 0.055, 0.022)
		arc.scale = Vector3(0.96, 1.0, 0.88)
		root.add_child(arc)
	elif st_key == "goggles":
		# Twin thick round dust goggles + wrap strap
		for sx in [-1.0, 1.0]:
			var rim := MeshInstance3D.new()
			var rm := CylinderMesh.new()
			rm.top_radius = 0.036; rm.bottom_radius = 0.036; rm.height = 0.026; rm.radial_segments = 14
			rim.mesh = rm; rim.material_override = frame_mat
			rim.position = Vector3(sx * 0.044, 0.056, 0.104)
			rim.rotation_degrees = Vector3(90.0, 0.0, 0.0)
			root.add_child(rim)

			var lens := MeshInstance3D.new()
			var lm := CylinderMesh.new()
			lm.top_radius = 0.029; lm.bottom_radius = 0.029; lm.height = 0.030; lm.radial_segments = 14
			lens.mesh = lm; lens.material_override = lens_mat
			lens.position = Vector3(sx * 0.044, 0.056, 0.106)
			lens.rotation_degrees = Vector3(90.0, 0.0, 0.0)
			root.add_child(lens)

		var strap := MeshInstance3D.new()
		var stm := TorusMesh.new()
		stm.inner_radius = 0.104; stm.outer_radius = 0.116; stm.rings = 16; stm.ring_segments = 8
		strap.mesh = stm; strap.material_override = frame_mat
		strap.position = Vector3(0.0, 0.056, -0.002)
		root.add_child(strap)
	else:
		# Classic Aviator / Round Shades: twin lenses + metallic bridge + dual temple arms
		for sx in [-1.0, 1.0]:
			var lens := MeshInstance3D.new()
			var lm := CylinderMesh.new()
			lm.top_radius = 0.032; lm.bottom_radius = 0.032; lm.height = 0.008; lm.radial_segments = 14
			lens.mesh = lm; lens.material_override = lens_mat
			lens.position = Vector3(sx * 0.042, 0.054, 0.108)
			lens.rotation_degrees = Vector3(90.0, 0.0, 0.0)
			lens.scale = Vector3(1.12, 1.0, 0.88)
			root.add_child(lens)

			var temple := MeshInstance3D.new()
			var tm := CylinderMesh.new()
			tm.top_radius = 0.004; tm.bottom_radius = 0.004; tm.height = 0.115; tm.radial_segments = 6
			temple.mesh = tm; temple.material_override = frame_mat
			temple.position = Vector3(sx * 0.078, 0.058, 0.052)
			temple.rotation_degrees = Vector3(90.0, 0.0, 0.0)
			root.add_child(temple)

		var bridge := MeshInstance3D.new()
		var brm := CylinderMesh.new()
		brm.top_radius = 0.004; brm.bottom_radius = 0.004; brm.height = 0.034; brm.radial_segments = 6
		bridge.mesh = brm; bridge.material_override = frame_mat
		bridge.position = Vector3(0.0, 0.060, 0.109)
		bridge.rotation_degrees = Vector3(0.0, 0.0, 90.0)
		root.add_child(bridge)

	return root
