extends CharacterBody3D
var tuned:=false
var bike:=false
var speed:=0.0
var turn:=0.0
var lamps:=false
var indicator:=0
var model:MeshInstance3D
var beam:SpotLight3D
var signals:=[]
var blink:=0.0
var lamps_node:Node3D
var brakes:Node3D


const Fleet=preload("res://scripts/fleet.gd")
var world
var slot:int
var ai:bool
var spec:Array
var hp:=100.0
var mass:=1.0
var motor:=1.0
var cooldown:=0.0
var spin:=0.0
var impulse:=Vector3.ZERO
var drift:=0.0
var heave:=0.
var heave_v:=0.
var pitch_v:=0.
func height98(point:Vector3)->float:
	var q:Vector2=world.city.layout.logical(Vector2(point.x,point.z))
	if world.indoor<0 and world.city.layout.inside(q) and not world.city.layout.legacy(Vector2i((q/100.).floor())):
		return world.city.layout.surface(point)-position.y
	var x:=absf(fposmod(q.x+50.,100.)-50.)
	var z:=absf(fposmod(q.y+50.,100.)-50.)
	if minf(x,z)>7.32:return 0.
	return .095*maxf(0.,cos(minf(1.,(50.-maxf(x,z))/.66)*PI*.5))
func suspension(dt:float):
	if not is_finite(dt) or dt<=0.0:return
	var span:float=spec[3]*.301
	var a:=height98(position-basis.z*span)
	var b:=height98(position+basis.z*span)
	var aim:float=(a+b)*.5+.003*sin(wheel_path*4.)*minf(1.,absf(speed)*.12)
	var step:=minf(.033,dt)
	if not is_finite(heave):heave=0.
	if not is_finite(heave_v):heave_v=0.
	if not is_finite(pitch_v):pitch_v=0.
	heave_v+=((aim-heave)*214.-heave_v*19.)*step
	heave+=heave_v*step
	pitch_v+=(((a-b)/(2.*span)-model.rotation.x)*95.-pitch_v*13.)*step
	model.rotation.x+=pitch_v*step
	model.position.y=heave
	finish.set_shader_parameter("axle_lift",Vector2(a-heave,b-heave))

var smoke:CPUParticles3D
var idle:=0.0
var wheel_path:=0.
var finish:ShaderMaterial
var door_g:Node3D
var closed_g:Mesh
func supports_door_g()->bool:
	return not ai and not bike and hp>=84 and model.mesh==world.city.get_model(spec[1]) and ResourceLoader.exists("res://models/"+str(spec[1])+"_g_door.res")
func approach_g()->Vector3:
	return to_global(Vector3(-spec[2]*.5-.72,0,seat98().z))
func open_door_g()->bool:
	if not supports_door_g() or is_instance_valid(door_g):return false
	var part:Mesh=world.city.get_model(str(spec[1])+"_g_door")
	var body:Mesh=world.city.get_model(str(spec[1])+"_g_body")
	if part==null or body==null:return false
	closed_g=model.mesh
	model.mesh=body
	door_g=Node3D.new()
	door_g.name="DriverDoorG"
	model.add_child(door_g)
	door_g.position=part.get_meta("hinge")
	var panel:=MeshInstance3D.new()
	panel.mesh=part;panel.material_override=finish
	door_g.add_child(panel)
	panel.position=-door_g.position
	return true
func pose_door_g(amount:float):
	if not is_finite(amount):return
	if is_instance_valid(door_g):door_g.rotation.y=-1.12*clampf(amount,0.,1.)
func close_door_g():
	if is_instance_valid(door_g):
		door_g.free()
		door_g=null
		if closed_g!=null:model.mesh=closed_g
	closed_g=null

static var _cabin_glass_mat:StandardMaterial3D
static var _glow_tex:GradientTexture2D

func _mount_glass():
	if model.mesh==null or not model.mesh.has_meta("glass"):return
	if _cabin_glass_mat==null:
		_cabin_glass_mat=StandardMaterial3D.new()
		_cabin_glass_mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
		_cabin_glass_mat.albedo_color=Color(0.07,0.13,0.18,0.40)
		_cabin_glass_mat.roughness=0.05
		_cabin_glass_mat.metallic=0.58
		_cabin_glass_mat.metallic_specular=0.92
		_cabin_glass_mat.cull_mode=BaseMaterial3D.CULL_DISABLED
	var g_inst:=MeshInstance3D.new()
	g_inst.name="CabinGlass"
	g_inst.mesh=model.mesh.get_meta("glass")
	g_inst.material_override=_cabin_glass_mat
	g_inst.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	model.add_child(g_inst)

