extends "res://tools/mesh_kit.gd"
# High-detail part-based vehicle builders using smooth cyl(), pipe(), lathe(), loft(), bevel_box(),
# recessed wheel-well arches, visible interiors behind translucent glass_part metadata,
# explicit COLOR.a material IDs, and vertex welding (auto_weld = true).

const C_TRIM     := Color(0.086, 0.110, 0.141, MAT_TRIM)      # satin dark charcoal plastic/trim
const C_LINER    := Color(0.055, 0.067, 0.086, MAT_TRIM)      # deep matte wheel-well liner
const C_SHUT     := Color(0.043, 0.055, 0.071, MAT_TRIM)      # crisp panel shut-line
const C_CARBON   := Color(0.110, 0.122, 0.141, MAT_TRIM)      # dark carbon aero trim
const C_STEEL    := Color(0.270, 0.318, 0.376, MAT_METAL)     # brushed steel / chassis
const C_ROTOR    := Color(0.545, 0.573, 0.596, MAT_METAL)     # brake rotor disc
const C_SILVER   := Color(0.737, 0.776, 0.800, MAT_METAL)     # chrome / bright alloy
const C_GUNMETAL := Color(0.227, 0.251, 0.290, MAT_METAL)     # forged gunmetal alloy
const C_BRONZE   := Color(0.604, 0.486, 0.306, MAT_METAL)     # forged bronze / gold alloy
const C_GOLD     := Color(0.941, 0.698, 0.220, MAT_METAL)     # anodized gold
const C_TITANIUM := Color(0.610, 0.625, 0.690, MAT_METAL)     # titanium exhaust
const C_COPPER   := Color(0.620, 0.365, 0.220, MAT_METAL)     # trellis bronze/copper
const C_RUBBER   := Color(0.094, 0.106, 0.125, MAT_RUBBER)    # tire rubber
const C_TREAD    := Color(0.125, 0.137, 0.157, MAT_RUBBER)    # tire tread shoulder
const C_LEATHER  := Color(0.169, 0.141, 0.129, MAT_LEATHER)   # dark leather interior
const C_TAN_L    := Color(0.357, 0.239, 0.173, MAT_LEATHER)   # cognac executive leather
const C_SADDLE   := Color(0.390, 0.220, 0.150, MAT_LEATHER)   # heritage saddlebag leather
const C_GLASS    := Color(0.102, 0.196, 0.251, MAT_GLASS)     # opaque smoked glass detail
const C_HEAD     := Color(0.961, 0.941, 0.863, MAT_HEADLIGHT) # headlight projector lens
const C_DRL      := Color(0.847, 0.953, 1.000, MAT_HEADLIGHT) # LED DRL strip
const C_TAIL     := Color(0.722, 0.078, 0.125, MAT_TAILLIGHT) # ruby taillight lens
const C_AMBER    := Color(0.941, 0.635, 0.110, MAT_TAILLIGHT) # amber indicator lens
const C_PLATE    := Color(0.961, 0.925, 0.831, MAT_TRIM)      # license plate (never resprayed)
const C_CAL_RED  := Color(0.851, 0.133, 0.165, MAT_METAL)     # red caliper
const C_CAL_GOLD := Color(0.886, 0.647, 0.157, MAT_METAL)     # gold caliper
const C_CAL_BLUE := Color(0.118, 0.376, 0.722, MAT_METAL)     # blue caliper

func _init():
	auto_weld = true
	weld_cos = 0.50

static func pc(hex:String)->Color:
	return mc(Color(hex), MAT_PAINT)

static func paint_col(col:Color)->Color:
	return mc(col, MAT_PAINT)

func _ensure_glass():
	if glass_part == null:
		var Kit = preload("res://tools/mesh_kit.gd")
		glass_part = Kit.new()
		glass_part.auto_weld = true
		glass_part.weld_cos = 0.5

func glass_quad(a:Vector3, b:Vector3, d:Vector3, e:Vector3, col:Color=C_GLASS):
	_ensure_glass()
	glass_part.quad(a, b, d, e, col)

func glass_tri(a:Vector3, b:Vector3, d:Vector3, col:Color=C_GLASS):
	_ensure_glass()
	glass_part.tri(a, b, d, col)

func glass_loft(rows:Array, col:Color=C_GLASS):
	_ensure_glass()
	glass_part.loft(rows, col, false, false, 0.4)

# Part-based wheel: lathed tire + concave alloy rim barrel + angled spokes + brake rotor + center cap + lug nuts.
# Stationary brake caliper sits OUTSIDE begin_wheel()/end_wheel() so the rotor spins behind it.
func wheel_assembly(x:float, y:float, z:float, r:float, tw:float, style:String="sport", rim_col:Color=C_SILVER, cal_col:Color=C_CAL_RED, segs:int=22):
	var side := 1.0 if x >= 0.0 else -1.0
	var a_rot := rot
	var a_org := origin
	# Orient local +Y outward along world X axis so rim dish & lug nuts always face out.
	origin = point(x, y, z)
	rot = rot * Basis(Vector3.BACK, -PI * 0.5 * side)
	var hw := tw * 0.5

	begin_wheel()
	# Tire rubber profile revolved cleanly around wheel axis (local Y).
	var tire_prof := [
		[r * 0.69, -hw * 0.90, C_RUBBER],
		[r * 0.78, -hw * 1.04, C_RUBBER],
		[r * 0.91, -hw * 0.98, C_RUBBER],
		[r * 0.975, -hw * 0.74, C_TREAD],
		[r * 1.00, -hw * 0.44, C_TREAD],
		[r * 1.00,  hw * 0.44, C_TREAD],
		[r * 0.975,  hw * 0.74, C_TREAD],
		[r * 0.91,  hw * 0.98, C_RUBBER],
		[r * 0.78,  hw * 1.04, C_RUBBER],
		[r * 0.69,  hw * 0.90, C_RUBBER],
	]
	lathe(tire_prof, segs, C_RUBBER, 0.52)

	# Concave alloy rim barrel with stepped outer lip and dark inner drum.
	var rim_r := r * 0.715
	var rim_prof := [
		[rim_r * 0.62, -hw * 0.78, C_TRIM],
		[rim_r * 0.88, -hw * 0.82, C_STEEL],
		[rim_r * 0.92,  hw * 0.62, C_STEEL],
		[rim_r * 1.01,  hw * 0.86, rim_col],
		[rim_r * 0.99,  hw * 0.96, rim_col],
		[rim_r * 0.91,  hw * 0.95, rim_col],
		[rim_r * 0.86,  hw * 0.78, rim_col.darkened(0.18)],
		[rim_r * 0.82, -hw * 0.76, C_TRIM],
	]
	lathe(rim_prof, segs, rim_col, 0.48)

	# Drilled brake rotor disc & central hat spinning inside rim behind spokes.
	var rot_r := r * 0.54
	var rot_y := hw * 0.16
	var rotor_prof := [
		[r * 0.16, rot_y - 0.015, C_STEEL],
		[r * 0.25, rot_y - 0.015, C_STEEL],
		[r * 0.27, rot_y - 0.008, C_ROTOR],
		[rot_r,    rot_y - 0.008, C_ROTOR],
		[rot_r,    rot_y + 0.012, C_ROTOR],
		[r * 0.27, rot_y + 0.012, C_ROTOR],
		[r * 0.24, rot_y + 0.045, C_STEEL],
		[r * 0.13, rot_y + 0.045, C_STEEL],
	]
	lathe(rotor_prof, 16, C_ROTOR, 0.42)

	# Multi-spoke concave alloy spokes angled outward from hub to rim lip.
	var spoke_count := 7
	var twin := false
	match style:
		"super": spoke_count = 5; twin = true
		"sport": spoke_count = 7; twin = false
		"exec", "suv", "utility": spoke_count = 10; twin = false
		"mesh": spoke_count = 10; twin = true
		_: spoke_count = 7
	var spoke_r := r * (0.040 if not twin else 0.028)
	var hub_y := hw * 0.48
	var lip_y := hw * 0.82
	for k in spoke_count:
		var ang := float(k) * TAU / float(spoke_count)
		var d1 := Vector3(sin(ang), 0.0, cos(ang))
		if twin:
			var perp := Vector3(cos(ang), 0.0, -sin(ang))
			for off_v in [-0.055, 0.055]:
				var off:float = off_v
				var p_in:Vector3 = d1 * (r * 0.17) + perp * (off * r * 0.45) + Vector3(0, hub_y, 0)
				var p_out:Vector3 = d1 * (rim_r * 0.90) + perp * (off * r * 1.15) + Vector3(0, lip_y, 0)
				cyl(p_in, p_out, spoke_r * 1.12, spoke_r * 0.86, rim_col, 6, true, true)
		else:
			var p_in := d1 * (r * 0.16) + Vector3(0, hub_y, 0)
			var p_out := d1 * (rim_r * 0.90) + Vector3(0, lip_y, 0)
			cyl(p_in, p_out, spoke_r * 1.18, spoke_r * 0.84, rim_col, 6, true, true)

	# Center hub boss + center cap + 5 lug nuts.
	cyl(Vector3(0, hub_y - 0.04, 0), Vector3(0, hub_y + 0.065, 0), r * 0.19, r * 0.16, rim_col.darkened(0.1), 12)
	cyl(Vector3(0, hub_y + 0.065, 0), Vector3(0, hub_y + 0.088, 0), r * 0.115, r * 0.105, cal_col if style == "super" else C_TRIM, 10)
	for l in 5:
		var lang := float(l) * TAU / 5.0
		var lp := Vector3(sin(lang) * r * 0.145, hub_y + 0.04, cos(lang) * r * 0.145)
		cyl(lp, lp + Vector3(0, 0.032, 0), r * 0.022, r * 0.022, C_SILVER, 6)
	end_wheel(y, z, x, r)

	# Stationary brake caliper sitting around the rear-upper edge of the rotor (does NOT spin!).
	if style != "utility_drum":
		var cal_ang := 0.55 if z < 0.0 else -0.55
		var cx := sin(cal_ang) * (rot_r * 0.88)
		var cz := cos(cal_ang) * (rot_r * 0.88)
		bevel_box(cx, rot_y + 0.015, cz, r * 0.18, 0.095, r * 0.25, 0.018, cal_col)

	rot = a_rot
	origin = a_org

