extends Node

var passed := 0
var failed := 0

func check(cond: bool, label: String):
	if cond:
		passed += 1
		print("PASS " + label)
	else:
		failed += 1
		print("FAIL " + label)

func _ready():
	var world_scene: PackedScene = load("res://scenes/Main.tscn")
	var w = world_scene.instantiate()
	add_child(w)
	await get_tree().process_frame
	await get_tree().process_frame

	var view = w.rail_crossing_view_o
	var ctrl = w.rail_crossing_o
	check(view != null, "rail_crossing_view_o exists in world")
	check(view.entries.size() == 4, "4 physical 3D railway crossings built")

	var entry: Dictionary = {}
	for e in view.entries:
		if e.id == "mirpur_north":
			entry = e
			break
	check(not entry.is_empty(), "mirpur_north 3D crossing present")

	# Initially OPEN: arms upright, warning lights off, vehicles allowed.
	var row_open: Dictionary = ctrl.get_crossing("mirpur_north")
	check(ctrl.state_name("mirpur_north") == "OPEN", "initial state is OPEN")
	check(absf(entry.arms[0].node.rotation.z - 1.43) < 0.05, "left arm raised upright when OPEN")
	check(absf(entry.arms[1].node.rotation.z + 1.43) < 0.05, "right arm raised upright when OPEN")
	check(not entry.lamps_a[0].emission_enabled and not entry.lamps_b[0].emission_enabled, "warning beacons off when OPEN")
	check(not ctrl.should_stop_vehicle(row_open.pos + Vector3(0, 0, 10)), "vehicles pass freely when OPEN")

	# Distance culling when player is far away vs near the crossing.
	w.player.position = row_open.pos + Vector3(0, 0, 400)
	view.sync(0.016)
	check(not entry.root.visible, "crossing culled when player > 260m away")

	w.player.position = row_open.pos + Vector3(0, 0, 25)
	view.sync(0.016)
	check(entry.root.visible, "crossing visible when player is nearby")

	# Approach train: transitions OPEN -> CLOSING -> CLOSED, swings 3D barrier arms flat, lights flash.
	ctrl.update_train_distance("mirpur_north", 80.0)
	for _i in 20:
		ctrl.step(0.08)
		view.sync(0.08)
	check(ctrl.state_name("mirpur_north") == "CLOSED", "state reaches CLOSED when train approaches")
	check(absf(entry.arms[0].node.rotation.z) < 0.05, "left 3D barrier arm lowered horizontal")
	check(absf(entry.arms[1].node.rotation.z) < 0.05, "right 3D barrier arm lowered horizontal")
	check(bool(entry.bell_active), "crossing bell cue active while closed")
	check(ctrl.should_stop_vehicle(row_open.pos + Vector3(0, 0, 10)), "traffic stopped at closed 3D gate")

	# Check alternating beacon flash toggles lamp A vs lamp B across blink cycle.
	ctrl.get_crossing("mirpur_north").blink = 0.1
	view.sync(0.01)
	var phase_a_on: bool = entry.lamps_a[0].emission_enabled and not entry.lamps_b[0].emission_enabled
	ctrl.get_crossing("mirpur_north").blink = 0.55
	view.sync(0.01)
	var phase_b_on: bool = entry.lamps_b[0].emission_enabled and not entry.lamps_a[0].emission_enabled
	check(phase_a_on and phase_b_on, "warning red beacons alternate properly")

	# Train passes then clears: CLOSED -> TRAIN_PASSING -> OPENING -> OPEN.
	ctrl.update_train_distance("mirpur_north", 12.0)
	ctrl.step(0.05)
	check(ctrl.state_name("mirpur_north") == "TRAIN_PASSING", "state enters TRAIN_PASSING at close range")
	ctrl.update_train_distance("mirpur_north", 260.0)
	for _i in 25:
		ctrl.step(0.08)
		view.sync(0.08)
	check(ctrl.state_name("mirpur_north") == "OPEN", "crossing reopens to OPEN after train clears")
	check(absf(entry.arms[0].node.rotation.z - 1.43) < 0.05, "left arm raised back upright after train clears")
	check(not entry.lamps_a[0].emission_enabled and not entry.lamps_b[0].emission_enabled, "warning beacons off after reopening")
	check(not bool(entry.bell_active), "crossing bell silent after reopening")

	# Indoor hide check
	w.indoor = 1
	view.sync(0.016)
	check(not entry.root.visible, "crossing hidden while player is indoors")
	w.indoor = -1

	print("Summary: %d PASS, %d FAIL" % [passed, failed])
	get_tree().quit(0 if failed == 0 else 1)
