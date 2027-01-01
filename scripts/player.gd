extends CharacterBody3D
const Human=preload("res://scripts/human.gd")
var hero:=Human.new()
var identity:=0
var camera:=Camera3D.new()
var shoulder:float=0.0
var yaw:=0.0
var pitch:=-0.19
var dist:=4.15
var ride=null
var crouch:=false
var sprint:=false
var steer_delay:=0.0
var jump_button:=false
var world
var stamina:=100.0
var health:=100.0
var stun:=0.0
var buffer:=0.0
var ycam:=0.0
var capsule:=CapsuleShape3D.new()
var col:=CollisionShape3D.new()
var entry_g=preload("res://scripts/vehicle_entry_g.gd").new()

func setup(game):
	world=game
	name="RAN"
	position=Vector3(-5.16,0,24.5)
	motion_mode=MOTION_MODE_FLOATING
	collision_layer=4
	collision_mask=3
	capsule.height=1.86
	capsule.radius=0.295
	col.shape=capsule
	col.position.y=0.94
	add_child(col)
	add_child(hero)
	hero.setup(world.city,0)
	hero.rig.enable_ran_art()
	world.add_child(camera)
	camera.current=true
	camera.near=0.06
	camera.far=300
	camera.fov=61

func change_character(id:int):
	if entry_g.active:entry_g.finish()
	if identity==id:return
	var angle:=hero.rotation
	var old:=hero
	hero=Human.new()
	add_child(hero)
	hero.setup(world.city,id)
	if id==0:hero.rig.enable_ran_art()
	hero.rotation=angle
	old.queue_free()
	identity=id
	name="Player_"+str(id)

func look(d:Vector2):
	yaw-=d.x*0.0053*world.sensitivity
	pitch=clampf(pitch-d.y*0.0037*world.sensitivity,-0.92,0.12)
	steer_delay=1.35

func view(dt:float,instant:bool=false):
	var aim:=position+Vector3(0,1.24 if not crouch else 0.99,0)
	if instant:ycam=position.y
	ycam=lerpf(ycam,position.y,minf(1,dt*6))
	aim.y+=ycam-position.y
	var radius:=3.46 if world.indoor>=0 else 4.44
	var fov:=60.0
	if ride:
		steer_delay-=dt
		if steer_delay<=0 and absf(ride.speed)>0.7:
			yaw=lerp_angle(yaw,ride.rotation.y,minf(1,dt*4.9))
			pitch=lerpf(pitch,-0.239,minf(1,dt*3.4))
		radius=(5.38 if ride.bike else 7.12+maxf(0,ride.spec[3]-4.6)*.91)+absf(ride.speed)*0.032
		fov=63+absf(ride.speed)*0.234
		aim.y=position.y+maxf(1.34,ride.spec[4]*.76)
	elif sprint: fov=65
	radius*=([.76,1.,1.28][world.hud.camera_mode_h] if world.indoor<0 else [.83,1.,1.12][world.hud.camera_mode_h])
	fov+=[-4.,0.,3.][world.hud.camera_mode_h]
	var direction:=Basis.from_euler(Vector3(pitch,yaw,0)).z
	for side in [-.19,.19]:
		var offset:Vector3=Basis(Vector3.UP,yaw).x*side
		var test:=PhysicsRayQueryParameters3D.create(aim+offset,aim+offset+direction*radius,1)
		var wall:=get_world_3d().direct_space_state.intersect_ray(test)
		if wall:radius=maxf(.32,(aim+offset).distance_to(wall.position)-.34)
	var q:=PhysicsRayQueryParameters3D.create(aim,aim+direction*radius,1)
	var hit:=get_world_3d().direct_space_state.intersect_ray(q)
	if hit:radius=maxf(0.35,aim.distance_to(hit.position)-0.34)
	if ride and radius<2.55:
		# Prefer an unobstructed side view to pushing the camera inside the rider.
		var best_len:=radius
		var best_dir:=direction
		for turn in [.48,-.48,.94,-.94,1.5,-1.5,2.15,-2.15,PI]:
			var candidate:=direction.rotated(Vector3.UP,turn)
			var clearance:=3.8
			for side in [-.2,0.,.2]:
				var off:Vector3=candidate.cross(Vector3.UP)*side
				var probe:=PhysicsRayQueryParameters3D.create(aim+off,aim+off+candidate*3.8,1)
				var obstruction:=get_world_3d().direct_space_state.intersect_ray(probe)
				if obstruction:clearance=minf(clearance,(aim+off).distance_to(obstruction.position)-.32)
			if clearance>best_len:
				best_len=clearance
				best_dir=candidate
			if best_len>=3.2:break
		direction=best_dir
		radius=best_len
	if instant or radius<dist:dist=radius
	else:dist=lerpf(dist,radius,minf(1,dt*6))
	if world.indoor>=0:
		# Leave room for the door, window frames and wall lettering.
		var rel:Vector3=aim-world.ROOM
		for k in [0,2]:
			if absf(direction[k])>.00001:
				var bound:float=11.26 if k==0 else 9.1
				dist=minf(dist,maxf(.23,(bound*signf(direction[k])-rel[k])/direction[k]))
	camera.position=aim+direction*dist
	camera.position.y=maxf(0.36,camera.position.y)
	if world.shock>0:camera.position+=Vector3(sin(world.elapsed*94),cos(world.elapsed*131),0)*world.shock*.17
	camera.look_at(aim,Vector3.UP)
	# Gun camera: over-the-shoulder when armed, eye view through the scope.
	var ars=world.get("arsenal_w")
	var scoped:bool=ars!=null and bool(ars.scope_active)
	var armed:bool=ars!=null and ride==null and world.mode=="play" and ars.active_category() in ["PISTOL","SMG","AR","SHOTGUN","SNIPER","MARKSMAN"]
	var right:Vector3=camera.basis.x
	var want:float=0.0
	if armed and not scoped:
		want=0.62
		var sq:=PhysicsRayQueryParameters3D.create(aim,aim+right*0.85,1)
		var side_hit:Dictionary=get_world_3d().direct_space_state.intersect_ray(sq)
		if side_hit:want=clampf(aim.distance_to(side_hit.position)-0.23,0.0,0.62)
	shoulder=want if instant else lerpf(shoulder,want,minf(1,dt*8))
	camera.position+=right*shoulder
	if scoped:
		camera.position=aim+Vector3(0,0.3,0)-direction*0.45
		camera.look_at(camera.position-direction,Vector3.UP)
		fov=clampf(rad_to_deg(2.0*atan(tan(deg_to_rad(30.0))/maxf(1.0,float(ars.scope_zoom_level)))),4.0,60.0)
	elif armed and bool(ars.ads_active):
		fov=40.0
	camera.fov=lerpf(camera.fov,fov,minf(1,dt*5)) if not instant else fov
	hero.visible=dist>.82 if ride==null else dist>1.12
	if scoped:hero.visible=false