# Thin spoked wheel for bikes, cycles, rickshaws & CNGs (lathed tire + rim + radial spokes + rotor + caliper).
func bike_wheel(x:float, y:float, z:float, r:float, tw:float, spoked:bool=false, rim_col:Color=C_SILVER, cal_col:Color=C_CAL_GOLD):
	var a_rot := rot
	var a_org := origin
	origin = point(x, y, z)
	rot = rot * Basis(Vector3.BACK, -PI * 0.5)
	var hw := tw * 0.5
	var segs := 22

	begin_wheel()
	var tire_prof := [
		[r * 0.72, -hw * 0.86, C_RUBBER],
		[r * 0.86, -hw * 1.00, C_RUBBER],
		[r * 0.96, -hw * 0.68, C_TREAD],
		[r * 1.00,  0.0,       C_TREAD],
		[r * 0.96,  hw * 0.68, C_TREAD],
		[r * 0.86,  hw * 1.00, C_RUBBER],
		[r * 0.72,  hw * 0.86, C_RUBBER],
	]
	lathe(tire_prof, segs, C_RUBBER, 0.55)
	var rim_r := r * 0.74
	var rim_prof := [
		[rim_r * 0.90, -hw * 0.80, rim_col],
		[rim_r * 1.01, -hw * 0.84, rim_col],
		[rim_r * 1.01,  hw * 0.84, rim_col],
		[rim_r * 0.90,  hw * 0.80, rim_col.darkened(0.15)],
		[rim_r * 0.84,  0.0,       C_TRIM],
		[rim_r * 0.90, -hw * 0.80, rim_col],
	]
	lathe(rim_prof, segs, rim_col, 0.45)

	if spoked:
		var count := 12
		for k in count:
			var ang := float(k) * TAU / float(count)
			var out_p := Vector3(sin(ang) * rim_r * 0.90, 0.0, cos(ang) * rim_r * 0.90)
			var flange := hw * 0.38 if (k % 2 == 0) else -hw * 0.38
			cyl(Vector3(0, flange, 0), out_p, maxf(0.0045, r * 0.013), maxf(0.004, r * 0.011), C_SILVER, 5, false, false)
	else:
		# 5 split alloy sport-bike spokes
		for k in 5:
			var ang := float(k) * TAU / 5.0
			var d := Vector3(sin(ang), 0.0, cos(ang))
			var perp := Vector3(cos(ang), 0.0, -sin(ang))
			for off in [-0.04, 0.04]:
				cyl(d * r * 0.14 + perp * off * r * 0.3, d * rim_r * 0.91 + perp * off * r * 1.1, r * 0.025, r * 0.019, rim_col, 6)

	# Central hub + brake disc rotor(s)
	cyl(Vector3(0, -hw * 0.72, 0), Vector3(0, hw * 0.72, 0), r * 0.14, r * 0.14, C_STEEL, 12)
	if r >= 0.28 and tw >= 0.06:
		var disc_y := hw * 0.68
		var disc_r := r * 0.44
		lathe([
			[r * 0.16, disc_y - 0.006, C_GOLD if not spoked else C_STEEL],
			[disc_r,   disc_y - 0.006, C_ROTOR],
			[disc_r,   disc_y + 0.008, C_ROTOR],
			[r * 0.16, disc_y + 0.008, C_GOLD if not spoked else C_STEEL],
		], 16, C_ROTOR, 0.4)
		end_wheel(y, z, x, r)
		# Stationary caliper
		bevel_box(-disc_r * 0.78, disc_y + 0.005, disc_r * 0.42, 0.065, 0.052, 0.088, 0.01, cal_col)
	else:
		end_wheel(y, z, x, r)

	rot = a_rot
	origin = a_org

# Dark recessed semicircular wheel-well liner drum + swept painted arch flare lip.
func wheel_well(s:float, z:float, r:float, tw:float, body_x:float, flare_col:Color, flare_r:float=0.032, wide_flare:bool=false):
	var arch_r := r + 0.055
	var x_out := s * (body_x + (0.045 if wide_flare else 0.010))
	var x_in := s * maxf(0.18, body_x - tw - 0.14)
	var segs := 14
	var outer_row := PackedVector3Array()
	var inner_row := PackedVector3Array()
	var lip_pts := []
	for i in segs + 1:
		var ang := PI * float(i) / float(segs)
		var py := r * 0.96 + sin(ang) * arch_r
		var pz := z + cos(ang) * arch_r
		outer_row.append(point(x_out, py, pz))
		inner_row.append(point(x_in, py, pz))
		lip_pts.append(Vector3(x_out + s * (0.012 if wide_flare else 0.004), py, pz))
	# Dark recessed semicircular liner drum (both inward and outward faces so zero gaps show from any angle).
	for i in segs:
		quad(inner_row[i], inner_row[i+1], outer_row[i+1], outer_row[i], C_LINER)
		quad(outer_row[i], outer_row[i+1], inner_row[i+1], inner_row[i], C_LINER)
	# Flat dark inner backing wall so you never see through the chassis behind the wheel.
	var back_c := point(x_in, r * 0.96, z)
	for i in segs:
		tri(back_c, inner_row[i+1], inner_row[i], C_LINER)
		tri(back_c, inner_row[i], inner_row[i+1], C_LINER)
	# Smooth circular fender arch lip wrapping the wheel opening.
	pipe(lip_pts, flare_r, flare_col, 8, false)

# Cross-section profile for car/sports bodies with wheel-arch clearance cutout at axle stations.
func car_section(z:float, w:float, bottom:float, h:float, roof:float, axles:Array, arch_r:float, wheel_cy:float)->PackedVector3Array:
	var b := bottom
	var arch_inset := 0.0
	for az in axles:
		var dz:float = absf(z - float(az))
		if dz < arch_r:
			var y_a := wheel_cy + sqrt(maxf(0.0, arch_r * arch_r - dz * dz))
			if y_a > b:
				b = y_a
				arch_inset = clampf((y_a - bottom) / maxf(0.08, arch_r), 0.0, 1.0)
	var low_w := w * (1.0 - 0.14 * arch_inset)
	var dd := maxf(0.06, h - bottom)
	var b_mid := bottom + dd * 0.44
	var b_sh := bottom + dd * 0.68
	var b_top := bottom + dd * 0.82
	var b_cr := bottom + dd * 0.928
	var y_l1 := maxf(b, bottom + dd * 0.065)
	var y_l2 := maxf(b, bottom + dd * 0.19)
	var rf := minf(roof, 0.895)
	var pts := [
		Vector2(-0.78 * low_w, b),
		Vector2( 0.78 * low_w, b),
		Vector2( 0.94 * low_w, y_l1),
		Vector2( 0.985 * lerpf(w, low_w, 0.65), y_l2),
		Vector2( 1.00 * lerpf(w, low_w, 0.25), maxf(b, b_mid)),
		Vector2( 0.996 * w, maxf(b + 0.01, b_sh)),
		Vector2( 0.972 * w, maxf(b + 0.02, b_top)),
		Vector2( 0.922 * w, maxf(b + 0.03, b_cr)),
		Vector2( rf * w, bottom + dd * 0.975),
		Vector2( rf * 0.62 * w, bottom + dd * 1.00),
		Vector2( 0.0, bottom + dd * 1.016),
		Vector2(-rf * 0.62 * w, bottom + dd * 1.00),
		Vector2(-rf * w, bottom + dd * 0.975),
		Vector2(-0.922 * w, maxf(b + 0.03, b_cr)),
		Vector2(-0.972 * w, maxf(b + 0.02, b_top)),
		Vector2(-0.996 * w, maxf(b + 0.01, b_sh)),
		Vector2(-1.00 * lerpf(w, low_w, 0.25), maxf(b, b_mid)),
		Vector2(-0.985 * lerpf(w, low_w, 0.65), y_l2),
		Vector2(-0.94 * low_w, y_l1),
	]
	var row := PackedVector3Array()
	for p in pts:
		row.append(point(p.x, p.y, z))
	return row

func _sample_ribs(ribs:Array, z:float)->Array:
	if z <= float(ribs[0][0]):
		return ribs[0]
	var last:int = ribs.size() - 1
	if z >= float(ribs[last][0]):
		return ribs[last]
	for k in last:
		var z0 := float(ribs[k][0])
		var z1 := float(ribs[k+1][0])
		if z >= z0 and z <= z1:
			var t := (z - z0) / maxf(0.0001, z1 - z0)
			return [
				z,
				lerpf(float(ribs[k][1]), float(ribs[k+1][1]), t),
				lerpf(float(ribs[k][2]), float(ribs[k+1][2]), t),
				lerpf(float(ribs[k][3]), float(ribs[k+1][3]), t),
				lerpf(float(ribs[k][4]), float(ribs[k+1][4]), t),
			]
	return ribs[last]

func car_hull(ribs:Array, col:Color, axles:Array=[], arch_r:float=0.41, wheel_cy:float=0.37):
	var z_list:Array = []
	for data in ribs:
		z_list.append(float(data[0]))
	if not axles.is_empty():
		var z_min := float(ribs[0][0])
		var z_max := float(ribs[ribs.size()-1][0])
		for az_v in axles:
			var az := float(az_v)
			for f in [-1.04, -0.96, -0.78, -0.50, -0.22, 0.0, 0.22, 0.50, 0.78, 0.96, 1.04]:
				var z:float = az + float(f) * arch_r
				if z > z_min + 0.01 and z < z_max - 0.01:
					z_list.append(z)
		z_list.sort()
	# Deduplicate very close Z stations
	var unique_z:Array = []
	for zv in z_list:
		var z := float(zv)
		if unique_z.is_empty() or absf(z - float(unique_z[unique_z.size()-1])) > 0.018:
			unique_z.append(z)
	var rows := []
	for zv in unique_z:
		var data := _sample_ribs(ribs, float(zv))
		rows.append(car_section(float(data[0]), float(data[1]), float(data[2]), float(data[3]), float(data[4]), axles, arch_r, wheel_cy))
	loft(rows, col, true, true, 0.56)

