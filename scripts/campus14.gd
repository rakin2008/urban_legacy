extends RefCounted
# Seven physical storeys occupy a separate streamed interior, as in the existing room system.
const Kit=preload("res://tools/mesh_kit.gd")
const LEVELS=["Reception","Dining hall","Study lounge","Residence A","Residence B","Library","Roof garden"]
const HEIGHT=4.2
const CAR=Vector3(9.4,0,-7.25)
const OFFICE_POINT=Vector3(0,0,-5.8)
const REC_POINT=Vector3(6.8,0,0.3)
const CLASS_POINT=Vector3(-7.2,0,3.9)
const TASK_POINT=Vector3(5.3,0,4.5)
const PANEL=Vector3(9.4,0,-4.1)
const WALL=Color("dfd9cb")
const TRIM=Color("365d68")
const WOOD=Color("a27b55")
const STEEL=Color("8d969a")
const TILE=Color("bdc3bd")
var g
var current:=0
var target:=0
var travelling:=false
var time:=0.
var start_y:=0.
var cabin:Node3D
var door_left:MeshInstance3D
var door_right:MeshInstance3D
var landings:Array=[]
var plates:Array=[]
var floor_count:=0
var labels:Array=[]
var cached:Dictionary={}
var resident:Node3D
var activity_ai:=preload("res://scripts/student_ai18.gd").new()
var routine_slot:=-1
var college_students:Array=[]
var student_routes:Array=[]
var student_targets:Array=[]
var student_schedule:=-1
func box(k,x:float,y:float,z:float,w:float,h:float,d:float,c:Color,solid:bool=false):
	k.box(x,y,z,w,h,d,c,solid)
func sign_text(k,x:float,y:float,z:float,s:String,scale:float=.34):
	k.signboard(x,y,z,s,scale,"f3eee0")
func desk(k,x:float,y:float,z:float,w:float=2.0):
	box(k,x,y+.8,z,w,.10,.78,WOOD,true)
	for side in [-1,1]:
		box(k,x+side*(w*.5-.13),y+.39,z,.09,.78,.62,STEEL,true)
	box(k,x,y+.45,z+.91,.73,.11,.65,TRIM,true)
	box(k,x,y+.75,z+1.19,.73,.67,.10,TRIM,true)
	for a in [-.28,.28]:
		for b in [-.24,.24]:
			box(k,x+a,y+.20,z+.91+b,.062,.40,.062,STEEL)
	box(k,x,y+.87,z,.45,.04,.32,Color("f0ead2"))
func shelves(k,x:float,y:float,z:float):
	box(k,x,y+1.2,z,3.5,2.4,.47,WOOD,true)
	for row in 4:
		for j in 11:
			var h:=.29+.05*((row+j)%3)
			box(k,x-1.5+j*.30,y+.27+row*.5+h*.5,z+.24,.23,h,.20,[Color("627e93"),Color("ac8462"),Color("793c42"),Color("9c9f78")][(j+row)%4])
func bed(k,x:float,y:float,z:float,tint:Color):
	box(k,x,y+.32,z,2.15,.64,1.32,WOOD,true)
	box(k,x,y+.72,z,2.1,.19,1.27,Color("e7e1cb"),true)
	box(k,x+.64,y+.86,z,.58,.18,1.03,Color("d5d4ce"))
	box(k,x-.46,y+.84,z,1.1,.12,1.24,tint)
