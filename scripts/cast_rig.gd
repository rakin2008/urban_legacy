extends Skeleton3D
const SHIRTS=["223648","757e74","547359","e2dac9","cbbb9d","9f6955","718294","47799a","21554f","963848","5d91a3","493854","246575","d3c7a8","93543b","294552","536447","c0ad91","b3a086","354259","345567","8d4a65"]
const PANTS=["192334","222732","bda887","454346","c3b49e","212734","29364a","9a8566","4b4238","30283a","354759","46424a"]
const LEATHERS=["2e1e15","201a17","3b2418","222226","342014","291d16","1f1f24","2b2019","261c17","36231d","2c1b16","231a18"]
const FACES=[0,1,2,3,4,5,6,7,8,9,10,11,3,12,13,5,6,1,12,8,14,15]
const SKINS=["b27b58","b27b55","9c6546","ac7450","a2694c","b37a56","965e43","956344","a86a47","c58f6e","c38764","c88768","996141","a46f51","bc7f58","be8665"]
const JOINTS=["Pelvis","Spine","Chest","Neck","Head","Arm.L","Forearm.L","Hand.L","Thigh.L","Shin.L","Foot.L","Arm.R","Forearm.R","Hand.R","Thigh.R","Shin.R","Foot.R"]
const PARENTS=[-1,0,1,2,3,2,5,6,0,8,9,2,11,12,0,14,15]
const REST=[Vector3(0,.894,0),Vector3(0,1.052,0),Vector3(0,1.238,0),Vector3(0,1.49,.009),Vector3(0,1.557,.009),
 Vector3(-.19,1.386,0),Vector3(-.22,1.077,.006),Vector3(-.232,.81,-.036),Vector3(-.097,.88,.004),Vector3(-.103,.461,-.009),Vector3(-.106,.106,.005),
 Vector3(.19,1.386,0),Vector3(.22,1.077,.006),Vector3(.232,.81,-.036),Vector3(.097,.88,.004),Vector3(.103,.461,-.009),Vector3(.106,.106,.005)]

const TEX_PORTRAITS := preload("res://assets/cast/faces.png")
const TEX_FABRIC := preload("res://assets/cast/weave.png")
const TEX_SKIN_NORMAL := preload("res://assets/cast/skin_normal.png")
const TEX_CLOTH_NORMAL := preload("res://assets/cast/cloth_normal.png")
const TEX_CLOTH_ORM := preload("res://assets/cast/cloth_orm.png")
const TEX_LEATHER_NORMAL := preload("res://assets/cast/leather_normal.png")
const TEX_LEATHER_ORM := preload("res://assets/cast/leather_orm.png")
const TEX_HAIR_STRAND := preload("res://assets/cast/hair_strand.png")
const RiderIK := preload("res://scripts/rider_ik_v.gd")
const ModularMeshes := preload("res://scripts/modular_mesh_builder_v.gd")

var body:=MeshInstance3D.new()
var garment_shirt:=MeshInstance3D.new()
var garment_pants:=MeshInstance3D.new()
var garment_shoes:=MeshInstance3D.new()
var mat:=ShaderMaterial.new()
var profile:=0
var family:=0
var detail:=-1
var clock:=0.
var city
var driver:=false
var steering:=0.
var slope_pitch:=0.
var talking:=false
var drive_blend:=0.
var fight_blend:=0.
var air_blend:=0.
var look_yaw_smooth:=0.
var look_pitch_smooth:=0.
var next_update:=0.
var wrist:=BoneAttachment3D.new()
var head_attach:=BoneAttachment3D.new()
var _cap_node:Node3D=null
var _glasses_node:Node3D=null
var _hand_weapon_node:Node3D=null
var _hand_weapon_cat:=""
static var meshes:Dictionary={}
static var near_cache:Array[String]=[]
const NEAR_CACHE_LIMIT:=4
static var binding:Skin

const RanArt := preload("res://scripts/ran_art.gd")
var _ran_parts: Array[MeshInstance3D] = []
var _ran_cap: MeshInstance3D
var _ran_kit := 0
var _ran_cap_selected := false

# Called only on the playable RAN, never on crowd or sports doubles.
func enable_ran_art() -> void:
	if profile != 0 or not _ran_parts.is_empty():return
	var art := RanArt.get_set(self)
	if art.is_empty():return
	for part in RanArt.PARTS:
		var mi := MeshInstance3D.new()
		mi.name = "Art_" + part
		mi.mesh = art[part]
		mi.skeleton = NodePath("..")
		mi.skin = binding
		mi.custom_aabb = body.custom_aabb
		add_child(mi)
		_ran_parts.append(mi)
	if art.has(RanArt.CAP):
		_ran_cap = MeshInstance3D.new()
		_ran_cap.name = "Art_cap"
		_ran_cap.mesh = art[RanArt.CAP]
		head_attach.add_child(_ran_cap)
	_refresh_ran_art()