# Shared visible interior: floor, dashboard cowl, center console, steering wheel pipe torus, contoured seats.
func car_interior(z_dash:float, z_front_seat:float, z_rear_seat:float, half_w:float, floor_y:float, seat_col:Color, sport_mode:bool=false, has_rear:bool=true, rollbar:bool=false):
	var cabin_w := half_w * 1.62
	# Dark cabin floor pan & inner sill cards
	box(0, floor_y, (z_dash + (z_rear_seat if has_rear else z_front_seat + 0.25)) * 0.5, cabin_w, 0.07, absf((z_rear_seat if has_rear else z_front_seat + 0.35) - z_dash) + 0.35, C_TRIM)
	# Dashboard cowl + hooded gauge cluster + infotainment screen
	var dash_y := floor_y + 0.44
	bevel_box(0, dash_y, z_dash, cabin_w, 0.26, 0.38, 0.04, C_TRIM)
	bevel_box(-0.37, dash_y + 0.12, z_dash + 0.06, 0.42, 0.12, 0.24, 0.025, C_CARBON)
	box(0.0, dash_y + 0.09, z_dash + 0.175, 0.24, 0.12, 0.025, C_GLASS)
	# Center console tunnel + gear shifter
	var console_len := 1.15 if has_rear else 0.78
	bevel_box(0, floor_y + 0.19, z_dash + 0.54, 0.24, 0.28, console_len, 0.03, C_TRIM)
	cyl(Vector3(0, floor_y + 0.32, z_dash + 0.42), Vector3(0, floor_y + 0.48, z_dash + 0.46), 0.012, 0.010, C_SILVER, 8)
	bevel_box(0, floor_y + 0.50, z_dash + 0.465, 0.048, 0.052, 0.048, 0.016, C_CARBON)

	# Steering column + closed pipe torus steering wheel + 3 spokes
	var sw_c := Vector3(-0.37, dash_y + 0.10, z_dash + 0.26)
	cyl(Vector3(-0.37, dash_y + 0.02, z_dash + 0.04), sw_c, 0.032, 0.026, C_TRIM, 10)
	var sw_pts := []
	var sw_r := 0.165 if not sport_mode else 0.155
	for k in 18:
		var ang := TAU * float(k) / 18.0
		var lx := cos(ang) * sw_r
		var ly := sin(ang) * sw_r
		# Tilt steering wheel slightly back toward driver
		sw_pts.append(sw_c + Vector3(lx, ly * 0.92, -ly * 0.39))
	pipe(sw_pts, 0.018, seat_col if not sport_mode else C_CARBON, 8, true)
	for sp_ang in [PI, 0.0, -PI * 0.5]:
		var sp_end := sw_c + Vector3(cos(sp_ang) * sw_r, sin(sp_ang) * sw_r * 0.92, -sin(sp_ang) * sw_r * 0.39)
		cyl(sw_c, sp_end, 0.013, 0.011, C_SILVER, 6)

	# Contoured front seats (cushion, angled backrest, side bolsters, dual posts, headrest)
	for s in [-1.0, 1.0]:
		var sx:float = s * minf(0.39, half_w * 0.44)
		bevel_box(sx, floor_y + 0.14, z_front_seat - 0.10, 0.44, 0.12, 0.46, 0.035, seat_col)
		bevel_box(sx, floor_y + 0.44, z_front_seat + 0.12, 0.42, 0.50, 0.13, 0.035, seat_col)
		for bs in [-1.0, 1.0]:
			bevel_box(sx + bs * 0.20, floor_y + 0.42, z_front_seat + 0.06, 0.08, 0.42, 0.16, 0.025, seat_col.darkened(0.08))
		if not sport_mode:
			for px in [-0.055, 0.055]:
				cyl(Vector3(sx + px, floor_y + 0.67, z_front_seat + 0.12), Vector3(sx + px, floor_y + 0.76, z_front_seat + 0.12), 0.011, 0.011, C_SILVER, 6)
			bevel_box(sx, floor_y + 0.80, z_front_seat + 0.12, 0.22, 0.15, 0.10, 0.03, seat_col)
		else:
			bevel_box(sx, floor_y + 0.75, z_front_seat + 0.12, 0.21, 0.17, 0.11, 0.035, seat_col.lightened(0.06))

	# Rear contoured bench seat + headrests
	if has_rear:
		bevel_box(0, floor_y + 0.16, z_rear_seat - 0.10, cabin_w * 0.86, 0.13, 0.44, 0.035, seat_col)
		bevel_box(0, floor_y + 0.42, z_rear_seat + 0.14, cabin_w * 0.84, 0.44, 0.13, 0.035, seat_col)
		for s in [-1.0, 1.0]:
			bevel_box(s * half_w * 0.42, floor_y + 0.70, z_rear_seat + 0.15, 0.22, 0.14, 0.095, 0.03, seat_col)

	# Sport tubular rollbar hoop behind seats
	if rollbar:
		var rx := half_w * 0.56
		var rz := z_front_seat + 0.34
		pipe([
			Vector3(-rx, floor_y + 0.05, rz),
			Vector3(-rx * 0.96, floor_y + 0.66, rz + 0.04),
			Vector3(-rx * 0.65, floor_y + 0.78, rz + 0.05),
			Vector3( rx * 0.65, floor_y + 0.78, rz + 0.05),
			Vector3( rx * 0.96, floor_y + 0.66, rz + 0.04),
			Vector3( rx, floor_y + 0.05, rz),
		], 0.022, C_GUNMETAL, 8, false)

# Coupes & Sedans: car0, car1, car2, car3, and Phase K metro_exec
func coupe(paint_c:Color, full:bool, exec_mode:bool=false, variant_idx:int=0):
	var paint := paint_col(paint_c)
	var top := 1.44 if exec_mode else (1.425 if full else 1.47)
	var len_scale := 1.03 if exec_mode else 1.0
	var hw := 1.015 if exec_mode else 0.995
	var seat_c := C_TAN_L if (exec_mode or variant_idx == 2) else C_LEATHER
	var rim_c := C_SILVER if (exec_mode or variant_idx != 3) else C_GUNMETAL
	var cal_c := C_CAL_RED if (full or variant_idx == 3) else (C_CAL_GOLD if exec_mode else C_CAL_BLUE)
	var axles := [-1.41 * len_scale, 1.39 * len_scale]
	var wr := 0.375

	# Sculpted lower body hull with genuine wheel-arch cutouts
	car_hull([
		[-2.28 * len_scale, 0.58, 0.23, 0.58, 0.82],
		[-2.23 * len_scale, 0.82, 0.19, 0.67, 0.84],
		[-2.10 * len_scale, 0.93, 0.18, 0.75, 0.84],
		[-1.80 * len_scale, hw * 0.99, 0.175, 0.825, 0.82],
		[-1.41 * len_scale, hw * 1.01, 0.17, 0.875, 0.85],
		[-1.15 * len_scale, hw * 0.99, 0.165, 0.885, 0.83],
		[-0.86 * len_scale, hw * 0.98, 0.168, 0.895, 0.85],
		[ 0.26 * len_scale, hw * 0.97, 0.165, 0.902, 0.86],
		[ 0.98 * len_scale, hw * 0.99, 0.175, 0.930, 0.86],
		[ 1.39 * len_scale, hw * 1.01, 0.185, 0.970, 0.84],
		[ 1.84 * len_scale, hw * 0.98, 0.21, 0.945, 0.86],
		[ 2.11 * len_scale, 0.925, 0.24, 0.89, 0.81],
		[ 2.22 * len_scale, 0.82, 0.31, 0.855, 0.78],
		[ 2.25 * len_scale, 0.64, 0.39, 0.802, 0.80],
	], paint, axles, wr + 0.055, wr)

	# Hood power bulge & crisp character creases
	bevel_box(0, 0.865, -1.58 * len_scale, 0.72 if exec_mode else 0.62, 0.045, 1.02 * len_scale, 0.02, paint.lightened(0.02))
	for s in [-1.0, 1.0]:
		cyl(Vector3(s * 0.48, 0.86, -1.16 * len_scale), Vector3(s * 0.36, 0.76, -2.06 * len_scale), 0.018, 0.012, paint.lightened(0.04), 6)

	# Sculpted roof panel (panoramic dark glass roof on executive edition!)
	var roof_c := C_GLASS if exec_mode else paint
	car_hull([
		[-0.47 * len_scale, 0.60, top - 0.095, top - 0.048, 0.926],
		[-0.26 * len_scale, 0.68, top - 0.090, top - 0.010, 0.936],
		[ 0.24 * len_scale, 0.73, top - 0.068, top,         0.895],
		[ 0.65 * len_scale, 0.70, top - 0.085, top - 0.018, 0.950],
		[ 0.92 * len_scale, 0.63, top - 0.130, top - 0.082, 0.960],
	], roof_c)
	if exec_mode:
		for s in [-1.0, 1.0]:
			pipe([Vector3(s * 0.62, top - 0.05, -0.45 * len_scale), Vector3(s * 0.68, top - 0.02, 0.24 * len_scale), Vector3(s * 0.64, top - 0.08, 0.88 * len_scale)], 0.032, paint, 8)

	# Visible interior behind translucent front/rear glass_part!
	car_interior(-0.76 * len_scale, 0.22 * len_scale, 1.06 * len_scale, hw * 0.96, 0.42, seat_c, false, true, false)
	# Translucent windshield & rear glass panes
	glass_quad(Vector3(0.84, 0.848, -1.19 * len_scale), Vector3(-0.84, 0.848, -1.19 * len_scale), Vector3(-0.625, top - 0.055, -0.44 * len_scale), Vector3(0.625, top - 0.055, -0.44 * len_scale))
	glass_quad(Vector3(-0.84, 0.916, 1.66 * len_scale), Vector3(0.84, 0.916, 1.66 * len_scale), Vector3(0.618, top - 0.095, 0.88 * len_scale), Vector3(-0.618, top - 0.095, 0.88 * len_scale))
	# Windshield wipers
	for wx in [-0.32, 0.18]:
		cyl(Vector3(wx, 0.855, -1.20 * len_scale), Vector3(wx + 0.34, 0.89, -1.10 * len_scale), 0.011, 0.008, C_TRIM, 6)

	# Molded front splitter, recessed slatted grille, fog-light pods, rear diffuser & lip spoiler
	bevel_box(0, 0.195, -2.23 * len_scale, 1.56 if exec_mode else 1.48, 0.055, 0.22, 0.018, C_TRIM)
	bevel_box(0, 0.40, -2.265 * len_scale, 1.12, 0.24, 0.07, 0.018, C_LINER)
	for k in 5:
		var slat_col := C_SILVER if (exec_mode or k == 2) else C_TRIM
		box(0, 0.305 + 0.048 * k, -2.295 * len_scale, 1.06 - k * 0.045, 0.022, 0.032, slat_col)
	bevel_box(0, 0.245, 2.20 * len_scale, 1.58, 0.11, 0.18, 0.025, C_TRIM)
	for dx in [-0.42, -0.14, 0.14, 0.42]:
		box(dx, 0.225, 2.27 * len_scale, 0.024, 0.09, 0.05, C_CARBON)
	# Subtle ducktail / trunk lip spoiler on executive & sport coupe
	if exec_mode or full or variant_idx == 3:
		bevel_box(0, 0.86, 2.17 * len_scale, 1.38 if exec_mode else 1.44, 0.05, 0.16, 0.016, paint if exec_mode else C_CARBON)

	for side in [-1.0, 1.0]:
		var s:float = side
		for z in axles:
			wheel_assembly(s * (hw - 0.04), wr, z, wr, 0.245 if exec_mode else 0.235, "exec" if exec_mode else "sport", rim_c, cal_c)
			wheel_well(s, z, wr, 0.245 if exec_mode else 0.235, hw - 0.01, paint, 0.028, false)
		# Cylindrical A/B/C pillars + chrome/satin window beltline
		cyl(Vector3(s * 0.865, 0.818, -1.19 * len_scale), Vector3(s * 0.628, top - 0.041, -0.434 * len_scale), 0.036, 0.032, paint, 10)
		cyl(Vector3(s * 0.848, 0.901, 1.657 * len_scale), Vector3(s * 0.623, top - 0.114, 0.887 * len_scale), 0.068, 0.058, paint, 10)
		cyl(Vector3(s * 0.854, 0.856, 0.293 * len_scale), Vector3(s * 0.690, top - 0.055, 0.275 * len_scale), 0.034, 0.030, C_TRIM, 8)
		pipe([Vector3(s * 0.858, 0.86, -1.14 * len_scale), Vector3(s * 0.852, 0.895, 0.28 * len_scale), Vector3(s * 0.846, 0.926, 1.48 * len_scale)], 0.015, C_SILVER if exec_mode else C_TRIM, 6)
		# Side skirt molding & crisp door shut-lines
		bevel_box(s * (hw - 0.02), 0.215, 0.0, 0.075, 0.075, 1.98 * len_scale, 0.018, paint if exec_mode else C_TRIM)
		if exec_mode:
			box(s * (hw + 0.004), 0.44, 0.0, 0.014, 0.022, 1.92 * len_scale, C_SILVER)
		for sz in [-0.90 * len_scale, 0.29 * len_scale]:
			box(s * (hw - 0.005), 0.56, sz, 0.016, 0.56, 0.012, C_SHUT)
		# Exterior door handles
		for hz in [0.16 * len_scale, 0.92 * len_scale]:
			bevel_box(s * (hw - 0.005), 0.72, hz, 0.042, 0.034, 0.14, 0.01, C_SILVER if exec_mode else paint.lightened(0.08))
		# Sculpted wing mirror housing + stem + mirror glass
		cyl(Vector3(s * 0.88, 0.89, -0.72 * len_scale), Vector3(s * 1.00, 0.955, -0.64 * len_scale), 0.022, 0.018, C_TRIM, 8)
		bevel_box(s * 1.035, 0.962, -0.648 * len_scale, 0.165, 0.095, 0.125, 0.03, paint)
		box(s * 1.035, 0.962, -0.583 * len_scale, 0.125, 0.068, 0.014, C_SILVER)
		# Recessed headlight housings with LED DRL bar + fog-light pod
		var hl_pts := []
		var drl_pts := []
		for j in 7:
			var a := float(j) / 6.0
			hl_pts.append(Vector3((0.49 + 0.40 * a) * s, 0.585 + 0.10 * a * a, (-2.26 + 0.20 * pow(a, 2.7)) * len_scale))
			drl_pts.append(Vector3((0.49 + 0.40 * a) * s, 0.61 + 0.10 * a * a, (-2.295 + 0.20 * pow(a, 2.7)) * len_scale))
		pipe(hl_pts, 0.046, C_TRIM, 8)
		pipe(drl_pts, 0.014, C_DRL, 6)
		cyl(Vector3(0.62 * s, 0.58, -2.23 * len_scale), Vector3(0.62 * s, 0.58, -2.30 * len_scale), 0.046, 0.042, C_HEAD, 10)
		cyl(Vector3(0.75 * s, 0.30, -2.18 * len_scale), Vector3(0.75 * s, 0.30, -2.25 * len_scale), 0.046, 0.038, C_HEAD, 10)
		# Taillight lightbar clusters
		var tl_pts := []
		for j in 7:
			var a := float(j) / 6.0
			tl_pts.append(Vector3((0.36 + 0.52 * a) * s, 0.70 + 0.068 * a, (2.23 - 0.088 * a * a) * len_scale))
		pipe(tl_pts, 0.038, C_TAIL, 8)
		# Exhaust tips (quad on executive!)
		var ex_offsets := [0.58, 0.73] if exec_mode else [0.68]
		for ex in ex_offsets:
			cyl(Vector3(ex * s, 0.265, 2.12 * len_scale), Vector3(ex * s, 0.265, 2.29 * len_scale), 0.044, 0.044, C_SILVER, 12, false, true)
			cyl(Vector3(ex * s, 0.265, 2.26 * len_scale), Vector3(ex * s, 0.265, 2.296 * len_scale), 0.034, 0.034, C_LINER, 10, false, true)

	bevel_box(0, 0.56, 2.255 * len_scale, 0.514, 0.168, 0.038, 0.008, C_PLATE)
	signboard(0, 0.558, 2.280 * len_scale, "ঢাকা  ০৮" if exec_mode else "ঢাকা  ০৭", 0.105, "142327", true)

