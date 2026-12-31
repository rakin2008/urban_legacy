extends Node3D
## Standalone E.1 geometry and lift prototype. Not yet connected to world.gd.
const LEVELS = 7
const HEIGHT = 3.4
var cabin: AnimatableBody3D
var gates: Array[Node3D] = []
var current_floor: int = 0
var target_floor: int = 0
var moving: bool = false
var dwell: float = 0.0

func block(parent: Node3D, at: Vector3, size: Vector3, tint: Color, solid: bool = true) -> Node3D:
	var node := Node3D.new()
	parent.add_child(node)
	node.position = at
	var visual := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	visual.mesh = mesh
	var mat := StandardMaterial3D.new()
	mat.albedo_color = tint
	mat.roughness = 0.85
	visual.material_override = mat
	node.add_child(visual)
	if solid:
		var body := StaticBody3D.new()
		var collider := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = size
		collider.shape = shape
		body.add_child(collider)
		node.add_child(body)
	return node

func sign_at(parent: Node3D, at: Vector3, words: String) -> void:
	var tag := Label3D.new()
	tag.text = words
	tag.font_size = 48
	tag.pixel_size = 0.007
	parent.add_child(tag)
	tag.position = at

func _ready() -> void:
	var concrete := Color("b8b4a7")
	var wall := Color("e0d9c9")
	var wood := Color("876747")
	for f in range(LEVELS):
		var y: float = f * HEIGHT
		# Main floor ends before the separate lift shaft.
		block(self, Vector3(0,y-0.12,0),Vector3(12,0.24,10),concrete)
		block(self,Vector3(-6,y+1.5,0),Vector3(0.2,3,10),wall)
		block(self,Vector3(0,y+1.5,-5),Vector3(12,3,0.2),wall)
		block(self,Vector3(0,y+1.5,5),Vector3(12,3,0.2),wall)
		for z in [-3.5,3.5]:
			block(self,Vector3(6,y+1.5,z),Vector3(0.2,3,3),wall)
		var gate := block(self,Vector3(6,y+1.25,0),Vector3(0.18,2.5,4),Color("65717b"))
		gates.append(gate)
		sign_at(self,Vector3(4.8,y+2.6,-2.5),"HOSTEL / FLOOR %d" % (f+1))
		for z in [-3.0,3.0]:
			block(self,Vector3(-3,y+0.3,z),Vector3(1.1,0.6,2.1),wood)
			block(self,Vector3(-3,y+0.66,z),Vector3(1.05,0.12,2),Color("b5c8cf"))
			block(self,Vector3(-1,y+0.75,z),Vector3(1.2,0.12,0.7),wood)
	# Enclosed shaft, with opening toward the landing.
	block(self,Vector3(9.3,11.8,0),Vector3(0.2,24,4),wall)
	for z in [-2.1,2.1]:
		block(self,Vector3(7.6,11.8,z),Vector3(3.2,24,0.2),wall)
	cabin = AnimatableBody3D.new()
	add_child(cabin)
	cabin.position = Vector3(7.6,0,0)
	var mesh := BoxMesh.new()
	mesh.size = Vector3(3.2,0.24,4)
	var visual := MeshInstance3D.new()
	visual.mesh = mesh
	visual.position.y = -0.12
	cabin.add_child(visual)
	var collider := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = mesh.size
	collider.shape = shape
	collider.position.y = -0.12
	cabin.add_child(collider)
	# Separate college building with three furnished zones.
	for i in range(3):
		var x: float = -24.0 - i * 10.0
		block(self,Vector3(x,-0.12,0),Vector3(10,0.24,10),concrete)
		block(self,Vector3(x,1.5,-5),Vector3(10,3,0.2),wall)
		sign_at(self,Vector3(x,2.5,-4.8),["CLASSROOM","LIBRARY","CANTEEN"][i])
		for j in range(4):
			for k in range(2):
				var at := Vector3(x-2.5+k*4,0.75,-3+j*2)
				block(self,at,Vector3(2,0.15,0.8),wood)
				block(self,at-Vector3(0,0.4,0),Vector3(0.2,0.8,0.2),wood)
	open_gate(0)

func open_gate(floor_index: int) -> void:
	gates[floor_index].position.z = 4.1

func close_gate(floor_index: int) -> void:
	gates[floor_index].position.z = 0.0

func request_floor(floor_index: int) -> bool:
	if floor_index < 0 or floor_index >= LEVELS or moving or dwell > 0.0:
		return false
	if floor_index == current_floor:
		return true
	close_gate(current_floor)
	target_floor = floor_index
	moving = true
	return true

func _physics_process(delta: float) -> void:
	if dwell > 0.0:
		dwell = maxf(0.0,dwell-delta)
	if not moving:
		return
	var next_y := move_toward(cabin.position.y,target_floor*HEIGHT,2.0*delta)
	cabin.position.y = next_y
	if is_equal_approx(next_y,target_floor*HEIGHT):
		current_floor = target_floor
		moving = false
		open_gate(current_floor)
		dwell = 1.0
