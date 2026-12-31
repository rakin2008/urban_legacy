extends SceneTree
## Headless Godot 4.8 procedural articulated character mesh baker for URBAN LEGACY.
## Outputs all 36 drop-in assets: res://assets/cast/personas/persona{0..11}_{0..2}.res
## Preserves: 12 distinct personas, 17-bone JOINTS bind order (Hand.R=13),
## single indexed surface, UV2.x material IDs (0..11), UV2.y AO/mask,
## strictly decreasing vertex counts LOD0 > LOD1 > LOD2 > 500, outward CW winding.
##
## Run: /home/antigravity/.local/bin/godot --headless --script tools/cast/rebuild_personas.gd

const OUT_DIR := "res://assets/cast/personas"

# Material IDs stored in UV2.x (matched by scripts/cast.gdshader):
const MAT_SKIN := 0.0
const MAT_FACE := 1.0
const MAT_HAIR := 2.0
const MAT_SHIRT := 3.0
const MAT_TRIM := 4.0
const MAT_PANTS := 5.0
const MAT_SHOE := 6.0
const MAT_SOLE_TRIM := 7.0
const MAT_EYE := 8.0
const MAT_METAL := 9.0
const MAT_RUBBER := 10.0
const MAT_LEATHER := 11.0

# 12 fictional playable personas:
# [width, jaw, nose, brow, cheek, hair_style, top_cut, sleeve_mode, pant_fit, shoe_leather, belt, watch, necklace]
# sleeve_mode: 0=rolled 3/4, 1=short, 2=full
# top_cut: 0=zip jacket, 1=polo/button shirt, 2=open overshirt/bomber, 3=hoodie
const PROFILES := [
	[0.995, 0.96, 1.03, 1.00, 1.00,  0, 0, 0, 1.000, false, true,  true,  false], # 0 RAN
	[1.035, 1.06, 0.94, 0.85, 1.04,  1, 1, 1, 1.045, true,  true,  true,  false], # 1 ALIF
	[0.975, 0.92, 1.12, 1.08, 0.96,  2, 2, 0, 0.970, false, true,  false, false], # 2 Tamim
	[1.020, 1.01, 0.89, 0.92, 1.02,  3, 3, 2, 1.020, false, false, true,  false], # 3 Farabi (hoodie)
	[1.050, 1.03, 1.06, 0.92, 1.05,  4, 0, 2, 1.035, false, true,  true,  true ], # 4 Hyper
	[0.955, 0.94, 0.98, 1.08, 0.97,  5, 2, 1, 1.000, true,  true,  false, false], # 5 Arnob
	[1.012, 1.08, 0.93, 1.05, 1.02,  6, 1, 1, 0.990, false, true,  true,  false], # 6 Jarif
	[0.985, 1.02, 1.09, 0.88, 0.99,  7, 3, 2, 1.030, false, false, false, false], # 7 Hanif (hoodie)
	[1.035, 0.99, 1.02, 0.96, 1.01,  8, 2, 1, 0.980, true,  true,  true,  false], # 8 Sinha
	[0.980, 0.93, 1.00, 1.04, 1.06,  9, 3, 2, 1.020, false, false, true,  true ], # 9 Brishty (bob)
	[1.018, 1.01, 0.95, 0.90, 1.04, 10, 0, 0, 1.010, true,  true,  true,  true ], # 10 Rashmila (gathered)
	[0.965, 0.97, 1.07, 1.02, 1.05, 11, 1, 2, 0.985, true,  true,  false, true ], # 11 Ummamma (long)
]

# Working mesh buffers per persona/LOD
var _pos: PackedVector3Array
var _uv: PackedVector2Array
var _uv2: PackedVector2Array
var _bones: PackedInt32Array
var _weights: PackedFloat32Array
var _idx: PackedInt32Array
var _twins: Array[Vector2i]

var _variant := 0
var _lod := 0
var _female := false
var _width := 1.0
var _jaw := 1.0
var _nose := 1.0
var _brow := 1.0
var _cheek := 1.0
var _cut := 0
var _sleeve_mode := 0
var _pant_fit := 1.0
var _shoe_leather := false
var _has_belt := true
var _has_watch := true
var _has_necklace := false
var _seg_scale := 1.0


func _init():
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))
	var tot_v := 0
	var tot_t := 0
	var l0_t := 0; var l1_t := 0; var l2_t := 0
	var l0_v := 0; var l1_v := 0; var l2_v := 0
	var errs := 0
	for v_id in 12:
		var prof: Array = PROFILES[v_id]
		_variant = v_id
		_female = v_id >= 9
		_width = prof[0]
		_jaw = prof[1]
		_nose = prof[2]
		_brow = prof[3]
		_cheek = prof[4]
		_cut = prof[6]
		_sleeve_mode = prof[7]
		_pant_fit = prof[8]
		_shoe_leather = prof[9]
		_has_belt = prof[10]
		_has_watch = prof[11]
		_has_necklace = prof[12]
		var line := "persona%d:" % v_id
		for lod in 3:
			_lod = lod
			_seg_scale = [1.0, 0.47, 0.24][lod]
			_reset_buffers()
			_build_head_and_hair()
			_build_neck_and_torso()
			_build_limb_side(-1.0)
			_build_limb_side(1.0)
			var mesh := _finalize_mesh()
			var path := "%s/persona%d_%d.res" % [OUT_DIR, v_id, lod]
			var err := ResourceSaver.save(mesh, path, ResourceSaver.FLAG_COMPRESS)
			if err != OK:
				printerr("ERROR saving ", path, " code=", err)
				errs += 1
			var vc := _pos.size()
			var tc := _idx.size() / 3
			line += " L%d=%dv/%dt" % [lod, vc, tc]
			tot_v += vc; tot_t += tc
			if lod == 0: l0_v += vc; l0_t += tc
			elif lod == 1: l1_v += vc; l1_t += tc
			else: l2_v += vc; l2_t += tc
		print(line)
	print("REBUILT 36 PERSONAS: AVG L0=%.0fv/%.0ft L1=%.0fv/%.0ft L2=%.0fv/%.0ft TOTAL=%dv/%dt errs=%d" % [
		l0_v / 12.0, l0_t / 12.0, l1_v / 12.0, l1_t / 12.0, l2_v / 12.0, l2_t / 12.0, tot_v, tot_t, errs
	])
	quit(1 if errs > 0 else 0)


func _reset_buffers():
	_pos = PackedVector3Array()
	_uv = PackedVector2Array()
	_uv2 = PackedVector2Array()
	_bones = PackedInt32Array()
	_weights = PackedFloat32Array()
	_idx = PackedInt32Array()
	_twins = []


static func _sat(t: float) -> float:
	return clampf(t, 0.0, 1.0)


static func _sm(t: float) -> float:
	var c := clampf(t, 0.0, 1.0)
	return c * c * (3.0 - 2.0 * c)


static func _gauss(a: float, b: float) -> float:
	return exp(-a * a - b * b)


static func _mix_w(a: int, b: int, t: float) -> Array:
	var s := _sm(t)
	return [[a, 1.0 - s], [b, s]]


static func _w1(a: int) -> Array:
	return [[a, 1.0]]


func _torso_w(y: float) -> Array:
	if y < 1.155:
		return _mix_w(0, 1, (y - 0.94) / 0.215)
	if y < 1.485:
		return _mix_w(1, 2, (y - 1.155) / 0.185)
	return _mix_w(2, 3, (y - 1.485) / 0.055)


func _arm_w(y: float, side: float) -> Array:
	var upper := 5 if side < 0.0 else 11
	var fore := upper + 1
	var hand := upper + 2
	if y > 1.374:
		return _mix_w(upper, 2, (y - 1.374) / 0.105)
	if y > 1.01:
		return _mix_w(fore, upper, (y - 1.015) / 0.135)
	return _mix_w(hand, fore, (y - 0.786) / 0.072)


func _leg_w(y: float, side: float) -> Array:
	var thigh := 8 if side < 0.0 else 14
	var calf := thigh + 1
	var foot := thigh + 2
	if y > 0.80:
		return _mix_w(thigh, 0, (y - 0.80) / 0.15)
	if y > 0.26:
		return _mix_w(calf, thigh, (y - 0.39) / 0.155)
	return _mix_w(foot, calf, (y - 0.07) / 0.077)


