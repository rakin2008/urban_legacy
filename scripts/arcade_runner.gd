extends RefCounted
# Original three-lane in-game arcade runner logic, suitable for fixed-tick host.
signal changed
signal ended(points: int)
const LANES := 3
const STEP := 0.05
const MAX_TIME := 60.0
var lane := 1
var points := 0
var lives := 3
var running := false
var tick_count := 0
var accumulator := 0.0
var obstacles: Array[Dictionary] = []
var rng := RandomNumberGenerator.new()

func start(seed_value: int) -> void:
	rng.seed = seed_value
	lane = 1
	points = 0
	lives = 3
	tick_count = 0
	accumulator = 0.0
	obstacles.clear()
	running = true
	changed.emit()

func move_lane(direction: int) -> bool:
	if not running or direction not in [-1,1]:
		return false
	var next := clampi(lane+direction,0,LANES-1)
	if next == lane:
		return false
	lane = next
	changed.emit()
	return true

func advance(delta: float) -> void:
	if not running or not is_finite(delta) or delta <= 0:
		return
	accumulator += minf(delta,0.25)
	while accumulator+0.000001 >= STEP and running:
		accumulator -= STEP
		_step()

func _step() -> void:
	tick_count += 1
	if tick_count % 20 == 1:
		obstacles.append({"lane":rng.randi_range(0,LANES-1),"hit_tick":tick_count+40})
	for i in range(obstacles.size()-1,-1,-1):
		if int(obstacles[i].hit_tick) != tick_count:
			continue
		if int(obstacles[i].lane) == lane:
			lives -= 1
		else:
			points += 10
		obstacles.remove_at(i)
	if lives <= 0 or tick_count >= roundi(MAX_TIME/STEP):
		running = false
		ended.emit(points)
	changed.emit()
