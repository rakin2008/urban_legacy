extends Node3D
var g
var kind:=""
var camera:Camera3D
var actors:Array=[]
var tokens:Array=[]
var squares:Array=[]
var paddle_nodes:Array=[]
var stroke_time:=[0.,0.]
var target_positions:Array=[]
var old_board:Array=[]
var aim_line:MeshInstance3D
var old_result:=""
var elapsed:=0.
func mesh(parent:Node3D,m:Mesh,at:Vector3,c:Color)->MeshInstance3D:
	var n:=MeshInstance3D.new()
	n.mesh=m
	var mat:=StandardMaterial3D.new()
	mat.albedo_color=c
	mat.roughness=.55
	n.material_override=mat
	parent.add_child(n)
	n.position=at
	return n
func box(parent:Node3D,at:Vector3,s:Vector3,c:Color)->MeshInstance3D:
	var m:=BoxMesh.new();m.size=s
	return mesh(parent,m,at,c)
func disc(parent:Node3D,at:Vector3,r:float,h:float,c:Color,top:float=-1.)->MeshInstance3D:
	var m:=CylinderMesh.new()
	m.top_radius=r if top<0. else top;m.bottom_radius=r;m.height=h;m.radial_segments=12
	return mesh(parent,m,at,c)
func sphere(parent:Node3D,at:Vector3,r:float,c:Color)->MeshInstance3D:
	var m:=SphereMesh.new();m.radius=r;m.height=r*2.;m.radial_segments=12;m.rings=6
	return mesh(parent,m,at,c)
func setup(world,r):
	g=world;kind=r.game
	name="LiveRecreationTable"
	position=Vector3(4.2 if kind=="tennis" else (3. if kind=="chess" else 6.),4*g.campus.HEIGHT,-2. if kind=="tennis" else 3.)
	if kind=="tennis":rotation.y=PI*.5
	camera=Camera3D.new()
	add_child(camera)
	if kind=="tennis":
		camera.position=Vector3(1.52,2.78,3.25)
		camera.fov=58.
		camera.look_at(to_global(Vector3(0,.98,0)))
	else:
		camera.projection=Camera3D.PROJECTION_ORTHOGONAL
		camera.size=2.65
		camera.position=Vector3(0,3.78,0)
		camera.rotation_degrees=Vector3(-90,0,0)
	camera.make_current()
	for i in 2:
		var id:int=g.player.identity if i==0 else r.opponent
		var n=g.life.person(self,id,g.CP.NAMES[id],Vector3(0,0,(1.83 if kind=="tennis" else .96)*(1 if i==0 else -1)))
		n.rotation.y=0. if i==0 else PI
		n.seated=kind!="tennis"
		actors.append(n)
		if kind=="tennis":
			if is_instance_valid(n.rig.wrist):
				var handle:=box(n.rig.wrist,Vector3(0,-.13,0),Vector3(.035,.15,.035),Color("a77b49"))
				var paddle:=disc(n.rig.wrist,Vector3(0,-.23,0),.105,.027,Color("b54842") if i==0 else Color("255263"))
				paddle.rotation.x=PI*.5
				paddle_nodes.append(paddle)
	if kind=="tennis":
		tokens.append(sphere(self,Vector3.ZERO,.039,Color("fff8e2")))
		for x in [-.45,0.,.45]:box(self,Vector3(x,.829,1.22),Vector3(.20,.007,.055),Color("e3d2a4"))
	elif kind=="chess":
		for i in 64:
			var x:float=(i%8-3.5)*.14
			var z:float=(floori(i/8.)-3.5)*.14
			var tile:=box(self,Vector3(x,.851,z),Vector3(.14,.014,.14),Color("e3d3ab") if (i%8+floori(i/8.))%2==0 else Color("647c80"))
			squares.append(tile)
			var p:=Node3D.new();add_child(p);p.position=Vector3(x,.86,z);tokens.append(p)
			old_board.append(99)
	elif kind=="carrom":
		box(self,Vector3(0,.86,0),Vector3(1.1,.024,1.1),Color("d9b781"))
		for x in [-.53,.53]:
			for z in [-.53,.53]:disc(self,Vector3(x,.879,z),.07,.013,Color("211b19"))
		for i in 8:tokens.append(disc(self,Vector3.ZERO,.038,.024,Color("faf3dd") if i==0 else Color("704633")))
		aim_line=box(self,Vector3.ZERO,Vector3(.009,.009,.26),Color("368976"))
	sync(r,0.)
