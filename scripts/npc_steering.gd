extends RefCounted
## Shared lightweight steering, feeler obstacle avoidance, separation,
## line-of-sight, sidewalk cornering, storm sheltering, and event helpers.
## Designed for Android ARM64 / Godot 4.8 gl_compatibility performance budgets.

const MAX_EVENTS := 8

var frame_tick: int = 0

func advance_tick():
	frame_tick = (frame_tick + 1) & 0x3fffffff

func should_sample(slot_id: int, stride: int = 3) -> bool:
	if stride <= 1:
		return true
	return posmod(frame_tick + slot_id, stride) == 0

func ground_snap(pos: Vector3, layout) -> Vector3:
	if layout != null and layout.has_method("surface"):
		pos.y = float(layout.surface(pos))
	return pos

func _space_state(actor: Node3D) -> PhysicsDirectSpaceState3D:
	if not is_instance_valid(actor) or not actor.is_inside_tree():
		return null
	var w3d := actor.get_world_3d()
	if w3d == null:
		return null
	return w3d.direct_space_state

func has_line_of_sight(space_state: PhysicsDirectSpaceState3D, from_pos: Vector3, to_pos: Vector3, mask: int = 1, height: float = 1.35, exclude: Array = []) -> bool:
	if space_state == null:
		return true
	var a := from_pos + Vector3.UP * height
	var b := to_pos + Vector3.UP * height
	if a.distance_squared_to(b) < 0.04:
		return true
	var query := PhysicsRayQueryParameters3D.create(a, b, mask)
	if not exclude.is_empty():
		query.exclude = exclude
	return space_state.intersect_ray(query).is_empty()

func has_actor_los(actor: Node3D, target_pos: Vector3, mask: int = 1, height: float = 1.35, exclude: Array = []) -> bool:
	var ss := _space_state(actor)
	if ss == null:
		return true
	return has_line_of_sight(ss, actor.global_position, target_pos, mask, height, exclude)

func avoid_obstacles(actor: Node3D, desired_dir: Vector3, feeler_len: float = 2.6, side_angle: float = 0.55, mask: int = 1, ray_y: float = 1.0, exclude: Array = []) -> Vector3:
	if not desired_dir.is_finite():
		return Vector3.ZERO
	var dir := Vector3(desired_dir.x, 0.0, desired_dir.z)
	if dir.length_squared() < 0.0001:
		return Vector3.ZERO
	dir = dir.normalized()
	var ss := _space_state(actor)
	if ss == null or feeler_len <= 0.1:
		return dir
	var origin: Vector3 = actor.global_position + Vector3.UP * ray_y
	var q_center := PhysicsRayQueryParameters3D.create(origin, origin + dir * feeler_len, mask)
	if not exclude.is_empty():
		q_center.exclude = exclude
	var hit_c: Dictionary = ss.intersect_ray(q_center)

	var left_dir := dir.rotated(Vector3.UP, side_angle)
	var right_dir := dir.rotated(Vector3.UP, -side_angle)
	var side_len := feeler_len * 0.92
	var q_left := PhysicsRayQueryParameters3D.create(origin, origin + left_dir * side_len, mask)
	var q_right := PhysicsRayQueryParameters3D.create(origin, origin + right_dir * side_len, mask)
	if not exclude.is_empty():
		q_left.exclude = exclude
		q_right.exclude = exclude
	var hit_l: Dictionary = ss.intersect_ray(q_left)
	var hit_r: Dictionary = ss.intersect_ray(q_right)

	if hit_c.is_empty() and hit_l.is_empty() and hit_r.is_empty():
		return dir

	var clear_l: float = side_len if hit_l.is_empty() else origin.distance_to(hit_l.position)
	var clear_r: float = side_len if hit_r.is_empty() else origin.distance_to(hit_r.position)
	var steer := dir
	if not hit_c.is_empty():
		var c_dist: float = origin.distance_to(hit_c.position)
		var urgency: float = clampf(1.0 - c_dist / feeler_len, 0.25, 1.0)
		var normal: Vector3 = hit_c.get("normal", Vector3.ZERO)
		normal.y = 0.0
		var tangent := Vector3.ZERO
		if normal.length_squared() > 0.01:
			var n := normal.normalized()
			var t_left := Vector3(-n.z, 0.0, n.x)
			var t_right := Vector3(n.z, 0.0, -n.x)
			tangent = t_left if clear_l >= clear_r else t_right
			steer = (tangent * 0.8 + n * 0.35).lerp(dir, 1.0 - urgency * 0.9)
		else:
			steer = left_dir if clear_l >= clear_r else right_dir
	else:
		# Soft repulsion from grazed side feelers
		if not hit_l.is_empty():
			steer += right_dir * clampf(1.0 - clear_l / side_len, 0.0, 1.0) * 0.75
		if not hit_r.is_empty():
			steer += left_dir * clampf(1.0 - clear_r / side_len, 0.0, 1.0) * 0.75

	steer.y = 0.0
	if steer.length_squared() < 0.0001:
		return left_dir if clear_l >= clear_r else right_dir
	return steer.normalized()