func setup(game,id:int,start:Vector3,robot:bool=false):
	world=game
	ai=robot
	slot=id
	spec=Fleet.STOCK[id]
	mass=spec[5]
	motor=spec[9]
	var city=game.city
	bike=spec[10] in ["BIKE","CYCLE","RICKSHAW"]
	name="Aero" if bike else "Comet"
	position=start
	motion_mode=MOTION_MODE_FLOATING
	collision_layer=2
	collision_mask=7
	model=city.model(self,spec[1],Vector3.ZERO,not ai)
	finish=city.coat.duplicate()
	model.material_override=finish
	_mount_glass()
	city.shadow(self,spec[2]+.69,spec[3]+.92)
	var shape:=BoxShape3D.new()
	shape.size=Vector3(spec[2],spec[4],spec[3])
	var col:=CollisionShape3D.new()
	col.position.y=spec[4]*.5+.038
	col.shape=shape
	add_child(col)
	beam=SpotLight3D.new()
	beam.position=Vector3(0,0.92 if not bike else 1.04,-spec[3]*.49)
	beam.rotation.x=-0.105
	beam.spot_range=38.0
	beam.light_attenuation=0.48
	beam.spot_angle_attenuation=1.35
	beam.spot_angle=29.0
	beam.light_color=Color("ffeed0")
	beam.light_energy=8.0
	beam.shadow_enabled=false
	add_child(beam)
	lamps_node=Node3D.new()
	model.add_child(lamps_node)
	brakes=Node3D.new()
	model.add_child(brakes)
	var fw:float=spec[2]*.5
	var end:float=spec[3]*.5
	var is_super:bool=spec[10] in ["SUPERCAR"] or spec[1] in ["storm","rosso","eclipse"]
	var hl_y:=1.04 if bike else (.48 if is_super else (.86 if spec[4]>=1.6 else .59))
	var tl_y:=.90 if bike else (.665 if is_super else (.74 if spec[4]>=1.6 else .71))
	var sig_y:=.90 if bike else (hl_y+.02)
	var hl_x:float=0.0 if bike else fw*.61
	var tl_x:float=0.0 if bike else fw*.62
	var front_z:float=-end*.95 if not bike else (-0.82 if spec[10]=="BIKE" else -end*.95)
	var rear_z:float=end*.96
	if spec[1]=="cng":
		front_z=-1.04
		rear_z=1.24
		hl_y=.90
		tl_y=.76
		hl_x=.42
		tl_x=.51
	for s in [-1,1]:
		var holder:=Node3D.new()
		signals.append(holder)
		model.add_child(holder)
		if not ai:
			lamp(holder,Vector3(s*(0.16 if bike else fw*.80),sig_y,rear_z-.02),.075 if bike else .11,Color("ffae14"),true,false)
			lamp(holder,Vector3(s*(0.16 if bike else fw*.80),sig_y,front_z+.02),.075 if bike else .11,Color("ffae14"),false,false)
		if not bike or s>0:
			lamp(lamps_node,Vector3(0.0 if bike else s*hl_x,hl_y,front_z),.11 if bike else .28,Color("fff7e0"),false,true)
			lamp(brakes,Vector3(0.0 if bike else s*tl_x,tl_y,rear_z),.14 if bike else .30,Color("ff2226"),true,true)
	if not ai:
		_add_headlight_pool(lamps_node,front_z,fw)
	if ai and bike:
		var npc=preload("res://scripts/human.gd").new()
		add_child(npc)
		npc.setup(city,12+id%6)
		npc.pose(1,0,false,false,true)
	if not ai:
		smoke=CPUParticles3D.new()
		add_child(smoke)
		smoke.emitting=false
		smoke.position=Vector3(.159,hl_y+.042,-end*.67)
		smoke.amount=17
		smoke.lifetime=1.37
		smoke.direction=Vector3.UP
		smoke.initial_velocity_min=.85
		smoke.initial_velocity_max=2.3
		smoke.gravity=Vector3(.3,.58,.69)
		smoke.mesh=SphereMesh.new()
		smoke.mesh.radial_segments=6
		smoke.mesh.rings=3
		var soot:=StandardMaterial3D.new()
		soot.vertex_color_use_as_albedo=true
		soot.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
		smoke.mesh.material=soot
		smoke.scale_amount_min=.21
		smoke.scale_amount_max=.6
		smoke.color_ramp=Gradient.new()
		smoke.color_ramp.colors=PackedColorArray([Color(.19,.16,.16,.77),Color(.37,.39,.42,0)])
	update_lamps(0,false)

