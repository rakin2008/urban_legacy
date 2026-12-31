extends RefCounted
## Phase R (BUG-02) — Fictional non-graphic arcade Police AI & Wanted State Machine.
## Features:
## - Consistent event-based wanted stars (0..5) with cooldown
## - Explicit CLEAR / PATROL / PURSUIT / SEARCH / ARREST state machine
## - Physical Police Patrol Vehicle with alternating red/blue roof beacons during PURSUIT
## - Fictional Restricted Military Zone perimeter warning & trespass escalation
## - Non-graphic arrest/escort animation gesture before city10 custody/court/bail/jail handoff

const VehicleScript = preload("res://scripts/vehicle.gd")
const SteeringScript = preload("res://scripts/npc_steering.gd")

enum State { CLEAR, PATROL, PURSUIT, SEARCH, ARREST }

const STATE_NAMES := ["CLEAR", "PATROL", "PURSUIT", "SEARCH", "ARREST"]
const MAX_STARS := 5
const SEARCH_DURATION := 18.0
const SIGHT_RADIUS := 52.0
const LOSE_RADIUS := 68.0
const ARREST_RADIUS := 2.8
const ARREST_DURATION := 1.6
const EVENT_COOLDOWN := 2.5
const LOS_GRACE_TIME := 2.2

# Fictional restricted perimeter (away from Mirpur starter hub).
const MILITARY_ZONE_CENTER := Vector3(-4200.0, 0.0, -4200.0)
const MILITARY_ZONE_RADIUS := 280.0
const TRESPASS_GRACE := 3.0

var g
var services
var steering := SteeringScript.new()
var state: int = State.CLEAR
var wanted_stars: int = 0
var search_timer: float = 0.0
var event_cooldown: float = 0.0
var arrest_hold: float = 0.0
var arresting: bool = false
var arrest_notified: bool = false
var last_known_pos: Vector3 = Vector3.ZERO
var last_event: String = ""
var los_lost_timer: float = 0.0
var search_points: Array = []
var siren_event_cd: float = 0.0
var _last_siren_audio: bool = false

# Physical pooled patrol vehicles & siren beacon state
var patrol_car: Node3D
var siren_red: MeshInstance3D
var siren_blue: MeshInstance3D
var backup_car: Node3D
var backup_red: MeshInstance3D
var backup_blue: MeshInstance3D
var siren_phase: float = 0.0
var siren_active: bool = false

# Fictional restricted military zone tracking
var military_clearance: bool = false
var in_restricted_zone: bool = false
var trespass_timer: float = 0.0
var military_warned: bool = false

func bind(world, adapter):
	g = world
	services = adapter
	restore_state()

func _attach_lightbar(car: Node3D) -> Array:
	var bar_y: float = float(car.spec[4]) + 0.09
	var bar_mesh := BoxMesh.new()
	bar_mesh.size = Vector3(0.46, 0.12, 0.18)
	var red := MeshInstance3D.new()
	red.mesh = bar_mesh
	var rm := StandardMaterial3D.new()
	rm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	rm.albedo_color = Color("ff2f3d")
	red.material_override = rm
	red.position = Vector3(-0.26, bar_y, -0.1)
	car.add_child(red)
	var blue := MeshInstance3D.new()
	blue.mesh = bar_mesh
	var bm := StandardMaterial3D.new()
	bm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	bm.albedo_color = Color("2d88ff")
	blue.material_override = bm
	blue.position = Vector3(0.26, bar_y, -0.1)
	car.add_child(blue)
	red.visible = false
	blue.visible = false
	return [red, blue]

func _build_patrol_unit(park_pos: Vector3) -> Array:
	var car = VehicleScript.new()
	g.add_child(car)
	car.setup(g, 7, park_pos, true)
	car.finish.set_shader_parameter("respray", Color("18345c"))
	car.finish.set_shader_parameter("custom_coat", true)
	car.visible = false
	car.collision_layer = 0
	car.collision_mask = 0
	var bars := _attach_lightbar(car)
	return [car, bars[0], bars[1]]

func setup_patrol_vehicle():
	if g == null or is_instance_valid(patrol_car):
		return
	var primary := _build_patrol_unit(Vector3(11000.0, 0.0, 11000.0))
	patrol_car = primary[0]
	siren_red = primary[1]
	siren_blue = primary[2]
	var secondary := _build_patrol_unit(Vector3(11020.0, 0.0, 11000.0))
	backup_car = secondary[0]
	backup_red = secondary[1]
	backup_blue = secondary[2]

