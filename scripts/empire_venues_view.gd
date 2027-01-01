extends Node3D
## Lightweight Distance-Culled 3D Exterior Facade Builder for All 120 Ownable Venues.
## Generates distinct architectural silhouettes for Garment Factories, Manufacturing Plants,
## Food Plants, Car/Bike Dealerships, Restaurants, Showrooms, Shop Hubs, Logistics Depots,
## Corporate HQs, and Extra Homes across the 5 world regions (Dhaka, Madhabdi, Village, Hill, Coast).
## Distance-culled at 280m to keep Android ARM64 / Vivo Y17s FPS smooth.

const CULL_DIST := 280.0

const REGION_ORIGIN := {
	"Dhaka":    Vector2(280.0, -360.0),
	"Madhabdi": Vector2(5340.0, 4050.0),
	"Village":  Vector2(-5180.0, 4760.0),
	"Hill":     Vector2(-4620.0, -5520.0),
	"Coast":    Vector2(-2280.0, 6860.0),
}

const ARCHETYPES := {
	"garment_factory":       {"size": Vector3(26.0, 9.5, 16.0),  "wall": Color("cbd5e1"), "accent": Color("0284c7"), "roof": "sawtooth"},
	"manufacturing_factory": {"size": Vector3(24.0, 10.0, 16.0), "wall": Color("94a3b8"), "accent": Color("ea580c"), "roof": "stack"},
	"food_factory":          {"size": Vector3(22.0, 8.5, 14.0),  "wall": Color("fef3c7"), "accent": Color("16a34a"), "roof": "silo"},
	"car_dealership":        {"size": Vector3(20.0, 6.2, 13.0),  "wall": Color("e2e8f0"), "accent": Color("2563eb"), "roof": "glass"},
	"bike_dealership":       {"size": Vector3(14.0, 5.4, 10.0),  "wall": Color("1f2937"), "accent": Color("ef4444"), "roof": "glass"},
	"restaurant":            {"size": Vector3(14.0, 5.2, 10.0),  "wall": Color("fed7aa"), "accent": Color("c2410c"), "roof": "awning"},
	"showroom":              {"size": Vector3(16.0, 6.0, 11.0),  "wall": Color("f1f5f9"), "accent": Color("7c3aed"), "roof": "glass"},
	"shop_hub":              {"size": Vector3(18.0, 6.5, 12.0),  "wall": Color("e5e7eb"), "accent": Color("0d9488"), "roof": "awning"},
	"logistics":             {"size": Vector3(28.0, 8.0, 18.0),  "wall": Color("64748b"), "accent": Color("facc15"), "roof": "dock"},
	"company_hq":            {"size": Vector3(18.0, 24.0, 14.0), "wall": Color("1e3a5f"), "accent": Color("38bdf8"), "roof": "tower"},
	"home":                  {"size": Vector3(11.0, 7.2, 10.0),  "wall": Color("f5f0e1"), "accent": Color("0f766e"), "roof": "flat"},
}

var world
var entries: Array = []
var _mats: Dictionary = {}

func _ready() -> void:
	name = "EmpireVenuesView"

func _mat(col: Color, rough: float = 0.78, metal: float = 0.0) -> StandardMaterial3D:
	var key := "%s_%.2f_%.2f" % [col.to_html(), rough, metal]
	if not _mats.has(key):
		var m := StandardMaterial3D.new()
		m.albedo_color = col
		m.roughness = rough
		m.metallic = metal
		_mats[key] = m
	return _mats[key]

func _box(parent: Node3D, pos: Vector3, size: Vector3, mat: Material) -> void:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	mi.material_override = mat
	mi.position = pos
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)

func _build_facade(venue: Dictionary, pos: Vector3) -> Node3D:
	var vt := str(venue.get("type", "shop_hub"))
	var spec: Dictionary = ARCHETYPES.get(vt, ARCHETYPES["shop_hub"])
	var sz: Vector3 = spec.size
	var wall_m := _mat(spec.wall, 0.80)
	var acc_m := _mat(spec.accent, 0.55)
	var glass_m := _mat(Color("38bdf8"), 0.20, 0.35)
	var dark_m := _mat(Color("1f2937"), 0.75)

	var root := Node3D.new()
	root.name = "Venue_" + str(venue.get("id", "x"))
	root.position = pos
	root.visible = false

	# Main structure + signboard band
	_box(root, Vector3(0.0, sz.y * 0.5, 0.0), sz, wall_m)
	_box(root, Vector3(0.0, sz.y - 0.9, sz.z * 0.5 + 0.18), Vector3(sz.x * 0.88, 1.1, 0.36), acc_m)

	# Distinct archetype silhouette
	match str(spec.roof):
		"sawtooth":
			for k in 3:
				_box(root, Vector3(-sz.x * 0.28 + float(k) * sz.x * 0.28, sz.y + 1.1, 0.0), Vector3(sz.x * 0.24, 2.2, sz.z * 0.82), acc_m)
		"stack":
			_box(root, Vector3(sz.x * 0.32, sz.y + 4.0, -sz.z * 0.2), Vector3(1.8, 8.0, 1.8), dark_m)
		"silo":
			_box(root, Vector3(-sz.x * 0.28, sz.y + 2.5, -sz.z * 0.15), Vector3(3.2, 5.0, 3.2), _mat(Color("cbd5e1"), 0.45, 0.4))
			_box(root, Vector3(-sz.x * 0.10, sz.y + 2.0, -sz.z * 0.15), Vector3(2.8, 4.0, 2.8), _mat(Color("cbd5e1"), 0.45, 0.4))
		"glass":
			_box(root, Vector3(0.0, sz.y * 0.42, sz.z * 0.5 + 0.12), Vector3(sz.x * 0.82, sz.y * 0.62, 0.22), glass_m)
		"awning":
			_box(root, Vector3(0.0, 3.1, sz.z * 0.5 + 1.1), Vector3(sz.x * 0.92, 0.35, 2.2), acc_m)
		"dock":
			for k in 3:
				_box(root, Vector3(-sz.x * 0.28 + float(k) * sz.x * 0.28, 2.2, sz.z * 0.5 + 0.15), Vector3(4.6, 4.2, 0.28), dark_m)
		"tower":
			_box(root, Vector3(0.0, sz.y + 1.2, 0.0), Vector3(sz.x * 0.55, 2.4, sz.z * 0.55), acc_m)
			_box(root, Vector3(0.0, sz.y * 0.5, sz.z * 0.5 + 0.12), Vector3(sz.x * 0.78, sz.y * 0.82, 0.2), glass_m)
		_:
			_box(root, Vector3(0.0, sz.y + 0.35, 0.0), Vector3(sz.x + 0.6, 0.7, sz.z + 0.6), acc_m)

	return root