func shell(k,y:float,hostel:bool):
	# Floor slab leaves a real elevator shaft opening in hostel.
	if hostel:
		box(k,-2.1,y-.12,0,19.8,.24,20,TILE,true)
		box(k,9.9,y-.12,2.5,4.2,.24,15,TILE,true)
	else:box(k,0,y-.12,0,24,.24,20,TILE,true)
	for x in range(-11,12,2):
		for z in range(-9,10,2):
			if hostel and x>=7 and z<-4:continue
			box(k,x,y+.006,z,1.94,.012,1.94,TILE.lightened(.035 if (x+z)%4==0 else .0))
	for side in [-1,1]:
		box(k,side*12,y+2.1,0,.24,4.2,20,WALL,true)
		box(k,0,y+2.1,side*10,24,4.2,.24,WALL,true)
		box(k,side*11.83,y+.38,0,.07,.76,20,TRIM)
		for z in [-7,-1,5]:
			box(k,side*11.82,y+2.43,z,.10,1.65,3.0,Color("a3c4cf"))
			box(k,side*11.72,y+2.43,z,.08,1.65,.09,STEEL)
			box(k,side*11.72,y+2.43,z,.08,.08,3.0,STEEL)
	for x in [-8,0,8]:
		for z in [-3,4]:
			box(k,x,y+4.02,z,2.9,.09,.32,Color("e7e9df"))
	if not hostel:box(k,0,y+4.22,0,24,.24,20,WALL,true)
func partition(k,y:float,x:float):
	# Two openings along a corridor, not sealed room boxes.
	for part in [[-7.5,5.0],[-.1,5.4],[7.4,5.2]]:
		box(k,x,y+2.1,part[0],.20,4.2,part[1],WALL,true)
		box(k,x,y+.5,part[0],.24,1.,part[1],TRIM)
	for z in [-3.8,3.8]:
		box(k,x,y+3.65,z,.25,1.1,2.3,TRIM,true)
func college_mesh():
	var k=Kit.new()
	shell(k,0.,false)
	partition(k,0.,-3.4)
	partition(k,0.,3.4)
	for side in [-1,1]:
		box(k,side*7.7,2.1,0,8.4,4.2,.20,WALL,true)
		for x in [side*5.3,side*9.0]:
			for z in [3.1,6.6]:desk(k,x,0.,z,2.1)
		box(k,side*7.6,2.4,.19,6.3,1.4,.12,Color("254b42"))
		box(k,side*7.6,.97,.65,2.5,.17,.75,WOOD,true)
	for x in [5.8,9.7]:
		shelves(k,x,0.,-9.3)
		desk(k,x,0.,-5.,2.4)
	for z in [-7.5,-4.0]:
		for x in [-5.8,-9.4]:desk(k,x,0.,z,2.0)
	box(k,0,.62,-7.8,3.4,1.24,.9,WOOD,true)
	sign_text(k,0,2.2,-8.3,"COLLEGE OFFICE",.30)
	box(k,0,2.8,-9.74,5.8,1.5,.12,TRIM)
	sign_text(k,0,2.8,-9.65,"COMMERCE COLLEGE",.57)
	for data in [[-6.8,.12,"CLASSROOM A"],[6.8,.12,"CLASSROOM B"],[-7.2,-9.65,"CANTEEN"],[7.2,-9.65,"LIBRARY"]]:
		sign_text(k,data[0],3.45,data[1],data[2],.37)
	box(k,0,1.4,9.76,3.0,2.8,.12,TRIM)
	sign_text(k,0,3.3,9.58,"EXIT",.42)
	return k.mesh()
