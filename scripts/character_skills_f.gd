extends RefCounted
signal progressed(id: int, skill: String, level: int)
const SKILLS = ["focus", "teamwork", "knowledge", "driving", "cycling", "creativity", "repair", "sports", "gaming", "music", "study", "social"]
const XP_CAP = 10000
var world: Node
func bind(node: Node) -> void:
	world = node
func xp(id: int) -> int:
	if not world.session11.people.has(id):
		return 0
	var value = world.session11.people[id].get("f_xp", 0)
	return clampi(value, 0, XP_CAP) if value is int else 0
func level(id: int) -> int:
	return 1 + int(sqrt(float(xp(id)) / 100.0))
# Invoke from a verified completed activity, never from a UI button alone.
func complete_activity(skill: String, event_key: String, reward: int) -> bool:
	var id: int = world.player.identity
	if id < 0 or id >= SKILLS.size() or not world.session11.people.has(id):
		return false
	if skill != SKILLS[id] or event_key.is_empty() or event_key.length() > 96 or reward < 1 or reward > 100:
		return false
	var record: Dictionary = world.session11.people[id]
	var seen = record.get("f_events", [])
	if not seen is Array:
		seen = []
	if event_key in seen:
		return false
	seen.append(event_key)
	if seen.size() > 128:
		seen.pop_front()
	record["f_events"] = seen
	record["f_xp"] = mini(XP_CAP, xp(id) + reward)
	world.save()
	progressed.emit(id, skill, level(id))
	return true
# Gameplay callers may apply this bounded multiplier to successful skill rewards.
func bonus(id: int, skill: String) -> float:
	if id < 0 or id >= SKILLS.size() or SKILLS[id] != skill:
		return 1.0
	return 1.0 + minf(0.20, float(level(id)) * 0.02)