func _add_headlight_pool(root:Node3D,front_z:float,fw:float):
	if _glow_tex==null:
		_glow_tex=GradientTexture2D.new()
		_glow_tex.gradient=Gradient.new()
		_glow_tex.gradient.colors=PackedColorArray([Color(1.0,0.95,0.82,0.34),Color(1.0,0.92,0.72,0.14),Color(1.0,0.9,0.68,0.0)])
		_glow_tex.gradient.offsets=PackedFloat32Array([0.0,0.45,1.0])
		_glow_tex.fill=GradientTexture2D.FILL_RADIAL
		_glow_tex.fill_from=Vector2(0.5,0.5)
		_glow_tex.fill_to=Vector2(1.0,0.5)
		_glow_tex.width=64;_glow_tex.height=64
	var pool:=MeshInstance3D.new()
	var quad:=PlaneMesh.new()
	quad.size=Vector2(maxf(2.6,fw*3.4),8.5)
	pool.mesh=quad
	var mat:=StandardMaterial3D.new()
	mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.blend_mode=BaseMaterial3D.BLEND_MODE_ADD
	mat.albedo_texture=_glow_tex
	mat.depth_draw_mode=BaseMaterial3D.DEPTH_DRAW_DISABLED
	pool.material_override=mat
	pool.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	pool.position=Vector3(0,0.045,front_z-4.4)
	root.add_child(pool)

# Recessed reflector housing + tinted emissive curved lens (no floating unshaded BoxMesh bricks!)
func lamp(root:Node3D,p:Vector3,w:float,tint:Color,is_rear:bool=false,is_main:bool=true):
	var holder:=Node3D.new()
	holder.position=p
	root.add_child(holder)
	# Dark recessed metallic reflector cup seated slightly inward
	var housing:=MeshInstance3D.new()
	var h_mesh:=BoxMesh.new()
	h_mesh.size=Vector3(w*1.08,0.072,0.032)
	housing.mesh=h_mesh
	var h_mat:=StandardMaterial3D.new()
	h_mat.albedo_color=Color(0.08,0.09,0.11)
	h_mat.metallic=0.85
	h_mat.roughness=0.22
	housing.material_override=h_mat
	housing.position.z=(-0.014 if is_rear else 0.014)
	holder.add_child(housing)
	# Contoured tinted emissive optical lens sitting inside the housing
	var lens:=MeshInstance3D.new()
	var l_mesh:=SphereMesh.new()
	l_mesh.radius=0.5
	l_mesh.height=1.0
	l_mesh.radial_segments=10
	l_mesh.rings=5
	lens.mesh=l_mesh
	lens.scale=Vector3(w,0.062 if is_main else 0.048,0.030)
	var mat:=StandardMaterial3D.new()
	mat.albedo_color=tint
	mat.roughness=0.08
	mat.metallic=0.18
	mat.emission_enabled=true
	mat.emission=tint
	mat.emission_energy_multiplier=2.8 if is_main else 2.2
	mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color.a=0.92
	lens.material_override=mat
	lens.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	holder.add_child(lens)

func update_lamps(dt:float,stopping:bool):
	blink+=dt
	brakes.visible=stopping
	beam.visible=lamps and not ai and hp>25
	lamps_node.visible=lamps and hp>25
	for i in 2: signals[i].visible=(indicator==i*2-1 and fmod(blink,0.74)<0.38)

# Only change the driver's LIGHT setting on entry or a dusk/dawn transition.
var _dark_drive:=false
func _sync_driving_lights():
	var dark:bool=world.clock>=18.0 or world.clock<6.3
	if dark!=_dark_drive:
		lamps=dark
		_dark_drive=dark

