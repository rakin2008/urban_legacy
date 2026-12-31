extends Node3D
## Procedural Lightweight 3D Avatar Builder for the 17 Villain Pack Characters (ULC_01..ULC_17).
## Strictly original fictional silhouettes & outfits driven by urban_cast/data/factions.json
## (zero private photos inside res://). Distance-culled at 120m for Android ARM64 performance.

const CULL_DIST := 120.0

# Original fictional outfit palettes matching each character's outfit_bn description.
const OUTFIT_COLORS := {
	"ULC_01": {"top": Color("7f1d1d"), "trim": Color("d97706"), "pants": Color("1f2937"), "acc": "collar"},
	"ULC_02": {"top": Color("4b5563"), "trim": Color("dc2626"), "pants": Color("111827"), "acc": "helmet"},
	"ULC_03": {"top": Color("881337"), "trim": Color("0f172a"), "pants": Color("1e293b"), "acc": "gloves"},
	"ULC_04": {"top": Color("18181b"), "trim": Color("b91c1c"), "pants": Color("27272a"), "acc": "badge"},
	"ULC_05": {"top": Color("78350f"), "trim": Color("84cc16"), "pants": Color("1e293b"), "acc": "armband"},
	"ULC_06": {"top": Color("f5f0e1"), "trim": Color("b91c1c"), "pants": Color("1f2937"), "acc": "jersey7"},
	"ULC_07": {"top": Color("60a5fa"), "trim": Color("334155"), "pants": Color("1e293b"), "acc": "pouch"},
	"ULC_08": {"top": Color("111827"), "trim": Color("d97706"), "pants": Color("1f2937"), "acc": "stripe"},
	"ULC_09": {"top": Color("1e3a5f"), "trim": Color("cbd5e1"), "pants": Color("0f172a"), "acc": "pin"},
	"ULC_10": {"top": Color("1d4ed8"), "trim": Color("e2e8f0"), "pants": Color("1e293b"), "acc": "keys"},
	"ULC_11": {"top": Color("f3f4f6"), "trim": Color("16a34a"), "pants": Color("1f2937"), "acc": "wrist"},
	"ULC_12": {"top": Color("0d9488"), "trim": Color("0f172a"), "pants": Color("1e293b"), "acc": "headset"},
	"ULC_13": {"top": Color("111827"), "trim": Color("94a3b8"), "pants": Color("09090b"), "acc": "tie"},
	"ULC_14": {"top": Color("2563eb"), "trim": Color("38bdf8"), "pants": Color("111827"), "acc": "band"},
	"ULC_15": {"top": Color("f8fafc"), "trim": Color("a78bfa"), "pants": Color("334155"), "acc": "watch"},
	"ULC_16": {"top": Color("18181b"), "trim": Color("e2e8f0"), "pants": Color("1f2937"), "acc": "lanyard"},
	"ULC_17": {"top": Color("7dd3fc"), "trim": Color("1e3a8a"), "pants": Color("1e293b"), "acc": "stripe"},
}

var world
var entries: Array = []
var _shared_mats: Dictionary = {}
var _skin_mat: StandardMaterial3D
var _hair_mat: StandardMaterial3D

func _ready() -> void:
	name = "RvBCastView"

func _mat(col: Color, rough: float = 0.72) -> StandardMaterial3D:
	var key := col.to_html() + "_" + str(snappedf(rough, 0.05))
	if not _shared_mats.has(key):
		var m := StandardMaterial3D.new()
		m.albedo_color = col
		m.roughness = rough
		_shared_mats[key] = m
	return _shared_mats[key]

