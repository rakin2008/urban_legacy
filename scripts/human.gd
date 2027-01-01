extends Node3D
var hair_extra:MeshInstance3D
var sit_weight:=0.
var stroke:=0.
var read_book:=false
var activity_pose:=0
var sport_gesture:=0.
var celebrate:=false
var lifestyle_pose:=""
var interaction=preload("res://scripts/interaction_g2.gd").new()
func begin_interaction(key:String,seconds:float):
	interaction.cancel()
	return interaction.begin(key,seconds)
var carrying10:=false
var workout:=false
var punch:=0.
var combat_state:=""
var combat_weight:=0.0
var combat_target_weight:=0.0
var combat_move:=""
var combat_timer:=0.0
var combat_duration:=0.38
var look_yaw:=0.0
var look_pitch:=0.0
const COMBAT_STATES:=["", "guard", "dodge_left", "dodge_right", "hit_react", "knockdown", "getup"]
const COMBAT_MOVE_DURATIONS:={
	"jab": 0.28,
	"cross": 0.36,
	"hook": 0.42,
	"kick": 0.48,
	"dodge_left": 0.32,
	"dodge_right": 0.32,
	"hit_react": 0.34,
	"knockdown": 0.65,
	"getup": 0.72,
	"guard": 0.40,
}

func set_combat_state(state_name:String, weight:float=1.0)->void:
	if state_name in COMBAT_STATES:
		combat_state=state_name
		var safe_w:=weight if is_finite(weight) else 0.0
		combat_target_weight=clampf(safe_w,0.0,1.0) if state_name!="" else 0.0
	else:
		combat_state=""
		combat_target_weight=0.0

func trigger_combat_move(move_name:String)->void:
	if COMBAT_MOVE_DURATIONS.has(move_name):
		combat_move=move_name
		combat_duration=float(COMBAT_MOVE_DURATIONS[move_name])
		combat_timer=combat_duration
		if move_name in ["jab", "cross", "hook", "kick"]:
			punch=maxf(punch, combat_duration)
	else:
		combat_move=""
		combat_timer=0.0

func set_look_at(yaw:float, pitch:float=0.0)->void:
	look_yaw=clampf(yaw,-0.65,0.65) if is_finite(yaw) else 0.0
	look_pitch=clampf(pitch,-0.38,0.38) if is_finite(pitch) else 0.0

var rig:=preload("res://scripts/cast_rig.gd").new()
func hair_length(level:int):
	hair_extra=rig.body if level>0 else null
	rig.mat.set_shader_parameter("growth",float(clampi(level,0,3)))
var torso:Node3D
var style:=0
var link
var idle:=0.0
var sip:=0.0
var cup:MeshInstance3D
var phone:MeshInstance3D
var phone_mode:=0
var seated:=false
var lying:=false
var swimming:=false
var snack:MeshInstance3D
var eat:=0.0
var speaking:=false
var pedalling:=false
var strain:=0.0
var lean:=0.0
var arms:=[]
var hands:=[]
var legs:=[]
var calves:=[]
var walk_time:=0.0
var pace:=0.0
var crouch:=0.0
var shade:Node3D

func setup(city,kind:int,mid_detail:bool=false):
	style=kind
	link=city
	if kind in [9,10,11,20,21]:scale=Vector3(.91,.92,.91)
	if kind==8:scale=Vector3(1.01,1.067,1.01)
	if kind==5:scale=Vector3(.99,.956,.99)
	if kind in [0,4]:scale=Vector3(.93,.979,.95)
	idle=kind*.563
	rig.name="Anatomy"
	add_child(rig)
	rig.configure(kind,city,mid_detail)
	torso=Node3D.new()
	add_child(torso)
	shade=city.shadow(self,1.1,0.75)
	for j in 2:
		for controls in [arms,hands,legs,calves]:
			var ctrl:=Node3D.new()
			torso.add_child(ctrl)
			controls.append(ctrl)
	if style<12:
		cup=MeshInstance3D.new()
		cup.mesh=CylinderMesh.new()
		cup.mesh.top_radius=.063
		cup.mesh.bottom_radius=.046
		cup.mesh.height=.127
		var mat:=StandardMaterial3D.new()
		mat.albedo_color=Color("d95725")
		cup.material_override=mat
		cup.position=Vector3(0,-.069,-.068)
		cup.visible=false
		rig.wrist.add_child(cup)
		provide_phone()
		snack=MeshInstance3D.new()
		var fruit:=SphereMesh.new()
		fruit.radius=.047
		fruit.height=.09
		snack.mesh=fruit
		var fruit_mat:=StandardMaterial3D.new()
		fruit_mat.albedo_color=Color("b9512c")
		snack.material_override=fruit_mat
		snack.position=Vector3(0,-.08,-.055)
		snack.visible=false
		rig.wrist.add_child(snack)

