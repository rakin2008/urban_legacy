extends Node
## Tier 4 — Scenario 6: Regression Integrity Sweep (Non-Save, run WITH -- --test in isolated XDG_DATA_HOME).
## Verifies all 36 persona LODs exist & load, 200 shops / 600 unique worker IDs intact,
## legacy story09 54 episodes unharmed, 40 .ogv cinematics present, and zero save pollution under --test.

const Harness = preload("res://tests/e2e/e2e_harness.gd")
const DB = preload("res://scripts/story_manager.gd")

var h = Harness.new()
var g

func _ready():
	g = preload("res://scenes/Main.tscn").instantiate()
	add_child(g)
	await h.wait_frames(get_tree(), 2)
	h.assert_true(not g.save_enabled, "S6: save_enabled=false under --test")
	g.free_play()
	g.caller = -1
	g.set_physics_process(false)

	# 1. All 36 persona LOD meshes exist & load
	var lod_ok := 0
	for p in 12:
		for l in 3:
			var path := "res://assets/cast/personas/persona%d_%d.res" % [p, l]
			if FileAccess.file_exists(path) and load(path) is Mesh:
				lod_ok += 1
	h.assert_eq(lod_ok, 36, "S6: all 36 persona LOD .res meshes exist & load")

	# 2. All 200 ordinary shops & 600 unique worker IDs intact
	var reg = load("res://scripts/shop_lifestyle_registry.gd").new()
	reg.build(g.city.layout)
	h.assert_eq(reg.shops.size(), 200, "S6: 200 ordinary shops intact")
	var worker_ids := {}
	for sid in reg.shops:
		for wid in reg.shops[sid].get("workers", []):
			worker_ids[str(wid)] = true
	h.assert_eq(worker_ids.size(), 600, "S6: 600 unique deterministic worker IDs intact")

	# 3. Legacy story09 54 episodes intact & structurally valid
	h.assert_eq(StoryManager.episodes.size(), 54, "S6: legacy story09 preserves all 54 episodes")
	var ep_ok := true
	for i in StoryManager.episodes.size():
		var ep = StoryManager.episodes[i]
		if not (ep is Dictionary):
			ep_ok = false
			break
		if str(ep.get("title", "")).is_empty() or int(ep.get("owner", -1)) < 0 or int(ep.get("owner", -1)) >= 12:
			ep_ok = false
			break
		if int(ep.get("start", -1)) < 0 or int(ep.get("start", -1)) >= DB.SPOTS.size() or int(ep.get("dest", -1)) < 0 or int(ep.get("dest", -1)) >= DB.SPOTS.size():
			ep_ok = false
			break
	h.assert_true(ep_ok, "S6: all 54 legacy episodes have valid title, owner [0..11], start and dest indices")

	# 4. Legacy story files present
	for sf in ["res://story/episodes.txt", "res://story/mission_owners.txt", "res://story/notebook.txt", "res://story/calls.txt"]:
		h.assert_true(FileAccess.file_exists(sf), "S6: legacy story file intact: " + sf.get_file())

	# 5. All 40 cinematic .ogv files exist
	var ogvs := 0
	var dir := DirAccess.open("res://assets/cinematics")
	if dir != null:
		dir.list_dir_begin()
		var n := dir.get_next()
		while not n.is_empty():
			if n.ends_with(".ogv"):
				ogvs += 1
			n = dir.get_next()
		dir.list_dir_end()
	h.assert_eq(ogvs, 40, "S6: all 40 .ogv cinematic assets intact")

	# 6. Access Fix & 24-vehicle Fleet intact
	h.assert_eq(g.Fleet.STOCK.size(), 24, "S6: Fleet.STOCK preserves 24 vehicles")
	h.assert_true(h.has_method_safe(g, "physical_access"), "S6: Access Fix physical_access() intact")

	# 7. Checksummed save contract untouched
	h.assert_eq(g.session11.VERSION, 2, "S6: session11.VERSION == 2")

	# 8. Confirm --test did not write mirpur03.cfg
	h.assert_true(not FileAccess.file_exists(g.STORE), "S6: --test run leaves isolated save dir clean")

	h.finish("t4_regression_sweep", g)