func _box(parent: Node3D, pos: Vector3, size: Vector3, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	mi.material_override = mat
	mi.position = pos
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi

func build_avatar(ulc_id: String, display_alias: String = "") -> Node3D:
	var spec: Dictionary = OUTFIT_COLORS.get(ulc_id, {"top": Color("475569"), "trim": Color("ef4444"), "pants": Color("1e293b"), "acc": ""})
	if _skin_mat == null:
		_skin_mat = _mat(Color("b9825c"), 0.65)
	if _hair_mat == null:
		_hair_mat = _mat(Color("1c1917"), 0.80)
	var top_m := _mat(spec.top, 0.72)
	var trim_m := _mat(spec.trim, 0.55)
	var pants_m := _mat(spec.pants, 0.82)

	var root := Node3D.new()
	root.name = "Avatar_" + ulc_id
	root.set_meta("ulc_id", ulc_id)
	root.set_meta("alias", display_alias)

	# Stylized realistic-proportion composite mannequin (legs, torso, arms, head, hair, trim)
	_box(root, Vector3(-0.11, 0.43, 0.0), Vector3(0.16, 0.86, 0.17), pants_m)
	_box(root, Vector3(0.11, 0.43, 0.0), Vector3(0.16, 0.86, 0.17), pants_m)
	_box(root, Vector3(0.0, 1.15, 0.0), Vector3(0.42, 0.62, 0.24), top_m)
	_box(root, Vector3(-0.29, 1.14, 0.0), Vector3(0.13, 0.56, 0.14), top_m)
	_box(root, Vector3(0.29, 1.14, 0.0), Vector3(0.13, 0.56, 0.14), top_m)
	_box(root, Vector3(0.0, 1.60, 0.0), Vector3(0.22, 0.25, 0.22), _skin_mat)
	_box(root, Vector3(0.0, 1.72, -0.01), Vector3(0.23, 0.08, 0.24), _hair_mat)

	# Unique outfit accessory / faction trim
	match str(spec.get("acc", "")):
		"helmet":
			_box(root, Vector3(0.0, 1.65, 0.0), Vector3(0.28, 0.24, 0.28), trim_m)
		"headset":
			_box(root, Vector3(0.0, 1.75, 0.0), Vector3(0.26, 0.04, 0.06), trim_m)
			_box(root, Vector3(-0.13, 1.62, 0.0), Vector3(0.04, 0.09, 0.09), trim_m)
			_box(root, Vector3(0.13, 1.62, 0.0), Vector3(0.04, 0.09, 0.09), trim_m)
		"tie":
			_box(root, Vector3(0.0, 1.24, 0.13), Vector3(0.06, 0.36, 0.02), trim_m)
		"lanyard":
			_box(root, Vector3(0.0, 1.22, 0.13), Vector3(0.18, 0.26, 0.02), trim_m)
		"armband":
			_box(root, Vector3(0.29, 1.26, 0.0), Vector3(0.15, 0.07, 0.16), trim_m)
		"pouch":
			_box(root, Vector3(0.18, 0.88, 0.12), Vector3(0.14, 0.12, 0.08), trim_m)
		"pin":
			_box(root, Vector3(0.11, 1.32, 0.13), Vector3(0.05, 0.05, 0.02), trim_m)
		"collar", "stripe", "jersey7", "badge":
			_box(root, Vector3(0.0, 1.39, 0.13), Vector3(0.32, 0.08, 0.02), trim_m)
		_:
			_box(root, Vector3(0.0, 1.35, 0.13), Vector3(0.26, 0.05, 0.02), trim_m)

	return root

func setup(game) -> void:
	world = game
	for ch in get_children():
		remove_child(ch)
		ch.queue_free()
	entries.clear()
	if world == null or world.get("red_vs_blue_w") == null:
		return
	var rvb = world.red_vs_blue_w
	var ulc_list: Array = rvb.cast_db.all_characters()
	# Place deterministic fictional showcase/encounter positions outside core spawn road.
	var region_anchors := {
		"old_dhaka": Vector3(-320.0, 0.0, 260.0),
		"dhaka": Vector3(160.0, 0.0, -180.0),
		"mirpur": Vector3(-110.0, 0.0, 95.0),
		"fictional_hostel": Vector3(-62.0, 0.0, -14.0),
		"gazipur": Vector3(260.0, 0.0, -420.0),
		"madhabdi": Vector3(5220.0, 0.0, 3910.0),
		"bogura": Vector3(-480.0, 0.0, -340.0),
		"bogura_mirpur": Vector3(-240.0, 0.0, -210.0),
		"mirpur_bogura": Vector3(-210.0, 0.0, -195.0),
		"noakhali_rural": Vector3(-2320.0, 0.0, 6820.0),
	}
	for i in ulc_list.size():
		var c: Dictionary = ulc_list[i]
		var cid := str(c.get("id", ""))
		var alias := str(c.get("display_alias", cid))
		var rhint := str(c.get("region_hint", "mirpur"))
		var base_p: Vector3 = region_anchors.get(rhint, Vector3(-110.0, 0.0, 95.0))
		var pos := base_p + Vector3(float(i % 4) * 3.8, 0.0, float(i / 4) * 3.4)
		var av := build_avatar(cid, alias)
		av.position = pos
		av.visible = false
		add_child(av)
		entries.append({"id": cid, "alias": alias, "node": av, "pos": pos})

func avatar_count() -> int:
	return entries.size()

func sync() -> void:
	if world == null or world.player == null:
		return
	var p: Vector3 = world.player.position
	var hide_all: bool = world.indoor >= 0
	for e in entries:
		var n: Node3D = e.node
		if is_instance_valid(n):
			n.visible = (not hide_all) and p.distance_to(e.pos) <= CULL_DIST