# Supercars & GTs:
# 0=storm (Vortex GT), 1=rosso (Fiamma V8), 2=eclipse (Eclipse X),
# 3=solaris (Solaris Apex), 4=mirpur_gtr (Mirpur GT-R), 5=bengal_legacy (Bengal Legacy)
func sports(i:int):
	var paints := ["ffbf13", "df1836", "154987", "eaedf2", "3a404a", "0f5e4d"]
	var trims  := [C_CARBON, C_CARBON, mc(Color("26d8fa"), MAT_METAL), C_CARBON, mc(Color("d6202e"), MAT_METAL), C_GOLD]
	var rims   := [C_GUNMETAL, C_SILVER, C_GUNMETAL, C_CARBON, C_GUNMETAL, C_BRONZE]
	var cals   := [C_CAL_RED, C_CAL_GOLD, C_CAL_BLUE, C_CAL_GOLD, C_CAL_RED, C_CAL_GOLD]
	var paint := pc(paints[i])
	var trim:Color = trims[i]
	var rim_c:Color = rims[i]
	var cal_c:Color = cals[i]
	var axles := [-1.46, 1.44]
	var wr := 0.365
	var wide := i in [2, 4, 5]
	var hw := 1.07 if wide else 1.03

	# Sculpted low-slung wedge body with recessed wheel-well arch cutouts
	car_hull([
		[-2.30, 0.80, 0.15, 0.43, 0.93],
		[-2.03, 1.00, 0.135, 0.625, 0.92],
		[-1.46, hw,   0.14, 0.81, 0.89],
		[-0.81, 0.95, 0.148, 0.795, 0.92],
		[ 0.66, 1.00, 0.14, 0.828, 0.94],
		[ 1.44, hw * 1.02, 0.165, 0.915, 0.91],
		[ 2.12, 1.00, 0.21, 0.81, 0.91],
		[ 2.28, 0.92, 0.29, 0.76, 0.88],
	], paint, axles, wr + 0.055, wr)

	# Sculpted roof canopy shell (dark carbon on Eclipse/Solaris/GT-R!)
	var roof_c := C_CARBON if i in [2, 3, 4] else paint
	car_hull([
		[-0.32, 0.64, 1.205, 1.235, 0.98],
		[ 0.10, 0.695, 1.230, 1.283, 0.97],
		[ 0.61, 0.688, 1.215, 1.252, 0.98],
		[ 1.48, 0.79, 0.90, 0.95, 0.96],
	], roof_c)

	# Twin aerodynamic roll-hoop humps on Bengal Legacy
	if i == 5:
		for s in [-1.0, 1.0]:
			bevel_box(s * 0.34, 1.07, 1.12, 0.28, 0.16, 0.62, 0.06, paint)
			box(s * 0.34, 1.155, 1.12, 0.05, 0.02, 0.56, C_GOLD)

	# Vented hood extractor for Solaris Apex & Mirpur GT-R
	if i in [3, 4]:
		bevel_box(0, 0.795, -1.48, 0.76, 0.035, 0.62, 0.015, C_CARBON)
		for k in 3:
			box(0, 0.812, -1.68 + k * 0.16, 0.62, 0.022, 0.05, C_LINER)

	# Visible cockpit interior + translucent curved greenhouse glass!
	car_interior(-0.78, 0.24, 0.95, 0.88, 0.28, C_TAN_L if i == 5 else C_LEATHER, true, false, i in [0, 3, 4, 5])
	glass_quad(Vector3(0.80, 0.80, -1.21), Vector3(-0.80, 0.80, -1.21), Vector3(-0.62, 1.21, -0.32), Vector3(0.62, 1.21, -0.32))
	glass_quad(Vector3(-0.78, 0.91, 1.54), Vector3(0.78, 0.91, 1.54), Vector3(0.62, 1.215, 0.61), Vector3(-0.62, 1.215, 0.61))

	# Front splitter, lower intake & intercooler fins (GT-R!), rear diffuser
	bevel_box(0, 0.155, -2.18, 1.98 if i in [3, 4] else 1.92, 0.055, 0.34, 0.015, C_CARBON)
	bevel_box(0, 0.285, -2.28, 0.82, 0.18, 0.075, 0.015, C_LINER)
	if i == 4:
		# Exposed front intercooler fins behind GT-R bumper
		for k in 5:
			box(0, 0.215 + k * 0.032, -2.295, 0.72, 0.016, 0.04, C_SILVER)
	bevel_box(0, 0.245, 2.15, 1.88, 0.13, 0.30, 0.02, C_CARBON)
	for dx in [-0.58, -0.38, -0.18, 0.18, 0.38, 0.58]:
		box(dx, 0.23, 2.27, 0.024, 0.15, 0.10, trim)
	bevel_box(0, 0.66, 2.265, 1.84, 0.20, 0.07, 0.02, C_CARBON)

	for s in [-1.0, 1.0]:
		for z in axles:
			wheel_assembly(s * (hw - 0.06), wr, z, wr, 0.26 if wide else 0.245, "super", rim_c, cal_c)
			wheel_well(s, z, wr, 0.26 if wide else 0.245, hw - 0.02, trim if i == 2 else paint, 0.034, wide)
		# Sleek cylindrical A/C pillars + roof edge rail
		cyl(Vector3(0.81 * s, 0.80, -1.20), Vector3(0.645 * s, 1.225, -0.31), 0.028, 0.025, paint, 10)
		cyl(Vector3(0.71 * s, 1.225, 0.54), Vector3(0.88 * s, 0.86, 1.56), 0.056, 0.048, roof_c, 10)
		pipe([Vector3(0.645 * s, 1.225, -0.31), Vector3(0.695 * s, 1.245, 0.12), Vector3(0.71 * s, 1.225, 0.54)], 0.022, roof_c, 8)
		# Aero wing mirrors
		cyl(Vector3(0.86 * s, 0.88, -0.72), Vector3(0.99 * s, 0.96, -0.64), 0.018, 0.015, C_CARBON, 8)
		bevel_box(1.01 * s, 0.97, -0.64, 0.18, 0.075, 0.14, 0.026, C_CARBON if i == 3 else paint)
		box(1.01 * s, 0.97, -0.568, 0.14, 0.052, 0.012, C_SILVER)
		# Side skirts & flush intake scoop blades
		bevel_box(0.975 * s, 0.18, 0.04, 0.09, 0.08, 1.98, 0.02, trim)
		pipe([Vector3(0.955 * s, 0.28, 0.44), Vector3(0.978 * s, 0.48, 0.62), Vector3(0.985 * s, 0.66, 0.80)], 0.028, trim, 8)
		for j in 4:
			box(0.980 * s, 0.31 + j * 0.098, 0.762, 0.036, 0.074, 0.42 - j * 0.068, C_LINER)
		# Front canards on Solaris & GT-R
		if i in [3, 4]:
			bevel_box(1.02 * s, 0.30, -2.02, 0.14, 0.022, 0.28, 0.008, trim)
		# Recessed projector headlight pods + DRL blade seated flush in nose
		bevel_box(0.64 * s, 0.415, -2.14, 0.48, 0.115, 0.18, 0.02, C_LINER)
		pipe([Vector3(0.42 * s, 0.435, -2.235), Vector3(0.84 * s, 0.475, -2.19)], 0.016, C_DRL, 8)
		var proj_xs := [0.54, 0.72] if i == 3 else [0.64]
		for px in proj_xs:
			cyl(Vector3(px * s, 0.42, -2.15), Vector3(px * s, 0.42, -2.245), 0.038, 0.034, C_HEAD, 10)
		# Lower intake ducts
		bevel_box(0.65 * s, 0.28, -2.25, 0.42, 0.15, 0.07, 0.012, C_LINER)
		# Rear taillight styles
		if i in [1, 4]:
			# Classic quad round afterburner taillights (Fiamma V8 & Mirpur GT-R)
			for j in 2:
				cyl(Vector3(s * (0.55 + j * 0.19), 0.665, 2.26), Vector3(s * (0.55 + j * 0.19), 0.665, 2.315), 0.068, 0.064, C_TAIL, 14)
		# Exhausts
		if i == 3:
			# Solaris central triple exhaust added outside loop
			pass
		elif i == 4:
			# GT-R twin titanium cannon tips
			for ex in [0.58, 0.76]:
				cyl(Vector3(ex * s, 0.30, 2.10), Vector3(ex * s, 0.30, 2.34), 0.056, 0.056, C_TITANIUM, 12, false, true)
				cyl(Vector3(ex * s, 0.30, 2.30), Vector3(ex * s, 0.30, 2.346), 0.044, 0.044, C_LINER, 10, false, true)
		else:
			cyl(Vector3(0.70 * s, 0.33, 2.12), Vector3(0.70 * s, 0.33, 2.32), 0.068, 0.062, C_SILVER, 12, false, true)
			cyl(Vector3(0.70 * s, 0.33, 2.29), Vector3(0.70 * s, 0.33, 2.326), 0.052, 0.052, C_LINER, 10, false, true)

	if i == 3:
		for ex in [-0.14, 0.0, 0.14]:
			cyl(Vector3(ex, 0.31, 2.12), Vector3(ex, 0.31, 2.33), 0.048, 0.048, C_TITANIUM, 12, false, true)
			cyl(Vector3(ex, 0.31, 2.29), Vector3(ex, 0.31, 2.336), 0.036, 0.036, C_LINER, 10, false, true)

	if i not in [1, 4]:
		bevel_box(0, 0.68, 2.305, 1.80, 0.048, 0.035, 0.01, C_TAIL)

	# Rear aero wings tailored per vehicle
	if i == 0:
		# Vortex GT swan-neck wing
		for s in [-1.0, 1.0]:
			bevel_box(0.72 * s, 0.94, 1.98, 0.055, 0.38, 0.14, 0.014, C_CARBON)
			bevel_box(1.02 * s, 1.11, 1.98, 0.025, 0.18, 0.32, 0.008, C_CARBON)
		bevel_box(0, 1.12, 1.98, 2.04, 0.052, 0.28, 0.016, C_CARBON)
	elif i == 3:
		# Solaris Apex twin-plane hypercar wing
		for s in [-1.0, 1.0]:
			cyl(Vector3(0.66 * s, 0.80, 1.94), Vector3(0.66 * s, 1.16, 2.02), 0.028, 0.024, C_CARBON, 8)
			bevel_box(1.06 * s, 1.18, 2.02, 0.026, 0.26, 0.34, 0.008, C_CARBON)
		bevel_box(0, 1.14, 2.00, 2.12, 0.042, 0.26, 0.014, C_CARBON)
		bevel_box(0, 1.25, 2.08, 2.12, 0.034, 0.14, 0.012, paint)
	elif i == 4:
		# Mirpur GT-R tall tuner wing with crimson endplates
		for s in [-1.0, 1.0]:
			bevel_box(0.62 * s, 1.00, 2.02, 0.048, 0.44, 0.15, 0.012, C_CARBON)
			bevel_box(1.04 * s, 1.20, 2.05, 0.028, 0.24, 0.32, 0.008, trim)
		bevel_box(0, 1.20, 2.04, 2.08, 0.048, 0.28, 0.015, C_CARBON)
	elif i == 5:
		# Bengal Legacy split heritage GT spoiler with gold trim
		for s in [-1.0, 1.0]:
			bevel_box(0.68 * s, 0.90, 2.04, 0.62, 0.045, 0.24, 0.014, C_CARBON)
			cyl(Vector3(0.56 * s, 0.78, 2.00), Vector3(0.56 * s, 0.90, 2.04), 0.026, 0.024, C_GOLD, 8)
		box(0, 0.925, 2.14, 1.98, 0.02, 0.03, C_GOLD)

	# Engine bay louvers
	for k in 6:
		box(0, 0.94, 1.53 + k * 0.074, 0.96, 0.044, 0.048, C_LINER)

	bevel_box(0, 0.456, 2.288, 0.482, 0.158, 0.028, 0.008, C_PLATE)
	var plate_txts := ["RAN  07", "F  19", "UL  03", "SOL  01", "MPR  99", "BNG  71"]
	signboard(0, 0.455, 2.309, plate_txts[i], 0.115, "0b1f32")