func _add_vert(p: Vector3, uv: Vector2, mat_id: float, shade: float, w_list: Array) -> int:
	var vi := _pos.size()
	_pos.append(p)
	_uv.append(uv)
	_uv2.append(Vector2(mat_id, shade))
	var b_arr := [0, 0, 0, 0]
	var w_arr := [0.0, 0.0, 0.0, 0.0]
	var total := 0.0
	var count := mini(4, w_list.size())
	for k in count:
		b_arr[k] = clampi(int(w_list[k][0]), 0, 16)
		var wk := maxf(0.0, float(w_list[k][1]))
		w_arr[k] = wk
		total += wk
	if total <= 1e-6:
		w_arr[0] = 1.0
		total = 1.0
	var inv := 1.0 / total
	for k in 4:
		_bones.append(b_arr[k])
		_weights.append(w_arr[k] * inv)
	return vi


# Emits a quad strip grid in Godot outward CW winding:
# Increasing u goes around +X from -Z (angle=0, front) -> +X -> +Z -> -X -> -Z.
# Increasing t goes upward (+Y).
# For (a, a+1, b): (b-a) x (a+1-a) = (+Y) x (+X) = -Z (outward front-face CW in Godot).
func _emit_grid_indices(first: int, n: int, m: int, reverse: bool = false, seal: bool = true):
	if seal:
		for j in m:
			_twins.append(Vector2i(first + j * (n + 1), first + j * (n + 1) + n))
	for j in range(1, m):
		for i in n:
			var a := first + (j - 1) * (n + 1) + i
			var b := a + n + 1
			if reverse:
				_idx.append(a); _idx.append(b); _idx.append(a + 1)
				_idx.append(b); _idx.append(b + 1); _idx.append(a + 1)
			else:
				_idx.append(a); _idx.append(a + 1); _idx.append(b)
				_idx.append(b); _idx.append(a + 1); _idx.append(b + 1)


# Catmull-Rom interpolation across control rows [y, rx, rz, cx, cz]
func _sample_rows(rows: Array, t_y: float) -> Vector4:
	var n := rows.size()
	if n == 1:
		return Vector4(rows[0][1], rows[0][2], rows[0][3], rows[0][4])
	if t_y <= rows[0][0]:
		return Vector4(rows[0][1], rows[0][2], rows[0][3], rows[0][4])
	if t_y >= rows[n - 1][0]:
		return Vector4(rows[n - 1][1], rows[n - 1][2], rows[n - 1][3], rows[n - 1][4])
	var k := 0
	for i in range(n - 1):
		if t_y >= rows[i][0] and t_y <= rows[i + 1][0]:
			k = i
			break
	var y1: float = rows[k][0]
	var y2: float = rows[k + 1][0]
	var u := (t_y - y1) / maxf(y2 - y1, 1e-6)
	var p1 := Vector4(rows[k][1], rows[k][2], rows[k][3], rows[k][4])
	var p2 := Vector4(rows[k + 1][1], rows[k + 1][2], rows[k + 1][3], rows[k + 1][4])
	var p0 := p1 if k == 0 else Vector4(rows[k - 1][1], rows[k - 1][2], rows[k - 1][3], rows[k - 1][4])
	var p3 := p2 if k + 2 >= n else Vector4(rows[k + 2][1], rows[k + 2][2], rows[k + 2][3], rows[k + 2][4])
	var u2 := u * u
	var u3 := u2 * u
	var v := 0.5 * ((2.0 * p1) + (-p0 + p2) * u + (2.0 * p0 - 5.0 * p1 + 4.0 * p2 - p3) * u2 + (-p0 + 3.0 * p1 - 3.0 * p2 + p3) * u3)
	v.x = maxf(0.001, v.x)
	v.y = maxf(0.001, v.y)
	return v


func _interp_rows(rows: Array, t_y: float) -> Vector4:
	var n := rows.size()
	if t_y <= rows[0][0]:
		return Vector4(rows[0][1], rows[0][2], rows[0][3], rows[0][4])
	if t_y >= rows[n - 1][0]:
		return Vector4(rows[n - 1][1], rows[n - 1][2], rows[n - 1][3], rows[n - 1][4])
	for i in range(n - 1):
		if t_y >= rows[i][0] and t_y <= rows[i + 1][0]:
			var u := (t_y - float(rows[i][0])) / maxf(float(rows[i + 1][0]) - float(rows[i][0]), 1e-6)
			return Vector4(
				lerpf(rows[i][1], rows[i + 1][1], u),
				lerpf(rows[i][2], rows[i + 1][2], u),
				lerpf(rows[i][3], rows[i + 1][3], u),
				lerpf(rows[i][4], rows[i + 1][4], u)
			)
	return Vector4(rows[0][1], rows[0][2], rows[0][3], rows[0][4])


# Smooth loft along ascending Y.
# warp_fn signature: (angle, y, rx, rz, cx, cz) -> [rx, rz, cx, cz, shade]
func _loft(rows: Array, mat_id: float, w_fn, seg_n: int, ring_mult: float = 1.0, cap_bot: bool = false, cap_top: bool = false, crease_mode: int = 0):
	var n := maxi(6, int(round(seg_n * _seg_scale)))
	var y_min: float = rows[0][0]
	var y_max: float = rows[rows.size() - 1][0]
	var m: int = maxi(3, int(round(rows.size() * ring_mult * (1.0 if _lod == 0 else (0.64 if _lod == 1 else 0.44)))))
	m = maxi(rows.size() if _lod == 0 else 3, m)
	var first := _pos.size()
	for j in m:
		var t := float(j) / float(m - 1)
		var y := lerpf(y_min, y_max, t)
		var vals := _sample_rows(rows, y)
		var w: Array = w_fn.call(y) if w_fn is Callable else w_fn
		for i in range(n + 1):
			var u := float(i) / float(n)
			var a := TAU * (u - 0.5)
			var rx := vals.x
			var rz := vals.y
			var cx := vals.z
			var cz := vals.w
			var shade := 1.0
			if crease_mode == 1: # torso cloth creases
				var c := sin(86.0 * y + sin(2.0 * a) * 2.8 + sin(5.0 * a)) * 0.0034 * (0.35 + 0.65 * _gauss((y - 1.02) / 0.12, 0.0))
				c += 0.0018 * sin(10.0 * a + 7.0 * y)
				rx += c; rz += c
				shade = clampf(0.95 + 14.0 * c, 0.72, 1.05)
				# subtle underarm/side AO darkening
				shade *= 0.90 + 0.10 * absf(cos(a))
			elif crease_mode == 2: # limb cloth wrinkles (knee/elbow/ankle)
				var f := sin(y * 102.0 + 2.0 * sin(a * 2.0) + sin(6.0 * a + y * 7.0))
				f *= (0.0010 + 0.0024 * (_gauss((y - 0.19) / 0.09, 0.0) + _gauss((y - 0.45) / 0.065, 0.0) + _gauss((y - 1.12) / 0.09, 0.0)))
				rx += f; rz += f
				shade = clampf(0.95 + 16.0 * f, 0.72, 1.05)
			elif crease_mode == 3: # neck/ear slight shading
				shade = clampf(0.86 + 0.14 * cos(a), 0.76, 1.0)
			elif crease_mode == 4: # shoe toe/heel shading
				shade = clampf(0.82 + 0.18 * t, 0.72, 1.0)
			var px := cx + rx * sin(a)
			var pz := cz - rz * cos(a)
			_add_vert(Vector3(px, y, pz), Vector2(u, t), mat_id, shade, w)
	_emit_grid_indices(first, n, m, false, true)
	if cap_bot:
		_cap_ring(first, n, Vector3(rows[0][3], y_min, rows[0][4]), false, mat_id, 0.72, w_fn.call(y_min) if w_fn is Callable else w_fn)
	if cap_top:
		var top_start := first + (m - 1) * (n + 1)
		_cap_ring(top_start, n, Vector3(rows[rows.size() - 1][3], y_max, rows[rows.size() - 1][4]), true, mat_id, 0.96, w_fn.call(y_max) if w_fn is Callable else w_fn)


func _cap_ring(ring_start: int, n: int, center: Vector3, is_top: bool, mat_id: float, shade: float, w: Array):
	var ci := _add_vert(center, Vector2(0.5, 1.0 if is_top else 0.0), mat_id, shade, w)
	for i in n:
		var a := ring_start + i
		var b := ring_start + i + 1
		if is_top:
			# Outward +Y normal -> (b-ci) x (a-ci) points +Y => (ci, a, b)
			_idx.append(ci); _idx.append(a); _idx.append(b)
		else:
			# Outward -Y normal => (ci, b, a)
			_idx.append(ci); _idx.append(b); _idx.append(a)


