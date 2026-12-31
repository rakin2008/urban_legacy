extends RefCounted
## Phase O — Functional Railway Crossing Controller.
## Synchronizes road intersections with passing trains:
## OPEN -> CLOSING -> CLOSED -> TRAIN_PASSING -> OPENING -> OPEN.
## Provides barrier angle, warning lights, audio cue flag, and traffic-stop check.

enum State { OPEN, CLOSING, CLOSED, TRAIN_PASSING, OPENING }

const STATE_NAMES := ["OPEN", "CLOSING", "CLOSED", "TRAIN_PASSING", "OPENING"]
const GATE_SPEED := 1.4 # radians per second normalized factor (0=open, 1=closed)
const STOP_DISTANCE := 18.0
const CLEAR_MARGIN := 32.0

var crossings: Array = []
var sim_time: float = 0.0
var timetable: Dictionary = {
	"mirpur_north": {"period": 96.0, "phase": 76.0, "speed": 26.0, "dir": Vector3(1.0, 0.0, 0.0), "half_span": 260.0},
	"madhabdi_east": {"period": 112.0, "phase": 64.0, "speed": 24.0, "dir": Vector3(0.0, 0.0, 1.0), "half_span": 260.0},
	"village_bend": {"period": 128.0, "phase": 58.0, "speed": 22.0, "dir": Vector3(1.0, 0.0, 0.0), "half_span": 260.0},
	"hill_pass": {"period": 140.0, "phase": 46.0, "speed": 20.0, "dir": Vector3(0.0, 0.0, 1.0), "half_span": 260.0},
}

func _init():
	# Default Bangladesh-inspired rail-road intersections across the 15x15 km world.
	crossings = [
		{"id": "mirpur_north", "pos": Vector3(0.0, 0.0, -320.0), "state": State.OPEN, "gate": 0.0, "warning": false, "blink": 0.0, "bell": false, "train_dist": 999.0, "prev_dist": 999.0, "cleared": false},
		{"id": "madhabdi_east", "pos": Vector3(5100.0, 0.0, 3920.0), "state": State.OPEN, "gate": 0.0, "warning": false, "blink": 0.0, "bell": false, "train_dist": 999.0, "prev_dist": 999.0, "cleared": false},
		{"id": "village_bend", "pos": Vector3(-5220.0, 0.0, 4680.0), "state": State.OPEN, "gate": 0.0, "warning": false, "blink": 0.0, "bell": false, "train_dist": 999.0, "prev_dist": 999.0, "cleared": false},
		{"id": "hill_pass", "pos": Vector3(-4560.0, 0.0, -5620.0), "state": State.OPEN, "gate": 0.0, "warning": false, "blink": 0.0, "bell": false, "train_dist": 999.0, "prev_dist": 999.0, "cleared": false},
	]

func get_crossing(id: String) -> Dictionary:
	for row in crossings:
		if row.id == id:
			return row
	return {}

func state_name(id: String) -> String:
	var row := get_crossing(id)
	if row.is_empty():
		return "UNKNOWN"
	return STATE_NAMES[clampi(int(row.state), 0, STATE_NAMES.size() - 1)]

func update_train_distance(id: String, distance_m: float):
	var row := get_crossing(id)
	if row.is_empty() or not is_finite(distance_m):
		return
	var nd: float = maxf(0.0, distance_m)
	var old_d: float = float(row.train_dist)
	row.prev_dist = old_d
	row.train_dist = nd
	if nd >= 150.0:
		row.cleared = false
	elif bool(row.get("cleared", false)) and nd < old_d - 0.5:
		row.cleared = false