func _refresh_ran_art() -> void:
	if _ran_parts.is_empty():return
	# Never stack two outfits. Keep the original shader for custom kits and distance LODs.
	var active := detail == 0 and _ran_kit == 0 and not (garment_shirt.visible or garment_pants.visible or garment_shoes.visible)
	body.visible = not active
	for mi in _ran_parts:mi.visible = active
	if _ran_cap != null:_ran_cap.visible = active and not _ran_cap_selected

func configure(id:int,environment,mid_detail:bool=false):
	profile=clampi(id,0,FACES.size()-1)
	city=environment
	# Playable identities have their own three-LOD mesh assets. Civilians reuse
	# compatible meshes for bounded memory while retaining separate face/outfit IDs.
	family=profile if profile<12 else [3,1,4,5,6,2,7,8,9,11][profile-12]
	for j in JOINTS.size():
		add_bone(JOINTS[j])
		var at:Vector3=REST[j]
		if PARENTS[j]>=0:
			set_bone_parent(j,PARENTS[j])
			at-=REST[PARENTS[j]]
		set_bone_rest(j,Transform3D(Basis.IDENTITY,at))
	reset_bone_poses()
	if binding==null:
		binding=Skin.new()
		for j in JOINTS.size():binding.add_bind(j,Transform3D(Basis.IDENTITY,-REST[j]))
	add_child(body)
	body.skeleton=NodePath("..")
	body.skin=binding
	body.custom_aabb=AABB(Vector3(-1.2,-.7,-1.5),Vector3(2.4,3.1,3.0))
	mat.shader=preload("res://scripts/cast.gdshader")
	mat.set_shader_parameter("portraits",TEX_PORTRAITS)
	mat.set_shader_parameter("fabric",TEX_FABRIC)
	mat.set_shader_parameter("skin_normal",TEX_SKIN_NORMAL)
	mat.set_shader_parameter("cloth_normal",TEX_CLOTH_NORMAL)
	mat.set_shader_parameter("cloth_orm",TEX_CLOTH_ORM)
	mat.set_shader_parameter("leather_normal",TEX_LEATHER_NORMAL)
	mat.set_shader_parameter("leather_orm",TEX_LEATHER_ORM)
	mat.set_shader_parameter("hair_strand",TEX_HAIR_STRAND)
	var face:int=FACES[profile]
	mat.set_shader_parameter("tile",Vector2(face%4,floori(face/4.)))
	mat.set_shader_parameter("complexion",Color(SKINS[face]))
	mat.set_shader_parameter("leather_tint",Color(LEATHERS[profile%LEATHERS.size()]))
	mat.set_shader_parameter("warmth",.98 if face in [1,9,10,11] else 1.)
	body.material_override=mat
	outfit(0)
	set_detail(1 if mid_detail or id>=12 else 0)
	if id<12:
		add_child(wrist)
		wrist.bone_idx=13
		add_child(head_attach)
		head_attach.name="HeadAttachment3D"
		head_attach.bone_idx=4
		for g_node in [garment_shirt,garment_pants,garment_shoes]:
			add_child(g_node)
			g_node.skeleton=NodePath("..")
			g_node.skin=binding
			g_node.custom_aabb=body.custom_aabb
			g_node.visible=false
		garment_shirt.name="SkinnedShirtMesh"
		garment_pants.name="SkinnedPantsMesh"
		garment_shoes.name="SkinnedShoesMesh"
	else:
		wrist.free()
		head_attach.free()
		garment_shirt.free()
		garment_pants.free()
		garment_shoes.free()
	clock=fmod(id*.07,.28)

func set_modular_garment(slot_name:String, style_tag:String, col:Color)->void:
	if profile>=12:return
	var target:MeshInstance3D=null
	var m:Mesh=null
	var is_leather:=false
	var hide_param:=""
	match slot_name:
		"BODY":
			target=garment_shirt
			m=ModularMeshes.get_shirt_mesh(style_tag)
			is_leather=(style_tag=="coat")
			hide_param="hide_shirt"
		"PANTS":
			target=garment_pants
			m=ModularMeshes.get_pants_mesh(style_tag)
			hide_param="hide_pants"
		"SHOES":
			target=garment_shoes
			m=ModularMeshes.get_shoes_mesh(style_tag)
			is_leather=true
			hide_param="hide_shoes"
	if target==null or not is_instance_valid(target):return
	if style_tag=="none" or col.a<=0.01 or m==null:
		target.visible=false
		if not hide_param.is_empty():mat.set_shader_parameter(hide_param,false)
		_refresh_ran_art()
		return
	target.mesh=m
	var gm:=StandardMaterial3D.new()
	gm.albedo_color=col
	gm.albedo_texture=TEX_FABRIC
	gm.normal_enabled=true
	gm.normal_texture=TEX_LEATHER_NORMAL if is_leather else TEX_CLOTH_NORMAL
	gm.normal_scale=0.65
	gm.roughness=0.52 if is_leather else 0.84
	gm.metallic=0.08 if is_leather else 0.02
	gm.uv1_scale=Vector3(3.0,3.0,1.0)
	target.material_override=gm
	target.visible=true
	if not hide_param.is_empty():mat.set_shader_parameter(hide_param,true)
	_refresh_ran_art()