func restore_state():
	if services == null:
		return
	wanted_stars = clampi(int(services.read_flag("police_r_stars", 0)), 0, MAX_STARS)
	var saved_state: int = clampi(int(services.read_flag("police_r_state", State.CLEAR)), 0, State.ARREST)
	state = saved_state if wanted_stars > 0 else State.CLEAR
	military_clearance = bool(services.read_flag("police_r_mil_pass", false))
	if state == State.SEARCH:
		search_timer = SEARCH_DURATION * 0.5

func persist_state():
	if services == null:
		return
	services.set_flag("police_r_stars", wanted_stars)
	services.set_flag("police_r_state", state)
	services.set_flag("police_r_mil_pass", military_clearance)

func set_military_clearance(allowed: bool):
	military_clearance = allowed
	persist_state()

func is_in_military_zone(pos: Vector3) -> bool:
	var flat_a := Vector2(pos.x, pos.z)
	var flat_b := Vector2(MILITARY_ZONE_CENTER.x, MILITARY_ZONE_CENTER.z)
	return flat_a.distance_to(flat_b) <= MILITARY_ZONE_RADIUS

func state_name() -> String:
	return STATE_NAMES[clampi(state, 0, STATE_NAMES.size() - 1)]

func siren_audio_active() -> bool:
	return siren_active and wanted_stars > 0

func _sync_siren_audio():
	var want := siren_audio_active()
	if want == _last_siren_audio:
		return
	_last_siren_audio = want
	if g != null and g.sound != null:
		if want and g.sound.has_method("play_siren"):
			g.sound.play_siren()
		elif not want and g.sound.has_method("stop_siren"):
			g.sound.stop_siren()

func _hide_car(car: Node3D, red: MeshInstance3D, blue: MeshInstance3D):
	if is_instance_valid(car):
		car.park()
		car.visible = false
		car.collision_layer = 0
		car.collision_mask = 0
	if is_instance_valid(red):
		red.visible = false
	if is_instance_valid(blue):
		blue.visible = false

func clear_siren_on_indoor():
	siren_active = false
	arresting = false
	arrest_notified = false
	arrest_hold = 0.0
	los_lost_timer = 0.0
	_hide_car(patrol_car, siren_red, siren_blue)
	_hide_car(backup_car, backup_red, backup_blue)
	if wanted_stars > 0 and state == State.PURSUIT:
		state = State.SEARCH
		search_timer = SEARCH_DURATION * 0.75
		if g != null and is_instance_valid(g.player):
			last_known_pos = g.player.position
	_sync_siren_audio()

func clear_wanted():
	wanted_stars = 0
	state = State.CLEAR
	search_timer = 0.0
	arrest_hold = 0.0
	arresting = false
	arrest_notified = false
	siren_active = false
	los_lost_timer = 0.0
	search_points.clear()
	last_event = ""
	_hide_car(patrol_car, siren_red, siren_blue)
	_hide_car(backup_car, backup_red, backup_blue)
	if g != null:
		g.incidents = 0
	_sync_siren_audio()
	persist_state()

func _refresh_search_points():
	var layout = g.city.layout if (g != null and g.city != null) else null
	var count := maxi(3, g.patrols.size() if g != null else 3)
	search_points = steering.flanking_points(last_known_pos, count, 14.0, layout)

func report_event(kind: String, severity: int = 1) -> bool:
	if g == null or g.story or g.jobs.active() or g.civic_case:
		return false
	if event_cooldown > 0.0 or severity <= 0:
		return false
	event_cooldown = EVENT_COOLDOWN
	last_event = kind
	wanted_stars = clampi(wanted_stars + clampi(severity, 1, 2), 1, MAX_STARS)
	state = State.PURSUIT
	search_timer = SEARCH_DURATION
	los_lost_timer = 0.0
	siren_active = true
	if is_instance_valid(g.player):
		last_known_pos = g.player.position
		_spawn_patrol_car_near(g.player.position, patrol_car, Vector3(24.0, 0.0, 24.0))
		if wanted_stars >= 3:
			_spawn_patrol_car_near(g.player.position, backup_car, Vector3(-28.0, 0.0, -24.0))
		_refresh_search_points()
		if g.traffic != null and g.traffic.has_method("notify_event"):
			g.traffic.notify_event("crime" if kind != "traffic_collision" else "crash", g.player.position, 42.0)
	if g != null:
		g.incidents = mini(3, wanted_stars)
	_sync_siren_audio()
	persist_state()
	return true