func park():
	_dark_drive=false
	if not ai:lamps=false
	speed=0.0
	turn=0.0
	finish.set_shader_parameter("steer",0.)
	indicator=0
	model.rotation.z=0.0
	velocity=Vector3.ZERO
	update_lamps(0,false)

	impulse=Vector3.ZERO
	model.rotation.x=0
	spin=0
	drift=0

func repair(amount:float=100.0):
	close_door_g()
	if is_finite(amount):hp=clampf(amount,0,100)
	elif not is_finite(hp):hp=100.0
	if smoke:smoke.emitting=hp<35 and motor>0
	model.mesh=world.city.get_model(spec[1])
	if hp<84 and not ai:dent(Vector3(0,0,-spec[3]*.5))

func dent(local_hit:Vector3):
	if not local_hit.is_finite():return
	close_door_g()
	# Displace the nearest panel in a private copy of the shared mesh.
	var data:Array=world.city.get_model(spec[1]).surface_get_arrays(0)
	var pts:PackedVector3Array=data[Mesh.ARRAY_VERTEX]
	var k:=0 if absf(local_hit.x/spec[2])>absf(local_hit.z/spec[3]) else 2
	var span:float=spec[2] if k==0 else spec[3]
	var hp_safe:=clampf(hp,0.0,100.0) if is_finite(hp) else 100.0
	for i in pts.size():
		var p:=pts[i]
		var w:=clampf((p[k]*signf(local_hit[k])/span-.295)*5,0,1)*(.004*(100-hp_safe))
		if w<=0 or (data[Mesh.ARRAY_TEX_UV2]!=null and data[Mesh.ARRAY_TEX_UV2][i].y>.02):continue
		p[k]-=w*signf(local_hit[k])*(.65+.29*cos(p.y*19))
		p.y+=w*(.15+.26*sin(p[2-k]*9))
		pts[i]=p
	data[Mesh.ARRAY_VERTEX]=pts
	var changed:=ArrayMesh.new()
	changed.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,data)
	model.mesh=changed

func hit(strength:float,point:Vector3,push:Vector3):
	if not is_finite(strength) or not point.is_finite() or not push.is_finite():return
	if cooldown>0 or strength<2.45:return
	cooldown=.38
	if not is_finite(hp):hp=0.0
	var amount:=minf(83,(strength-1.92)*1.63)
	hp=maxf(0,hp-amount)
	var raw_spin:float=(point-position).cross(push).y*.063
	spin=clampf(raw_spin,-1.33,1.33) if is_finite(raw_spin) else 0.0
	model.rotation.x=.13
	if not ai and amount>3:
		dent(to_local(point))
		smoke.emitting=hp<35 and motor>0
	if world.player.ride==self:
		world.shock=minf(.95,strength*.039)
		world.sound.play("crash")
		world.register_incident(strength)
		if hp<=0:world.toast("ইঞ্জিন বন্ধ • FLEET থেকে মেরামত করো")
		elif amount>8:world.toast("ধাক্কা লেগেছে  •  ক্ষতি %d%%"%roundi(amount))
	elif not world.player.ride and position.distance_squared_to(world.player.position)<81:world.sound.play("crash")