func hostel_mesh():
	var k=Kit.new()
	for i in 7:
		var y:=i*HEIGHT
		shell(k,y,true)
		# Elevator shaft: the visible hole has solid walls except the gated front.
		box(k,7.56,y+2.1,-7.4,.16,4.2,4.8,STEEL,true)
		box(k,11.68,y+2.1,-7.4,.16,4.2,4.8,STEEL,true)
		box(k,9.62,y+2.1,-9.73,4.12,4.2,.20,STEEL,true)
		box(k,9.62,y+3.55,-5.,4.12,1.30,.20,TRIM,true)
		box(k,7.92,y+1.45,-5.,.70,2.9,.20,TRIM,true)
		box(k,11.32,y+1.45,-5.,.70,2.9,.20,TRIM,true)
		box(k,0,y+2.85,-9.7,8.5,.8,.14,TRIM)
		sign_text(k,0,y+2.85,-9.60,"L"+str(i+1)+"   /   "+LEVELS[i].to_upper(),.48)
		for s in [-1,1]:
			box(k,s*10.4,y+.43,7.6,1.55,.86,.70,TRIM,true)
		if i>0:
			box(k,TASK_POINT.x,y+.025,TASK_POINT.z,1.5,.05,1.5,Color("6aa3a0"))
			box(k,TASK_POINT.x,y+.4,TASK_POINT.z+1.15,1.4,.8,.45,WOOD,true)
		if i in [1,2,3,4,5,6]:
			for x in [8.,10.3]:
				if i==3:bed(k,x,y,5.38,TRIM)
				elif i==4:
					bed(k,x,y,8.35,TRIM)
					desk(k,x,y,4.47,1.3)
				elif i==6:box(k,x,y+.18,5.38,.85,.36,.50,WOOD,true)
				else:desk(k,x,y,4.47,1.30)
		match i:
			0:
				box(k,-5,y+.62,-5.8,5,1.24,1.0,WOOD,true)
				box(k,-5,y+1.28,-5.8,5.14,.12,1.1,STEEL)
				sign_text(k,-5,y+2.4,-6.5,"RECEPTION",.40)
				for x in [-8.,-4.]:desk(k,x,y,4.,2.5)
			1:
				for x in [-8.,-3.,2.]:
					for z in [-2.,3.,7.]:desk(k,x,y,z,2.5)
				box(k,-6,y+.62,-8.,7,1.24,1.05,WOOD,true)
			2,5:
				if i==2:
					for x in [5.,8.]:
						desk(k,x,y,-2.,1.8)
						box(k,x,y+1.22,-2.2,.62,.44,.08,Color("213b49"))
						box(k,x,y+.89,-1.87,.50,.035,.18,Color("343f46"))
				for x in [-8.,-3.,2.]:
					shelves(k,x,y,-9.3)
					for z in [-3.,2.,6.]:desk(k,x,y,z,2.1)
			3,4:
				for x in [-8.7,-3.]:
					for z in [-4.,1.,6.]:bed(k,x,y,z,TRIM.lightened(.08*i))
				box(k,-.5,y+2.1,0,.18,4.2,10,WALL,true)
				if i==4:
					box(k,4.2,y+.76,-2.0,2.74,.12,1.52,Color("285f75"),true)
					for a in [-1.,1.]:
						for b in [-.55,.55]:box(k,4.2+a,y+.35,-2.+b,.08,.7,.08,STEEL,true)
					box(k,4.2,y+.93,-2.,.035,.22,1.52,Color("e0e4dd"))
					box(k,4.2,y+.83,-2.,2.74,.012,.025,Color("ffffff"))
					sign_text(k,4.2,y+2.3,-3.2,"TABLE TENNIS",.30)
					for x in [3.,6.]:
						box(k,x,y+.78,3.,1.2,.1,1.2,WOOD,true)
						box(k,x,y+.39,3.,.12,.78,.12,STEEL,true)
						for row in 8:
							for col in 8:
								if x==3.:box(k,x-.49+row*.14,y+.84,2.51+col*.14,.14,.014,.14,Color("eee3c9") if (row+col)%2==0 else Color("79553b"))
						if x==6.:box(k,x,y+.84,3.,1.0,.025,1.0,Color("e6c99a"))
						sign_text(k,x,y+1.65,3.4,"CHESS" if x==3. else "CARROM",.23)
			6:
				for x in [-9.,-4.,2.]:
					for z in [-5.,1.,6.]:
						box(k,x,y+.38,z,2.3,.76,1.6,WOOD,true)
						k.blob(x,y+1.15,z,.75,.90,.67,Color("619054"),8)
	# Roof ceiling caps the shaft at level seven.
	box(k,0,7*HEIGHT+.12,0,24,.24,20,WALL,true)
	return k.mesh()
func add_shapes(body:StaticBody3D,mesh:ArrayMesh):
	for entry in mesh.get_meta("solids",[]):
		var own:=body.create_shape_owner(body)
		var shape:=BoxShape3D.new()
		shape.size=entry[1]
		body.shape_owner_set_transform(own,Transform3D(Basis.IDENTITY,entry[0]))
		body.shape_owner_add_shape(own,shape)