func set_modular_head_prop(slot_name:String, style_tag:String, col:Color)->void:
	if profile>=12 or not is_instance_valid(head_attach):return
	if slot_name=="CAP":
		_ran_cap_selected=true
		_refresh_ran_art()
		if is_instance_valid(_cap_node):
			_cap_node.queue_free()
			_cap_node=null
		if style_tag=="none" or col.a<=0.01:return
		_cap_node=ModularMeshes.build_cap_node(style_tag,col)
		head_attach.add_child(_cap_node)
	elif slot_name=="GLASSES":
		if is_instance_valid(_glasses_node):
			_glasses_node.queue_free()
			_glasses_node=null
		if style_tag=="none" or col.a<=0.01:return
		_glasses_node=ModularMeshes.build_glasses_node(style_tag,col)
		head_attach.add_child(_glasses_node)

func set_equipped_weapon(cat:String, weapon_id:String="")->void:
	if profile>=12 or not is_instance_valid(wrist):return
	var norm:=cat.to_upper()
	if _hand_weapon_cat==norm and is_instance_valid(_hand_weapon_node):return
	_hand_weapon_cat=norm
	if is_instance_valid(_hand_weapon_node):
		_hand_weapon_node.queue_free()
		_hand_weapon_node=null
	if norm.is_empty() or norm=="UNARMED" or norm=="TACTICAL":return
	var root:=Node3D.new()
	root.name="EquippedWeapon3D"
	var metal:=StandardMaterial3D.new()
	metal.albedo_color=Color("222831")
	metal.metallic=0.78
	metal.roughness=0.32
	var grip_m:=StandardMaterial3D.new()
	grip_m.albedo_color=Color("3b2f24") if norm in ["AR","SNIPER","SHOTGUN"] else Color("181c22")
	grip_m.roughness=0.78
	var barrel_len:=0.22
	var body_len:=0.18
	match norm:
		"PISTOL": barrel_len=0.18; body_len=0.14
		"SMG": barrel_len=0.28; body_len=0.24
		"SHOTGUN": barrel_len=0.52; body_len=0.34
		"AR": barrel_len=0.46; body_len=0.34
		"MARKSMAN": barrel_len=0.56; body_len=0.38
		"SNIPER": barrel_len=0.68; body_len=0.42
	# Receiver body
	var rec:=MeshInstance3D.new()
	var rb:=BoxMesh.new(); rb.size=Vector3(0.042,0.068,body_len)
	rec.mesh=rb; rec.material_override=metal
	rec.position=Vector3(0.0,0.03,-body_len*0.35)
	root.add_child(rec)
	# Cylindrical barrel
	var bar:=MeshInstance3D.new()
	var bc:=CylinderMesh.new(); bc.top_radius=0.011; bc.bottom_radius=0.013; bc.height=barrel_len; bc.radial_segments=10
	bar.mesh=bc; bar.material_override=metal
	bar.rotation_degrees=Vector3(90,0,0)
	bar.position=Vector3(0.0,0.044,-body_len*0.5-barrel_len*0.38)
	root.add_child(bar)
	# Grip
	var grp:=MeshInstance3D.new()
	var gb:=BoxMesh.new(); gb.size=Vector3(0.032,0.095,0.044)
	grp.mesh=gb; grp.material_override=grip_m
	grp.rotation_degrees=Vector3(16,0,0)
	grp.position=Vector3(0.0,-0.028,-0.01)
	root.add_child(grp)
	# Magazine for SMG/AR/MARKSMAN/SNIPER
	if norm in ["SMG","AR","MARKSMAN","SNIPER"]:
		var mag:=MeshInstance3D.new()
		var mb:=BoxMesh.new(); mb.size=Vector3(0.026,0.12 if norm!="SNIPER" else 0.08,0.042)
		mag.mesh=mb; mag.material_override=metal
		mag.rotation_degrees=Vector3(-12,0,0)
		mag.position=Vector3(0.0,-0.042,-body_len*0.42)
		root.add_child(mag)
	# Buttstock for long guns
	if norm in ["AR","SHOTGUN","MARKSMAN","SNIPER"]:
		var stk:=MeshInstance3D.new()
		var sb:=BoxMesh.new(); sb.size=Vector3(0.036,0.078,0.22)
		stk.mesh=sb; stk.material_override=grip_m
		stk.position=Vector3(0.0,0.018,0.12)
		root.add_child(stk)
	# Optical Scope tube for MARKSMAN / SNIPER
	if norm in ["MARKSMAN","SNIPER"]:
		var scp:=MeshInstance3D.new()
		var sc:=CylinderMesh.new(); sc.top_radius=0.018; sc.bottom_radius=0.016; sc.height=0.22; sc.radial_segments=10
		scp.mesh=sc; scp.material_override=metal
		scp.rotation_degrees=Vector3(90,0,0)
		scp.position=Vector3(0.0,0.092,-body_len*0.35)
		root.add_child(scp)
	root.position=Vector3(0.01,-0.02,-0.04)
	_hand_weapon_node=root
	wrist.add_child(root)