func tick_virtual_trains(dt: float, world_pos: Vector3) -> Dictionary:
	if not is_finite(dt):
		dt = 0.0
	dt = maxf(dt, 0.0)
	if dt > 0.0:
		sim_time += dt
	var best_row: Dictionary = {}
	var best_dist := 1e12
	var best_train_pos := Vector3.ZERO
	var best_train_dir := Vector3(1.0, 0.0, 0.0)
	var best_train_active := false

	for row in crossings:
		var cid: String = str(row.id)
		var sched: Dictionary = timetable.get(cid, {"period": 120.0, "phase": 60.0, "speed": 24.0, "dir": Vector3(1.0, 0.0, 0.0), "half_span": 260.0})
		var period: float = maxf(30.0, float(sched.period))
		var phase: float = float(sched.phase)
		var speed: float = maxf(5.0, float(sched.speed))
		var tdir: Vector3 = Vector3(sched.dir).normalized()
		var half_span: float = maxf(140.0, float(sched.half_span))
		var sweep_dur: float = (half_span * 2.0) / speed
		var cycle: float = fposmod(sim_time + phase, period)
		var train_active: bool = cycle < sweep_dur
		var along: float = (-half_span + cycle * speed) if train_active else 999.0
		var train_dist: float = absf(along) if train_active else 999.0
		var train_pos: Vector3 = Vector3(row.pos) + tdir * along
		update_train_distance(cid, train_dist)
		if train_active and along > CLEAR_MARGIN + 20.0 and train_dist < 150.0 and int(row.state) == State.OPEN:
			row.cleared = true

		var pd: float = world_pos.distance_to(row.pos)
		if pd < best_dist:
			best_dist = pd
			best_row = row
			best_train_pos = train_pos
			best_train_dir = tdir
			best_train_active = train_active

	if best_row.is_empty():
		return {"crossing_id": "", "distance": 9999.0, "state": "UNKNOWN", "bell_active": false, "train_pos": Vector3.ZERO, "train_dir": Vector3(1.0, 0.0, 0.0), "train_active": false}

	return {
		"crossing_id": str(best_row.id),
		"distance": best_dist,
		"state": state_name(str(best_row.id)),
		"state_id": int(best_row.state),
		"bell_active": bool(best_row.bell),
		"warning": bool(best_row.warning),
		"gate": float(best_row.gate),
		"train_pos": best_train_pos,
		"train_dir": best_train_dir,
		"train_dist": float(best_row.train_dist),
		"train_active": best_train_active,
	}

func step(dt: float):
	if not is_finite(dt) or dt <= 0.0:
		return
	for row in crossings:
		var d: float = float(row.train_dist)
		match int(row.state):
			State.OPEN:
				row.warning = false
				row.bell = false
				if d < 120.0 and not bool(row.get("cleared", false)):
					row.state = State.CLOSING
					row.warning = true
					row.bell = true
			State.CLOSING:
				row.warning = true
				row.bell = true
				row.gate = minf(1.0, float(row.gate) + dt * GATE_SPEED)
				if float(row.gate) >= 1.0:
					row.state = State.CLOSED
			State.CLOSED:
				row.warning = true
				row.bell = true
				if d < CLEAR_MARGIN:
					row.state = State.TRAIN_PASSING
				elif d > 150.0:
					row.state = State.OPENING
					row.bell = false
					row.cleared = true
			State.TRAIN_PASSING:
				row.warning = true
				row.bell = true
				if d > CLEAR_MARGIN + 20.0:
					row.state = State.OPENING
					row.bell = false
					row.cleared = true
			State.OPENING:
				row.warning = true
				row.bell = false
				row.gate = maxf(0.0, float(row.gate) - dt * GATE_SPEED)
				if float(row.gate) <= 0.0:
					row.state = State.OPEN
					row.warning = false
		if row.warning:
			row.blink = fmod(float(row.blink) + dt, 0.8)
		else:
			row.blink = 0.0

func should_stop_vehicle(pos: Vector3) -> bool:
	for row in crossings:
		if int(row.state) in [State.CLOSING, State.CLOSED, State.TRAIN_PASSING]:
			var cp: Vector3 = row.pos
			if pos.distance_to(cp) <= STOP_DISTANCE:
				return true
	return false