# Venue coordinates also drive ambience. Reposition the decorative shell
# when its footprint crosses a street. Check the warped grid once at setup.
func _overlaps_street(pos: Vector3, spec: Dictionary) -> bool:
	var size: Vector3 = spec.size
	var half := Vector2(size.x, size.z) * 0.5 + Vector2(0.4, 0.4)
	if spec.roof == "awning":
		half.y += 1.8
	var center := Vector2(pos.x, pos.z)
	var layout = world.city.layout
	var corners := [Vector2(-half.x, -half.y), Vector2(half.x, -half.y), half, Vector2(-half.x, half.y)]
	for edge in 4:
		var a: Vector2 = corners[edge]
		var b: Vector2 = corners[(edge + 1) % 4]
		var steps := ceili(a.distance_to(b) / 4.0)
		for i in range(steps + 1):
			var p: Vector2 = layout.logical(center + a.lerp(b, float(i) / steps))
			var offset := (p - (p / 100.0).round() * 100.0).abs()
			if minf(offset.x, offset.y) <= layout.ROAD + 1.5:
				return true
	return false

func _bounds(pos: Vector3, spec: Dictionary) -> Rect2:
	var span := Vector2(spec.size.x, spec.size.z) + Vector2(1.0, 4.5)
	return Rect2(Vector2(pos.x, pos.z) - span * 0.5, span)

func _place_shell(pos: Vector3, spec: Dictionary, used: Array[Rect2]) -> Vector3:
	# Check adjacent plots without moving the gameplay or audio anchor.
	for radius in [12.0, 22.0, 32.0, 42.0, 52.0, 62.0]:
		for step in 8:
			var offset: Vector2 = Vector2.RIGHT.rotated(step * PI / 4.0) * radius
			var candidate := pos + Vector3(offset.x, 0, offset.y)
			var rect := _bounds(candidate, spec)
			var busy := false
			for other in used:
				if rect.intersects(other):
					busy = true
					break
			if busy or _overlaps_street(candidate, spec):
				continue
			var layout = world.city.layout
			var p: Vector2 = layout.logical(Vector2(candidate.x, candidate.z))
			if layout.water_depth(p) > 0.1:
				continue
			candidate.y = layout.ground(p)
			used.append(rect)
			return candidate
	return Vector3.INF

func setup(game) -> void:
	world = game
	for ch in get_children():
		remove_child(ch)
		ch.queue_free()
	entries.clear()
	if world == null or world.get("commerce_empire_m") == null:
		return
	var emp = world.commerce_empire_m
	var region_idx := {"Dhaka": 0, "Madhabdi": 0, "Village": 0, "Hill": 0, "Coast": 0}
	var used: Array[Rect2] = []
	var pending := []
	for v in emp.VENUES:
		var reg := str(v.get("region", "Dhaka"))
		var idx: int = int(region_idx.get(reg, 0))
		region_idx[reg] = idx + 1
		var orig: Vector2 = REGION_ORIGIN.get(reg, Vector2(280.0, -360.0))
		var col := idx % 6
		var row := idx / 6
		var pos := Vector3(orig.x + float(col) * 44.0, 0.0, orig.y + float(row) * 38.0)
		var spec: Dictionary = ARCHETYPES.get(str(v.get("type", "")), ARCHETYPES["shop_hub"])
		var blocked := _overlaps_street(pos, spec)
		pending.append([v, pos, spec, blocked])
		if not blocked:
			used.append(_bounds(pos, spec))
	for item in pending:
		var v: Dictionary = item[0]
		var pos: Vector3 = item[1]
		var visual: Vector3 = _place_shell(pos, item[2], used) if item[3] else pos
		var node: Node3D
		if not visual.is_finite():
			node = Node3D.new()
			node.name = "Venue_" + str(v.id)
			node.position = pos
		else:
			node = _build_facade(v, visual)
		add_child(node)
		entries.append({"id": str(v.id), "type": str(v.get("type", "")), "node": node, "pos": pos})

func venue_node_count() -> int:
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