func _spawn_patrol_car_near(target: Vector3, car: Node3D, offset: Vector3):
	if not is_instance_valid(car):
		return
	if car.visible and car.position.distance_to(target) < LOSE_RADIUS:
		return
	var spawn_pt: Vector3 = target + offset
	if g != null and g.city != null and g.city.layout != null:
		spawn_pt.y = g.city.layout.surface(spawn_pt)
	car.position = spawn_pt
	car.repair()
	car.collision_layer = 2
	car.collision_mask = 7
	car.visible = true

func _move_car_safely(car: Node3D, target: Vector3, want_spd: float, dt: float):
	var to_target: Vector3 = target - car.position
	to_target.y = 0.0
	var dist := to_target.length()
	car.speed = move_toward(car.speed, want_spd, dt * (9.5 if wanted_stars >= 3 else 8.0))
	if dist <= 0.25 or want_spd <= 0.0:
		car.velocity = Vector3.ZERO
		return
	var exclude: Array = [car.get_rid()] if car is CollisionObject3D else []
	var dir: Vector3 = steering.steer_direction(car, target, [], 5.5, 2.2, 1, 1.0, exclude, true)
	if dir.length_squared() < 0.0001:
		dir = to_target.normalized()
	var desired_yaw := atan2(-dir.x, -dir.z)
	car.rotation.y = lerp_angle(car.rotation.y, desired_yaw, clampf(dt * (3.8 if wanted_stars >= 3 else 3.2), 0.0, 1.0))
	var move_vec: Vector3 = -car.basis.z * car.speed
	car.velocity = move_vec
	var step_delta: Vector3 = move_vec * dt
	var next_pos: Vector3 = car.position + step_delta
	if car.is_inside_tree() and car.collision_mask != 0 and car.has_method("move_and_collide"):
		var hit: KinematicCollision3D = car.move_and_collide(step_delta, true)
		if hit != null:
			var n := hit.get_normal()
			n.y = 0.0
			if n.length_squared() > 0.01:
				var slide_dir := step_delta.slide(n.normalized())
				next_pos = car.position + slide_dir
			else:
				next_pos = car.position
	if g != null and g.city != null and g.city.layout != null:
		next_pos.y = g.city.layout.surface(next_pos)
	car.position = next_pos

func _update_one_car(car: Node3D, red: MeshInstance3D, blue: MeshInstance3D, dt: float, target: Vector3, active: bool, spawn_offset: Vector3):
	if not is_instance_valid(car):
		return
	if not active:
		_hide_car(car, red, blue)
		return
	if not car.visible:
		_spawn_patrol_car_near(target, car, spawn_offset)
	if is_instance_valid(red):
		red.visible = siren_phase < 1.0
	if is_instance_valid(blue):
		blue.visible = siren_phase >= 1.0
	var flat_dist := Vector2(target.x - car.position.x, target.z - car.position.z).length()
	var want_spd: float = 0.0
	if flat_dist > 6.5 and state == State.PURSUIT:
		want_spd = minf(24.0, 8.5 + float(wanted_stars) * 2.9)
	elif state == State.SEARCH and flat_dist > 10.0:
		want_spd = 7.5
	_move_car_safely(car, target, want_spd, dt)
	car.lamps = true
	car.update_lamps(dt, want_spd < 0.5)

func _update_patrol_car(dt: float, target: Vector3):
	siren_phase = fmod(siren_phase + dt * 5.0, 2.0)
	var active := siren_active and wanted_stars > 0
	var lead_target := target
	if active and state == State.PURSUIT and wanted_stars >= 3 and g != null and is_instance_valid(g.player):
		lead_target = target + g.player.velocity * clampf(0.15 * float(wanted_stars - 2), 0.0, 0.45)
	_update_one_car(patrol_car, siren_red, siren_blue, dt, lead_target, active, Vector3(24.0, 0.0, 24.0))
	var backup_active := active and wanted_stars >= 3
	var backup_target := lead_target
	if backup_active and state == State.SEARCH and search_points.size() >= 2:
		backup_target = search_points[1]
	elif backup_active and state == State.PURSUIT:
		backup_target = lead_target + Vector3(-8.0, 0.0, 8.0)
	_update_one_car(backup_car, backup_red, backup_blue, dt, backup_target, backup_active, Vector3(-28.0, 0.0, -24.0))