# Closed outward-facing curved tube with perpendicular frame transport
func _tube(points: Array, radii: Array, mat_id: float, w_fn, seg_n: int = 6, shade: float = 1.0, seal_ends: bool = true):
	var pcount := points.size()
	if pcount < 2:
		return
	var n := maxi(4, int(round(seg_n * (1.0 if _lod == 0 else (0.72 if _lod == 1 else 0.55)))))
	var tangents := PackedVector3Array()
	tangents.resize(pcount)
	for i in pcount:
		var d: Vector3
		if i == 0:
			d = points[1] - points[0]
		elif i == pcount - 1:
			d = points[pcount - 1] - points[pcount - 2]
		else:
			d = points[i + 1] - points[i - 1]
		tangents[i] = d.normalized() if d.length_squared() > 1e-10 else Vector3.UP
	var first := _pos.size()
	var d0 := tangents[0]
	var ref := Vector3.RIGHT if absf(d0.x) < 0.85 else Vector3.FORWARD
	var side_a := d0.cross(ref).normalized()
	for j in pcount:
		var dj := tangents[j]
		side_a = (side_a - dj * side_a.dot(dj))
		if side_a.length_squared() < 1e-8:
			ref = Vector3.RIGHT if absf(dj.x) < 0.85 else Vector3.FORWARD
			side_a = dj.cross(ref)
		side_a = side_a.normalized()
		var side_b := dj.cross(side_a).normalized()
		# Verify handedness: for (a, a+1, b) with d=(b-a), (d) x (tangent_u) should point outward!
		# tangent_u = -side_a*sin + side_b*cos. d x tangent_u = side_a*(-cos) + side_b*(-sin) -> NEGATIVE radial!
		# So reverse=true => (a, b, a+1): (a+1-a) x (b-a) = tangent_u x d = +radial (OUTWARD CW in Godot)!
		var p: Vector3 = points[j]
		var r: float = radii[j]
		var t := float(j) / float(pcount - 1)
		var w: Array = w_fn.call(p.y) if w_fn is Callable else w_fn
		for i in range(n + 1):
			var u := float(i) / float(n)
			var ang := TAU * u
			var off := (side_a * cos(ang) + side_b * sin(ang)) * r
			_add_vert(p + off, Vector2(u, t), mat_id, shade, w)
	_emit_grid_indices(first, n, pcount, true, true)
	if seal_ends:
		var p_start: Vector3 = points[0]
		var w0: Array = w_fn.call(p_start.y) if w_fn is Callable else w_fn
		var c0 := _add_vert(p_start, Vector2(0.5, 0.0), mat_id, shade * 0.8, w0)
		for i in n:
			_idx.append(c0); _idx.append(first + i); _idx.append(first + i + 1)
		var p_end: Vector3 = points[pcount - 1]
		var w1: Array = w_fn.call(p_end.y) if w_fn is Callable else w_fn
		var c1 := _add_vert(p_end, Vector2(0.5, 1.0), mat_id, shade * 0.8, w1)
		var top := first + (pcount - 1) * (n + 1)
		for i in n:
			_idx.append(c1); _idx.append(top + i + 1); _idx.append(top + i)


# Closed sculpted hair lock wedge/ribbon (4-sided flattened diamond cross-section, watertight & outward CW!)
func _hair_ribbon(points: Array, widths: Array, thicknesses: Array, up_hint: Vector3, shade_base: float):
	var pcount := points.size()
	if pcount < 2:
		return
	var n := 4 # flattened diamond: 0=+side, 1=+out, 2=-side, 3=-out
	var first := _pos.size()
	var d_prev: Vector3 = (points[1] - points[0]).normalized()
	for j in pcount:
		var p: Vector3 = points[j]
		var d: Vector3
		if j == 0:
			d = points[1] - points[0]
		elif j == pcount - 1:
			d = points[pcount - 1] - points[pcount - 2]
		else:
			d = points[j + 1] - points[j - 1]
		d = d.normalized() if d.length_squared() > 1e-10 else d_prev
		d_prev = d
		# out_dir points away from head center (1.675)
		var radial := (p - Vector3(0.0, 1.675, 0.012))
		var out_dir := (radial - d * radial.dot(d))
		if out_dir.length_squared() < 1e-3:
			out_dir = up_hint - d * up_hint.dot(d)
		if out_dir.length_squared() < 1e-4:
			var horiz := Vector3(p.x, 0.0, p.z - 0.012)
			out_dir = horiz - d * horiz.dot(d)
		if out_dir.length_squared() < 1e-6:
			out_dir = Vector3.FORWARD - d * Vector3.FORWARD.dot(d)
		out_dir = out_dir.normalized()
		var side_dir := d.cross(out_dir).normalized()
		var hw: float = widths[j]
		var ht: float = thicknesses[j]
		var t := float(j) / float(pcount - 1)
		# Darken slightly at root and brighten slightly along mid-shaft for volumetric depth
		var v_shade := shade_base * (0.76 + 0.28 * sin(t * PI * 0.85))
		var ring := [
			[side_dir * hw, 0.0, v_shade * 0.90],
			[out_dir * ht, 0.5, v_shade * 1.08],
			[-side_dir * hw, 1.0, v_shade * 0.88],
			[-out_dir * (ht * 0.80), 0.5, v_shade * 0.68],
			[side_dir * hw, 0.0, v_shade * 0.90],
		]
		# Check winding: ang goes side -> out -> -side -> -out.
		# For tangent_u = out - side, d x tangent_u: d = side x out => d x out = -side, d x (-side) = -out.
		# So reverse=true => (a, b, a+1) gives (a+1-a) x (b-a) = tangent_u x d = +out (OUTWARD CW!).
		for k in 5:
			var r_info: Array = ring[k]
			_add_vert(p + r_info[0], Vector2(float(r_info[1]), t), MAT_HAIR, float(r_info[2]), _w1(4))
	_emit_grid_indices(first, n, pcount, true, true)


# UV sphere helper (closed outward CW, non-degenerate pole fans) for eyes, buttons, watch bezel, studs
func _uv_sphere(center: Vector3, radii: Vector3, mat_id: float, w: Array, seg_u: int = 10, seg_v: int = 6, front_uv: bool = false, shade_base: float = 1.0):
	seg_u = maxi(4, seg_u)
	seg_v = maxi(2, seg_v)
	var mid_rings := seg_v - 1
	var first := _pos.size()
	for j in range(1, seg_v):
		var t := float(j) / float(seg_v)
		var phi := (t - 0.5) * PI # strictly inside (-pi/2, +pi/2)
		var cy := sin(phi)
		var cp := cos(phi)
		for i in range(seg_u + 1):
			var u := float(i) / float(seg_u)
			var a := TAU * (u - 0.5) # a=0 => -Z front
			var px := center.x + radii.x * cp * sin(a)
			var py := center.y + radii.y * cy
			var pz := center.z - radii.z * cp * cos(a)
			var uv := Vector2(u, t)
			if front_uv:
				# Maps front hemisphere (-Z) cleanly onto UV (0.5, 0.5) for iris rendering!
				uv = Vector2(0.5 + 0.5 * cp * sin(a), 0.5 - 0.5 * cy)
			var sh := shade_base * (0.85 + 0.15 * cp)
			_add_vert(Vector3(px, py, pz), uv, mat_id, sh, w)
	_emit_grid_indices(first, seg_u, mid_rings, false, true)
	# Bottom pole (-Y outward CW: (pole, ring[i+1], ring[i]))
	var bot_uv := Vector2(0.5, 1.0) if front_uv else Vector2(0.5, 0.0)
	var bot_i := _add_vert(Vector3(center.x, center.y - radii.y, center.z), bot_uv, mat_id, shade_base * 0.85, w)
	for i in seg_u:
		_idx.append(bot_i); _idx.append(first + i + 1); _idx.append(first + i)
	# Top pole (+Y outward CW: (pole, ring[i], ring[i+1]))
	var top_uv := Vector2(0.5, 0.0) if front_uv else Vector2(0.5, 1.0)
	var top_i := _add_vert(Vector3(center.x, center.y + radii.y, center.z), top_uv, mat_id, shade_base * 0.85, w)
	var top_ring := first + (mid_rings - 1) * (seg_u + 1)
	for i in seg_u:
		_idx.append(top_i); _idx.append(top_ring + i); _idx.append(top_ring + i + 1)


