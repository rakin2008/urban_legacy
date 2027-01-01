extends RefCounted
## Optional authored starter set. Never attach an imported skeleton or run imported scripts.
const DIR := "res://assets/cast/modular/ran/"
const PARTS := ["ran_body", "shirt_tee", "pants_jeans", "shoes_sneaker"]
const CAP := "cap_baseball"
static var _checked := false
static var _meshes := {}

# GLTF bind order is not necessarily Godot Skeleton3D traversal order.
# The live rig uses an indexed Skin, so check the actual bind table by name.
static func _compatible(mi: MeshInstance3D, rig: Skeleton3D) -> bool:
	var skin := mi.skin
	if skin == null or skin.get_bind_count() != 17 or mi.skeleton.is_empty():
		return false
	var sk := mi.get_node_or_null(mi.skeleton) as Skeleton3D
	if sk == null or sk.get_bone_count() != 17:
		return false
	for i in 17:
		var name_in_skin := skin.get_bind_name(i)
		var bone := sk.find_bone(name_in_skin) if not name_in_skin.is_empty() else skin.get_bind_bone(i)
		if bone < 0 or bone >= 17 or sk.get_bone_name(bone) != rig.get_bone_name(i):
			return false
		var parent := sk.get_bone_parent(bone)
		var expected := rig.get_bone_parent(i)
		if (parent < 0) != (expected < 0):
			return false
		if parent >= 0 and sk.get_bone_name(parent) != rig.get_bone_name(expected):
			return false
		var rest := rig.get_bone_global_rest(i)
		for pose in [sk.get_bone_global_rest(bone), skin.get_bind_pose(i).affine_inverse()]:
			if not pose.is_finite() or not pose.basis.is_equal_approx(rest.basis) or pose.origin.distance_to(rest.origin) > 0.002:
				return false
	return true

static func _extract(root: Node, rig: Skeleton3D, prop: bool) -> Mesh:
	var nodes := root.find_children("*","MeshInstance3D",true,false)
	if root is MeshInstance3D:
		nodes.append(root)
	if nodes.size() != 1:
		return null
	var mi := nodes[0] as MeshInstance3D
	var mesh := mi.mesh as ArrayMesh
	if mesh == null or mesh.get_surface_count() == 0:
		return null
	var node: Node = mi
	while node != null:
		if node is Node3D and not node.transform.is_equal_approx(Transform3D.IDENTITY):
			return null
		node = node.get_parent()
	if prop:
		if mi.skin != null:return null
	elif not _compatible(mi,rig):
		return null
	for i in mesh.get_surface_count():
		if mesh.surface_get_material(i) == null or mesh.surface_get_primitive_type(i) != Mesh.PRIMITIVE_TRIANGLES:
			return null
		var a := mesh.surface_get_arrays(i)
		if a[Mesh.ARRAY_TEX_UV] == null or a[Mesh.ARRAY_NORMAL] == null:
			return null
		if prop:continue
		var bones = a[Mesh.ARRAY_BONES]
		var weights = a[Mesh.ARRAY_WEIGHTS]
		if bones == null or weights == null or bones.size() != 4 * a[Mesh.ARRAY_VERTEX].size() or weights.size() != bones.size():
			return null
		for offset in range(0,bones.size(),4):
			var total := 0.0
			for j in range(offset,offset+4):
				if bones[j] < 0 or bones[j] >= 17 or not is_finite(weights[j]) or weights[j] < 0.0:
					return null
				total += weights[j]
			if absf(total - 1.0) > 0.005:return null
	return mesh

static func _read(part: String, rig: Skeleton3D) -> Mesh:
	var path := DIR + part + ".glb"
	if not ResourceLoader.exists(path):return null
	var scene := load(path) as PackedScene
	if scene == null:return null
	var root := scene.instantiate()
	if root == null:return null
	var mesh := _extract(root,rig,part == CAP)
	root.free()
	if mesh == null:push_warning("Incompatible RAN mesh: " + path)
	return mesh

static func get_set(rig: Skeleton3D) -> Dictionary:
	if _checked:return _meshes
	_checked = true
	if not ResourceLoader.exists(DIR + "ran_body.glb"):return {}
	var pending := {}
	for part in PARTS:
		var mesh := _read(part,rig)
		if mesh == null:
			push_warning("Using original RAN outfit. Missing or invalid " + part + ".glb")
			return {}
		pending[part] = mesh
	var cap := _read(CAP,rig)
	if cap != null:pending[CAP] = cap
	_meshes = pending
	return _meshes