# Motorcycles: blue, ninja, classic, bike, and Phase K thunder650 (zero blob()!)
func bike(style:String="bike"):
	var paint_map := {"blue":"1564dc","ninja":"5ea81e","classic":"781f32","bike":"0aa4b3","thunder650":"9e2e20"}
	var paint := pc(paint_map[style])
	var fork_col := C_GOLD if style in ["blue","ninja","thunder650"] else C_SILVER
	var frame_col := C_COPPER if style == "thunder650" else (C_SILVER if style == "classic" else C_STEEL)
	var rim_col := C_BRONZE if style == "thunder650" else (C_GOLD if style == "blue" else (C_SILVER if style == "classic" else C_GUNMETAL))
	var cal_col := C_CAL_RED if style in ["ninja","thunder650"] else C_CAL_GOLD
	var is_spoked := style == "classic"
	var rear_w := 0.185 if style == "thunder650" else 0.155

	# Front & rear wheels with lathed tires, disc rotors & stationary calipers
	bike_wheel(0, 0.34, -0.75, 0.34, 0.125, is_spoked, rim_col, cal_col)
	bike_wheel(0, 0.34,  0.73, 0.34, rear_w, is_spoked, rim_col, cal_col)

	for s in [-1.0, 1.0]:
		# Inverted telescopic front forks (upper thick gold tube + lower chrome stanchion + axle clamp)
		cyl(Vector3(0.115 * s, 0.62, -0.635), Vector3(0.105 * s, 1.15, -0.47), 0.036, 0.042, fork_col, 12)
		cyl(Vector3(0.122 * s, 0.33, -0.75),  Vector3(0.115 * s, 0.64, -0.63), 0.028, 0.028, C_SILVER, 12)
		bevel_box(0.122 * s, 0.34, -0.75, 0.042, 0.068, 0.072, 0.012, C_STEEL)
		# Curved cast swingarm
		pipe([Vector3(0.125 * s, 0.33, 0.73), Vector3(0.140 * s, 0.38, 0.38), Vector3(0.128 * s, 0.44, 0.04)], 0.036, C_STEEL, 8, false, 0.044)
		# Trellis/tubular main frame rails
		pipe([Vector3(0.11 * s, 1.02, -0.45), Vector3(0.175 * s, 0.76, -0.14), Vector3(0.14 * s, 0.46, 0.04)], 0.022, frame_col, 8)
		pipe([Vector3(0.11 * s, 0.90, -0.42), Vector3(0.165 * s, 0.66, -0.06), Vector3(0.14 * s, 0.46, 0.04)], 0.018, frame_col, 8)
		# Subframe rails
		cyl(Vector3(0.125 * s, 0.56, 0.14), Vector3(0.118 * s, 0.86, 0.62), 0.016, 0.014, frame_col, 8)
		# Exhaust header pipes sweeping from engine cylinders down and back
		if style == "classic":
			pipe([Vector3(0.12 * s, 0.52, -0.26), Vector3(0.16 * s, 0.28, -0.18), Vector3(0.19 * s, 0.27, 0.24), Vector3(0.20 * s, 0.31, 0.86)], 0.024, C_SILVER, 10, false, 0.042)
		elif style == "thunder650":
			pipe([Vector3(0.12 * s, 0.50, -0.28), Vector3(0.16 * s, 0.26, -0.16), Vector3(0.20 * s, 0.34, 0.28), Vector3(0.23 * s, 0.54, 0.84)], 0.028, C_TITANIUM, 10, false, 0.056)
			cyl(Vector3(0.22 * s, 0.42, 0.34), Vector3(0.24 * s, 0.66, 0.80), 0.040, 0.048, C_CARBON, 10)
		elif s > 0.0 or style == "blue":
			pipe([Vector3(0.11 * s, 0.50, -0.28), Vector3(0.15 * s, 0.25, -0.12), Vector3(0.19 * s, 0.36, 0.28)], 0.025, C_TITANIUM, 10)
			cyl(Vector3(0.19 * s, 0.36, 0.28), Vector3(0.225 * s, 0.59, 0.86), 0.052, 0.062, C_CARBON if style == "ninja" else C_SILVER, 12)
			cyl(Vector3(0.225 * s, 0.59, 0.86), Vector3(0.232 * s, 0.62, 0.90), 0.042, 0.036, C_LINER, 10)

		# Handlebar grips, levers, stalks & mirrors
		cyl(Vector3(0.15 * s, 1.155, -0.45), Vector3(0.36 * s, 1.145, -0.405), 0.015, 0.015, C_SILVER, 8)
		cyl(Vector3(0.26 * s, 1.150, -0.425), Vector3(0.41 * s, 1.142, -0.392), 0.022, 0.022, C_RUBBER, 10)
		cyl(Vector3(0.27 * s, 1.145, -0.47), Vector3(0.38 * s, 1.140, -0.48), 0.008, 0.006, C_SILVER, 6)
		if style == "thunder650":
			# Bar-end round cafe mirrors
			cyl(Vector3(0.41 * s, 1.142, -0.392), Vector3(0.45 * s, 1.24, -0.392), 0.010, 0.010, C_TRIM, 6)
			cyl(Vector3(0.45 * s, 1.27, -0.398), Vector3(0.45 * s, 1.27, -0.376), 0.046, 0.046, C_SILVER, 12)
		else:
			pipe([Vector3(0.24 * s, 1.15, -0.44), Vector3(0.34 * s, 1.28, -0.46), Vector3(0.38 * s, 1.32, -0.46)], 0.010, C_TRIM, 6)
			bevel_box(0.40 * s, 1.325, -0.46, 0.115, 0.056, 0.036, 0.016, C_TRIM)
		# Footpegs & rear turn signals
		cyl(Vector3(0.16 * s, 0.41, 0.10), Vector3(0.27 * s, 0.41, 0.10), 0.014, 0.014, C_SILVER, 8)
		bevel_box(0.16 * s, 0.90, 0.77, 0.068, 0.038, 0.088, 0.012, C_AMBER)
		# Rear fender hugger/front mudguard stays tucked tightly under fender
		var arc_pts := []
		for k in 7:
			var a := 0.90 + float(k) * 0.135
			arc_pts.append(Vector3(0.088 * s, 0.34 + 0.358 * sin(a), -0.75 + 0.358 * cos(a)))
		pipe(arc_pts, 0.012, paint, 6)

	# Triple clamps & steering stem
	bevel_box(0, 1.12, -0.48, 0.28, 0.034, 0.11, 0.012, C_STEEL)
	bevel_box(0, 0.90, -0.54, 0.27, 0.036, 0.11, 0.012, C_STEEL)

	# Rear coilover shock + coiled pipe spring (center monoshock!)
	cyl(Vector3(0, 0.39, 0.42), Vector3(0, 0.70, 0.20), 0.024, 0.024, C_SILVER, 10)
	var spring_pts := []
	for k in 28:
		var t := float(k) / 27.0
		var ang := t * TAU * 5.0
		var base_p := Vector3(0, 0.43, 0.39).lerp(Vector3(0, 0.66, 0.23), t)
		spring_pts.append(base_p + Vector3(cos(ang) * 0.038, 0.0, sin(ang) * 0.038))
	pipe(spring_pts, 0.0085, C_CAL_RED, 6)

	# Finned engine block + radiator core + oil pan (NO blob()!)
	bevel_box(0, 0.48, -0.06, 0.28, 0.26, 0.36, 0.04, C_TRIM)
	bevel_box(0, 0.60, -0.22, 0.32, 0.22, 0.18, 0.03, C_STEEL)
	for j in 5:
		box(0, 0.47 + 0.048 * j, -0.14, 0.34, 0.014, 0.20, C_SILVER)
	bevel_box(0, 0.57, -0.37, 0.30, 0.22, 0.055, 0.012, C_GUNMETAL) # radiator
	# Chain guard
	bevel_box(-0.145, 0.41, 0.40, 0.026, 0.068, 0.64, 0.008, C_CARBON)

	# Sculpted swept lofted fuel tank (NO blob()!)
	var tank_rows := []
	var tank_spec := [
		[-0.45, 0.085, 0.85, 0.99],
		[-0.32, 0.155, 0.78, 1.07],
		[-0.16, 0.195 if style != "classic" else 0.215, 0.74, 1.085],
		[ 0.00, 0.165, 0.76, 1.00],
		[ 0.11, 0.115, 0.77, 0.88],
	]
	for ts in tank_spec:
		var z := float(ts[0]); var w := float(ts[1]); var b := float(ts[2]); var tp := float(ts[3])
		var row := PackedVector3Array()
		for ang_i in 10:
			var ang := TAU * float(ang_i) / 10.0
			row.append(point(sin(ang) * w, (b + tp) * 0.5 + cos(ang) * (tp - b) * 0.5, z))
		tank_rows.append(row)
	loft(tank_rows, paint, true, true, 0.42)
	# Tank fuel cap
	cyl(Vector3(0, 1.06, -0.22), Vector3(0, 1.082, -0.22), 0.042, 0.040, C_SILVER, 12)

	# Sculpted stepped seat (rider + pillion) & sleek tail cowl
	var seat_rows := []
	for ss in [[0.06, 0.11, 0.78, 0.86], [0.24, 0.135, 0.78, 0.87], [0.40, 0.125, 0.82, 0.94], [0.62, 0.11, 0.85, 0.96], [0.76, 0.075, 0.87, 0.94]]:
		var z := float(ss[0]); var w := float(ss[1]); var b := float(ss[2]); var tp := float(ss[3])
		var row := PackedVector3Array()
		for ang_i in 8:
			var ang := TAU * float(ang_i) / 8.0
			row.append(point(sin(ang) * w, (b + tp) * 0.5 + cos(ang) * (tp - b) * 0.5, z))
		seat_rows.append(row)
	loft(seat_rows, C_SADDLE if style == "classic" else C_LEATHER, true, true, 0.45)

	# Tail fender, ruby taillight & license plate
	bevel_box(0, 0.89, 0.82, 0.18, 0.062, 0.12, 0.015, C_TAIL)
	bevel_box(0, 0.72, 0.87, 0.24, 0.15, 0.025, 0.006, C_PLATE)

	# Front mudguard curved shell
	bevel_box(0, 0.695, -0.75, 0.16, 0.045, 0.44, 0.02, paint)

	# Digital gauge cluster
	bevel_box(0, 1.185, -0.57, 0.18, 0.075, 0.09, 0.02, C_TRIM)
	box(0, 1.195, -0.522, 0.13, 0.048, 0.012, C_GLASS)

	# Style-specific fairings, headlights & windscreens
	if style in ["blue", "ninja"]:
		for s in [-1.0, 1.0]:
			bevel_box(s * 0.205, 0.71, -0.24, 0.07, 0.34, 0.52, 0.028, C_PLATE if style == "blue" else C_CARBON)
			pipe([Vector3(s * 0.24, 0.54, 0.04), Vector3(s * 0.25, 0.84, -0.44), Vector3(s * 0.21, 1.08, -0.72)], 0.042, paint, 8)
		# Aggressive twin-eye nose cowl + translucent double-bubble windscreen
		bevel_box(0, 1.04, -0.70, 0.34, 0.20, 0.22, 0.05, paint)
		for s in [-1.0, 1.0]:
			cyl(Vector3(0.08 * s, 1.04, -0.77), Vector3(0.08 * s, 1.04, -0.825), 0.044, 0.040, C_HEAD, 10)
		glass_quad(Vector3(-0.14, 1.12, -0.74), Vector3(0.14, 1.12, -0.74), Vector3(0.12, 1.32, -0.56), Vector3(-0.12, 1.32, -0.56))
	elif style == "classic":
		# Chrome round headlight bucket + leather saddlebags
		cyl(Vector3(0, 1.04, -0.66), Vector3(0, 1.04, -0.80), 0.11, 0.125, C_SILVER, 16)
		cyl(Vector3(0, 1.04, -0.79), Vector3(0, 1.04, -0.825), 0.105, 0.095, C_HEAD, 16)
		for s in [-1.0, 1.0]:
			bevel_box(s * 0.245, 0.69, 0.60, 0.17, 0.28, 0.38, 0.04, C_SADDLE)
	elif style == "thunder650":
		# Naked streetfighter round LED projector + compact smoked flyscreen
		cyl(Vector3(0, 1.05, -0.66), Vector3(0, 1.05, -0.77), 0.10, 0.115, C_TRIM, 16)
		cyl(Vector3(0, 1.05, -0.76), Vector3(0, 1.05, -0.795), 0.094, 0.088, C_HEAD, 16)
		glass_quad(Vector3(-0.11, 1.15, -0.71), Vector3(0.11, 1.15, -0.71), Vector3(0.09, 1.29, -0.59), Vector3(-0.09, 1.29, -0.59))
	else:
		# Aero street commuter half-fairing
		bevel_box(0, 1.04, -0.69, 0.29, 0.21, 0.20, 0.05, paint)
		cyl(Vector3(0, 1.04, -0.76), Vector3(0, 1.04, -0.81), 0.072, 0.062, C_HEAD, 12)
		glass_quad(Vector3(-0.12, 1.13, -0.71), Vector3(0.12, 1.13, -0.71), Vector3(0.10, 1.27, -0.58), Vector3(-0.10, 1.27, -0.58))

