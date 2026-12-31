extends RefCounted
signal changed
signal period_changed(period: int)
signal match_ended(winner: int)
var half_seconds := 180.0
var elapsed := 0.0
var half := 1
var phase := "idle"
var score := [0,0]
var winner := -2
var goal_events: Dictionary = {}

func start(seconds_per_half: float) -> bool:
	if not is_finite(seconds_per_half) or seconds_per_half < 10.0 or seconds_per_half > 2700.0:
		return false
	half_seconds = seconds_per_half
	elapsed = 0
	half = 1
	phase = "playing"
	score = [0,0]
	winner = -2
	goal_events.clear()
	changed.emit()
	return true

func tick(delta: float) -> void:
	if phase != "playing" or not is_finite(delta) or delta <= 0.0:
		return
	elapsed = minf(half_seconds,elapsed+delta)
	if elapsed >= half_seconds:
		if half == 1:
			phase = "half_time"
		else:
			phase = "finished"
			winner = -1 if score[0] == score[1] else (0 if score[0] > score[1] else 1)
			match_ended.emit(winner)
	changed.emit()

func resume_second_half() -> bool:
	if phase != "half_time":
		return false
	half = 2
	elapsed = 0.0
	phase = "playing"
	period_changed.emit(half)
	changed.emit()
	return true

# Host validates crossing of goal line, ball in play and referee decision.
func goal(team: int, event_id: String) -> bool:
	if phase != "playing" or team not in [0,1] or event_id.is_empty() or goal_events.has(event_id):
		return false
	goal_events[event_id] = true
	score[team] += 1
	changed.emit()
	return true

func set_paused(paused: bool) -> bool:
	if paused and phase == "playing":
		phase = "paused"
	elif not paused and phase == "paused":
		phase = "playing"
	else:
		return false
	changed.emit()
	return true

func displayed_minute() -> int:
	return mini(90,(half-1)*45 + floori(elapsed/half_seconds*45.0))