# Small closed oriented box/plate (belt buckle, watch case, zipper pull, pocket flap)
func _beveled_box(center: Vector3, half: Vector3, mat_id: float, w: Array, shade: float = 1.0):
	var x0 := center.x - half.x; var x1 := center.x + half.x
	var y0 := center.y - half.y; var y1 := center.y + half.y
	var z0 := center.z - half.z; var z1 := center.z + half.z
	var faces := [
		# Front (-Z)
		[Vector3(x0,y0,z0), Vector3(x1,y0,z0), Vector3(x1,y1,z0), Vector3(x0,y1,z0), shade],
		# Back (+Z)
		[Vector3(x1,y0,z1), Vector3(x0,y0,z1), Vector3(x0,y1,z1), Vector3(x1,y1,z1), shade * 0.85],
		# Left (-X)
		[Vector3(x0,y0,z1), Vector3(x0,y0,z0), Vector3(x0,y1,z0), Vector3(x0,y1,z1), shade * 0.90],
		# Right (+X)
		[Vector3(x1,y0,z0), Vector3(x1,y0,z1), Vector3(x1,y1,z1), Vector3(x1,y1,z0), shade * 0.90],
		# Top (+Y)
		[Vector3(x0,y1,z0), Vector3(x1,y1,z0), Vector3(x1,y1,z1), Vector3(x0,y1,z1), shade * 1.05],
		# Bottom (-Y)
		[Vector3(x0,y0,z1), Vector3(x1,y0,z1), Vector3(x1,y0,z0), Vector3(x0,y0,z0), shade * 0.72],
	]
	for q in faces:
		var a := _add_vert(q[0], Vector2(0.0, 0.0), mat_id, q[4], w)
		var b := _add_vert(q[1], Vector2(1.0, 0.0), mat_id, q[4], w)
		var c := _add_vert(q[2], Vector2(1.0, 1.0), mat_id, q[4], w)
		var d := _add_vert(q[3], Vector2(0.0, 1.0), mat_id, q[4], w)
		# Winding check: front (-Z): (0,0)->(1,0) = +X, (0,0)->(0,1) = +Y. (c-a) x (b-a) = +Y x +X = -Z (outward CW!)
		_idx.append(a); _idx.append(b); _idx.append(c)
		_idx.append(a); _idx.append(c); _idx.append(d)