# Utility vehicles: suv, hill_explorer, pickup, van, medic, bus, truck
func utility(key:String):
	var data := {
		"suv":           [2.06, 4.87, 2.00, "274355"],
		"hill_explorer": [2.10, 4.98, 2.08, "465438"],
		"truck":         [2.39, 7.68, 2.90, "ebb01e"],
		"bus":           [2.48, 9.28, 3.02, "008084"],
		"van":           [2.05, 5.29, 2.30, "9aaab8"],
		"medic":         [2.05, 5.29, 2.30, "f0ece2"],
		"pickup":        [2.05, 5.46, 1.94, "b8422b"],
	}
	var spec:Array = data[key]
	var w:float = spec[0]
	var d:float = spec[1]
	var h:float = spec[2]
	var paint := pc(spec[3])
	var bus := key == "bus"
	var truck := key == "truck"
	var overland := key == "hill_explorer"
	var suv := key == "suv" or overland
	var cargo := truck or key == "pickup"
	var rad := 0.50 if (truck or bus) else (0.43 if overland else 0.408)
	var tw := 0.285 if overland else 0.255
	var z0 := -d * 0.5
	var length := (2.32 if truck else 3.152) if cargo else d
	var hood := 0.0 if (truck or bus) else (0.94 if (suv or key == "pickup") else 0.44)
	var top := z0 + hood
	var rear := z0 + length
	var sill := h * 0.552
	var hw := w * 0.5
	var axles := [z0 + d * 0.202, d * 0.293]
	if truck:
		axles.append(d * 0.293 - 1.123)

	# Heavy steel ladder chassis frame rails
	for s in [-1.0, 1.0]:
		box(s * hw * 0.52, 0.48, 0.0, 0.14, 0.20, d - 0.25, C_STEEL)
	box(0, 0.54, 0.0, w * 0.86, 0.22, d - 0.22, C_TRIM)

	# Lower body hull with recessed wheel-well cutouts
	car_hull([
		[z0,          w * 0.435, 0.34, sill * 0.875, 0.83],
		[z0 + 0.28,   w * 0.495, 0.34, sill,         0.87],
		[rear - 0.26, w * 0.498, 0.34, sill,         0.84],
		[rear,        w * 0.457, 0.36, sill * 0.93,  0.813],
	], paint, axles, rad + 0.055, rad)

	# Recessed cabin roof (solid beveled shell) + open glass apertures with visible interior!
	bevel_box(0, h - 0.075, (top + rear) * 0.5, w - 0.02, 0.15, rear - top, 0.045, paint)
	bevel_box(0, sill - 0.03, (top + rear) * 0.5, w + 0.02, 0.08, rear - top, 0.02, C_TRIM)

	# Visible interior inside utility cabin!
	car_interior(top + 0.34, top + 0.94, minf(rear - 0.55, top + 1.85), hw * 0.92, sill - 0.44, C_TAN_L if overland else C_LEATHER, false, not truck, false)

	# Translucent windshield & rear glass panels (glass_part metadata!)
	glass_quad(Vector3(hw - 0.12, sill + 0.04, top + 0.03), Vector3(-hw + 0.12, sill + 0.04, top + 0.03), Vector3(-hw + 0.14, h - 0.14, top + 0.09), Vector3(hw - 0.14, h - 0.14, top + 0.09))
	if not truck:
		glass_quad(Vector3(-hw + 0.12, sill + 0.04, rear - 0.03), Vector3(hw - 0.12, sill + 0.04, rear - 0.03), Vector3(hw - 0.14, h - 0.14, rear - 0.05), Vector3(-hw + 0.14, h - 0.14, rear - 0.05))

	# Recessed dark slatted front grille
	bevel_box(0, 0.68, z0 - 0.012, w * 0.50, 0.36, 0.06, 0.016, C_LINER)
	for j in 6:
		box(0, 0.53 + 0.054 * j, z0 - 0.038, w * 0.47, 0.024, 0.03, C_SILVER if suv else C_STEEL)

	# Molded front & rear bumpers
	for s in [-1.0, 1.0]:
		bevel_box(0, 0.385, d * 0.5 * s, w + (0.04 if overland else 0.0), 0.165, 0.14, 0.03, C_CARBON if overland else C_TRIM)
	# Overland raised steel bullbar & winch skidplate
	if overland:
		bevel_box(0, 0.31, z0 - 0.08, w * 0.56, 0.12, 0.14, 0.02, C_SILVER)
		pipe([
			Vector3(-w * 0.34, 0.44, z0 - 0.14),
			Vector3(-w * 0.34, 0.88, z0 - 0.12),
			Vector3(-w * 0.24, 0.94, z0 - 0.10),
			Vector3( w * 0.24, 0.94, z0 - 0.10),
			Vector3( w * 0.34, 0.88, z0 - 0.12),
			Vector3( w * 0.34, 0.44, z0 - 0.14),
		], 0.026, C_CARBON, 8)
		# Snorkel pipe climbing the right A-pillar!
		pipe([
			Vector3(hw + 0.02, sill - 0.10, top - 0.35),
			Vector3(hw + 0.06, sill - 0.02, top + 0.06),
			Vector3(hw + 0.06, h + 0.06, top + 0.12),
			Vector3(hw + 0.06, h + 0.12, top + 0.02),
		], 0.036, C_TRIM, 8)

	# Wheels + recessed wheel-well liners + flared arches + pillars + handles + mirrors + lamps
	for s in [-1.0, 1.0]:
		var wheel_style := "suv" if suv else "utility"
		var rim_c := C_GUNMETAL if overland else C_SILVER
		var cal_c := C_CAL_GOLD if overland else C_CAL_BLUE
		for az in axles:
			wheel_assembly(s * (hw - 0.09), rad, az, rad, tw, wheel_style, rim_c, cal_c, 20)
			wheel_well(s, az, rad, tw, hw - 0.01, C_CARBON if overland else paint, 0.042 if overland else 0.028, overland)
		# Pillars (cylindrical A/B/C/D!)
		for pz in [top + 0.055, rear - 0.055]:
			cyl(Vector3(s * (hw - 0.065), sill - 0.02, pz), Vector3(s * (hw - 0.065), h - 0.08, pz), 0.062, 0.056, paint, 8)
		var count := 8 if bus else (2 if cargo else 4)
		for i in range(1, count):
			var zz := lerpf(top, rear, float(i) / float(count))
			cyl(Vector3((hw - 0.05) * s, sill, zz), Vector3((hw - 0.05) * s, h - 0.08, zz), 0.040, 0.038, C_TRIM, 8)
			bevel_box(hw * s, sill - 0.18, zz - 0.21, 0.046, 0.044, 0.19, 0.01, C_TRIM)
		# Side running boards on SUV / pickup
		if suv or key == "pickup":
			bevel_box(s * (hw + 0.02), 0.34, (top + rear) * 0.48, 0.14, 0.045, 2.05, 0.012, C_SILVER if key == "suv" else C_CARBON)
		# Mirrors (tubular arm + sculpted shell)
		cyl(Vector3(w * 0.46 * s, sill + 0.22, top + 0.22), Vector3(w * 0.56 * s, sill + 0.34, top + 0.16), 0.022, 0.018, C_TRIM, 8)
		bevel_box(w * 0.57 * s, sill + 0.42, top + 0.15, 0.085, 0.24, 0.12, 0.025, C_TRIM)
		box(w * 0.57 * s, sill + 0.42, top + 0.212, 0.065, 0.20, 0.012, C_SILVER)
		# Recessed headlights & ruby taillights
		bevel_box(s * (hw - 0.31), 0.86, z0 - 0.005, 0.46, 0.15, 0.07, 0.02, C_LINER)
		bevel_box(s * (hw - 0.31), 0.86, z0 - 0.032, 0.38, 0.095, 0.03, 0.012, C_HEAD)
		bevel_box(s * (hw - 0.20), 0.74, d * 0.5, 0.24, 0.32, 0.07, 0.02, C_TAIL)
		# Side livery stripe
		box(s * hw, sill - 0.36, z0 + length * 0.5, 0.035, 0.14, length, mc(Color("e02832"), MAT_PAINT) if key == "medic" else C_GOLD)
		# Exhaust pipe
		if s < 0.0:
			cyl(Vector3(s * (hw - 0.28), 0.30, d * 0.5 - 0.28), Vector3(s * (hw - 0.28), 0.30, d * 0.5 + 0.06), 0.042, 0.042, C_STEEL, 10, false, true)
		if bus:
			# Dual folding passenger doors + safety handrails
			for dz in [top + 1.05, rear - 1.26]:
				bevel_box(s * hw, 1.53, dz, 0.075, 2.20, 1.01, 0.015, C_TRIM)
				for j in [-1, 1]:
					box(s * (hw + 0.042), 1.68, dz + j * 0.236, 0.032, 1.67, 0.41, C_GLASS)
			for i in 5:
				cyl(Vector3(s * (hw + 0.03), 0.56 + i * 0.09, -0.98 + i * 0.18), Vector3(s * (hw + 0.03), 1.22 + i * 0.045, 1.52 + i * 0.06), 0.020, 0.020, C_PLATE, 8)
		if key == "van":
			# Sliding door rail
			box(s * (hw + 0.008), sill - 0.06, 0.85, 0.02, 0.03, 1.95, C_SILVER)

	# Cargo bed / container
	if cargo:
		var c_len := d - length
		bevel_box(0, 0.88, length * 0.5, w, 0.25, c_len - 0.10, 0.03, C_STEEL)
		if truck:
			# Cab roof wind deflector + side fuel/air tanks between axles + underrun bars
			bevel_box(0, h + 0.18, rear - 0.55, w * 0.88, 0.36, 0.92, 0.08, paint)
			cyl(Vector3(-hw * 0.72, 0.46, -0.45), Vector3(-hw * 0.72, 0.46, 0.65), 0.20, 0.20, C_SILVER, 12)
			for s in [-1.0, 1.0]:
				pipe([Vector3(s * (hw - 0.06), 0.46, -0.92), Vector3(s * (hw - 0.06), 0.46, 0.85)], 0.026, C_SILVER, 6)
			bevel_box(0, 1.98, length * 0.5, w - 0.02, 2.21, c_len - 0.09, 0.04, mc(Color("0b6c8f"), MAT_PAINT))
			for i in 12:
				box(0, 1.98, rear + 0.2 + i * (c_len - 0.4) / 11.0, w + 0.035, 2.18, 0.072, mc(Color("268bb0"), MAT_PAINT))
			for rx in [-0.76, -0.12, 0.12, 0.76]:
				cyl(Vector3(rx, 0.95, d * 0.5 + 0.02), Vector3(rx, 3.00, d * 0.5 + 0.02), 0.028, 0.028, C_SILVER, 8)
		else:
			# Pickup bed walls + tubular rollbar arch
			for s in [-1.0, 1.0]:
				bevel_box(s * (hw - 0.05), 1.09, length * 0.5, 0.10, 0.71, c_len, 0.02, paint)
			bevel_box(0, 1.09, d * 0.5 - 0.05, w, 0.71, 0.105, 0.02, paint)
			pipe([
				Vector3(-hw * 0.86, 1.42, rear + 0.14),
				Vector3(-hw * 0.72, h + 0.04, rear + 0.14),
				Vector3( hw * 0.72, h + 0.04, rear + 0.14),
				Vector3( hw * 0.86, 1.42, rear + 0.14),
			], 0.036, C_CHROME_OR(C_CARBON), 8)

	if bus:
		bevel_box(0, h - 0.266, z0, w - 0.18, 0.39, 0.08, 0.02, C_TRIM)
		bevel_box(0, h - 0.266, d * 0.5, w - 0.16, 0.387, 0.08, 0.02, C_TRIM)
		signboard(0, h - 0.27, d * 0.5 + 0.048, "ঢাকা    •    মাধবদী", 0.277, "ffce54", true)
		for z in [-2.0, 0.0, 2.0]:
			bevel_box(0, h + 0.088, z, 1.62, 0.175, 1.15, 0.05, C_PLATE)

	if key == "medic":
		for i in [-1, 1]:
			bevel_box(i * 0.30, h + 0.095, top + 0.55, 0.56, 0.185, 0.24, 0.04, mc(Color("e0222e"), MAT_TAILLIGHT) if i > 0 else mc(Color("155bd7"), MAT_HEADLIGHT))
		box(0, 1.59, d * 0.5, 0.16, 0.697, 0.06, C_TAIL)
		box(0, 1.59, d * 0.5, 0.697, 0.16, 0.06, C_TAIL)

	if key == "suv":
		for x in [-0.68, 0.68]:
			pipe([Vector3(x, h + 0.01, -1.02), Vector3(x, h + 0.07, -0.82), Vector3(x, h + 0.07, 1.62), Vector3(x, h + 0.01, 1.82)], 0.026, C_STEEL, 8)
		# Tailgate spare wheel
		wheel_assembly(0.0, 1.10, d * 0.5 + 0.16, 0.38, 0.22, "suv", C_SILVER, C_CAL_BLUE, 18)

	if overland:
		# Expedition roof rack + auxiliary LED lightbar + rear ladder + spare tire cover
		for x in [-0.74, 0.74]:
			pipe([Vector3(x, h + 0.01, -1.05), Vector3(x, h + 0.14, -0.88), Vector3(x, h + 0.14, 1.88), Vector3(x, h + 0.01, 2.02)], 0.026, C_CARBON, 8)
		for rz in [-0.75, -0.25, 0.25, 0.75, 1.25, 1.75]:
			cyl(Vector3(-0.74, h + 0.14, rz), Vector3(0.74, h + 0.14, rz), 0.018, 0.018, C_CARBON, 6)
		bevel_box(0, h + 0.16, -0.88, 1.12, 0.065, 0.08, 0.015, C_DRL)
		for lx in [-0.46, -0.28]:
			cyl(Vector3(lx, 0.80, d * 0.5 + 0.08), Vector3(lx, h + 0.06, d * 0.5 + 0.08), 0.016, 0.016, C_CARBON, 6)
		for ly in [0.95, 1.22, 1.49, 1.76]:
			cyl(Vector3(-0.46, ly, d * 0.5 + 0.08), Vector3(-0.28, ly, d * 0.5 + 0.08), 0.014, 0.014, C_CARBON, 6)
		wheel_assembly(0.22, 1.12, d * 0.5 + 0.18, 0.40, 0.24, "suv", C_CARBON, C_CAL_GOLD, 18)

	bevel_box(0, 0.60, d * 0.5 + 0.01, 0.493, 0.178, 0.055, 0.01, C_PLATE)

