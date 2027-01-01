extends Node3D
## GLES3-compatible Runtime Graphics Environment Controller for URBAN LEGACY.
## Drives:
##   1. Dynamic Color Grading LUTs (day_crisp, golden_sunset, monsoon_rain, neon_night)
##   2. Volumetric Sun Shafts & Drifting Valley Mist Rig (zero Forward+ dependency)
##   3. Lightweight 3D Monsoon Rain Streaks MultiMesh (140 stretched quads around camera)
##   4. Emissive Bloom glow_levels tuning (strictly respects env.glow_enabled = quality != 1)

const SHAFT_SHADER := preload("res://scripts/volumetric_shaft.gdshader")
const RAIN_COUNT := 140

var world = null
var env: Environment = null
var quality := 0
var color_grade_name := "day_crisp"
var luts: Dictionary = {}

var shaft_rig := Node3D.new()
var shaft_mat := ShaderMaterial.new()
var mist_mat := ShaderMaterial.new()

var rain_node := MultiMeshInstance3D.new()
var rain_mesh := MultiMesh.new()
var rain_mat := StandardMaterial3D.new()
var rain_seeds: Array[Vector3] = []
var rain_speeds: Array[float] = []
var rain_time := 0.0

var shafts_visible := false
var rain_3d_active := false

func setup(w, environment: Environment) -> void:
	world = w
	env = environment
	_build_luts()
	_build_shaft_rig()
	_build_rain_rig()
	if env != null:
		env.adjustment_enabled = true
		env.adjustment_color_correction = luts.get("day_crisp")
		_tune_bloom(quality)

func _make_lut(stops: PackedFloat32Array, colors: PackedColorArray) -> GradientTexture1D:
	var grad := Gradient.new()
	grad.offsets = stops
	grad.colors = colors
	var tex := GradientTexture1D.new()
	tex.width = 64
	tex.gradient = grad
	return tex

func _build_luts() -> void:
	# Subtle cinematic filmic response curves matching ACES tonemapping
	luts["day_crisp"] = _make_lut(
		PackedFloat32Array([0.0, 0.25, 0.55, 0.85, 1.0]),
		PackedColorArray([Color(0.0, 0.015, 0.03), Color(0.24, 0.25, 0.27), Color(0.56, 0.56, 0.55), Color(0.88, 0.86, 0.83), Color(1.0, 0.99, 0.96)])
	)
	luts["golden_sunset"] = _make_lut(
		PackedFloat32Array([0.0, 0.25, 0.55, 0.85, 1.0]),
		PackedColorArray([Color(0.025, 0.01, 0.035), Color(0.27, 0.245, 0.23), Color(0.585, 0.55, 0.51), Color(0.90, 0.85, 0.79), Color(1.0, 0.98, 0.94)])
	)
	luts["monsoon_rain"] = _make_lut(
		PackedFloat32Array([0.0, 0.28, 0.58, 0.86, 1.0]),
		PackedColorArray([Color(0.0, 0.015, 0.03), Color(0.21, 0.26, 0.30), Color(0.49, 0.55, 0.59), Color(0.79, 0.84, 0.88), Color(0.93, 0.96, 0.99)])
	)
	luts["neon_night"] = _make_lut(
		PackedFloat32Array([0.0, 0.24, 0.55, 0.84, 1.0]),
		PackedColorArray([Color(0.0, 0.01, 0.035), Color(0.235, 0.25, 0.28), Color(0.53, 0.55, 0.59), Color(0.84, 0.85, 0.92), Color(1.0, 0.97, 0.92)])
	)

func _build_shaft_rig() -> void:
	shaft_rig.name = "VolumetricShaftRig"
	add_child(shaft_rig)
	shaft_mat.shader = SHAFT_SHADER
	shaft_mat.set_shader_parameter("is_mist", false)
	mist_mat.shader = SHAFT_SHADER
	mist_mat.set_shader_parameter("is_mist", true)

	# 4 angled volumetric sunbeams
	for i in 4:
		var mi := MeshInstance3D.new()
		var q := QuadMesh.new()
		q.size = Vector2(18.0 + float(i) * 4.0, 42.0)
		mi.mesh = q
		mi.material_override = shaft_mat
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.position = Vector3(-16.0 + float(i) * 11.0, 14.0, -28.0 - float(i % 2) * 8.0)
		mi.rotation_degrees = Vector3(14.0, float(i) * 18.0 - 22.0, -26.0)
		shaft_rig.add_child(mi)

	# 2 low-altitude drifting valley mist planes
	for i in 2:
		var mm := MeshInstance3D.new()
		var mq := QuadMesh.new()
		mq.size = Vector2(72.0, 18.0)
		mm.mesh = mq
		mm.material_override = mist_mat
		mm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mm.position = Vector3(-10.0 + float(i) * 20.0, 5.5 + float(i) * 2.5, -46.0 - float(i) * 18.0)
		mm.rotation_degrees = Vector3(-6.0, float(i) * 24.0 - 12.0, 0.0)
		shaft_rig.add_child(mm)
	shaft_rig.visible = false