# ============================================================
# HEAD, FACE, EYES, EARS, SCULPTED LAYERED HAIR
# ============================================================
func _build_head_and_hair():
	var head_rows := [
		[1.545, 0.004, 0.011, 0.0, -0.068],
		[1.552, 0.027, 0.036, 0.0, -0.049],
		[1.568, 0.050, 0.061, 0.0, -0.030],
		[1.594, 0.069, 0.075, 0.0, -0.015],
		[1.617, 0.077, 0.088, 0.0, -0.006],
		[1.649, 0.082, 0.099, 0.0,  0.002],
		[1.676, 0.082, 0.104, 0.0,  0.006],
		[1.706, 0.083, 0.105, 0.0,  0.009],
		[1.740, 0.078, 0.097, 0.0,  0.011],
		[1.765, 0.061, 0.080, 0.0,  0.015],
		[1.784, 0.030, 0.041, 0.0,  0.015],
		[1.789, 0.002, 0.002, 0.0,  0.015],
	]
	var n: int = [44, 28, 16][_lod]
	var m: int = [34, 20, 12][_lod]
	var f_scale := 0.944 if _female else 1.0
	var first := _pos.size()
	for j in m:
		var t := float(j) / float(m - 1)
		var y := lerpf(1.545, 1.789, t)
		var span := _sample_rows(head_rows, y)
		var rx := span.x; var rz := span.y; var cz := span.w
		var jaw_curve := 1.0 + (_jaw - 1.0) * _gauss((y - 1.596) / 0.046, 0.0)
		for i in range(n + 1):
			var u := float(i) / float(n)
			var a := (u - 0.5) * TAU
			var ca := cos(a)
			var sa := sin(a)
			var x := sa * rx * f_scale * _width * jaw_curve
			var z := cz - rz * ca
			var ax := absf(x) / (_width * f_scale)
			if ca > 0.0:
				var face_env := _sm((y - 1.549) / 0.018) * _sm((1.772 - y) / 0.028)
				var dz := 0.0
				# Mid-face plane flattening
				dz -= 0.017 * sa * sa * ca * 2.15
				# Zygomatic cheekbone prominence
				dz -= 0.0055 * _cheek * _gauss((ax - 0.044) / 0.020, (y - 1.646) / 0.017)
				# Deeper sculpted orbital eye sockets
				dz += 0.0125 * _gauss((ax - 0.0315) / 0.019, (y - 1.675) / 0.0115)
				# Subtle upper eyelid crease + lower eyelid shelf
				dz -= 0.0036 * _gauss((ax - 0.0315) / 0.016, (y - 1.685) / 0.0042)
				dz -= 0.0022 * _gauss((ax - 0.0315) / 0.015, (y - 1.664) / 0.0038)
				# Brow ridge
				dz -= 0.0065 * _brow * _gauss((ax - 0.030) / 0.029, (y - 1.696) / 0.0088)
				# Temple hollow
				dz += 0.0026 * _gauss((ax - 0.060) / 0.014, (y - 1.700) / 0.018)
				# Nasal bridge + nose tip + nostril alae wings
				dz -= (0.016 * _gauss(ax / 0.0095, (y - 1.656) / 0.023) + 0.024 * _gauss(ax / 0.011, (y - 1.637) / 0.0095)) * _nose
				dz -= 0.0095 * _nose * _gauss((ax - 0.0125) / 0.0062, (y - 1.633) / 0.0060)
				# Under-nose nostril shadow recess
				dz += 0.0042 * _gauss((ax - 0.008) / 0.0055, (y - 1.628) / 0.0032)
				# Philtrum groove
				dz += 0.0026 * _gauss(ax / 0.0045, (y - 1.620) / 0.0065)
				# Beveled upper & lower lips + subtle mouth line
				dz -= 0.0052 * _gauss(ax / 0.0185, (y - 1.6105) / 0.0042)
				dz -= 0.0056 * _gauss(ax / 0.0175, (y - 1.5995) / 0.0048)
				dz += 0.0042 * _gauss(ax / 0.020, (y - 1.605) / 0.0022)
				# Chin prominence + sharper jaw taper
				dz -= 0.0062 * _gauss(ax / 0.021, (y - 1.568) / 0.012)
				# Mentolabial fold under lower lip
				dz += 0.0032 * _gauss(ax / 0.016, (y - 1.584) / 0.006)
				z += dz * face_env
			# Align precisely with 4x4 portrait atlas (eyes v=.445, nose v=.64, lips v=.804)
			var fu := 0.5 + x / (_width * (0.187 if _female else 0.192))
			var fv := 0.447 + (1.675 - y) * 5.04
			var mask := _sm((ca - 0.19) / 0.47) * _sm((1.01 - fv) * 16.0)
			_add_vert(
				Vector3(x, y, z),
				Vector2(clampf(fu, 0.07, 0.93), clampf(fv, 0.012, 0.986)),
				MAT_FACE,
				mask,
				_w1(4)
			)
	_emit_grid_indices(first, n, m, false, true)

	# Separate glossy eyeball cornea/iris shells recessed inside sockets (LOD 0 & LOD 1)
	if _lod < 2:
		var eye_seg_u := 12 if _lod == 0 else 8
		var eye_seg_v := 8 if _lod == 0 else 5
		for s in [-1.0, 1.0]:
			var ex: float = s * 0.0315 * f_scale * _width
			var ey := 1.675
			var ez := -0.0785
			_uv_sphere(Vector3(ex, ey, ez), Vector3(0.0132, 0.0112, 0.0108), MAT_EYE, _w1(4), eye_seg_u, eye_seg_v, true, 1.0)

	# Multi-plane sculpted ears (outer helix + lobe + concha recess shading)
	if _lod < 2:
		for s in [-1.0, 1.0]:
			var ex: float = s * 0.0815 * _width * (0.95 if _female else 1.0)
			var ear_rows := [
				[1.615, 0.002, 0.003, ex,            0.002],
				[1.624, 0.0085, 0.010, ex + s * 0.001, 0.000],
				[1.643, 0.0115, 0.016, ex + s * 0.0035, 0.001],
				[1.663, 0.0105, 0.014, ex + s * 0.006, 0.002],
				[1.673, 0.002, 0.003, ex + s * 0.003, 0.005],
			]
			_loft(ear_rows, MAT_SKIN, _w1(4), 10, 1.0, false, false, 3)
			_tube([
				Vector3(ex + s * 0.009, 1.625, 0.000),
				Vector3(ex + s * 0.0145, 1.644, -0.008),
				Vector3(ex + s * 0.0155, 1.658, -0.006),
				Vector3(ex + s * 0.0140, 1.664, 0.000),
				Vector3(ex + s * 0.0125, 1.662, 0.006),
				Vector3(ex + s * 0.010, 1.642, 0.012),
			], [0.0015, 0.0022, 0.0024, 0.0024, 0.0021, 0.0015], MAT_SKIN, _w1(4), 5, 0.88)

	# Hair volume scalp shell (present & shaped at ALL 3 LODs, non-degenerate apex fan)
	var hair_n: int = [34, 18, 12][_lod]
	var hair_m: int = [11, 7, 5][_lod]
	var hair_first := _pos.size()
	var hairline: float = [0.004, 0.009, -0.004, 0.012, -0.003, 0.001, 0.008, -0.005, 0.006, -0.005, 0.003, -0.008][_variant]
	var vol_lift: float = [0.011, 0.015, 0.005, 0.012, 0.020, 0.005, 0.014, 0.008, 0.012, 0.007, 0.009, 0.011][_variant]
	var body_m := hair_m - 1
	for j in body_m:
		var t := float(j) / float(hair_m - 1)
		for i in range(hair_n + 1):
			var u := float(i) / float(hair_n)
			var a := TAU * (u - 0.5)
			var ca := cos(a)
			var sa := sin(a)
			var low := 1.596 + 0.145 * _sm((ca + 0.57) / 1.54) - 0.008 * sin(3.0 * a + _variant * 0.74) * maxf(0.0, ca) + 0.002 * sin(17.0 * a) + hairline * maxf(0.0, ca)
			var theta := (1.0 - t) * acos(clampf((low - 1.691) / 0.111, -1.0, 1.0))
			var x := 0.0885 * _width * f_scale * sin(theta) * sa
			var z := 0.113 * (-ca) * sin(theta) + 0.012
			var y := 1.691 + (0.110 + vol_lift * 0.58) * cos(theta) + 0.0024 * sin(a * 14.0 + t * 7.0) * sin(theta)
			if ca > 0.25 and t < 0.25:
				z -= 0.003 * (1.0 - t * 4.0)
			# Hair strand AO & variation in UV2.y
			var h_shade := clampf(0.76 + 0.16 * sin(a * 13.0 + t * 3.0) + 0.08 * t, 0.62, 1.02)
			_add_vert(Vector3(x, y, z), Vector2(u * 2.0, t), MAT_HAIR, h_shade, _w1(4))
	_emit_grid_indices(hair_first, hair_n, body_m, false, true)
	var apex_y := 1.691 + (0.110 + vol_lift * 0.58)
	var apex_i := _add_vert(Vector3(0.0, apex_y, 0.012), Vector2(1.0, 1.0), MAT_HAIR, 0.90, _w1(4))
	var top_hair_ring := hair_first + (body_m - 1) * (hair_n + 1)
	for i in hair_n:
		_idx.append(apex_i); _idx.append(top_hair_ring + i); _idx.append(top_hair_ring + i + 1)

	# Sculpted directional wedge/ribbon locks preserved across LOD 0, LOD 1, AND LOD 2!
	var lock_count: int = [20, 18, 12, 18, 22, 14, 18, 16, 18, 20, 16, 22][_variant]
	if _lod == 1:
		lock_count = maxi(8, int(round(lock_count * 0.58)))
	elif _lod == 2:
		lock_count = maxi(5, int(round(lock_count * 0.30)))
	var sweep: float = [-0.048, 0.032, -0.015, 0.042, -0.056, 0.012, -0.036, 0.016, 0.026, -0.032, 0.030, 0.020][_variant]
	var peak_lift: float = [0.016, 0.022, 0.006, 0.015, 0.026, 0.009, 0.020, 0.012, 0.018, 0.010, 0.011, 0.013][_variant]
	var pts_per_lock: int = [6, 4, 3][_lod]
	for li in lock_count:
		var frac := float(li) / maxf(1.0, float(lock_count - 1))
		var a0 := -1.85 + 3.70 * frac
		var pts := []
		var wds := []
		var ths := []
		var is_front := cos(a0) > 0.15
		var drop_extra := 0.0
		if _variant in [3, 7] and is_front:
			drop_extra = 0.014
		elif _variant == 4 and is_front:
			drop_extra = -0.012
		for s_i in pts_per_lock:
			var t := float(s_i) / float(pts_per_lock - 1)
			var q := a0 + sweep * 8.5 * sin(t * PI)
			var theta := (1.0 - t) * (1.14 + 0.24 * absf(a0) + 0.035 * sin(li * 11.0)) + 0.06 * t
			if _variant in [9, 11] and absf(a0) > 0.9:
				theta = minf(1.82, theta + 0.25 * (1.0 - t))
			var x := 0.087 * _width * f_scale * sin(theta) * sin(q) + sweep * sin(t * PI) * 0.34
			var y := 1.691 + 0.111 * cos(theta) + peak_lift * sin(t * PI) + 0.003 * sin(3.0 * a0 + 4.0 * t) - drop_extra * (1.0 - t)
			var z := 0.011 - 0.113 * cos(q) * sin(theta)
			# Push slightly out of skull surface so no skin pokes through
			pts.append(Vector3(x * 1.02, y + 0.004, z * 1.02))
			var taper := sin(clampf(t, 0.08, 0.97) * PI)
			var base_w := (0.018 if _lod == 0 else (0.023 if _lod == 1 else 0.030))
			if _variant in [2, 5]:
				base_w *= 0.85
			wds.append(maxf(0.0035, base_w * (0.45 + 0.65 * taper)))
			ths.append(maxf(0.003, 0.012 * (0.40 + 0.72 * taper)))
		var lock_shade := 0.78 + 0.20 * sin(li * 2.13 + _variant)
		_hair_ribbon(pts, wds, ths, Vector3.UP, lock_shade)

	# Distinct rear / long silhouettes for female personas (ALL 3 LODs!)
	if _female:
		if _variant == 9: # layered chin-length bob
			_loft([
				[1.472, 0.032, 0.018, 0.0, 0.106],
				[1.500, 0.086, 0.038, 0.0, 0.098],
				[1.585, 0.092, 0.064, 0.0, 0.065],
				[1.682, 0.089, 0.089, 0.0, 0.036],
				[1.755, 0.056, 0.062, 0.0, 0.041],
			], MAT_HAIR, _w1(4), 22, 1.0, true, true)
			# Side-framing bob ribbons
			if _lod < 2:
				for s in [-1.0, 1.0]:
					_hair_ribbon([
						Vector3(s * 0.072, 1.725, -0.020),
						Vector3(s * 0.086, 1.650, -0.028),
						Vector3(s * 0.081, 1.568, -0.018),
						Vector3(s * 0.066, 1.505, -0.004),
					], [0.022, 0.026, 0.023, 0.008], [0.012, 0.014, 0.011, 0.004], Vector3.RIGHT * s, 0.90)
		elif _variant == 10: # gathered ponytail + sleek crown bun
			_loft([
				[1.485, 0.009, 0.011, 0.0, 0.160],
				[1.545, 0.039, 0.032, 0.0, 0.172],
				[1.622, 0.043, 0.041, 0.0, 0.165],
				[1.690, 0.031, 0.028, 0.0, 0.145],
				[1.722, 0.011, 0.012, 0.0, 0.128],
			], MAT_HAIR, _w1(4), 18, 1.0, true, true)
			_loft([
				[1.662, 0.014, 0.014, 0.0, 0.143],
				[1.688, 0.043, 0.041, 0.0, 0.148],
				[1.725, 0.045, 0.046, 0.0, 0.144],
				[1.756, 0.007, 0.009, 0.0, 0.136],
			], MAT_HAIR, _w1(4), 18, 1.0, true, true)
			# Hair tie accent ring (trim)
			_loft([
				[1.668, 0.020, 0.020, 0.0, 0.138],
				[1.678, 0.023, 0.023, 0.0, 0.138],
			], MAT_TRIM, _w1(4), 14, 1.0)
		else: # variant 11: long layered flowing hair draping past shoulders
			_loft([
				[1.265, 0.009, 0.007, 0.008, 0.155],
				[1.305, 0.050, 0.024, 0.014, 0.164],
				[1.402, 0.068, 0.038, 0.012, 0.158],
				[1.490, 0.086, 0.044, 0.005, 0.128],
				[1.612, 0.092, 0.077, 0.0,   0.073],
				[1.712, 0.086, 0.089, 0.0,   0.044],
				[1.768, 0.052, 0.056, 0.0,   0.041],
			], MAT_HAIR, _w1(4), 22, 1.0, true, true)
			if _lod < 2:
				for s in [-1.0, 1.0]:
					_hair_ribbon([
						Vector3(s * 0.074, 1.720, -0.012),
						Vector3(s * 0.088, 1.615, -0.016),
						Vector3(s * 0.092, 1.485,  0.005),
						Vector3(s * 0.082, 1.355,  0.024),
						Vector3(s * 0.062, 1.275,  0.032),
					], [0.024, 0.028, 0.030, 0.024, 0.009], [0.013, 0.015, 0.014, 0.011, 0.004], Vector3.RIGHT * s, 0.92)