static func C_CHROME_OR(c:Color)->Color:
	return c

# Authentic Dhaka CNG auto-rickshaw with tubular frame, curved canvas hood ribs & 3 wheels
func cng():
	var green := pc("14925a")
	var canvas := mc(Color("161c22"), MAT_TRIM)
	# Front & twin rear wheels (lathed tires + steel hubs)
	bike_wheel(0, 0.29, -0.99, 0.29, 0.145, false, C_SILVER, C_CAL_GOLD)
	for s in [-1.0, 1.0]:
		bike_wheel(0.64 * s, 0.29, 0.76, 0.29, 0.16, false, C_SILVER, C_CAL_GOLD)
		# Front fork & curved front mudguard
		cyl(Vector3(0.11 * s, 0.29, -0.99), Vector3(0.09 * s, 0.88, -0.82), 0.022, 0.024, C_STEEL, 8)
		# Curved tubular roof canopy hoops seated flush under canvas edge & side guard rails
		pipe([Vector3(0.64 * s, 0.90, -0.84), Vector3(0.64 * s, 1.54, -0.72), Vector3(0.64 * s, 1.54, 1.15), Vector3(0.64 * s, 0.90, 1.18)], 0.026, green, 8)
		pipe([Vector3(0.64 * s, 0.84, -0.62), Vector3(0.68 * s, 1.18, -0.58), Vector3(0.68 * s, 1.18, 0.88), Vector3(0.64 * s, 0.84, 0.92)], 0.018, C_SILVER, 6)
		# Side headlamps & ruby tail lamps
		cyl(Vector3(0.42 * s, 0.90, -1.00), Vector3(0.42 * s, 0.90, -1.06), 0.088, 0.080, C_HEAD, 12)
		bevel_box(0.51 * s, 0.76, 1.24, 0.16, 0.16, 0.04, 0.015, C_TAIL)

	# Curved canvas hood rib hoops spanning side-to-side
	for rz in [-0.46, 0.18, 0.82]:
		var pts := []
		for j in 10:
			var a := PI * float(j) / 9.0
			pts.append(Vector3(0.68 * cos(a), 1.56 + 0.34 * sin(a), rz))
		pipe(pts, 0.024, C_STEEL, 8)
	# Swept curved canvas roof skin lofted over the hoops
	var hood_rows := []
	for hz in [-0.72, -0.35, 0.22, 0.86, 1.20]:
		var row := PackedVector3Array()
		var scale_y := 0.86 if (hz < -0.5 or hz > 1.0) else 1.0
		for j in 10:
			var a := PI * float(j) / 9.0
			row.append(point(0.71 * cos(a), 1.54 + 0.37 * sin(a) * scale_y, hz))
		for j in 9:
			var a := PI * float(9 - j) / 9.0
			row.append(point(0.66 * cos(a), 1.50 + 0.33 * sin(a) * scale_y, hz))
		hood_rows.append(row)
	loft(hood_rows, canvas, true, true, 0.48)

	# Rounded body tub, nose cowl, interior driver/passenger seats, rear grille
	bevel_box(0, 0.62, 0.24, 1.30, 0.54, 1.84, 0.09, green)
	bevel_box(0, 0.92, -0.80, 1.18, 0.56, 0.44, 0.09, green)
	bevel_box(0, 0.54, -0.99, 0.28, 0.09, 0.46, 0.03, green)
	for j in 6:
		cyl(Vector3(-0.27, 0.61 + j * 0.04, -1.13), Vector3(0.27, 0.61 + j * 0.04, -1.13), 0.011, 0.011, C_SILVER, 6)
	# Interior bench seat & handlebars
	bevel_box(0, 0.78, 0.58, 1.10, 0.14, 0.44, 0.03, C_LEATHER)
	bevel_box(0, 1.02, 0.84, 1.12, 0.42, 0.14, 0.03, C_LEATHER)
	bevel_box(0, 0.82, -0.34, 0.36, 0.12, 0.34, 0.03, C_LEATHER)
	cyl(Vector3(-0.28, 1.10, -0.62), Vector3(0.28, 1.10, -0.62), 0.018, 0.018, C_SILVER, 8)
	# Rear panel + small window + plate
	bevel_box(0, 1.32, 1.20, 1.34, 0.90, 0.08, 0.03, C_STEEL)
	box(0, 1.39, 1.245, 0.92, 0.32, 0.02, C_GLASS)
	glass_quad(Vector3(0.59, 1.10, -0.86), Vector3(-0.59, 1.10, -0.86), Vector3(-0.59, 1.72, -0.78), Vector3(0.59, 1.72, -0.78))
	bevel_box(0, 0.67, 1.216, 0.48, 0.19, 0.03, 0.008, C_PLATE)

