extends SceneTree
# Run after importing assets: godot --headless --script res://tools/check_ran_art.gd
# Exit 0 for a complete starter set or clean legacy install, 1 for a partial/broken set.
const Art = preload("res://scripts/ran_art.gd")
const Rig = preload("res://scripts/cast_rig.gd")

func _init() -> void:
	var rig := Rig.new()
	rig.configure(0,null)
	var present := false
	var cap_present := false
	for key in Art.PARTS + [Art.CAP]:
		var path: String = Art.DIR + key + ".glb"
		if FileAccess.file_exists(path) or ResourceLoader.exists(path):
			present = true
			if key == Art.CAP:cap_present = true
	rig.enable_ran_art()
	var ok := rig.get_bone_count() == 17 and rig.head_attach.bone_idx == 4 and rig.wrist.bone_idx == 13
	if present:
		ok = ok and rig._ran_parts.size() == 4 and not rig.body.visible
		if cap_present:ok = ok and is_instance_valid(rig._ran_cap)
		for part in rig._ran_parts:
			ok = ok and part.skin == rig.binding and part.get_node(part.skeleton) == rig and part.material_override == null
	else:
		ok = ok and rig._ran_parts.is_empty() and rig.body.visible
	for level in [1,2,0]:
		rig.set_detail(level)
		var authored: bool = present and level == 0
		ok = ok and rig.body.mesh != null and rig.body.visible != authored
		for part in rig._ran_parts:
			ok = ok and part.visible == authored
	rig.outfit(1)
	ok = ok and rig.body.visible
	rig.outfit(0)
	ok = ok and rig.body.visible != present
	rig.free()
	print("RAN ", "authored" if present else "legacy", " set: ", "PASS" if ok else "FAIL")
	quit(0 if ok else 1)