# ============================================================
# NECK, ANATOMICAL TORSO, COLLAR, LAPELS, BELT, BUCKLE, ZIPPER
# ============================================================
func _build_neck_and_torso():
	var neck_rows := [
		[1.428, 0.085, 0.075, 0.0, 0.014],
		[1.485, 0.068, 0.063, 0.0, 0.014],
		[1.520, 0.054, 0.052, 0.0, 0.014],
		[1.558, 0.051, 0.054, 0.0, 0.013],
		[1.616, 0.055, 0.062, 0.0, 0.014],
	]
	_loft(neck_rows, MAT_SKIN, func(y): return _mix_w(3, 4, (y - 1.51) / 0.09), 18, 1.0, false, false, 3)

	# Articulated clavicle/trapezius/pectoral/waist/pelvis silhouette
	var base_shirt := [
		[0.862, 0.162, 0.128, 0.0, 0.008],
		[0.878, 0.181, 0.138, 0.0, 0.006],
		[0.905, 0.179, 0.136, 0.0, 0.005],
		[0.948, 0.166, 0.128, 0.0, 0.000],
		[0.985, 0.171, 0.125, 0.0, 0.000],
		[1.028, 0.161, 0.116, 0.0, 0.003],
		[1.084, 0.158, 0.116, 0.0, 0.006],
		[1.158, 0.166, 0.115, 0.0, 0.008],
		[1.236, 0.184, 0.126, 0.0, 0.005],
		[1.314, 0.204, 0.135, 0.0, 0.000],
		[1.372, 0.210, 0.128, 0.0, -0.002],
		[1.410, 0.224, 0.112, 0.0, 0.000],
		[1.434, 0.211, 0.097, 0.0, 0.000],
		[1.458, 0.166, 0.079, 0.0, 0.002],
		[1.482, 0.092, 0.072, 0.0, 0.007],
		[1.490, 0.059, 0.055, 0.0, 0.013],
	]
	var shirt_rows := []
	for r in base_shirt:
		var y: float = r[0]
		var rx: float = r[1]
		var rz: float = r[2]
		if y < 0.96:
			rx *= 1.07 if not _female else 1.11
			rz *= 1.14 if not _female else 1.17
		elif _female:
			# Subtle natural waist-to-chest curve
			rx *= 0.88 if y < 1.16 else 0.93
			rz *= 0.92 if y < 1.14 else 1.02
		if _cut == 3:
			rx += 0.008; rz += 0.010
		elif _cut == 0:
			rx += 0.003; rz += 0.004
		shirt_rows.append([y, rx, rz, r[3], r[4]])
	_loft(shirt_rows, MAT_SHIRT, _torso_w, 28, 1.35, false, true, 1)

	# Collar / folded neckline ring
	var collar_mat := MAT_LEATHER if (_cut == 0 and _variant in [0, 4]) else MAT_TRIM
	if _cut in [0, 2]:
		_loft([
			[1.450, 0.096, 0.092, 0.0, 0.003],
			[1.480, 0.088, 0.079, 0.0, 0.006],
			[1.504, 0.078, 0.070, 0.0, 0.008],
			[1.510, 0.063, 0.060, 0.0, 0.008],
		], collar_mat, _torso_w, 22, 1.0)
	else:
		_loft([
			[1.460, 0.090, 0.082, 0.0, 0.005],
			[1.476, 0.086, 0.076, 0.0, 0.009],
			[1.494, 0.071, 0.064, 0.0, 0.012],
		], collar_mat, _torso_w, 22, 1.0)

	# Draped hood on hoodie variants 3 and 7 (visible at ALL LODs for clear silhouette!)
	if _variant in [3, 7]:
		_loft([
			[1.305, 0.014, 0.010, 0.0, 0.138],
			[1.340, 0.078, 0.034, 0.0, 0.141],
			[1.394, 0.109, 0.049, 0.0, 0.130],
			[1.464, 0.100, 0.040, 0.0, 0.088],
			[1.496, 0.056, 0.028, 0.0, 0.049],
		], MAT_TRIM, _torso_w, 20, 1.0, true, true, 1)

	# Structured hem band at bottom of shirt/jacket
	if _lod < 2:
		var hem_r := _interp_rows(shirt_rows, 0.878)
		_loft([
			[0.863, hem_r.x - 0.005, hem_r.y - 0.005, 0.0, 0.006],
			[0.879, hem_r.x + 0.004, hem_r.y + 0.004, 0.0, 0.006],
			[0.895, hem_r.x - 0.001, hem_r.y - 0.001, 0.0, 0.006],
		], MAT_TRIM, _torso_w, 22, 1.0)

	# Waist belt (leather) + brushed metallic buckle centered in front
	if _has_belt:
		var belt_r := _interp_rows(shirt_rows, 0.922)
		var b_rx := belt_r.x + 0.006
		var b_rz := belt_r.y + 0.006
		_loft([
			[0.904, b_rx, b_rz, 0.0, 0.003],
			[0.922, b_rx + 0.0015, b_rz + 0.0015, 0.0, 0.003],
			[0.940, b_rx, b_rz, 0.0, 0.003],
		], MAT_LEATHER, _w1(0), 22, 1.0)
		if _lod < 2:
			_beveled_box(Vector3(0.0, 0.922, -b_rz - 0.002), Vector3(0.028, 0.021, 0.007), MAT_METAL, _w1(0), 1.0)
			# Belt keeper loop beside buckle
			_beveled_box(Vector3(0.036, 0.922, -b_rz - 0.001), Vector3(0.007, 0.020, 0.006), MAT_LEATHER, _w1(0), 0.92)

	# Clothing trims: lapels, metallic zipper track / buttons, pockets, drawstrings, necklace
	if _lod < 2:
		var front_pt := func(x: float, y: float, off: float = 0.005) -> Vector3:
			var vals := _interp_rows(shirt_rows, y)
			var sq := sqrt(maxf(0.04, 1.0 - (x / vals.x) * (x / vals.x)))
			return Vector3(x, y, vals.w - vals.y * sq - off)

		# Jacket lapels (cut 0, 2)
		if _cut in [0, 2]:
			for s in [-1.0, 1.0]:
				_tube([
					Vector3(s * 0.068, 1.498, -0.012),
					front_pt.call(s * 0.072, 1.472, 0.009),
					front_pt.call(s * 0.049, 1.422, 0.009),
					front_pt.call(s * 0.028, 1.380, 0.007),
				], [0.011, 0.014, 0.010, 0.002], collar_mat, _torso_w, 6, 0.95)
		# Front zipper track (metal on cut 0, trim placket on cut 1/2/3)
		if _cut == 0:
			var zpts := []
			var zrs := []
			for zy in [0.90, 1.00, 1.12, 1.24, 1.36, 1.45]:
				zpts.append(front_pt.call(0.0, zy, 0.006))
				zrs.append(0.0045)
			_tube(zpts, zrs, MAT_METAL, _torso_w, 5, 1.0)
			# Zipper pull tab
			var pull_p: Vector3 = front_pt.call(0.0, 1.36, 0.012)
			_beveled_box(pull_p, Vector3(0.006, 0.014, 0.004), MAT_METAL, _torso_w(pull_p.y), 1.05)
		elif _cut == 2:
			var ppts := []
			for py in [1.28, 1.35, 1.42, 1.46]:
				ppts.append(front_pt.call(0.0, py, 0.007))
			_tube(ppts, [0.006, 0.006, 0.006, 0.006], MAT_TRIM, _torso_w, 5, 0.95)
			for by in [1.33, 1.39]:
				_uv_sphere(front_pt.call(0.0, by, 0.011), Vector3(0.006, 0.006, 0.004), MAT_METAL, _torso_w(by), 6, 4)
		elif _cut == 1:
			# Button shirt placket + small metal buttons
			var bpts := []
			for by in [0.95, 1.10, 1.25, 1.40, 1.46]:
				bpts.append(front_pt.call(0.0, by, 0.004))
			_tube(bpts, [0.007, 0.007, 0.007, 0.007, 0.007], MAT_TRIM, _torso_w, 4, 0.95)
			for by in [1.02, 1.14, 1.26, 1.37]:
				_uv_sphere(front_pt.call(0.0, by, 0.010), Vector3(0.0055, 0.0055, 0.0035), MAT_METAL, _torso_w(by), 6, 4)
		elif _cut == 3:
			# Hoodie drawstrings
			for s in [-1.0, 1.0]:
				_tube([
					front_pt.call(s * 0.036, 1.456, 0.008),
					front_pt.call(s * 0.042, 1.385, 0.010),
					front_pt.call(s * 0.040, 1.318, 0.008),
				], [0.004, 0.0038, 0.0032], MAT_SOLE_TRIM, _torso_w, 4, 0.96)
				# Metal aglet tips
				_uv_sphere(front_pt.call(s * 0.040, 1.315, 0.009), Vector3(0.0045, 0.008, 0.0045), MAT_METAL, _torso_w(1.315), 5, 4)

		# Chest / hip pocket flaps (clean beveled plates instead of messy thin tubes)
		if _cut in [0, 2]:
			var pp: Vector3 = front_pt.call(-0.088, 1.242, 0.006)
			_beveled_box(pp, Vector3(0.036, 0.008, 0.006), MAT_TRIM, _torso_w(pp.y), 0.96)
			_beveled_box(pp + Vector3(0.0, -0.032, 0.001), Vector3(0.035, 0.030, 0.004), MAT_TRIM, _torso_w(pp.y - 0.032), 0.88)
		elif _cut == 3:
			# Kangaroo pocket lip
			for s in [-1.0, 1.0]:
				var kp: Vector3 = front_pt.call(s * 0.095, 1.035, 0.006)
				_beveled_box(kp, Vector3(0.042, 0.048, 0.006), MAT_TRIM, _torso_w(kp.y), 0.92)

		# Subtle necklace/chain accent on select personas
		if _has_necklace:
			var npts := []
			var nrs := []
			for k in 9:
				var u := float(k) / 8.0
				var ang := lerpf(-0.95, 0.95, u)
				var ny := 1.472 - 0.068 * cos(ang * 1.45)
				var nx := 0.068 * sin(ang)
				var vals := _interp_rows(shirt_rows, ny)
				var nz := vals.w - vals.y * sqrt(maxf(0.1, 1.0 - (nx / vals.x) * (nx / vals.x))) - 0.008
				npts.append(Vector3(nx, ny, nz))
				nrs.append(0.0032)
			_tube(npts, nrs, MAT_METAL, _torso_w, 4, 1.05, false)

	# Pelvis / hips base connecting smoothly into thighs
	_loft([
		[0.777, 0.050, 0.066, 0.0, 0.011],
		[0.818, 0.158, 0.121, 0.0, 0.017],
		[0.872, 0.161, 0.124, 0.0, 0.008],
		[0.928, 0.161, 0.125, 0.0, 0.006],
	], MAT_PANTS, _w1(0), 22, 1.0, true, false)