func part(parent,pos:Vector3,size:Vector3,color:Color)->MeshInstance3D:
	var b:=BoxMesh.new()
	b.size=size
	return g.prop(parent,b,pos,color)
func install(world,id:int):
	g=world
	current=0;target=0;travelling=false;floor_count=7 if id==5 else 1
	landings.clear();plates.clear();labels.clear()
	if not cached.has(id):cached[id]=hostel_mesh() if id==5 else college_mesh()
	var mesh:MeshInstance3D=MeshInstance3D.new()
	mesh.name="CampusInterior"
	mesh.mesh=cached[id]
	mesh.material_override=g.city.room_material
	g.room.add_child(mesh)
	g.city.signs(mesh)
	add_shapes(g.room,mesh.mesh)
	if id==1:
		g.label97(g.room,CLASS_POINT+Vector3(0,1.8,0),"CLASS ATTENDANCE")
		g.label97(g.room,OFFICE_POINT+Vector3(0,1.65,-1.4),"FEE OFFICE")
		return
	cabin=Node3D.new()
	cabin.name="ElevatorCabin"
	g.room.add_child(cabin)
	cabin.position=CAR
	part(cabin,Vector3(0,-.12,0),Vector3(3.5,.24,4.1),STEEL)
	part(cabin,Vector3(0,2.98,0),Vector3(3.5,.16,4.1),Color("d6ddd7"))
	part(cabin,Vector3(-1.73,1.42,0),Vector3(.12,2.84,4.1),STEEL)
	part(cabin,Vector3(1.73,1.42,0),Vector3(.12,2.84,4.1),STEEL)
	part(cabin,Vector3(0,1.42,-2.02),Vector3(3.5,2.84,.12),STEEL)
	door_left=part(cabin,Vector3(-1.72,1.41,2.12),Vector3(1.4,2.82,.12),Color("bec8bf"))
	door_right=part(cabin,Vector3(1.72,1.41,2.12),Vector3(1.4,2.82,.12),Color("bec8bf"))
	for i in 7:
		var gate:=StaticBody3D.new()
		gate.name="Landing"+str(i)
		g.room.add_child(gate)
		gate.position=Vector3(9.62,i*HEIGHT+1.43,-5.01)
		part(gate,Vector3.ZERO,Vector3(2.72,2.86,.16),Color("a0aba9"))
		var collision:=CollisionShape3D.new()
		var shape:=BoxShape3D.new()
		shape.size=Vector3(2.72,2.86,.18)
		collision.shape=shape
		gate.add_child(collision)
		landings.append(gate)
		plates.append(collision)
		part(g.room,Vector3(11.26,i*HEIGHT+1.35,-4.83),Vector3(.20,.42,.11),Color("244450"))
		part(g.room,Vector3(11.26,i*HEIGHT+1.42,-4.75),Vector3(.10,.10,.04),Color("81c3a1"))
		var pl=g.label97(g.room,Vector3(9.62,i*HEIGHT+3.21,-4.85),"LIFT  •  "+str(i+1))
		labels.append(pl)
		if i>0:g.label97(g.room,Vector3(TASK_POINT.x,i*HEIGHT+1.65,TASK_POINT.z+1.15),"ACTIVITY POINT")
	set_gates()
	g.label97(g.room,REC_POINT+Vector3(0,4*HEIGHT+1.8,0),"RECREATION")
func reset():
	activity_ai.clear_actors()
	routine_slot=-1
	college_students.clear()
	student_routes.clear();student_targets.clear();student_schedule=-1
	resident=null
	travelling=false;current=0;target=0;floor_count=0
	cabin=null;landings.clear();plates.clear();labels.clear()
func set_gates():
	for i in landings.size():
		var opened:=i==current and not travelling
		landings[i].visible=not opened
		plates[i].set_deferred("disabled",opened)
