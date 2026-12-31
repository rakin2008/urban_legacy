extends RefCounted
## Phase Q — City-wide Weather, Storm, Flood, Power Disruption, NPC Shelter & Recovery.
## Supports BOTH optional player recovery missions (rewarding TAKA + LB)
## and automatic recovery even without player participation.

enum State { CLEAR, RAIN, STORM, FLOOD, RECOVERING }

const STATE_NAMES := ["CLEAR", "RAIN", "STORM", "FLOOD", "RECOVERING"]
const STORM_DURATION := 25.0
const FLOOD_DURATION := 30.0
const RECOVERY_DURATION := 20.0

var g
var services
var state: int = State.CLEAR
var timer: float = 0.0
var flood_level: float = 0.0
var power_out: bool = false
var npc_sheltering: bool = false
var recovery_missions_done: int = 0

func bind(world, adapter):
	g = world
	services = adapter
	if services != null:
		recovery_missions_done = int(services.read_flag("weather_q_missions", 0))

func state_name() -> String:
	return STATE_NAMES[clampi(state, 0, STATE_NAMES.size() - 1)]

func start_storm():
	state = State.STORM
	timer = STORM_DURATION
	power_out = true
	npc_sheltering = true
	flood_level = 0.15
	if g != null:
		g.weather = 2
		g.toast("ঝড়ের সতর্কতা! আশ্রয়ে থাকো।")

func step(dt: float):
	if dt <= 0.0 or state == State.CLEAR:
		return
	timer -= dt
	match state:
		State.RAIN:
			flood_level = minf(0.25, flood_level + dt * 0.02)
			if timer <= 0.0:
				state = State.CLEAR
				flood_level = 0.0
				if g != null: g.weather = 0
		State.STORM:
			flood_level = minf(0.65, flood_level + dt * 0.03)
			power_out = true
			npc_sheltering = true
			if timer <= 0.0:
				state = State.FLOOD
				timer = FLOOD_DURATION
		State.FLOOD:
			flood_level = minf(1.0, flood_level + dt * 0.02)
			power_out = true
			npc_sheltering = true
			if timer <= 0.0:
				# Automatic recovery proceeds even if player ignores optional missions.
				state = State.RECOVERING
				timer = RECOVERY_DURATION
		State.RECOVERING:
			flood_level = maxf(0.0, flood_level - dt * 0.06)
			if timer <= 0.0 or flood_level <= 0.0:
				state = State.CLEAR
				flood_level = 0.0
				power_out = false
				npc_sheltering = false
				if g != null:
					g.weather = 0
					g.toast("আবহাওয়া স্বাভাবিক হয়েছে।")

func complete_recovery_mission(mission_id: String) -> bool:
	if state not in [State.STORM, State.FLOOD, State.RECOVERING]:
		return false
	if services == null or mission_id.is_empty():
		return false
	var flag_key := "weather_q_done_" + mission_id
	if bool(services.read_flag(flag_key, false)):
		return false
	services.set_flag(flag_key, true)
	recovery_missions_done += 1
	services.set_flag("weather_q_missions", recovery_missions_done)
	services.earn(350)
	if g != null and g.economy_j != null:
		g.economy_j.award_lb(5, "recovery_" + mission_id, "recovery")
	timer = maxf(0.0, timer - 12.0)
	flood_level = maxf(0.0, flood_level - 0.35)
	return true