# ============================================================
# ARTICULATED ARMS, HANDS, WATCH, LEGS & STRUCTURED SHOES
# ============================================================
func _build_limb_side(s: float):
	var upper := 5 if s < 0.0 else 11
	var hand_b := upper + 2
	var foot_b := upper + 5
	var arm_w_fn := func(y): return _arm_w(y, s)
	var leg_w_fn := func(y): return _leg_w(y, s)

	var make_side_rows := func(rows: Array, x_scale: float = 1.0) -> Array:
		var out := []
		for r in rows:
			out.append([r[0], r[1], r[2], s * float(r[3]) * x_scale, r[4]])
		return out

	# Base sleeve/arm silhouette with deltoid cap & bicep/elbow/forearm taper
	var sleeve_base := [
		[1.024, 0.049, 0.055, 0.250,  0.004],
		[1.054, 0.064, 0.065, 0.249,  0.006],
		[1.096, 0.063, 0.067, 0.248,  0.006],
		[1.138, 0.070, 0.075, 0.246,  0.004],
		[1.204, 0.070, 0.078, 0.242,  0.000],
		[1.280, 0.076, 0.078, 0.236, -0.002],
		[1.346, 0.080, 0.087, 0.225,  0.000],
		[1.392, 0.077, 0.085, 0.214,  0.000],
		[1.425, 0.058, 0.062, 0.205,  0.000],
		[1.450, 0.014, 0.016, 0.186,  0.000],
	]
	var skin_base := [
		[0.790, 0.026, 0.025, 0.261, -0.037],
		[0.826, 0.030, 0.032, 0.261, -0.033],
		[0.882, 0.035, 0.040, 0.258, -0.027],
		[0.956, 0.047, 0.053, 0.255, -0.012],
		[1.008, 0.053, 0.055, 0.251, -0.004],
		[1.066, 0.050, 0.050, 0.248,  0.004],
	]

	if _sleeve_mode == 2: # full sleeve + wrist cuff
		var full_s := [
			[0.808, 0.036, 0.036, 0.261, -0.036],
			[0.840, 0.039, 0.042, 0.261, -0.032],
			[0.900, 0.046, 0.052, 0.258, -0.024],
			[0.956, 0.057, 0.063, 0.255, -0.012],
			[1.008, 0.062, 0.069, 0.251, -0.004],
		] + sleeve_base
		_loft(make_side_rows.call(full_s, 0.89), MAT_SHIRT, arm_w_fn, 18, 1.15, false, true, 2)
		_loft(make_side_rows.call([
			[0.799, 0.037, 0.037, 0.261, -0.037],
			[0.816, 0.040, 0.040, 0.261, -0.036],
			[0.842, 0.040, 0.042, 0.261, -0.032],
		], 0.89), MAT_TRIM, arm_w_fn, 14, 1.0)
		_loft(make_side_rows.call([
			[0.790, 0.026, 0.025, 0.261, -0.037],
			[0.822, 0.030, 0.031, 0.261, -0.034],
			[0.844, 0.031, 0.032, 0.261, -0.032],
		], 0.89), MAT_SKIN, arm_w_fn, 12, 1.0)
	elif _sleeve_mode == 1: # short sleeve + folded hem + exposed forearm/elbow
		_loft(make_side_rows.call(sleeve_base.slice(4), 0.89), MAT_SHIRT, arm_w_fn, 16, 1.1, false, true, 2)
		_loft(make_side_rows.call([
			[1.186, 0.065, 0.073, 0.243,  0.000],
			[1.205, 0.072, 0.079, 0.242,  0.000],
			[1.229, 0.070, 0.079, 0.240, -0.001],
		], 0.89), MAT_TRIM, arm_w_fn, 14, 1.0)
		var short_skin := skin_base + [
			[1.138, 0.063, 0.066, 0.246, 0.004],
			[1.206, 0.064, 0.069, 0.242, 0.000],
			[1.236, 0.064, 0.069, 0.240, 0.000],
		]
		_loft(make_side_rows.call(short_skin, 0.89), MAT_SKIN, arm_w_fn, 14, 1.05)
	else: # rolled 3/4 sleeve
		_loft(make_side_rows.call(sleeve_base, 0.89), MAT_SHIRT, arm_w_fn, 16, 1.1, false, true, 2)
		_loft(make_side_rows.call([
			[1.016, 0.055, 0.056, 0.250, 0.003],
			[1.024, 0.064, 0.065, 0.250, 0.002],
			[1.052, 0.069, 0.070, 0.250, 0.004],
			[1.060, 0.061, 0.063, 0.250, 0.004],
		], 0.89), MAT_TRIM, arm_w_fn, 14, 1.0)
		_loft(make_side_rows.call(skin_base, 0.89), MAT_SKIN, arm_w_fn, 14, 1.0)

	# Wristwatch on LEFT wrist (s < 0), leaving RIGHT wrist (Hand.R=13) clear for props!
	if _has_watch and s < 0.0 and _lod < 2:
		var wx := s * 0.232
		var wz := -0.032
		var wy := 0.848
		_loft([
			[wy - 0.011, 0.036, 0.038, wx, wz],
			[wy,         0.038, 0.040, wx, wz],
			[wy + 0.011, 0.036, 0.038, wx, wz],
		], MAT_LEATHER, arm_w_fn, 14, 1.0)
		_beveled_box(Vector3(wx - 0.036, wy, wz - 0.002), Vector3(0.008, 0.019, 0.019), MAT_METAL, arm_w_fn.call(wy), 1.08)

	# Sculpted palm + articulated fingers (LOD 0 & 1) or tapered hand+thumb (LOD 2)
	_loft(make_side_rows.call([
		[0.721, 0.015, 0.032, 0.262, -0.057],
		[0.745, 0.023, 0.044, 0.264, -0.049],
		[0.785, 0.026, 0.038, 0.264, -0.040],
		[0.810, 0.025, 0.029, 0.261, -0.037],
		[0.836, 0.023, 0.025, 0.261, -0.031],
	], 0.89), MAT_SKIN, _w1(hand_b), 12, 1.0, true, false)

	if _lod < 2:
		var f_lens := [0.077, 0.085, 0.078, 0.064]
		for k in 4:
			var L: float = f_lens[k]
			var z := -0.081 + 0.018 * float(k)
			_tube([
				Vector3(s * 0.236, 0.745, z),
				Vector3(s * 0.234, 0.718, z - 0.004),
				Vector3(s * 0.226, 0.740 - L * 0.72, z - 0.009),
				Vector3(s * 0.215, 0.740 - L, z - 0.009),
			], [0.0105, 0.0095, 0.0078, 0.0032], MAT_SKIN, _w1(hand_b), 5 if _lod == 0 else 4, 0.96)
		_tube([
			Vector3(s * 0.225, 0.790, -0.061),
			Vector3(s * 0.219, 0.764, -0.085),
			Vector3(s * 0.207, 0.738, -0.095),
			Vector3(s * 0.192, 0.728, -0.094),
		], [0.0145, 0.0125, 0.0095, 0.0035], MAT_SKIN, _w1(hand_b), 5, 0.98)
	else:
		_loft(make_side_rows.call([
			[0.672, 0.014, 0.028, 0.244, -0.060],
			[0.704, 0.019, 0.040, 0.260, -0.059],
			[0.746, 0.021, 0.043, 0.262, -0.050],
		], 0.89), MAT_SKIN, _w1(hand_b), 8, 1.0, true, false)

	# Thigh / Knee / Calf / Ankle trousers
	var pant_base := [
		[0.098, 0.053, 0.066, 0.105,  0.008],
		[0.122, 0.061, 0.069, 0.106,  0.008],
		[0.152, 0.057, 0.065, 0.106,  0.006],
		[0.184, 0.061, 0.065, 0.106,  0.008],
		[0.236, 0.059, 0.066, 0.106,  0.010],
		[0.314, 0.074, 0.081, 0.105,  0.014], # gastrocnemius calf peak
		[0.365, 0.075, 0.078, 0.105,  0.012],
		[0.412, 0.068, 0.073, 0.104,  0.002], # knee taper
		[0.456, 0.069, 0.079, 0.103, -0.009], # patella knee front
		[0.496, 0.072, 0.081, 0.104, -0.009],
		[0.550, 0.078, 0.090, 0.104, -0.006],
		[0.648, 0.088, 0.099, 0.101,  0.004], # quad thigh peak
		[0.748, 0.096, 0.110, 0.098,  0.009],
		[0.826, 0.095, 0.115, 0.092,  0.011],
		[0.892, 0.076, 0.102, 0.084,  0.009],
		[0.917, 0.048, 0.064, 0.080,  0.008],
	]
	var pant_rows := []
	for r in pant_base:
		var y: float = r[0]
		var fit_s := 1.0 + (_pant_fit - 1.0) * minf(1.0, (0.8 - y) / 0.4 if y < 0.8 else 0.0)
		pant_rows.append([y, float(r[1]) * fit_s, float(r[2]) * fit_s, s * float(r[3]), r[4]])
	_loft(pant_rows, MAT_PANTS, leg_w_fn, 18, 1.15, true, true, 2)

	# Cargo pockets on variants 3, 7, 9
	if _lod < 2 and _variant in [3, 7, 9]:
		var cx := s * 0.186
		_beveled_box(Vector3(cx, 0.646, -0.005), Vector3(0.010, 0.048, 0.056), MAT_TRIM, leg_w_fn.call(0.65), 0.90)
		_beveled_box(Vector3(cx + s * 0.003, 0.692, -0.005), Vector3(0.010, 0.010, 0.059), MAT_TRIM, leg_w_fn.call(0.69), 0.98)

	# Structured multi-part shoes:
	# 1) Matte rubber lugged outsole (MAT_RUBBER=10)
	_loft(make_side_rows.call([
		[0.009, 0.054, 0.136, 0.106, -0.058],
		[0.016, 0.061, 0.148, 0.106, -0.061],
		[0.026, 0.064, 0.150, 0.106, -0.062],
	]), MAT_RUBBER, _w1(foot_b), 16, 1.0, true, false, 4)
	# 2) Contrasting sculpted midsole band (MAT_SOLE_TRIM=7)
	_loft(make_side_rows.call([
		[0.025, 0.063, 0.149, 0.106, -0.062],
		[0.039, 0.063, 0.148, 0.106, -0.062],
		[0.049, 0.060, 0.144, 0.106, -0.060],
	]), MAT_SOLE_TRIM if not _shoe_leather else MAT_RUBBER, _w1(foot_b), 16, 1.0, false, false, 4)
	# 3) Upper toe box, vamp, heel counter & padded collar (MAT_LEATHER or MAT_SHOE)
	var upper_mat := MAT_LEATHER if _shoe_leather else MAT_SHOE
	_loft(make_side_rows.call([
		[0.043, 0.061, 0.144, 0.106, -0.061],
		[0.067, 0.061, 0.137, 0.106, -0.060],
		[0.082, 0.057, 0.119, 0.106, -0.048],
		[0.109, 0.053, 0.094, 0.106, -0.018],
		[0.131, 0.049, 0.070, 0.106,  0.002],
		[0.144, 0.047, 0.060, 0.106,  0.008],
	]), upper_mat, _w1(foot_b), 16, 1.0, false, true, 4)

	# Shoe laces & tongue accent on LOD 0
	if _lod == 0:
		for li in 4:
			var lz := -0.133 + 0.016 * float(li)
			var ly := 0.089 + 0.0105 * float(li)
			_tube([
				Vector3(s * 0.076, ly - 0.005, lz),
				Vector3(s * 0.106, ly + 0.003, lz),
				Vector3(s * 0.136, ly - 0.005, lz),
			], [0.0028, 0.0032, 0.0028], MAT_SOLE_TRIM if not _shoe_leather else MAT_SHOE, _w1(foot_b), 4, 0.96, false)