# Road Bicycle & Dhaka Cycle-Rickshaw (cylindrical frame, spoked hubs, curved canopy ribs)
func pedal(trike:bool):
	var trim := pc("e03e36") if trike else pc("24c29c")
	var wheel_xs:Array = [-0.56, 0.56] if trike else [0.0]

	# Wheels: lathed thin tires + rims + real radial cyl() spokes + hubs
	bike_wheel(0.0, 0.35, -0.68, 0.345, 0.048, true, C_SILVER, C_STEEL)
	for x in wheel_xs:
		bike_wheel(float(x), 0.35, 0.68, 0.345, 0.048, true, C_SILVER, C_STEEL)

	# Cylindrical tubular diamond frame
	var frame_tubes := [
		[Vector3(0, 0.35, -0.68), Vector3(0, 1.08, -0.44)],
		[Vector3(0, 0.92, -0.49), Vector3(0, 0.92,  0.17)],
		[Vector3(0, 0.92, -0.49), Vector3(0, 0.36,  0.03)],
		[Vector3(0, 0.96,  0.17), Vector3(0, 0.36,  0.03)],
		[Vector3(0, 0.36,  0.03), Vector3(0, 0.35,  0.69)],
		[Vector3(0, 0.35,  0.69), Vector3(0, 0.95,  0.17)],
	]
	for ft in frame_tubes:
		cyl(ft[0], ft[1], 0.020, 0.020, trim, 10)

	# Chainring & crank
	var cr_pts := []
	for i in 16:
		var a := TAU * float(i) / 16.0
		cr_pts.append(Vector3(0.085, 0.355 + 0.115 * sin(a), 0.026 + 0.115 * cos(a)))
	pipe(cr_pts, 0.009, C_STEEL, 6, true)

	# Handlebars with rubber grips & contoured saddle
	cyl(Vector3(-0.32, 1.10, -0.44), Vector3(0.32, 1.10, -0.44), 0.015, 0.015, C_SILVER, 8)
	for s in [-1.0, 1.0]:
		cyl(Vector3(0.22 * s, 1.10, -0.44), Vector3(0.35 * s, 1.10, -0.44), 0.020, 0.020, C_RUBBER, 8)
	bevel_box(0, 0.97, 0.16, 0.16, 0.05, 0.27, 0.02, C_LEATHER)

	if trike:
		# Rear axle shaft + wooden/painted passenger deck + upholstered seat + armrests
		cyl(Vector3(-0.56, 0.35, 0.68), Vector3(0.56, 0.35, 0.68), 0.022, 0.022, C_STEEL, 10)
		bevel_box(0, 0.58, 0.95, 1.20, 0.20, 1.20, 0.04, pc("066450"))
		bevel_box(0, 0.88, 1.22, 1.08, 0.16, 0.58, 0.04, C_TAIL)
		bevel_box(0, 1.26, 1.50, 1.16, 0.90, 0.16, 0.04, trim)
		for s in [-1.0, 1.0]:
			cyl(Vector3(0.56 * s, 0.68, 0.72), Vector3(0.56 * s, 1.80, 0.76), 0.018, 0.018, C_GOLD, 8)
			pipe([Vector3(0.56 * s, 1.22, 0.76), Vector3(0.56 * s, 1.24, 1.48)], 0.022, C_GOLD, 8)
		# Curved folding canopy with steel rib hoops + painted canvas shell
		for cz in [0.72, 1.12, 1.48]:
			var rib_pts := []
			for j in 12:
				var a := PI * float(j) / 11.0
				rib_pts.append(Vector3(0.62 * cos(a), 1.48 + 0.48 * sin(a), cz))
			pipe(rib_pts, 0.022, C_GOLD, 8)
		var can_rows := []
		for cz in [0.66, 1.10, 1.54]:
			var row := PackedVector3Array()
			for j in 12:
				var a := PI * float(j) / 11.0
				row.append(point(0.64 * cos(a), 1.50 + 0.50 * sin(a), cz))
			for j in 11:
				var a := PI * float(11 - j) / 11.0
				row.append(point(0.60 * cos(a), 1.46 + 0.46 * sin(a), cz))
			can_rows.append(row)
		loft(can_rows, pc("189766"), true, true, 0.46)
		# Ornate brass rear rosettes & Dhaka signboard
		for i in 7:
			cyl(Vector3(-0.48 + i * 0.16, 1.35, 1.58), Vector3(-0.48 + i * 0.16, 1.35, 1.62), 0.055, 0.055, C_GOLD if (i % 2 == 0) else C_PLATE, 10)
		signboard(0, 1.08, 1.60, "ঢাকা", 0.206, "feefaa", true)