func set_detail(k:int):
	if detail==k:return
	detail=k
	var key:="res://assets/cast/personas/persona%d_%d.res"%[family,k]
	if not meshes.has(key):meshes[key]=load(key)
	body.mesh=meshes[key]
	_refresh_ran_art()
	if k==0:
		near_cache.erase(key)
		near_cache.append(key)
		while near_cache.size()>NEAR_CACHE_LIMIT:
			meshes.erase(near_cache.pop_front()) # live actors keep their own mesh reference
	mat.set_shader_parameter("close_detail",k==0)
	body.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF if k==2 else GeometryInstance3D.SHADOW_CASTING_SETTING_ON

func _sync_environment():
	if city!=null and "walls" in city and city.walls is ShaderMaterial:
		var wm:ShaderMaterial=city.walls
		var w_val=wm.get_shader_parameter("wet")
		var n_val=wm.get_shader_parameter("night")
		var s_val=wm.get_shader_parameter("sunset")
		if w_val!=null: mat.set_shader_parameter("wet",float(w_val))
		if n_val!=null: mat.set_shader_parameter("night",float(n_val))
		if s_val!=null: mat.set_shader_parameter("sunset",float(s_val))

func _process(dt:float):
	clock-=dt
	if clock>0:return
	clock=.24
	if not is_visible_in_tree():return
	_sync_environment()
	var cam:=get_viewport().get_camera_3d()
	if not cam:return
	var dist:=global_position.distance_to(cam.global_position)
	var near_limit:=3.1 if city.lite else (8.5 if city.high else 5.6)
	var middle:=12. if city.lite else (26. if city.high else 19.)
	if detail==0:near_limit+=.85
	if detail==1:middle+=2.
	set_detail(0 if dist<near_limit else (1 if dist<middle else 2))

func outfit(k:int):
	_ran_kit=k
	_refresh_ran_art()
	var top:=Color(SHIRTS[profile])
	var bottom:=Color(PANTS[profile%12])
	if k==1:
		top=Color("e0d3b8") if profile%2==0 else Color("365574")
		bottom=Color("253044")
	elif k==2:
		top=Color("314948") if profile%2==0 else Color("85493e")
		bottom=Color("9e8971")
	elif k>=6:
		top=Color.from_hsv(fmod((k-6)*.137+.04,1.),.42+.07*(k%4),.64+.05*(k%5))
		bottom=Color(["303947","635448","445753","363333"][k%4])
	elif k>=3:
		top=Color(["7c3037","506046","e3decd"][k-3])
		bottom=Color(["29292f","3a4350","243754"][k-3])
	mat.set_shader_parameter("shirt",top)
	mat.set_shader_parameter("denim",bottom)
	mat.set_shader_parameter("trim",top.darkened(.19))
	mat.set_shader_parameter("style_seed",float(profile+k))
	mat.set_shader_parameter("garment_pattern",posmod(profile+k,6))

func rotate_joint(i:int,ax:float,ay:float,az:float):
	set_bone_pose_rotation(i,Quaternion.from_euler(Vector3(ax,ay,az)))