# ============================================================
# FINALIZE MESH: AREA-WEIGHTED SMOOTH NORMALS + SEAM WELDING
# ============================================================
func _finalize_mesh() -> ArrayMesh:
	var n_verts := _pos.size()
	var nrm := PackedVector3Array()
	nrm.resize(n_verts)
	for i in n_verts:
		nrm[i] = Vector3.ZERO
	# Godot CW front-face normal = (p2 - p0) x (p1 - p0)
	for f in range(0, _idx.size(), 3):
		var i0 := _idx[f]; var i1 := _idx[f + 1]; var i2 := _idx[f + 2]
		var fn := (_pos[i2] - _pos[i0]).cross(_pos[i1] - _pos[i0])
		nrm[i0] += fn
		nrm[i1] += fn
		nrm[i2] += fn
	# Weld seam twin normals so UV wrap seam is 100% invisible
	for pair in _twins:
		var a := pair.x; var b := pair.y
		var sum := nrm[a] + nrm[b]
		nrm[a] = sum
		nrm[b] = sum
	for i in n_verts:
		var v := nrm[i]
		nrm[i] = v.normalized() if v.length_squared() > 1e-12 else Vector3.UP

	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = _pos
	arrays[Mesh.ARRAY_NORMAL] = nrm
	arrays[Mesh.ARRAY_TEX_UV] = _uv
	arrays[Mesh.ARRAY_TEX_UV2] = _uv2
	arrays[Mesh.ARRAY_BONES] = _bones
	arrays[Mesh.ARRAY_WEIGHTS] = _weights
	arrays[Mesh.ARRAY_INDEX] = _idx
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return mesh