func near_vehicle():
	if world.indoor>=0:return null
	var best=null
	var radius:=4.45
	for car in world.vehicles:
		var gap:=position.distance_to(car.position)-maxf(0,car.spec[3]-4.6)*.43
		if gap<radius:
			radius=gap
			best=car
	if not world.story and not world.jobs.active() and not world.cases.active():
		for other in world.traffic.drivers:
			if not other.visible or absf(other.speed)>1.2:continue
			var r:float=position.distance_to(other.position)
			if r<minf(3.45,radius):
				best=other
				radius=r
	return best

# Only the player's existing parked vehicles are eligible for this context.
func parked_access():
	if world.indoor>=0 or ride:return null
	var best=null
	var best_dist:=2.55
	for car in world.vehicles:
		if not is_instance_valid(car) or not car.visible or car.ai or absf(car.speed)>=.8:continue
		var q:Vector3=car.to_local(global_position)
		if absf(q.y)>1.7:continue
		var distance:=Vector2(maxf(absf(q.x)-float(car.spec[2])*.5,0.),maxf(absf(q.z)-float(car.spec[3])*.5,0.)).length()
		if distance<best_dist:
			best_dist=distance
			best=car
	return best

func path_clear_access(a:Vector3,b:Vector3)->bool:
	var steps:=maxi(1,ceili(a.distance_to(b)/.35))
	for i in range(1,steps+1):
		var pt:=a.lerp(b,float(i)/steps)
		pt.y=world.city.layout.surface(pt)
		if not free_spot(pt):return false
	return true

