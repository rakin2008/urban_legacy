extends RefCounted
# Additive Phase F foundation; existing session schema remains unchanged.
const ABILITIES = ["focus", "teamwork", "knowledge", "driving", "cycling", "creativity", "repair", "sports", "gaming", "music", "study", "social"]
const COOLDOWN_SECONDS = 90
var world: Node

func bind(node: Node) -> void:
	world = node

func roster() -> Array[Dictionary]:
	var rows: Array[Dictionary] = []
	for id in range(12):
		rows.append({"id": id, "name": world.CP.NAMES[id], "ability": ABILITIES[id], "active": world.player.identity == id, "available": not (world.plus.locked() and id == int(world.plus.val("inmate")))})
	return rows

func select_character(id: int) -> bool:
	if id < 0 or id >= 12 or world.story or world.mode != "play" or world.indoor >= 0:
		return false
	if not world.character_f.can_switch():
		return false
	world.set_player_identity(id)
	world.save()
	return world.player.identity == id

func remaining(id: int, game_seconds: int) -> int:
	if id < 0 or id >= 12 or not world.session11.people.has(id):
		return 0
	var record: Dictionary = world.session11.people[id]
	return maxi(0, int(record.get("f_ready_at", 0)) - game_seconds)

# Call only after the associated gameplay action succeeds. Does not grant effects.
func record_ability_use(id: int, game_seconds: int) -> bool:
	if id < 0 or id >= 12 or game_seconds < 0 or id != world.player.identity:
		return false
	if not world.session11.people.has(id) or remaining(id, game_seconds) > 0:
		return false
	world.session11.people[id]["f_ready_at"] = game_seconds + COOLDOWN_SECONDS
	world.save()
	return true
