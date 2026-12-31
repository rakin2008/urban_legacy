extends RefCounted
## Temporary visual-only transition for the player's parked civilian vehicle.
## Logical mount/dismount uses the existing player and vehicle service.
var p
var car
var elapsed:=0.
var entering:=true
var origin:=Vector3.ZERO
var destination:=Vector3.ZERO
var hinge_side:=-1.
var active:=false
var door:=false
var path:=PackedVector3Array()
var walk_point:=Vector3.ZERO
var walk_index:=0
var want_door:=false
const SECONDS:=1.8
func start(player,vehicle,inside:bool,from_world:Vector3,to_world:Vector3,use_door:bool,walk:PackedVector3Array=PackedVector3Array()):
	p=player;car=vehicle;entering=inside;elapsed=0.;origin=from_world;destination=to_world
	path=walk;walk_point=from_world;walk_index=0;want_door=use_door
	door=false
	hinge_side=signf(car.to_local(origin if entering else destination).x)
	if hinge_side==0.:hinge_side=-1.
	active=true
	p.hero.rig.driver=false
	p.hero.seated=not entering and not car.bike
	p.hero.sit_weight=float(p.hero.seated)
	if path.is_empty():begin_animation()
	p.world.switch("vehicle_g")
	tick(0.)
func begin_animation():
	door=want_door and car.open_door_g()
	p.hero.begin_interaction("board" if entering else "exit",SECONDS)
func tick(dt:float):
	if not active:return
	if not is_instance_valid(car):
		p.world.switch("play");return
	if walk_index<path.size():
		var next:=path[walk_index]
		var dir:=next-walk_point
		var step:=maxf(0.,dt)*3.2
		if dir.length()<=step:
			walk_point=next
			walk_index+=1
		else:walk_point=walk_point.move_toward(next,step)
		p.hero.position=p.to_local(walk_point)
		if dir.length_squared()>.0001:p.hero.rotation.y=atan2(-dir.x,-dir.z)-p.rotation.y
		p.hero.seated=false
		p.hero.pose(dt,3.2,false,false,false)
		p.hero.visible=true
		var target:=walk_point+Vector3.UP*1.1
		var desired:=target+Vector3(4,2,4)
		var probe:=PhysicsRayQueryParameters3D.create(target,desired,1)
		var hit:Dictionary=p.get_world_3d().direct_space_state.intersect_ray(probe)
		if not hit.is_empty():desired=hit.position.move_toward(target,.3)
		p.camera.position=desired
		p.camera.look_at(target)
		if walk_index==path.size():
			origin=walk_point
			hinge_side=-1.
			begin_animation()
		return
	elapsed=minf(SECONDS,elapsed+maxf(0.,dt))
	var t:=elapsed/SECONDS
	var slide:=smoothstep(.19,.83,t)
	var point:=origin.lerp(destination,slide)
	# A step and gradual crouch/sit transition rather than snapping to the seat.
	point.y+=sin(PI*slide)*(.14 if car.bike else .07)
	p.hero.position=p.to_local(point)
	var side_yaw:float=car.rotation.y+hinge_side*PI*.5
	var yaw:float=lerp_angle(side_yaw,car.rotation.y,smoothstep(.35,.9,t)) if entering else lerp_angle(car.rotation.y,side_yaw,smoothstep(.14,.72,t))
	p.hero.rotation=Vector3(0,yaw-p.rotation.y,0)
	p.hero.seated=(t>.43 if entering else t<.43) and not car.bike
	var on_bike:bool=car.bike and (t>.58 if entering else t<.42)
	p.hero.pose(dt,0.,sin(PI*t)>.45,false,on_bike)
	p.hero.visible=true
	if door:car.pose_door_g(smoothstep(0.,.21,t)*(1.-smoothstep(.77,1.,t)))
	var target:Vector3=car.to_global(Vector3(0,1.05,car.seat98().z))
	var desired:Vector3=car.to_global(Vector3(hinge_side*4.9,2.25,car.seat98().z+3.1))
	var probe:=PhysicsRayQueryParameters3D.create(target,desired,1)
	var hit:Dictionary=p.get_world_3d().direct_space_state.intersect_ray(probe)
	if not hit.is_empty():desired=hit.position.move_toward(target,.3)
	p.camera.position=desired
	p.camera.look_at(target)
	p.camera.fov=48.
	if elapsed>=SECONDS:p.world.switch("play")
func finish():
	if not active:return
	active=false
	if is_instance_valid(car):car.close_door_g()
	p.hero.interaction.cancel()
	p.hero.rotation=Vector3.ZERO if p.ride else Vector3(0,p.yaw,0)
	p.hero.position=p.ride.seat98() if p.ride else Vector3.ZERO
	p.hero.seated=p.ride!=null and not p.ride.bike
	p.hero.sit_weight=float(p.hero.seated)
	p.hero.rig.driver=p.ride!=null and not p.ride.bike
	p.hero.pose(.2,0.,false,false,p.ride!=null and p.ride.bike)
	p.view(0,true)
	car=null
	p=null