func _build_rain_rig() -> void:
	rain_node.name = "MonsoonRain3D"
	var quad := QuadMesh.new()
	quad.size = Vector2(0.032, 0.92)
	rain_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	rain_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	rain_mat.albedo_color = Color(0.76, 0.87, 0.98, 0.34)
	rain_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	rain_mat.billboard_mode = BaseMaterial3D.BILLBOARD_FIXED_Y
	quad.material = rain_mat

	rain_mesh.transform_format = MultiMesh.TRANSFORM_3D
	rain_mesh.mesh = quad
	rain_mesh.instance_count = RAIN_COUNT
	rain_seeds.clear()
	rain_speeds.clear()
	var rng := RandomNumberGenerator.new()
	rng.seed = 202703
	for i in RAIN_COUNT:
		var ang := rng.randf() * TAU
		var rad := sqrt(rng.randf()) * 20.0
		var y := rng.randf_range(0.0, 16.0)
		var pos := Vector3(cos(ang) * rad, y, sin(ang) * rad)
		rain_seeds.append(pos)
		rain_speeds.append(rng.randf_range(16.0, 24.0))
		rain_mesh.set_instance_transform(i, Transform3D(Basis.IDENTITY, pos))

	rain_node.multimesh = rain_mesh
	rain_node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	rain_node.visible = false
	add_child(rain_node)

func _tune_bloom(q: int) -> void:
	if env == null:
		return
	env.set("glow_levels/1", 0.0)
	env.set("glow_levels/2", 0.25)
	env.set("glow_levels/3", 0.48)
	env.set("glow_levels/4", 0.30)
	env.set("glow_levels/5", 0.10)
	env.glow_hdr_threshold = 1.18
	env.glow_bloom = [0.025, 0.0, 0.035, 0.045][clampi(q, 0, 3)]

func apply_quality(q: int) -> void:
	quality = clampi(q, 0, 3)
	_tune_bloom(quality)
	shaft_mat.set_shader_parameter("shaft_intensity", [0.16, 0.0, 0.24, 0.30][quality])
	mist_mat.set_shader_parameter("mist_intensity", [0.12, 0.0, 0.18, 0.24][quality])
	if quality == 1:
		shaft_rig.visible = false
		rain_node.visible = false
		shafts_visible = false
		rain_3d_active = false

func update_environment(day: float, sunset: float, cloud: float, weather: int, is_indoor: bool, sun_dir: Vector3) -> void:
	var night := clampf(1.0 - day, 0.0, 1.0)
	if weather == 2:
		color_grade_name = "monsoon_rain"
	elif sunset > 0.35:
		color_grade_name = "golden_sunset"
	elif night > 0.55:
		color_grade_name = "neon_night"
	else:
		color_grade_name = "day_crisp"

	if env != null:
		env.adjustment_enabled = true
		if luts.has(color_grade_name):
			env.adjustment_color_correction = luts[color_grade_name]
		match color_grade_name:
			"monsoon_rain":
				env.adjustment_brightness = 1.0
				env.adjustment_contrast = 1.02
				env.adjustment_saturation = 0.94
			"golden_sunset":
				env.adjustment_brightness = 1.0
				env.adjustment_contrast = 1.025
				env.adjustment_saturation = 1.0
			"neon_night":
				env.adjustment_brightness = 1.03
				env.adjustment_contrast = 0.99
				env.adjustment_saturation = 0.98
			_:
				env.adjustment_brightness = 1.0
				env.adjustment_contrast = 1.03
				env.adjustment_saturation = 1.0

	var safe_dir := sun_dir.normalized() if sun_dir.length_squared() > 0.0001 else Vector3(-0.44, 0.41, -0.8)
	for mtl in [shaft_mat, mist_mat]:
		mtl.set_shader_parameter("sun_dir", safe_dir)
		mtl.set_shader_parameter("sunset", sunset)
		mtl.set_shader_parameter("night", night)
		mtl.set_shader_parameter("cloud", cloud)

	shafts_visible = (quality != 1 and not is_indoor and day > 0.08)
	shaft_rig.visible = shafts_visible
	rain_3d_active = (weather == 2 and not is_indoor and quality != 1)
	rain_node.visible = rain_3d_active

func update_frame(dt: float, cam_pos: Vector3, cloud: float) -> void:
	if not is_finite(dt) or dt <= 0.0:
		return
	if shafts_visible:
		shaft_rig.global_position = cam_pos
	if rain_3d_active:
		rain_node.global_position = cam_pos + Vector3(0.0, -5.0, 0.0)
		rain_time += dt
		var wind_tilt := Basis(Vector3.FORWARD, clampf(cloud * 0.14, 0.04, 0.18))
		var step_count := RAIN_COUNT if quality >= 2 else 90
		for i in step_count:
			var p: Vector3 = rain_seeds[i]
			var ny := fposmod(p.y - rain_time * rain_speeds[i], 16.0)
			var nx := p.x - fposmod(rain_time * 1.4, 4.0)
			rain_mesh.set_instance_transform(i, Transform3D(wind_tilt, Vector3(nx, ny, p.z)))

func get_status() -> Dictionary:
	return {
		"color_grade": color_grade_name,
		"shafts_visible": shafts_visible,
		"rain_3d_active": rain_3d_active,
		"quality": quality,
		"lut_loaded": env != null and env.adjustment_color_correction != null,
	}