func _move_unit_safely(unit: Node3D, target: Vector3, move_spd: float, dt: float, slot_idx: int):
	var to_t := target - unit.position
	to_t.y = 0.0
	if to_t.length_squared() < 0.09:
		return
	var sample_rays: bool = steering.should_sample(slot_idx, 2)
	var move_dir: Vector3 = steering.steer_direction(unit, target, g.patrols if g != null else [], 2.4, 1.15, 1, 1.0, [], sample_rays)
	if move_dir.length_squared() < 0.0001:
		move_dir = to_t.normalized()
	var step_len: float = minf(to_t.length(), dt * move_spd)
	var next_pos: Vector3 = unit.position + move_dir * step_len
	if unit.is_inside_tree():
		var ss := unit.get_world_3d().direct_space_state
		var q := PhysicsRayQueryParameters3D.create(unit.position + Vector3.UP * 1.0, next_pos + Vector3.UP * 1.0, 1)
		var hit: Dictionary = ss.intersect_ray(q)
		if not hit.is_empty():
			var n: Vector3 = hit.get("normal", Vector3.ZERO)
			n.y = 0.0
			if n.length_squared() > 0.01:
				var slide: Vector3 = (move_dir * step_len).slide(n.normalized())
				next_pos = unit.position + slide
			else:
				next_pos = unit.position
	if g != null and g.city != null and g.city.layout != null:
		next_pos.y = g.city.layout.surface(next_pos)
	unit.position = next_pos
	unit.rotation.y = lerp_angle(unit.rotation.y, atan2(-move_dir.x, -move_dir.z), clampf(dt * 9.0, 0.0, 1.0))

func _any_unit_has_los(target_pos: Vector3) -> bool:
	if g == null:
		return false
	for unit in g.patrols:
		if not is_instance_valid(unit):
			continue
		var d: float = unit.position.distance_to(target_pos)
		if d <= SIGHT_RADIUS and steering.has_actor_los(unit, target_pos, 1, 1.35):
			return true
	if is_instance_valid(patrol_car) and patrol_car.visible:
		var cd: float = patrol_car.position.distance_to(target_pos)
		var ex: Array = [patrol_car.get_rid()] if patrol_car is CollisionObject3D else []
		if cd <= SIGHT_RADIUS and steering.has_actor_los(patrol_car, target_pos, 1, 1.45, ex):
			return true
	if is_instance_valid(backup_car) and backup_car.visible:
		var bd: float = backup_car.position.distance_to(target_pos)
		var bex: Array = [backup_car.get_rid()] if backup_car is CollisionObject3D else []
		if bd <= SIGHT_RADIUS and steering.has_actor_los(backup_car, target_pos, 1, 1.45, bex):
			return true
	return false

func nearest_patrol_dist() -> float:
	if g == null or not is_instance_valid(g.player):
		return 9999.0
	var best := 9999.0
	for unit in g.patrols:
		if not is_instance_valid(unit):
			continue
		var d: float = unit.position.distance_to(g.player.position)
		if d < best:
			best = d
	if is_instance_valid(patrol_car) and patrol_car.visible:
		var cd: float = patrol_car.position.distance_to(g.player.position)
		if cd < best:
			best = cd
	if is_instance_valid(backup_car) and backup_car.visible:
		var bd: float = backup_car.position.distance_to(g.player.position)
		if bd < best:
			best = bd
	return best

func _step_military_zone(dt: float):
	in_restricted_zone = is_in_military_zone(g.player.position)
	if not in_restricted_zone or military_clearance:
		trespass_timer = 0.0
		military_warned = false
		return
	if not military_warned:
		military_warned = true
		g.toast("সংরক্ষিত এলাকা! এখনই বেরিয়ে যাও।")
	trespass_timer += dt
	if trespass_timer >= TRESPASS_GRACE and wanted_stars < 2:
		event_cooldown = 0.0
		report_event("restricted_zone", 2)