func badge(text:String):
	var tag:=Label3D.new()
	tag.text=text
	tag.font=link.EN
	tag.font_size=42
	tag.pixel_size=.00595
	tag.visibility_range_begin=2.65
	tag.outline_size=12
	tag.position.y=2.28
	tag.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	tag.modulate=Color("ffdc84")
	tag.visibility_range_end=19
	add_child(tag)

func change_kit(k:int):
	rig.outfit(clampi(k,0,25))

var dance_beat:=-1.0
func pose(dt:float,speed:float,crouching:bool=false,air:bool=false,riding:bool=false):
	interaction.tick(dt)
	idle+=dt
	var rate:=minf(1,dt*13.4)
	pace=move_toward(pace,clampf(speed*.49,0,1),dt*6.6)
	crouch=move_toward(crouch,float(crouching),dt*5.8)
	var running:=smoothstep(2.55,6.72,speed)
	var stride:=lerpf(1.85,3.68,running)
	walk_time=fmod(walk_time+dt*TAU*(speed/stride if not riding else 1.44),TAU)
	var wave:=sin(walk_time)*pace
	var lift:=cos(walk_time)*pace
	shade.visible=not riding
	strain=move_toward(strain,0,dt*4.0)
	sip=maxf(0,sip-dt)
	if cup:cup.visible=sip>.01
	if phone:phone.visible=phone_mode>0
	eat=maxf(0,eat-dt)
	if snack:snack.visible=eat>0
	sit_weight=move_toward(sit_weight,float(seated),dt*2.45)
	stroke=move_toward(stroke,float(swimming),dt*2.8)
	punch=maxf(0,punch-dt)
	combat_weight=move_toward(combat_weight,combat_target_weight,dt*8.0)
	if combat_timer>0.0:
		combat_timer=maxf(0.0,combat_timer-dt)
		if combat_timer<=0.0:
			combat_move=""
	if workout:strain=.5+.5*sin(idle*4.)
	var bob:=.007*sin(idle*2.1)+(.029+running*.047)*(wave*wave)-strain*.173
	torso.position.y=lerpf(torso.position.y,-.325*crouch+bob,minf(1,dt*25))
	torso.rotation.x=lerpf(torso.rotation.x,-(.17*running+.132*crouch+.036*pace+strain*.25),rate)
	torso.rotation.y=lerp_angle(torso.rotation.y,-wave*(.13+.063*running)+sin(idle*1.2)*.018,rate)
	torso.rotation.z=lerpf(torso.rotation.z,lift*.032+lean*.081,rate)
	if riding:
		torso.position=Vector3(0,.054,.32)
		torso.rotation=Vector3(-.342,0,0)
	else:torso.position.z=0
	if sit_weight>0:
		torso.position.y=lerpf(torso.position.y,-.335,sit_weight)
		torso.rotation.x-=sin(PI*sit_weight)*dt*2.
	if not riding and not lying:
		torso.position.z=.15*sit_weight
		torso.rotation.x=lerpf(torso.rotation.x,-1.33,stroke)
		torso.position.z+=stroke*.95
	if lying:
		torso.rotation.x=-PI*.49
		torso.position=Vector3(0,.24,.47)
	if swimming:torso.position.y=lerpf(torso.position.y,-.29+.034*sin(idle*5.),stroke)
	for i in 2:
		var s:=float(i*2-1)
		var swing:=s*wave
		var fold:=maxf(0,-lift*s)
		var thigh:=.92*crouch+.087+swing*(.47+running*.41)+fold*.28+strain*.55
		var knee:=-1.61*crouch-.132-fold*(.69+running*.61)-strain*.88
		var arm:=-swing*(.46+.49*running)-.19*pace+.31*crouch+.039*sin(idle*1.84+s)
		var elbow:=.16+running*1.03+maxf(0,-swing)*.31
		if air:
			arm=.75*s-.14
			thigh=.582+s*.436
			knee=-.98
		if speaking and i==1:
			arm=.45+.28*sin(idle*4.1)
			elbow=1.23+.23*cos(idle*5.8)
		if sip>0 and i==1:
			arm=.82+.21*sin(sip*2)
			elbow=1.91
			if cup:cup.rotation.x=-arm-elbow+.11
		if sit_weight>0:
			thigh=lerpf(thigh,1.48,sit_weight)
			knee=lerpf(knee,-1.54,sit_weight)
			if sip<=0 and not phone_mode:
				arm=.34
				elbow=1.02
		if read_book:
			arm=.58
			elbow=1.33
			if i==1:
				var turn:=pow(maxf(0.,sin(idle*2.1)),8.)
				arm+=.20*turn
				elbow-=.25*turn
		if activity_pose>0:
			match activity_pose:
				1:
					arm=.73+.06*sin(idle*2.)
					elbow=1.00
				2,3,5:
					arm=.56+(.19*sin(idle*4.) if i==1 else 0.)
					elbow=1.25
				4:
					arm=.8+.1*sin(idle*2.4)
					elbow=.82
				6:
					arm=.72+.25*sin(idle*3.)
					elbow=.92+.12*cos(idle*3.)
		if lifestyle_pose=="handover" and i==1:
			arm=1.05;elbow=.35
		elif lifestyle_pose=="stretch":
			arm=1.65+.4*sin(idle*2.);elbow=.65
		elif lifestyle_pose=="write":
			arm=.82+.10*sin(idle*5.);elbow=1.0
		elif lifestyle_pose=="chat":
			arm=.48+.22*sin(idle*3.+s);elbow=1.10
		if sport_gesture>0. and i==1:
			var hit_sweep:=sin(clampf(sport_gesture/.65,0.,1.)*PI)
			arm=.65+hit_sweep*1.15;elbow=1.0-hit_sweep*.55
		if celebrate:
			arm=1.8+.35*sin(idle*5.+s);elbow=.7
		if swimming:
			arm=sin(idle*4.1+s*PI*.5)*1.49
			elbow=.55
			thigh=sin(idle*5.4+s*PI*.5)*.32
		if carrying10 and i==1:
			arm=.49
			elbow=.84
		if eat>0 and i==1:
			arm=.94
			elbow=1.76
		if phone_mode>0 and i==1:
			arm=.51 if phone_mode==1 else 1.15
			elbow=1.54 if phone_mode==1 else 1.93
			if phone:phone.rotation.x=-.2
		if not riding and not swimming and not rig.driver and interaction.action!="":
			var weight:float=interaction.weights.x if i==1 else interaction.weights.y
			var reach:=1.12 if interaction.action in ["greet","lift","serve","board","exit"] else .80
			arm=lerpf(arm,reach,weight)
			elbow=lerpf(elbow,1.65 if interaction.action in ["eat","drink","phone","greet"] else .62,weight)
		if riding:
			arm=1.27
			elbow=.504
			thigh=1.502+(.42*s*sin(walk_time) if pedalling else 0.0)
			knee=-1.75+(.59*s*sin(walk_time) if pedalling else 0.0)
		legs[i].rotation.z=lerpf(legs[i].rotation.z,s*.348 if riding else 0.,rate)
		legs[i].rotation.x=lerp_angle(legs[i].rotation.x,thigh,minf(1,dt*19))
		calves[i].rotation.x=lerp_angle(calves[i].rotation.x,knee,minf(1,dt*19))
		arms[i].rotation.x=lerp_angle(arms[i].rotation.x,arm,minf(1,dt*18))
		hands[i].rotation.x=lerp_angle(hands[i].rotation.x,elbow,rate)
	if dance_beat>=0.:
		torso.rotation.z=.16*sin(dance_beat)
		torso.rotation.y=.28*cos(dance_beat)
		for side in 2:
			var t:=dance_beat+PI*side
			arms[side].rotation.x=1.1+.96*sin(t)
			hands[side].rotation.x=.85+.55*cos(t*2.)
			legs[side].rotation.x=.52*maxf(0.,sin(t))
			calves[side].rotation.x=-.72*maxf(0.,sin(t))
	rig.animate(self,dt,running,air,riding)

func provide_phone():
	if not phone:
		if not is_instance_valid(rig.wrist):
			rig.wrist=BoneAttachment3D.new()
			rig.add_child(rig.wrist)
			rig.wrist.bone_idx=13
		phone=MeshInstance3D.new()
		var shell:=BoxMesh.new()
		shell.size=Vector3(.078,.154,.011)
		phone.mesh=shell
		var dark:=StandardMaterial3D.new()
		dark.albedo_color=Color("202632")
		dark.roughness=.32
		phone.material_override=dark
		phone.position=Vector3(.014,-.072,-.032)
		rig.wrist.add_child(phone)
		var screen:=MeshInstance3D.new()
		var display:=BoxMesh.new()
		display.size=Vector3(.067,.141,.002)
		screen.mesh=display
		var lit:=StandardMaterial3D.new()
		lit.albedo_color=Color("85c7ed")
		lit.emission_enabled=true
		lit.emission=Color("327baf")
		screen.material_override=lit
		screen.position.z=-.006
		phone.add_child(screen)
		phone.visible=false