# Find a short, collision-checked walk around the player's parked car.
func boarding_path(car)->PackedVector3Array:
	var from:=global_position
	var target:Vector3=car.approach_g()
	target.y=world.city.layout.surface(target)
	if from.distance_to(target)<=1.6 and path_clear_access(from,target):
		return PackedVector3Array([target])
	if path_clear_access(from,target):return PackedVector3Array([target])
	var best:=PackedVector3Array()
	var length:=INF
	var width:float=float(car.spec[2])*.5+.84
	var depth:float=float(car.spec[3])*.5+.84
	var side:float=signf(car.to_local(from).x)
	if side==0.:side=1.
	for end in [-1.,1.]:
		var corner:Vector3=car.to_global(Vector3(side*width,0,end*depth))
		var next:Vector3=car.to_global(Vector3(-width,0,end*depth))
		corner.y=world.city.layout.surface(corner)
		next.y=world.city.layout.surface(next)
		var points:=PackedVector3Array([corner,next,target])
		var a:=from
		var score:=0.
		var clear:=true
		for b in points:
			if not path_clear_access(a,b):
				clear=false
				break
			score+=a.distance_to(b)
			a=b
		if clear and score<length:
			length=score
			best=points
	return best

func mount(car,animate:bool=false,walk:PackedVector3Array=PackedVector3Array()):
	if entry_g.active:entry_g.finish()
	var origin:=global_position
	ride=car
	hero.sip=0
	world.sound.play("door")
	collision_layer=0
	collision_mask=0
	crouch=false
	sprint=false
	jump_button=false
	velocity=Vector3.ZERO
	hero.visible=true
	hero.rig.driver=not car.bike
	hero.rig.slope_pitch=0.0
	hero.seated=not car.bike
	hero.position=car.seat98()
	position=car.position
	rotation.y=car.rotation.y
	hero.rotation=Vector3.ZERO
	yaw=car.rotation.y
	pitch=-0.24
	steer_delay=0
	hero.pose(0.2,0,false,false,car.bike)
	view(0,true)
	if animate:entry_g.start(self,car,true,origin,car.to_global(car.seat98()),car.supports_door_g(),walk)

func free_spot(pt:Vector3)->bool:
	var query:=PhysicsShapeQueryParameters3D.new()
	query.shape=capsule
	query.transform=Transform3D(Basis.IDENTITY,pt+Vector3.UP*0.95)
	query.collision_mask=3
	return get_world_3d().direct_space_state.intersect_shape(query,1).is_empty()

func dismount(force:bool=false,animate:bool=false)->bool:
	if entry_g.active:entry_g.finish()
	if not ride:return true
	var departing=ride
	var origin:Vector3=ride.to_global(ride.seat98())
	if absf(ride.speed)>3.6 and not force:
		world.toast("আগে ব্রেক করে গতি কমাও")
		return false
	var pt:Vector3=ride.position
	var side:float=1.18 if ride.bike else 1.82
	var found:=false
	var offsets:=[Vector3.RIGHT*side,Vector3.LEFT*side,Vector3.BACK*3,Vector3.FORWARD*3,Vector3.RIGHT*3,Vector3.LEFT*3]
	if animate and ride.supports_door_g():
		side=maxf(side,float(ride.spec[2])*.5+.72)
		var align_z:Vector3=Vector3(0,0,ride.seat98().z)
		offsets=[Vector3.LEFT*side+align_z,Vector3.RIGHT*side+align_z,Vector3.BACK*3,Vector3.FORWARD*3]
	for offset in offsets:
		pt=ride.position+ride.basis*offset
		if free_spot(pt):
			found=true
			break
	if not found and not force:
		world.toast("পাশে জায়গা নেই। একটু এগিয়ে নামো।")
		return false
	ride.park()
	ride=null
	hero.position=Vector3.ZERO
	hero.seated=false
	hero.rig.driver=false
	if not force:hero.begin_interaction("exit",1.1)
	hero.rig.steering=0.
	position=pt
	if world.indoor<0:
		position.x=clampf(position.x,-7498.,7498.)
		position.z=clampf(position.z,-7498.,7498.)
		position.y=world.floor97(position)
	collision_mask=3
	collision_layer=4
	hero.visible=true
	rotation=Vector3.ZERO
	hero.rotation=Vector3(0,yaw,0)
	hero.pose(0.25,0)
	view(0,true)
	if animate and not force and found:
		var left:bool=departing.to_local(pt).x<-.5
		if departing.bike or (left and departing.supports_door_g()):entry_g.start(self,departing,false,origin,global_position,left)
	return true

