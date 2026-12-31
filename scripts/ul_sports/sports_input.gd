extends RefCounted
## Abstract sports controls & physics impulse helpers for URBAN LEGACY (Phases T & U).
## Backwards-compatible with ul_tuvw/sports_input.gd static API.

static func football_pass(origin: Vector3, target: Vector3, power: float) -> Vector3:
	var dir := target - origin
	if dir.length_squared() < 0.0001:
		return Vector3.ZERO
	return dir.normalized() * clampf(power, 0.0, 1.0) * 18.0

static func football_shot(origin: Vector3, target: Vector3, power: float, loft: float = 0.18, curl: float = 0.0) -> Dictionary:
	var flat := Vector3(target.x - origin.x, 0.0, target.z - origin.z)
	if flat.length_squared() < 0.0001:
		flat = Vector3.FORWARD
	var fwd := flat.normalized()
	var pwr := clampf(power, 0.15, 1.0)
	var speed := lerpf(15.0, 32.0, pwr)
	var vy := clampf(loft, 0.0, 0.65) * lerpf(8.0, 18.0, pwr)
	var vel := Vector3(fwd.x * speed, vy, fwd.z * speed)
	# Spin around Y axis produces classic FIFA-style finesse curl in flight.
	var spin_y := clampf(curl, -1.0, 1.0) * lerpf(3.0, 9.5, pwr)
	return {"velocity": vel, "spin_y": spin_y, "power": pwr}

static func penalty_shot(aim_x_norm: float, aim_y_norm: float, power: float, curl: float = 0.0) -> Dictionary:
	# Goal mouth is along X [-3.66, 3.66], Y [0.0, 2.44] at z = -goal_z (11m from penalty spot).
	var tx := clampf(aim_x_norm, -1.05, 1.05) * 3.55
	var ty := clampf(aim_y_norm, 0.08, 1.02) * 2.38
	var pwr := clampf(power, 0.25, 1.0)
	var t_flight := lerpf(0.62, 0.36, pwr)
	var vx := tx / t_flight
	var vz := -11.0 / t_flight
	var vy := (ty + 0.5 * 9.81 * t_flight * t_flight) / t_flight
	return {
		"velocity": Vector3(vx, vy, vz),
		"spin_y": clampf(curl, -1.0, 1.0) * 5.2,
		"target_xy": Vector2(tx, ty),
		"power": pwr,
	}

static func cricket_contact(timing_error: float, power: float, direction: Vector3) -> Vector3:
	if direction.length_squared() < 0.0001:
		return Vector3.ZERO
	var quality: float = clampf(1.0 - absf(timing_error) / 0.35, 0.0, 1.0)
	return direction.normalized() * quality * clampf(power, 0.0, 1.0) * 24.0

static func cricket_shot_profile(timing_error: float, power: float, angle_deg: float, lofted: bool) -> Dictionary:
	var err := absf(timing_error)
	var grade := "miss"
	if err <= 0.05:
		grade = "perfect"
	elif err <= 0.13:
		grade = "good"
	elif err <= 0.24:
		grade = "early_late"
	var quality := clampf(1.0 - err / 0.32, 0.0, 1.0)
	var pwr := clampf(power, 0.1, 1.0)
	var rad := deg_to_rad(clampf(angle_deg, -135.0, 135.0))
	var horiz := quality * pwr * (34.0 if lofted else 27.0)
	var vy := quality * pwr * (16.5 if lofted else 3.2)
	return {
		"grade": grade,
		"quality": quality,
		"velocity": Vector3(sin(rad) * horiz, vy, -cos(rad) * horiz),
		"lofted": lofted,
	}

static func keeper_target(ball: Vector3, goal: Vector3, half_width: float) -> Vector3:
	return Vector3(clampf(ball.x, goal.x - half_width, goal.x + half_width), goal.y, goal.z)

static func apply_deadzone(v: Vector2, dz: float = 0.14) -> Vector2:
	var len := v.length()
	if len < dz:
		return Vector2.ZERO
	return v.normalized() * clampf((len - dz) / (1.0 - dz), 0.0, 1.0)
