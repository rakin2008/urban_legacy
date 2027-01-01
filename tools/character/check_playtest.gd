extends Node

var ok := true

func check(valid: bool, label: String):
	if not valid:
		push_error("RAN test failed: " + label)
		ok = false

func _ready():
	if not OS.get_cmdline_user_args().has("--test"):
		get_tree().quit(1)
		return
	var world = load("res://scenes/Main.tscn").instantiate()
	add_child(world)
	world.begin(false)
	world.switch("pause")
	var actor = world.player.hero
	var rig = actor.rig
	var hud = world.hud
	check(rig.get_bone_count() == 17 and rig._ran_parts.size() == 5, "rig.get_bone_count() == 17 and rig._ran_parts.size() == 5")
	check(world.rvb_cast_view.is_inside_tree() and world.player.identity == 0, "world.rvb_cast_view.is_inside_tree() and world.player.identity == 0")
	for i in [0,1,2,0]:
		rig.set_detail(i)
		check(rig.body.visible == (i == 2), "rig.body.visible == (i == 2)")
		for part in rig._ran_parts:
			check(part.visible == (i < 2) and part.skin == rig.binding, "part.visible == (i < 2) and part.skin == rig.binding")
			check(part.get_node(part.skeleton) == rig, "part.get_node(part.skeleton) == rig")
	for classic in [true,false]:
		hud.command("ran_ab")
		check(rig.body.visible == classic, "rig.body.visible == classic")
		for part in rig._ran_parts:check(part.visible != classic, "part.visible != classic")
	rig.outfit(1)
	check(rig.body.visible, "rig.body.visible")
	rig.outfit(0)
	check(not rig.body.visible, "not rig.body.visible")
	actor.pace = 1.0
	var moved := false
	for i in 60:
		actor.pose(1.0/30.0, 6.5 if i>29 else 2.0)
		for j in 17:check(rig.get_bone_global_pose(j).is_finite(), "rig.get_bone_global_pose(j).is_finite()")
		if not rig.get_bone_pose_rotation(9).is_equal_approx(Quaternion.IDENTITY):moved = true
	check(moved, "moved")
	world.set_player_identity(1)
	check(world.player.hero.rig._ran_parts.is_empty(), "world.player.hero.rig._ran_parts.is_empty()")
	world.set_player_identity(0)
	check(world.player.hero.rig._ran_parts.size() == 5, "world.player.hero.rig._ran_parts.size() == 5")
	world.queue_free()
	await get_tree().process_frame
	await get_tree().process_frame
	print("RAN playtest ", "PASS" if ok else "FAIL")
	get_tree().quit(0 if ok else 1)
