extends RefCounted
## Analytical 2-bone limb Inverse Kinematics (IK) solver for cast_rig.gd's 17-bone skeleton.
## Rest bone coordinates match cast_rig.gd REST exactly:
##   Arm.L=5, Forearm.L=6, Hand.L=7 | Arm.R=11, Forearm.R=12, Hand.R=13
##   Thigh.L=8, Shin.L=9, Foot.L=10 | Thigh.R=14, Shin.R=15, Foot.R=16
## Every output angle is clamped and guarded against NaN/Inf.

const ARM_UPPER_LEN := 0.310
const ARM_LOWER_LEN := 0.270
const LEG_UPPER_LEN := 0.420
const LEG_LOWER_LEN := 0.355

const SHOULDER_L := Vector3(-0.19, 1.386, 0.0)
const SHOULDER_R := Vector3(0.19, 1.386, 0.0)
const HIP_L := Vector3(-0.097, 0.88, 0.004)
const HIP_R := Vector3(0.097, 0.88, 0.004)

static func _safe(v: float, fallback: float = 0.0) -> float:
	return v if is_finite(v) else fallback

static func solve_two_bone(shoulder_pos: Vector3, target_pos: Vector3, len_upper: float, len_lower: float, pole_hint: Vector3) -> Dictionary:
	var l1 := maxf(len_upper, 0.01)
	var l2 := maxf(len_lower, 0.01)
	var delta := target_pos - shoulder_pos
	var raw_dist := delta.length()
	var reachable := raw_dist <= (l1 + l2 - 0.002) and raw_dist >= absf(l1 - l2) + 0.002
	var d := clampf(maxf(raw_dist, 0.001), absf(l1 - l2) + 0.003, l1 + l2 - 0.003)
	var dir := (delta / maxf(raw_dist, 0.001)) if raw_dist > 0.001 else Vector3(0.0, -1.0, 0.0)

	# Law of Cosines for upper shoulder offset angle and elbow/knee hinge bend
	var cos_upper := clampf((l1 * l1 + d * d - l2 * l2) / maxf(2.0 * l1 * d, 0.0001), -0.999, 0.999)
	var cos_bend := clampf((l1 * l1 + l2 * l2 - d * d) / maxf(2.0 * l1 * l2, 0.0001), -0.999, 0.999)
	var upper_ang := acos(cos_upper)
	var inner_ang := acos(cos_bend)
	var hinge_bend := PI - inner_ang

	# Build a safe pole direction perpendicular to dir
	var pole := pole_hint - dir * pole_hint.dot(dir)
	if pole.length_squared() < 0.0001:
		pole = Vector3.FORWARD if absf(dir.dot(Vector3.FORWARD)) < 0.9 else Vector3.RIGHT
		pole = pole - dir * pole.dot(dir)
	pole = pole.normalized()

	# Upper segment points toward (dir rotated toward pole by upper_ang)
	var upper_dir := (dir * cos(upper_ang) + pole * sin(upper_ang)).normalized()

	# Convert upper_dir (rest bone hangs along -Y) to rig Euler angles matching cast_rig.gd conventions:
	# Positive X pitches forward (-Z) from -Y; Z rolls laterally.
	var pitch := atan2(-upper_dir.z, maxf(-upper_dir.y, 0.001))
	var roll := atan2(upper_dir.x, maxf(sqrt(upper_dir.y * upper_dir.y + upper_dir.z * upper_dir.z), 0.001))
	var yaw := atan2(upper_dir.x, maxf(-upper_dir.z, 0.05)) * 0.25

	return {
		"pitch": _safe(clampf(pitch, -2.4, 2.6)),
		"yaw": _safe(clampf(yaw, -0.9, 0.9)),
		"roll": _safe(clampf(roll, -1.2, 1.2)),
		"bend": _safe(clampf(hinge_bend, 0.0, 2.45)),
		"reachable": reachable,
	}

static func solve_bike_hands(steering: float, lean: float) -> Dictionary:
	var st := _safe(clampf(steering, -1.0, 1.0))
	var ln := _safe(clampf(lean, -0.8, 0.8))
	var fork_pivot := Vector3(0.0, 1.06, -0.44)
	var steer_yaw := -st * 0.42
	var steer_basis := Basis(Vector3.UP, steer_yaw)
	# Lean shifts shoulders slightly toward corner inside while hands stay locked on grips
	var body_shift := Vector3(ln * 0.08, -0.02, 0.16)
	var left_grip := fork_pivot + steer_basis * Vector3(-0.27, 0.02, -0.08)
	var right_grip := fork_pivot + steer_basis * Vector3(0.27, 0.02, -0.08)

	var left_ik := solve_two_bone(SHOULDER_L + body_shift, left_grip, ARM_UPPER_LEN, ARM_LOWER_LEN, Vector3(-0.4, -0.2, 0.8))
	var right_ik := solve_two_bone(SHOULDER_R + body_shift, right_grip, ARM_UPPER_LEN, ARM_LOWER_LEN, Vector3(0.4, -0.2, 0.8))

	return {
		"left_pitch": _safe(left_ik.pitch),
		"left_yaw": _safe(left_ik.yaw),
		"left_roll": _safe(left_ik.roll),
		"left_elbow": _safe(left_ik.bend),
		"right_pitch": _safe(right_ik.pitch),
		"right_yaw": _safe(right_ik.yaw),
		"right_roll": _safe(right_ik.roll),
		"right_elbow": _safe(right_ik.bend),
	}