func step(dt:float,hud):
	if ride:
		ride.step(dt,hud.axis().x,hud.down("gas"),hud.down("brake"),hud.down("rev"),hud.down("hand"))
		position=ride.position
		rotation.y=ride.rotation.y
		hero.rotation.z=ride.model.rotation.z
		hero.pedalling=ride.motor==0 and absf(ride.speed)>0.7
		hero.rig.steering=ride.turn
		hero.pose(dt,0,false,false,ride.bike)
	else:
		var input:Vector2=hud.axis()
		var water:bool=world.indoor<0 and world.city.is_water(position)
		var edge:=maxf(absf(fposmod(position.x,100)-50.)/33.5,absf(fposmod(position.z,100)-50.)/30.5)
		hero.swimming=water and (not world.city.layout.legacy(world.city.layout.cell(Vector2(position.x,position.z))) or edge<.88)
		if water:sprint=false
		if hero.seated or hero.lying:
			if input.length()>.18 or sprint or jump_button:
				hero.seated=false
				hero.lying=false
				jump_button=false
			else:
				velocity=Vector3.ZERO
				hero.pose(dt,0)
				view(dt)
				return
		if sprint and input.length()<.1 and world.indoor<0:input=Vector2.UP
		var dir:=Basis(Vector3.UP,yaw)*Vector3(input.x,0,input.y)
		stun=maxf(0,stun-dt)
		var running:bool=(sprint or Input.is_key_pressed(KEY_SHIFT)) and stamina>1 and dir.length()>.37 and world.indoor<0
		stamina=clampf(stamina+dt*(-4.2 if running else 8.0),0,100)
		if stamina<=1:stamina=1.01 # Auto-run continues at the exhausted jog pace.
		var spd:=1.67 if crouch else ((5.1 if stamina<10 else 7.34) if running else (2.83 if world.indoor>=0 else 4.32))
		if water:spd=2.25 if hero.swimming else 1.52
		if running:spd*=world.life.run_factor()
		var target:=dir*spd
		var flat:=Vector3(velocity.x,0,velocity.z)
		var accel:=10.4 if position.y>world.floor97(position)+.04 else (23.0 if target.length()>.1 else 28.4)
		flat=flat.move_toward(target,dt*accel*(.4 if stun>0 else 1.))
		velocity.x=flat.x
		velocity.z=flat.z
		hero.lean=move_toward(hero.lean,0,dt*4)
		if dir.length()>.045:
			var theta:=atan2(-dir.x,-dir.z)
			hero.lean=clampf(angle_difference(hero.rotation.y,theta),-1,1)
			hero.rotation.y=lerp_angle(hero.rotation.y,theta,1-exp(-dt*13.4))
		buffer=.15 if jump_button else maxf(0,buffer-dt)
		if buffer>0 and position.y<=world.floor97(position)+.06 and stamina>=5 and not water:
			velocity.y=5.93
			stamina-=5
			crouch=false
			buffer=0
		jump_button=false
		velocity.y-=dt*16.8
		var down:=velocity.y
		move_and_slide()
		var ground:float=world.floor97(position)
		if position.y<=ground:
			if down< -3.4:
				hero.strain=clampf(-down*.137,0,1)
				world.sound.play("step")
				if down< -10:apply_damage(-down*1.64)
			position.y=ground
			velocity.y=0
		if world.indoor<0:
			position.x=clampf(position.x,-7498,7498)
			position.z=clampf(position.z,-7498,7498)
		hero.pose(dt,Vector2(velocity.x,velocity.z).length(),crouch,position.y>ground+.05)
		if world.indoor<0:
			var fwd:=Vector3(-sin(hero.rotation.y),0.0,-cos(hero.rotation.y))
			var h_ahead:float=world.floor97(position+fwd*0.65)
			var h_behind:float=world.floor97(position-fwd*0.65)
			hero.rig.slope_pitch=clampf(atan2(h_ahead-h_behind,1.30),-0.35,0.35)
		else:
			hero.rig.slope_pitch=0.0
		hero.shade.position.y=.046+ground-position.y
	view(dt)

func apply_damage(raw_amount:float)->float:
	if not is_finite(raw_amount) or raw_amount<=0.0:return 0.0
	var amt:=raw_amount
	if world!=null and world.services11!=null:
		var cur_armor:float=clampf(float(world.services11.read_flag("player_armor",0.0)),0.0,100.0)
		if cur_armor>0.0:
			var absorb:=minf(cur_armor,amt*0.70)
			world.services11.set_flag("player_armor",clampf(cur_armor-absorb,0.0,100.0))
			amt-=absorb
	health=maxf(0.0,health-amt)
	return amt

func bump(dir:Vector3,power:float):
	if stun>0 or power<2 or ride:return
	stun=.58
	hero.strain=1.
	apply_damage(minf(28.0,power*1.1))
	velocity+=dir*minf(power,5)
	world.shock=.35