func near_panel()->bool:
	if g.indoor!=5 or travelling:return false
	var p:Vector3=g.player.position-g.ROOM-Vector3.UP*current*HEIGHT
	return Vector2(p.x-PANEL.x,p.z-PANEL.z).length()<3.3 or (absf(p.x-CAR.x)<1.7 and absf(p.z-CAR.z)<2.)
func near_activity()->bool:
	if g.indoor!=5 or travelling:return false
	var at:=Vector3(-5.,current*HEIGHT,-4.2 if current==0 else -2.0)
	var p:Vector3=g.player.position-g.ROOM
	return p.distance_to(at)<3.2
func near_office()->bool:
	return is_instance_valid(g) and g.indoor==1 and g.player.position.distance_to(g.ROOM+OFFICE_POINT)<2.0
func near_recreation()->bool:
	return is_instance_valid(g) and g.indoor==5 and current==4 and not travelling and g.player.position.distance_to(g.ROOM+REC_POINT+Vector3.UP*4*HEIGHT)<2.1
func near_class()->bool:
	return is_instance_valid(g) and g.indoor==1 and g.player.position.distance_to(g.ROOM+CLASS_POINT)<2.2
func class_session()->String:
	if not is_instance_valid(g):return ""
	if g.clock>=8. and g.clock<12.:return "Morning class"
	if g.clock>=13. and g.clock<17.:return "Afternoon class"
	return ""
func near_library()->bool:
	if not is_instance_valid(g):return false
	if g.indoor==5:return current in [2,5] and near_activity()
	if g.indoor==1:return g.player.position.distance_to(g.ROOM+Vector3(5.8,0,-4.09))<3.2
	return false
func near_task()->bool:
	return g.indoor==5 and current>0 and not travelling and g.player.position.distance_to(g.ROOM+TASK_POINT+Vector3.UP*current*HEIGHT)<1.8
func request(i:int)->bool:
	if i<0 or i>=7 or not near_panel() or i==current:return false
	if i>0 and not g.plus.val("hostel"):
		g.toast("রিসেপশনে রুম বুক করো");return false
	target=i;start_y=current*HEIGHT;time=0.;travelling=true
	g.player.position=g.ROOM+CAR+Vector3.UP*start_y
	g.player.velocity=Vector3.ZERO
	g.player.hero.seated=false
	g.player.hero.lying=false
	set_gates()
	g.switch("play")
	g.player.hero.begin_interaction("lift",1.4)
	g.toast("LIFT  "+str(current+1)+" → "+str(target+1))
	return true
func routine_phase(hour:float)->int:
	if hour<7. or hour>=21.:return 0
	if hour<8.:return 1
	if hour<12.:return 2
	if hour<13.:return 3
	if hour<17.:return 4
	return 5
func move_routine(n:Node3D,dest:Vector3,dt:float):
	var delta:=dest-n.position
	var walking:=delta.length()>.12
	if walking:
		n.position=n.position.move_toward(dest,dt*.85)
		n.rotation.y=atan2(delta.x,delta.z)
	n.seated=false;n.lying=false;n.speaking=false;n.phone_mode=0;n.activity_pose=0
	n.pose(dt,.85 if walking else 0.)
func college_destination(slot:int,j:int)->Vector3:
	var side:float=-1. if j==0 else 1.
	match slot:
		0:return Vector3(side*1.3,0,6.7)
		1:return Vector3(side*1.3,0,2.)
		2:return Vector3(side*4.05,0,3.8)
		3:return Vector3(-4.05,0,-3.8-j*.48)
		4:return Vector3(-side*4.05,0,3.8)
		_:return Vector3(4.05,0,-3.8-j*.48)
func college_route(from:Vector3,dest:Vector3,j:int)->Array:
	var lane:float=-1.3 if j==0 else 1.3
	var points:Array=[]
	# Leave side rooms through their actual two corridor openings.
	if absf(from.x)>3.5:
		var door_z:float=3.8 if from.z>=0. else -3.8
		points.append(Vector3(from.x,0,door_z))
		points.append(Vector3(lane,0,door_z))
	else:
		points.append(Vector3(lane,0,from.z))
	var entry_z:float=(3.8 if dest.z>=0. else -3.8) if absf(dest.x)>3.5 else dest.z
	points.append(Vector3(lane,0,entry_z))
	if absf(dest.x)>3.5:points.append(Vector3(dest.x,0,entry_z))
	points.append(dest)
	return points