func chess_piece(parent:Node3D,p:int):
	for n in parent.get_children():n.queue_free()
	if p==0:return
	var c:=Color("f4e5c9") if p>0 else Color("252a32")
	var k:=absi(p)
	disc(parent,Vector3(0,.012,0),.048,.024,c)
	disc(parent,Vector3(0,.047,0),.033,.054,c,.022)
	match k:
		1:sphere(parent,Vector3(0,.091,0),.026,c)
		2:
			box(parent,Vector3(0,.09,-.009),Vector3(.044,.074,.045),c)
			box(parent,Vector3(0,.116,-.027),Vector3(.045,.031,.065),c)
		3:
			disc(parent,Vector3(0,.094,0),.031,.056,c,.009)
			sphere(parent,Vector3(0,.129,0),.014,c)
		4:
			disc(parent,Vector3(0,.089,0),.043,.040,c)
			for x in [-.025,.025]:
				for z in [-.025,.025]:box(parent,Vector3(x,.118,z),Vector3(.019,.024,.019),c)
		5:
			disc(parent,Vector3(0,.10,0),.035,.06,c,.046)
			for j in 5:sphere(parent,Vector3(cos(j*TAU/5.)*.035,.139,sin(j*TAU/5.)*.035),.011,c)
		6:
			disc(parent,Vector3(0,.10,0),.035,.055,c,.041)
			box(parent,Vector3(0,.151,0),Vector3(.018,.056,.018),c)
			box(parent,Vector3(0,.16,0),Vector3(.057,.016,.018),c)
func pulse(i:int):
	stroke_time[i]=.65
func sync(r,dt:float):
	elapsed+=dt
	for i in 2:
		stroke_time[i]=maxf(0.,stroke_time[i]-dt)
		actors[i].sport_gesture=stroke_time[i]
		actors[i].celebrate=not r.result.is_empty() and ((i==0 and r.result=="YOU WIN") or (i==1 and r.result=="OPPONENT WINS"))
		actors[i].pose(dt,0.)
	if kind=="tennis":
		var t:float=clampf(r.phase,0.,1.) if not r.returned else 1.-clampf((r.phase-.72)/1.13,0.,1.)
		tokens[0].position=Vector3((r.ball_lane-1)*.45,.87+sin(t*PI)*.40,lerpf(-1.17,1.17,t))
		actors[0].position.x=move_toward(actors[0].position.x,(r.lane-1)*.45,dt*4.2)
		actors[1].position.x=move_toward(actors[1].position.x,(r.ball_lane-1)*.45,dt*3.2)
		if r.returned and r.phase>1.60:pulse(1)
	elif kind=="carrom":
		for i in tokens.size():
			var p:Vector2=r.discs[i]
			tokens[i].visible=p!=Vector2(9,9)
			tokens[i].position=Vector3(p.x*.57,.893,p.y*.57)
		aim_line.visible=not r.in_motion and r.carrom_turn==0 and r.result.is_empty()
		aim_line.position=tokens[0].position+Vector3(sin(r.shot_angle),0,-cos(r.shot_angle))*.13
		aim_line.rotation.y=-r.shot_angle
	elif kind=="chess":
		for i in 64:
			var p:int=r.board[i]
			if old_board[i]!=p:
				chess_piece(tokens[i],p)
				old_board[i]=p
			squares[i].material_override.albedo_color=Color("f5bd4b") if i==r.selected else (Color("e3d3ab") if (i%8+floori(i/8.))%2==0 else Color("647c80"))
func chess_rect(i:int,h)->Rect2:
	var square:Node3D=squares[i]
	var center:Vector2=camera.unproject_position(square.global_position)
	var a:Vector2=camera.unproject_position(square.global_position+global_basis*Vector3(.07,0,.07))
	var b:Vector2=camera.unproject_position(square.global_position-global_basis*Vector3(.07,0,.07))
	var sz:=Vector2(absf(a.x-b.x),absf(a.y-b.y))
	var vp:Vector2=get_viewport().get_visible_rect().size
	var scale2:=Vector2(h.W/vp.x,h.H/vp.y)
	return Rect2((center-sz*.5)*scale2,sz*scale2)