static func solve_car_hands(steering: float) -> Dictionary:
	var st := _safe(clampf(steering, -1.0, 1.0))
	var hub := Vector3(-0.02, 0.99, -0.42)
	var radius := 0.175
	var wheel_rot := -st * 1.15
	# 9-and-3 grip points tilted slightly backward like a real car steering column
	var tilt := Basis(Vector3.RIGHT, 0.35)
	var left_grip := hub + tilt * Vector3(-cos(wheel_rot) * radius, -sin(wheel_rot) * radius, 0.0)
	var right_grip := hub + tilt * Vector3(cos(wheel_rot) * radius, sin(wheel_rot) * radius, 0.0)

	var seat_shift := Vector3(0.0, -0.28, 0.08)
	var left_ik := solve_two_bone(SHOULDER_L + seat_shift, left_grip, ARM_UPPER_LEN, ARM_LOWER_LEN, Vector3(-0.5, -0.5, 0.5))
	var right_ik := solve_two_bone(SHOULDER_R + seat_shift, right_grip, ARM_UPPER_LEN, ARM_LOWER_LEN, Vector3(0.5, -0.5, 0.5))

	return {
		"left_pitch": _safe(left_ik.pitch),
		"left_yaw": _safe(left_ik.yaw),
		"left_roll": _safe(left_ik.roll),
		"left_elbow": _safe(left_ik.bend),
		"right_pitch": _safe(right_ik.pitch),
		"right_yaw": _safe(right_ik.yaw),
		"right_roll": _safe(right_ik.roll),
		"right_elbow": _safe(right_ik.bend),
	}

static func solve_rider_feet(bike: bool, pedalling: bool, walk_time: float, slope_pitch: float = 0.0) -> Dictionary:
	var wt := _safe(walk_time)
	var sp := _safe(clampf(slope_pitch, -0.35, 0.35))
	if bike:
		var seat_shift := Vector3(0.0, -0.02, 0.20)
		var l_target := Vector3(-0.21, 0.34, -0.08)
		var r_target := Vector3(0.21, 0.34, -0.08)
		if pedalling:
			var crank_r := 0.14
			l_target = Vector3(-0.18, 0.36 + sin(wt) * crank_r, -0.10 + cos(wt) * crank_r)
			r_target = Vector3(0.18, 0.36 + sin(wt + PI) * crank_r, -0.10 + cos(wt + PI) * crank_r)
		var l_ik := solve_two_bone(HIP_L + seat_shift, l_target, LEG_UPPER_LEN, LEG_LOWER_LEN, Vector3(-0.15, 0.2, -1.0))
		var r_ik := solve_two_bone(HIP_R + seat_shift, r_target, LEG_UPPER_LEN, LEG_LOWER_LEN, Vector3(0.15, 0.2, -1.0))
		return {
			"left_thigh": _safe(clampf(l_ik.pitch, 0.6, 2.0)),
			"left_knee": _safe(-clampf(l_ik.bend, 0.3, 2.2)),
			"left_ankle": _safe(clampf(-(l_ik.pitch - l_ik.bend) * 0.4, -0.5, 0.5)),
			"right_thigh": _safe(clampf(r_ik.pitch, 0.6, 2.0)),
			"right_knee": _safe(-clampf(r_ik.bend, 0.3, 2.2)),
			"right_ankle": _safe(clampf(-(r_ik.pitch - r_ik.bend) * 0.4, -0.5, 0.5)),
		}
	# Ground-slope foot/leg compensation when walking/standing on hills
	var lift_l := maxf(0.0, sp * 0.18)
	var lift_r := maxf(0.0, -sp * 0.18)
	return {
		"left_thigh": _safe(clampf(lift_l * 1.4, -0.3, 0.35)),
		"left_knee": _safe(clampf(-lift_l * 1.8, -0.5, 0.0)),
		"left_ankle": _safe(clampf(-sp * 0.72, -0.45, 0.45)),
		"right_thigh": _safe(clampf(lift_r * 1.4, -0.3, 0.35)),
		"right_knee": _safe(clampf(-lift_r * 1.8, -0.5, 0.0)),
		"right_ankle": _safe(clampf(-sp * 0.72, -0.45, 0.45)),
	}