func separation_force(actor_pos: Vector3, peers: Array, radius: float = 1.35, self_node = null) -> Vector3:
	if radius <= 0.05 or peers.is_empty():
		return Vector3.ZERO
	var r2 := radius * radius
	var push := Vector3.ZERO
	for item in peers:
		if item == null or item == self_node:
			continue
		if not is_instance_valid(item) or not (item is Node3D):
			continue
		if not item.visible:
			continue
		var diff: Vector3 = actor_pos - item.global_position
		diff.y = 0.0
		var d2 := diff.length_squared()
		if d2 > 0.0001 and d2 < r2:
			var d := sqrt(d2)
			push += (diff / d) * ((radius - d) / radius)
	return push

func steer_direction(actor: Node3D, target: Vector3, peers: Array = [], feeler_len: float = 2.6, sep_radius: float = 1.35, mask: int = 1, ray_y: float = 1.0, exclude: Array = [], sample_rays: bool = true) -> Vector3:
	if not is_instance_valid(actor) or not target.is_finite() or not actor.global_position.is_finite():
		return Vector3.ZERO
	var to_target: Vector3 = target - actor.global_position
	to_target.y = 0.0
	if to_target.length_squared() < 0.0004:
		return Vector3.ZERO
	var desired := to_target.normalized()
	if not peers.is_empty():
		var sep := separation_force(actor.global_position, peers, sep_radius, actor)
		if sep.length_squared() > 0.0001:
			desired = (desired + sep * 0.85).normalized()
	if sample_rays:
		desired = avoid_obstacles(actor, desired, feeler_len, 0.55, mask, ray_y, exclude)
	return desired

func sidewalk_corner_steer(pos: Vector3, goal: Vector3, layout = null, cell_size: float = 100.0) -> Vector3:
	if layout == null or not layout.has_method("logical") or not layout.has_method("world"):
		return goal
	var flat_dist := Vector2(goal.x - pos.x, goal.z - pos.z).length()
	if flat_dist < 6.0 or flat_dist > 140.0:
		return goal
	var lp: Vector2 = layout.logical(Vector2(pos.x, pos.z))
	var lg: Vector2 = layout.logical(Vector2(goal.x, goal.z))
	var cp := Vector2i((lp / cell_size).floor())
	var cg := Vector2i((lg / cell_size).floor())
	if cp != cg:
		return goal
	var origin := Vector2(cp) * cell_size
	var rp := lp - origin
	var rg := lg - origin
	var edge := 9.45
	var hi := cell_size - edge
	var p_on_x: bool = absf(rp.x - edge) < 3.5 or absf(rp.x - hi) < 3.5
	var p_on_y: bool = absf(rp.y - edge) < 3.5 or absf(rp.y - hi) < 3.5
	var g_on_x: bool = absf(rg.x - edge) < 3.5 or absf(rg.x - hi) < 3.5
	var g_on_y: bool = absf(rg.y - edge) < 3.5 or absf(rg.y - hi) < 3.5
	# Perpendicular sidewalk strips on the same block: walk via the block corner.
	if p_on_x and g_on_y and not p_on_y:
		var corner_x := edge if absf(rp.x - edge) < absf(rp.x - hi) else hi
		var corner_y := edge if absf(rg.y - edge) < absf(rg.y - hi) else hi
		var corner_w: Vector3 = layout.world(origin + Vector2(corner_x, corner_y))
		if pos.distance_to(corner_w) > 1.8:
			return corner_w
	elif p_on_y and g_on_x and not p_on_x:
		var corner_x := edge if absf(rg.x - edge) < absf(rg.x - hi) else hi
		var corner_y := edge if absf(rp.y - edge) < absf(rp.y - hi) else hi
		var corner_w: Vector3 = layout.world(origin + Vector2(corner_x, corner_y))
		if pos.distance_to(corner_w) > 1.8:
			return corner_w
	return goal