func step(dt: float):
	if g == null or not is_instance_valid(g.player):
		return
	steering.advance_tick()
	event_cooldown = maxf(0.0, event_cooldown - dt)
	siren_event_cd = maxf(0.0, siren_event_cd - dt)
	if g.story or g.jobs.active() or g.indoor >= 0:
		clear_siren_on_indoor()
		return
	_step_military_zone(dt)
	if wanted_stars <= 0:
		siren_active = false
		arresting = false
		arrest_notified = false
		los_lost_timer = 0.0
		state = State.PATROL if not g.patrols.is_empty() else State.CLEAR
		_sync_siren_audio()
		_update_patrol_car(dt, g.player.position)
		return

	var dist := nearest_patrol_dist()
	siren_active = state in [State.PURSUIT, State.SEARCH]
	_sync_siren_audio()
	if siren_active and siren_event_cd <= 0.0 and is_instance_valid(patrol_car) and patrol_car.visible:
		siren_event_cd = 1.6
		if g.traffic != null and g.traffic.has_method("notify_event"):
			g.traffic.notify_event("police_siren", patrol_car.position, 36.0)
	var car_target: Vector3 = last_known_pos if state == State.SEARCH else g.player.position
	if state == State.SEARCH and not search_points.is_empty():
		car_target = search_points[0]
	_update_patrol_car(dt, car_target)

	if state == State.PURSUIT:
		var has_los := _any_unit_has_los(g.player.position)
		if dist <= SIGHT_RADIUS and has_los:
			los_lost_timer = 0.0
			last_known_pos = g.player.position
			search_timer = SEARCH_DURATION
			var chase_speed: float = 2.6 + float(wanted_stars) * 0.52
			var closest_unit = null
			var closest_d := 9999.0
			for i in g.patrols.size():
				var unit = g.patrols[i]
				if not is_instance_valid(unit):
					continue
				_move_unit_safely(unit, g.player.position, chase_speed, dt, i)
				unit.visible = true
				var ud: float = unit.position.distance_to(g.player.position)
				if ud < closest_d:
					closest_d = ud
					closest_unit = unit
			var escort_now: bool = is_instance_valid(closest_unit) and closest_d <= ARREST_RADIUS and not g.player.ride
			for unit in g.patrols:
				if not is_instance_valid(unit):
					continue
				if escort_now and unit == closest_unit:
					# Non-graphic escort / detain pose gesture applied cleanly before rig.animate().
					unit.pose(dt, 0.0)
					if unit.arms.size() >= 2:
						unit.arms[0].rotation.x = 1.48
						unit.arms[1].rotation.x = 0.65
					if unit.hands.size() >= 2:
						unit.hands[0].rotation.x = 0.35
						unit.hands[1].rotation.x = 0.85
					if is_instance_valid(unit.rig):
						unit.rig.next_update = 1.0
						unit.rig.animate(unit, dt, 0.0, false, false)
				else:
					unit.pose(dt, chase_speed * 0.65)
			if escort_now:
				arresting = true
				arrest_hold += dt
				if not arrest_notified:
					arrest_notified = true
					g.toast("অফিসার: থামো — থানায় নিয়ে যাওয়া হচ্ছে।")
				if arrest_hold >= ARREST_DURATION:
					trigger_arrest()
			else:
				arresting = false
				arrest_notified = false
				arrest_hold = maxf(0.0, arrest_hold - dt * 0.5)
		else:
			los_lost_timer += dt
			if dist > LOSE_RADIUS or los_lost_timer >= LOS_GRACE_TIME:
				state = State.SEARCH
				arresting = false
				arrest_notified = false
				arrest_hold = 0.0
				search_timer = SEARCH_DURATION
				_refresh_search_points()
				persist_state()
	elif state == State.SEARCH:
		search_timer -= dt
		if search_points.is_empty():
			_refresh_search_points()
		var search_spd: float = 2.1 + float(wanted_stars) * 0.25
		for i in g.patrols.size():
			var unit = g.patrols[i]
			if not is_instance_valid(unit):
				continue
			var sp: Vector3 = search_points[i % search_points.size()]
			_move_unit_safely(unit, sp, search_spd, dt, i)
			unit.pose(dt, search_spd * 0.55 if unit.position.distance_to(sp) > 1.2 else 0.0)
		var regained_los := dist <= SIGHT_RADIUS * 0.8 and _any_unit_has_los(g.player.position)
		if regained_los:
			state = State.PURSUIT
			los_lost_timer = 0.0
			search_timer = SEARCH_DURATION
			last_known_pos = g.player.position
			persist_state()
		elif search_timer <= 0.0:
			wanted_stars = maxi(0, wanted_stars - 1)
			if wanted_stars == 0:
				clear_wanted()
			else:
				search_timer = SEARCH_DURATION * 0.65
				_refresh_search_points()
				persist_state()

func trigger_arrest():
	state = State.ARREST
	arrest_hold = 0.0
	arresting = false
	arrest_notified = false
	siren_active = false
	wanted_stars = 0
	los_lost_timer = 0.0
	search_points.clear()
	_hide_car(patrol_car, siren_red, siren_blue)
	_hide_car(backup_car, backup_red, backup_blue)
	_sync_siren_audio()
	persist_state()
	if g != null and not g.civic_case:
		g.civic_case = true
		g.incidents = 0
		if g.plus != null:
			g.plus.arrest()