func integrate(dt:float):
	if not is_finite(dt) or dt<0.0:return
	if not is_finite(spin):spin=0.0
	if not is_finite(rotation.y):rotation.y=0.0
	suspension(dt)
	cooldown=maxf(0,cooldown-dt)
	if not impulse.is_finite():impulse=Vector3.ZERO
	if not velocity.is_finite():velocity=Vector3.ZERO
	impulse=impulse.move_toward(Vector3.ZERO,dt*9.7)
	var yaw_step:=dt*spin
	if is_finite(yaw_step):rotation.y+=yaw_step
	spin=move_toward(spin,0,dt*3.1)
	var move:=velocity+impulse
	move.y=0
	if move.length_squared()<.0001:return
	var begin:=position
	var h:=move_and_collide(move*dt)
	if h:
		var n:=h.get_normal()
		n.y=0
		if n.length_squared()<.1:n=-move.normalized()
		n=n.normalized()
		var other=h.get_collider()
		var actor:bool=other==world.player
		var peer:bool=other!=null and other.has_method("dent")
		var other_speed:Vector3=(other.velocity+other.impulse) if peer else Vector3.ZERO
		var strike:=maxf(0.0,-(move-other_speed).dot(n))
		var split:float=(other.mass/(mass+other.mass)) if peer else 1.0
		var kick:Vector3=n*strike*1.15
		if peer:
			other.impulse-=kick*(1.0-split)*.63
			other.hit(strike*clampf(2*(1-split),.35,1.61),h.get_position(),-kick)
		elif actor:world.player.bump(-n,strike)
		if not actor:hit(strike*clampf(2*split if peer else 1.0,.36,1.61),h.get_position(),kick)
		velocity=move.slide(n)*.82
		if peer:velocity+=kick*.07
		impulse=Vector3.ZERO
		speed=velocity.dot(-basis.z)
		if velocity.length_squared()>.01:move_and_collide(h.get_remainder().slide(n)*.82)
	wheel_path+=-basis.z.dot(position-begin)
	finish.set_shader_parameter("rolling",wheel_path)
	if not ai:finish.set_shader_parameter("steer",turn*.364)
	if world.indoor<0:
		if absf(position.x)>7494 or absf(position.z)>7494:
			park()
			position=position.clamp(Vector3(-7494,position.y,-7494),Vector3(7494,position.y,7494))
		position.y=world.city.layout.surface(position)

func step(dt:float,axis:float,gas:bool,brake:bool,back:bool,hand:bool):
	if not is_finite(dt) or dt<0.0:return
	if not is_finite(axis):axis=0.0
	if not is_finite(hp):hp=0.0
	if not is_finite(speed):speed=0.0
	if not is_finite(turn):turn=0.0
	if not is_finite(rotation.y):rotation.y=0.0
	_sync_driving_lights()
	var grip:=.71 if world.weather==2 else 1.
	if tuned:grip*=1.08
	var power:=clampf(.36+hp*.008,.36,1.) if hp>0 else 0.
	if tuned:power*=1.105
	var want:float=spec[6]*power if gas else 0.
	var accel:float=spec[7]*grip*power if gas else (1.32 if motor==0 else 3.32)
	if back:
		want=-minf(8,spec[6]*.22)*power
		accel=11
	if brake or hand or hp<=0:
		want=0
		accel=(23 if hand else 18.7)*grip
	var prior:=speed
	speed=move_toward(speed,want,dt*accel)
	var spd_ratio:=clampf(absf(speed)/24.0,0.0,1.0)
	var steer_rate:float=(lerpf(4.3,3.15,spd_ratio)) if absf(axis)>.01 else 6.6
	turn=move_toward(turn,axis,dt*steer_rate)
	var angle:float=lerpf(spec[8],.72,clampf(absf(speed)*.026,0,1))
	var rot_delta:=turn*angle*dt*clampf(absf(speed)/3,0,1)*signf(speed)*(1.53 if hand else 1.)
	if is_finite(rot_delta):rotation.y-=rot_delta
	var heavy:bool=spec[10] in ["BUS","TRUCK"]
	var roll_scale:float=(-.365 if bike and slot!=16 else (.026 if heavy else .044))
	model.rotation.z=lerpf(model.rotation.z,turn*roll_scale*clampf(speed*.096,0,1),clampf(dt*8.1,0.0,1.0))
	model.rotation.x=lerpf(model.rotation.x,clampf((prior-speed)*-.125,-.052,.040),clampf(dt*8.0,0.0,1.0))

	velocity=velocity.lerp(-basis.z*speed,clampf(dt*(4.2 if hand else 19.6)*grip,0,1))
	drift=absf(velocity.dot(basis.x))
	if absf(speed)<.03:velocity=Vector3.ZERO
	integrate(dt)
	update_lamps(dt,brake or hand or back)

func seat98()->Vector3:
	match spec[10]:
		"BUS":return Vector3(-.56,.39,-3.5)
		"TRUCK":return Vector3(-.54,.37,-2.78)
		"CNG","RICKSHAW":return Vector3(0,.05,-.55)
		"VAN","AMBULANCE":return Vector3(-.39,.19,-1.18)
		"PICKUP":return Vector3(-.39,.11,-.84)
	return Vector3.ZERO if bike else Vector3(-.39,clampf(spec[4]-1.59,-.26,.18),-.29)