func tick_routine(dt:float):
	if not is_instance_valid(g) or travelling:return
	routine_slot=routine_phase(g.clock)
	if activity_ai.g==null:activity_ai.init(g,self)
	activity_ai.tick(dt)
	if g.indoor==1:
		if college_students.is_empty():
			for j in 2:
				var n=g.life.person(g.room,2+j*2,"Student",Vector3(-1.3+j*2.6,0,2.))
				college_students.append(n)
				student_routes.append([])
				student_targets.append(Vector3.ZERO)
			student_schedule=-1
		if student_schedule!=routine_slot:
			student_schedule=routine_slot
			for j in college_students.size():
				var dest:=college_destination(routine_slot,j)
				student_targets[j]=dest
				student_routes[j]=college_route(college_students[j].position,dest,j)
		for j in college_students.size():
			var n:Node3D=college_students[j]
			if not is_instance_valid(n):continue
			var path:Array=student_routes[j]
			while not path.is_empty() and n.position.distance_to(path[0])<.13:path.pop_front()
			n.read_book=path.is_empty() and routine_slot in [2,4,5]
			var student_act:="walk" if not path.is_empty() else ("read" if n.read_book else ("study" if routine_slot in [1,3] else "rest"))
			if not n.has_meta("civilian_i3_key"):n.set_meta("civilian_i3_key","legacy_college_student_%d"%j)
			n.set_meta("civilian_i3_activity",student_act)
			n.set_meta("civilian_i3_role","Student")
			move_routine(n,student_targets[j] if path.is_empty() else path[0],dt)
	elif g.indoor==5 and current>0:
		if not is_instance_valid(resident):update_resident()
		if not is_instance_valid(resident):return
		var destination:=Vector3(7.15,current*HEIGHT,[-.2,1.5,3.2,1.5,3.2,-.2][routine_slot])
		var moving_res:bool=resident.position.distance_to(destination)>=.15
		resident.read_book=current in [2,5] and routine_slot in [2,4] and not moving_res
		if not resident.has_meta("civilian_i3_key"):resident.set_meta("civilian_i3_key","legacy_hostel_resident_%d"%current)
		resident.set_meta("civilian_i3_activity","walk" if moving_res else ("read" if resident.read_book else "rest"))
		resident.set_meta("civilian_i3_role","Hostel resident")
		move_routine(resident,destination,dt)
func tick(dt:float):
	if not travelling:return
	time+=dt
	var duration:float=1.15+absi(target-current)*.80
	var alpha:=clampf((time-.35)/duration,0.,1.)
	var close:=smoothstep(0.,.35,time)
	if alpha>=1.:close=1.-smoothstep(duration+.35,duration+.75,time)
	door_left.position.x=lerpf(-1.72,-.66,close)
	door_right.position.x=lerpf(1.72,.66,close)
	var y:=lerpf(start_y,target*HEIGHT,smoothstep(0.,1.,alpha))
	cabin.position.y=y
	g.player.position=g.ROOM+CAR+Vector3.UP*y
	g.player.velocity=Vector3.ZERO
	g.player.hero.pose(dt,0)
	g.player.view(dt)
	g.scene_light.position=g.ROOM+Vector3(0,y+3.8,-1)
	if time>=duration+.75:
		current=target;travelling=false;set_gates()
		g.plus.put("floor",current)
		update_resident()
		g.arrange()
		g.toast(LEVELS[current])
		g.save()
func ground()->float:
	return cabin.position.y if travelling else current*HEIGHT

func update_resident():
	if is_instance_valid(resident):
		g.life.guests.erase(resident)
		resident.queue_free()
	resident=null
	routine_slot=-1
	if current==0:return
	resident=g.life.person(g.room,1+current%7,"Resident",Vector3(7.15,current*HEIGHT,-.2))