func _compute_combat_pose(h) -> Dictionary:
	var out := {
		"w": 0.0,
		"shift": Vector3.ZERO,
		"spine_x": 0.0, "spine_y": 0.0, "spine_z": 0.0,
		"chest_x": 0.0, "chest_y": 0.0, "chest_z": 0.0,
		"head_x": 0.0, "head_y": 0.0,
		"arm_l": Vector3.ZERO, "elbow_l": 0.0,
		"arm_r": Vector3.ZERO, "elbow_r": 0.0,
		"thigh_l": 0.0, "knee_l": 0.0,
		"thigh_r": 0.0, "knee_r": 0.0,
		"ankle_l": 0.0, "ankle_r": 0.0,
	}
	var st: String = h.combat_state
	var st_w: float = clampf(h.combat_weight, 0.0, 1.0)
	if st_w > 0.001:
		out.w = st_w
		match st:
			"guard":
				out.shift = Vector3(0.0, -0.055, 0.0)
				out.spine_x = -0.14; out.spine_y = -0.22
				out.chest_x = -0.08; out.chest_y = -0.18
				out.head_x = 0.14; out.head_y = 0.30
				out.arm_l = Vector3(1.12, 0.25, -0.22); out.elbow_l = 1.62
				out.arm_r = Vector3(0.96, -0.22, 0.26); out.elbow_r = 1.72
				out.thigh_l = 0.28; out.knee_l = -0.36
				out.thigh_r = -0.18; out.knee_r = -0.24
			"dodge_left":
				out.shift = Vector3(-0.18, -0.09, 0.02)
				out.spine_z = -0.28; out.chest_z = -0.18; out.spine_x = -0.18
				out.arm_l = Vector3(0.95, 0.18, -0.20); out.elbow_l = 1.55
				out.arm_r = Vector3(0.95, -0.18, 0.20); out.elbow_r = 1.55
				out.thigh_l = 0.34; out.knee_l = -0.48
				out.thigh_r = 0.18; out.knee_r = -0.28
			"dodge_right":
				out.shift = Vector3(0.18, -0.09, 0.02)
				out.spine_z = 0.28; out.chest_z = 0.18; out.spine_x = -0.18
				out.arm_l = Vector3(0.95, 0.18, -0.20); out.elbow_l = 1.55
				out.arm_r = Vector3(0.95, -0.18, 0.20); out.elbow_r = 1.55
				out.thigh_l = 0.18; out.knee_l = -0.28
				out.thigh_r = 0.34; out.knee_r = -0.48
			"hit_react":
				out.shift = Vector3(0.0, -0.04, 0.10)
				out.spine_x = 0.24; out.chest_x = 0.28; out.head_x = 0.36
				out.arm_l = Vector3(0.45, 0.0, -0.35); out.elbow_l = 0.72
				out.arm_r = Vector3(0.42, 0.0, 0.38); out.elbow_r = 0.65
				out.thigh_l = 0.14; out.knee_l = -0.24
				out.thigh_r = -0.10; out.knee_r = -0.18
			"knockdown":
				out.shift = Vector3(0.0, -0.62, 0.24)
				out.spine_x = 0.85; out.chest_x = 0.45; out.head_x = 0.28
				out.arm_l = Vector3(0.32, 0.0, -0.58); out.elbow_l = 0.55
				out.arm_r = Vector3(0.28, 0.0, 0.52); out.elbow_r = 0.50
				out.thigh_l = 0.95; out.knee_l = -0.62
				out.thigh_r = 0.42; out.knee_r = -0.38
			"getup":
				out.shift = Vector3(0.0, -0.36, 0.08)
				out.spine_x = -0.46; out.chest_x = -0.24; out.head_x = 0.32
				out.arm_l = Vector3(0.95, 0.0, -0.24); out.elbow_l = 0.95
				out.arm_r = Vector3(0.95, 0.0, 0.24); out.elbow_r = 0.95
				out.thigh_l = 1.25; out.knee_l = -1.35
				out.thigh_r = 0.55; out.knee_r = -0.95

	var mv: String = h.combat_move
	if mv != "" and h.combat_timer > 0.0:
		var dur: float = maxf(0.15, h.combat_duration)
		var u: float = clampf(1.0 - (h.combat_timer / dur), 0.0, 1.0)
		var env: float = sin(PI * u)
		# Crisp arcade snap envelope
		var snap: float = pow(env, 0.72)
		out.w = maxf(out.w, snap)
		match mv:
			"jab":
				out.spine_y = lerpf(out.spine_y, 0.28, snap)
				out.chest_y = lerpf(out.chest_y, 0.36, snap)
				out.shift.z = lerpf(out.shift.z, -0.07, snap)
				out.arm_l = out.arm_l.lerp(Vector3(1.56, 0.05, -0.06), snap)
				out.elbow_l = lerpf(out.elbow_l, 0.08, snap)
				out.arm_r = out.arm_r.lerp(Vector3(0.95, -0.22, 0.24), snap)
				out.elbow_r = lerpf(out.elbow_r, 1.68, snap)
			"cross":
				out.spine_y = lerpf(out.spine_y, -0.44, snap)
				out.chest_y = lerpf(out.chest_y, -0.52, snap)
				out.spine_x = lerpf(out.spine_x, -0.18, snap)
				out.shift.z = lerpf(out.shift.z, -0.11, snap)
				out.arm_r = out.arm_r.lerp(Vector3(1.62, -0.08, 0.05), snap)
				out.elbow_r = lerpf(out.elbow_r, 0.06, snap)
				out.arm_l = out.arm_l.lerp(Vector3(0.84, 0.24, -0.24), snap)
				out.elbow_l = lerpf(out.elbow_l, 1.62, snap)
			"hook":
				out.spine_y = lerpf(out.spine_y, -0.56 * (1.0 - 2.0 * u), snap)
				out.chest_y = lerpf(out.chest_y, -0.62 * (1.0 - 1.6 * u), snap)
				out.arm_r = out.arm_r.lerp(Vector3(1.42, -0.78 + 1.15 * u, 0.42), snap)
				out.elbow_r = lerpf(out.elbow_r, 1.18, snap)
				out.arm_l = out.arm_l.lerp(Vector3(0.92, 0.22, -0.20), snap)
				out.elbow_l = lerpf(out.elbow_l, 1.60, snap)
			"kick":
				out.spine_x = lerpf(out.spine_x, 0.22, snap)
				out.chest_y = lerpf(out.chest_y, -0.28, snap)
				out.shift.y = lerpf(out.shift.y, -0.04, snap)
				out.thigh_r = lerpf(out.thigh_r, 1.52, snap)
				out.knee_r = lerpf(out.knee_r, -0.12 if u > 0.32 else -1.15, snap)
				out.ankle_r = lerpf(out.ankle_r, -0.25, snap)
				out.thigh_l = lerpf(out.thigh_l, -0.16, snap)
				out.knee_l = lerpf(out.knee_l, -0.18, snap)
				out.arm_l = out.arm_l.lerp(Vector3(0.68, 0.0, -0.46), snap)
				out.arm_r = out.arm_r.lerp(Vector3(0.54, 0.0, 0.42), snap)
				out.elbow_l = lerpf(out.elbow_l, 1.15, snap)
				out.elbow_r = lerpf(out.elbow_r, 1.25, snap)
			"dodge_left":
				out.shift = out.shift.lerp(Vector3(-0.22, -0.10, 0.02), snap)
				out.spine_z = lerpf(out.spine_z, -0.32, snap)
				out.chest_z = lerpf(out.chest_z, -0.20, snap)
				out.arm_l = out.arm_l.lerp(Vector3(1.02, 0.2, -0.22), snap); out.elbow_l = lerpf(out.elbow_l, 1.58, snap)
				out.arm_r = out.arm_r.lerp(Vector3(1.02, -0.2, 0.22), snap); out.elbow_r = lerpf(out.elbow_r, 1.58, snap)
			"dodge_right":
				out.shift = out.shift.lerp(Vector3(0.22, -0.10, 0.02), snap)
				out.spine_z = lerpf(out.spine_z, 0.32, snap)
				out.chest_z = lerpf(out.chest_z, 0.20, snap)
				out.arm_l = out.arm_l.lerp(Vector3(1.02, 0.2, -0.22), snap); out.elbow_l = lerpf(out.elbow_l, 1.58, snap)
				out.arm_r = out.arm_r.lerp(Vector3(1.02, -0.2, 0.22), snap); out.elbow_r = lerpf(out.elbow_r, 1.58, snap)
			"hit_react":
				out.shift = out.shift.lerp(Vector3(0.0, -0.05, 0.12), snap)
				out.spine_x = lerpf(out.spine_x, 0.28, snap)
				out.chest_x = lerpf(out.chest_x, 0.32, snap)
				out.head_x = lerpf(out.head_x, 0.42, snap)
				out.arm_l = out.arm_l.lerp(Vector3(0.35, 0.0, -0.42), snap); out.elbow_l = lerpf(out.elbow_l, 0.65, snap)
				out.arm_r = out.arm_r.lerp(Vector3(0.32, 0.0, 0.45), snap); out.elbow_r = lerpf(out.elbow_r, 0.60, snap)
			"knockdown":
				var fall := _sm_ease(u)
				out.shift = out.shift.lerp(Vector3(0.0, -0.62, 0.24), fall)
				out.spine_x = lerpf(out.spine_x, 0.85, fall)
				out.chest_x = lerpf(out.chest_x, 0.45, fall)
				out.thigh_l = lerpf(out.thigh_l, 0.95, fall); out.knee_l = lerpf(out.knee_l, -0.62, fall)
				out.thigh_r = lerpf(out.thigh_r, 0.42, fall); out.knee_r = lerpf(out.knee_r, -0.38, fall)
			"getup":
				var rise := 1.0 - _sm_ease(u)
				out.shift = out.shift.lerp(Vector3(0.0, -0.52, 0.16), rise)
				out.spine_x = lerpf(out.spine_x, -0.52, rise)
				out.thigh_l = lerpf(out.thigh_l, 1.32, rise); out.knee_l = lerpf(out.knee_l, -1.42, rise)
	return out