func shelter_edge_target(pos: Vector3, layout = null, cell_size: float = 100.0) -> Vector3:
	if layout == null or not layout.has_method("logical") or not layout.has_method("world"):
		return pos
	var lp: Vector2 = layout.logical(Vector2(pos.x, pos.z))
	var cell := Vector2i((lp / cell_size).floor())
	var origin := Vector2(cell) * cell_size
	var rel := lp - origin
	# Move slightly inward from sidewalk curb (9.45 m) toward dry awning edge (11.6 m).
	var low_edge := 11.6
	var high_edge := cell_size - 11.6
	var sx := clampf(rel.x, low_edge, high_edge)
	var sz := clampf(rel.y, low_edge, high_edge)
	var d_left := absf(rel.x - low_edge)
	var d_right := absf(high_edge - rel.x)
	var d_top := absf(rel.y - low_edge)
	var d_bot := absf(high_edge - rel.y)
	var min_d := minf(minf(d_left, d_right), minf(d_top, d_bot))
	if min_d == d_left:
		sx = low_edge
	elif min_d == d_right:
		sx = high_edge
	elif min_d == d_top:
		sz = low_edge
	else:
		sz = high_edge
	var target_l := origin + Vector2(sx, sz)
	if layout.has_method("water_depth") and float(layout.water_depth(target_l)) > 0.12:
		return pos
	var out: Vector3 = layout.world(target_l)
	return ground_snap(out, layout)

func flanking_points(center: Vector3, count: int, radius: float, layout = null) -> Array:
	var out: Array = []
	var n := maxi(1, count)
	for i in n:
		var ang := (TAU * float(i) / float(n)) + 0.45
		var pt := center + Vector3(cos(ang) * radius, 0.0, sin(ang) * radius)
		out.append(ground_snap(pt, layout))
	return out

func make_event(kind: String, pos: Vector3, radius: float, duration: float = 8.0) -> Dictionary:
	var safe_dur := duration if is_finite(duration) else 0.5
	return {
		"kind": kind.to_lower(),
		"pos": pos,
		"radius": maxf(1.0, radius),
		"ttl": maxf(0.5, safe_dur),
	}

func push_event(events: Array, kind: String, pos: Vector3, radius: float, duration: float = 8.0):
	if not is_finite(duration) or duration <= 0.0:
		return
	var k := kind.to_lower()
	for ev in events:
		if str(ev.get("kind", "")) == k and Vector3(ev.get("pos", Vector3.ZERO)).distance_squared_to(pos) < 36.0:
			ev["pos"] = pos
			ev["radius"] = maxf(float(ev.get("radius", radius)), radius)
			ev["ttl"] = maxf(float(ev.get("ttl", 0.0)), duration)
			return
	events.append(make_event(k, pos, radius, duration))
	while events.size() > MAX_EVENTS:
		events.pop_front()

func tick_events(events: Array, dt: float):
	var step_dt: float = maxf(dt, 0.0) if is_finite(dt) else 0.0
	for i in range(events.size() - 1, -1, -1):
		var ev = events[i]
		if not (ev is Dictionary):
			events.remove_at(i)
			continue
		var ttl: float = float(ev.get("ttl", 0.0))
		if not is_finite(ttl):
			events.remove_at(i)
			continue
		ttl -= step_dt
		if ttl <= 0.0:
			events.remove_at(i)
		else:
			ev["ttl"] = ttl

func strongest_event(events: Array, pos: Vector3, kinds: Array = []) -> Dictionary:
	var best: Dictionary = {}
	var best_score := 0.0
	for ev in events:
		var k: String = str(ev.get("kind", ""))
		if not kinds.is_empty() and k not in kinds:
			continue
		var r: float = float(ev.get("radius", 0.0))
		var d: float = pos.distance_to(ev.get("pos", Vector3.ZERO))
		if d > r:
			continue
		var score: float = 1.0 - (d / maxf(1.0, r))
		if k in ["crime", "fight", "crash"]:
			score += 0.35
		elif k == "police_siren":
			score += 0.2
		if score > best_score:
			best_score = score
			best = ev
	return best