static func _sm_ease(t: float) -> float:
	var c := clampf(t, 0.0, 1.0)
	return c * c * (3.0 - 2.0 * c)

func animate(h,dt:float,run:float,air:bool,bike:bool):
	next_update+=dt
	if detail==2 and next_update<.078:return
	if detail==1 and next_update<.032:return
	var d:=minf(.2,next_update)
	next_update=0.
	var phase:float=h.walk_time
	var sway:float=h.pace*(1.-h.sit_weight)*(1.-h.stroke)
	var rest:float=h.idle
	if h.speaking or talking:
		talking=h.speaking
		mat.set_shader_parameter("speech",absf(sin(rest*14.)*cos(rest*5.)) if talking else 0.)
	var seat:float=h.sit_weight
	drive_blend=move_toward(drive_blend,float(driver),d*5.)
	air_blend=move_toward(air_blend,float(air),d*9.)
	# Preserve exact punch curve required by cast95.gd (fight_blend > 0.9 on punch=0.36)
	var punch_target:=sin(PI*clampf(h.punch/.38,0.,1.))
	var cp:=_compute_combat_pose(h)
	var cw:float=cp.w
	if h.combat_move!="" and h.combat_timer>0.0:
		punch_target=maxf(punch_target,cw)
	fight_blend=lerpf(fight_blend,punch_target,minf(1,d*22))

	# Smooth head/neck look-at damping
	var look_rate:=minf(1.0,d*8.5)
	look_yaw_smooth=lerpf(look_yaw_smooth,clampf(h.look_yaw,-0.65,0.65),look_rate)
	look_pitch_smooth=lerpf(look_pitch_smooth,clampf(h.look_pitch,-0.38,0.38),look_rate)

	# Breathing rhythm (gentle chest expansion + shoulder micro-rise)
	var breath:=sin(rest*(2.1+run*1.4))*(1.0 if not h.lying else 0.35)
	var breath_scale:=1.0+breath*(0.011+run*0.014)

	var shift:Vector3=h.torso.position
	var lean:float=h.torso.rotation.x
	var tilt:float=h.torso.rotation.z
	if h.lying:
		shift=Vector3(0,-.66,.16)
	elif h.swimming:
		shift=Vector3(0,-.88+.024*sin(rest*4.),.04)
	elif bike:
		shift=Vector3(0,-.02,.20)
	if cw>0.001 and not driver and not h.swimming and not h.lying:
		shift+=cp.shift*cw

	var twist:float=sin(phase)*sway
	var pelvis_yaw:float=twist*.105
	# Stride hip drop + counter-tilt
	var hip_drop:float=cos(phase*2.)*.018*sway
	var hip_roll:float=sin(phase)*.042*sway
	var bob:float=.014*sway*cos(phase*2.)-.07*air_blend+hip_drop*.35
	set_bone_pose_position(0,REST[0]+shift+Vector3(.021*twist,bob,0))

	var whole:float=lean if h.lying or h.swimming else lean*.21
	rotate_joint(0,whole,pelvis_yaw,tilt*.38+hip_roll)
	var sp_x:float=(lean-whole)*.62+.009*sin(rest*2.6)+cp.spine_x*cw
	var sp_y:float=-pelvis_yaw*1.58-.16*fight_blend+cp.spine_y*cw
	var sp_z:float=tilt*.36-hip_roll*.65+cp.spine_z*cw
	rotate_joint(1,sp_x,sp_y,sp_z)
	var ch_x:float=(lean-whole)*.38+.015*breath+cp.chest_x*cw
	var ch_y:float=-pelvis_yaw*.90-.31*fight_blend+.072*steering+cp.chest_y*cw
	var ch_z:float=tilt*.26-hip_roll*.35+cp.chest_z*cw
	rotate_joint(2,ch_x,ch_y,ch_z)
	# Subtle breathing chest ribcage expansion
	set_bone_pose_scale(2,Vector3(breath_scale,1.0+breath*0.006,1.0+breath*(0.017+run*0.016)))

	# Neck takes 35% of look-at damping, Head takes 65%
	rotate_joint(3,(.16 if bike else .014*sin(rest*2.3))+look_pitch_smooth*0.35,.023*sin(rest*.79)+look_yaw_smooth*0.35,0.)
	var glance:float=.075*sin(rest*.95)*(1.-sway)
	var head_x:float=(-.19 if h.read_book else .05*sin(rest*4.3) if h.speaking else .38 if h.swimming else .012*sin(rest*1.7))+look_pitch_smooth*0.65+cp.head_x*cw
	var head_y:float=glance+.05*twist+look_yaw_smooth*0.65+cp.head_y*cw
	rotate_joint(4,head_x,head_y,-tilt*.43)

	var bike_ik:Dictionary=RiderIK.solve_bike_hands(steering,tilt) if bike else {}
	var car_ik:Dictionary=RiderIK.solve_car_hands(steering) if drive_blend>0.01 else {}
	var foot_ik:Dictionary=RiderIK.solve_rider_feet(bike,h.pedalling,phase,slope_pitch) if (bike or (not driver and not h.swimming and not h.lying and absf(slope_pitch)>0.01)) else {}

	for i in 2:
		var j:=5+i*6
		var sign_side:=float(i*2-1)
		var arm:float=h.arms[i].rotation.x
		var elbow:float=h.hands[i].rotation.x
		var hip:float=h.legs[i].rotation.x
		var knee:float=h.calves[i].rotation.x
		var open_arm:float=h.arms[i].rotation.z+sign_side*(.064+.064*run*sway+.21*air_blend)
		var forward:float=0.
		var ankle_extra:=0.0
		if drive_blend>0:
			var cp_key:="right" if i==1 else "left"
			arm=lerpf(arm,float(car_ik.get(cp_key+"_pitch",1.04+steering*.27*sign_side)),drive_blend)
			forward=lerpf(forward,float(car_ik.get(cp_key+"_yaw",0.0)),drive_blend)
			open_arm=lerpf(open_arm,float(car_ik.get(cp_key+"_roll",0.0)),drive_blend)
			elbow=lerpf(elbow,float(car_ik.get(cp_key+"_elbow",.75-steering*.27*sign_side)),drive_blend)
			knee=lerpf(knee,-1.01,drive_blend)
		elif bike:
			var bk_key:="right" if i==1 else "left"
			arm=float(bike_ik.get(bk_key+"_pitch",arm))
			forward=float(bike_ik.get(bk_key+"_yaw",0.0))
			open_arm=float(bike_ik.get(bk_key+"_roll",.115*sign_side))
			elbow=float(bike_ik.get(bk_key+"_elbow",elbow))
			hip=float(foot_ik.get(bk_key+"_thigh",hip))
			knee=float(foot_ik.get(bk_key+"_knee",knee))
			ankle_extra=float(foot_ik.get(bk_key+"_ankle",0.0))
		elif h.phone_mode or h.sip>0 or h.eat>0:
			if i==1:forward=.29 if h.phone_mode==2 else .41
		if not bike and not driver and not h.swimming and not h.lying and not foot_ik.is_empty():
			var fk_key:="right" if i==1 else "left"
			hip+=float(foot_ik.get(fk_key+"_thigh",0.0))*0.65
			knee+=float(foot_ik.get(fk_key+"_knee",0.0))*0.65
			ankle_extra+=float(foot_ik.get(fk_key+"_ankle",0.0))
		# Legacy simple punch fallback
		if (h.punch>0 or fight_blend>.01) and (h.combat_move=="" or h.combat_timer<=0.0):
			arm=lerpf(arm,1.56 if i else .74,fight_blend)
			elbow=lerpf(elbow,.08 if i else 1.52,fight_blend)
		# Articulated arcade combat pose blend
		if cw>0.001 and not driver and not h.swimming and not h.lying:
			var ca:Vector3=cp.arm_r if i==1 else cp.arm_l
			var ce:float=cp.elbow_r if i==1 else cp.elbow_l
			arm=lerpf(arm,ca.x,cw)
			forward=lerpf(forward,ca.y,cw)
			open_arm=lerpf(open_arm,ca.z,cw)
			elbow=lerpf(elbow,ce,cw)
			hip=lerpf(hip,cp.thigh_r if i==1 else cp.thigh_l,cw)
			knee=lerpf(knee,cp.knee_r if i==1 else cp.knee_l,cw)
			ankle_extra=cp.ankle_r if i==1 else cp.ankle_l
		if h.swimming:
			open_arm=sign_side*(1.19+.72*cos(phase+PI*i+rest*3.))
		if not is_finite(arm):arm=0.0
		if not is_finite(forward):forward=0.0
		if not is_finite(open_arm):open_arm=0.0
		if not is_finite(elbow):elbow=0.0
		if not is_finite(hip):hip=0.0
		if not is_finite(knee):knee=0.0
		if not is_finite(ankle_extra):ankle_extra=0.0

		# Simulated clavicle lift + shoulder twist offset (no extra bones, preserves Hand.R=13!)
		var clav_lift:float=clampf((arm-0.45)*0.022, -0.006, 0.024)+maxf(0.0,breath)*0.005
		var clav_fwd:float=clampf(-forward*0.018, -0.016, 0.016)
		set_bone_pose_position(j,(REST[j]-REST[PARENTS[j]])+Vector3(0.0,clav_lift,clav_fwd))

		rotate_joint(j,arm,forward,open_arm)
		rotate_joint(j+1,elbow,0.,-.035*sign_side)
		rotate_joint(j+2,-.065+.035*twist,0.,-.02*sign_side)
		rotate_joint(j+3,hip,0.,h.legs[i].rotation.z)
		rotate_joint(j+4,knee,0.,0.)
		# Improved heel-to-toe ankle roll during walk/run stride
		var stride_wave:=sin(phase+(PI if i==1 else 0.0))
		var heel_toe:float=(stride_wave*0.26*sway)*(1.0-air_blend)*(1.0-seat)
		var foot_angle:float=clampf(-(hip+knee)*.62+heel_toe-.24*air_blend+ankle_extra,-.56,.62)
		rotate_joint(j+5,foot_angle,0.,0.)
