extends Node3D
# The same 100 m grid drives road geometry, streaming, vehicle routes and the map.
const BN=preload("res://assets/fonts/bn.ttf")
const EN=preload("res://assets/fonts/BarlowCondensed_700Bold.ttf")
const SKY=preload("res://assets/surfaces/horizon.png")
const CITY_ATLAS=preload("res://assets/surfaces/materials.png")
var foliage:=ShaderMaterial.new()
var room_material:ShaderMaterial
var fabric:=ShaderMaterial.new()
var palette:=StandardMaterial3D.new()
var coat:=ShaderMaterial.new()
var walls:=ShaderMaterial.new()
var asphalt:=ShaderMaterial.new()
var grass:=MultiMesh.new()
var grass_mat:=ShaderMaterial.new()
func make_grass():
	var mesh:=ArrayMesh.new()
	var arrays:=[]
	arrays.resize(Mesh.ARRAY_MAX)
	var v:=PackedVector3Array()
	var colors:=PackedColorArray()
	var normals:=PackedVector3Array()
	var uvs:=PackedVector2Array()
	for blade in 9:
		var a:=blade*2.4
		var d:=Vector3(sin(a),0,cos(a))
		var side:=Vector3(d.z,0,-d.x)*.024
		var start:=d*.108
		var tip:=d*.263+Vector3.UP*(.173+.104*sin(blade*1.42))
		var verts:=[start-side,tip,start+side,start+side,tip,start-side]
		var blade_uvs:=[Vector2(0.0,1.0),Vector2(0.5,0.0),Vector2(1.0,1.0),Vector2(1.0,1.0),Vector2(0.5,0.0),Vector2(0.0,1.0)]
		for idx_v in 6:
			var pt:Vector3=verts[idx_v]
			v.append(pt)
			normals.append((Vector3.UP+d).normalized())
			colors.append(Color("829058") if pt==tip else Color("394829"))
			uvs.append(blade_uvs[idx_v])
	arrays[Mesh.ARRAY_VERTEX]=v
	arrays[Mesh.ARRAY_COLOR]=colors
	arrays[Mesh.ARRAY_NORMAL]=normals
	arrays[Mesh.ARRAY_TEX_UV]=uvs
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	grass.transform_format=MultiMesh.TRANSFORM_3D
	grass.mesh=mesh
	grass.instance_count=160
	var rnd:=RandomNumberGenerator.new()
	rnd.seed=883
	for i in 160:
		var pos:=Vector3((14.8 if i%2 else 85.2)+rnd.randf_range(-1.,1.),.04,rnd.randf_range(15,85))
		var scale_factor:=rnd.randf_range(.81,1.67)
		grass.set_instance_transform(i,Transform3D(Basis(Vector3.UP,i*.74).scaled(Vector3.ONE*scale_factor),pos))

var layout:=preload("res://scripts/layout11.gd").new()
var shop_registry:=preload("res://scripts/shop_lifestyle_registry.gd").new()
var terrain11:=preload("res://scripts/terrain11.gd").new()
var parcel_map:={}
var loaded:={}
var chunks:={}
var last:=Vector2(-9999,-9999)
var high:=false
var lite:=false
var shadow_mat:=StandardMaterial3D.new()

func _ready():
	fabric.shader=preload("res://scripts/fabric.gdshader")
	coat.shader=preload("res://scripts/color.gdshader")
	walls.shader=preload("res://scripts/streets.gdshader")
	walls.set_shader_parameter("atlas",CITY_ATLAS)
	walls.set_shader_parameter("shops",preload("res://assets/surfaces/shops.png"))
	for entry in [["surface14_albedo","albedo"],["surface14_normal","normal"],["surface14_orm","orm"]]:
		walls.set_shader_parameter(entry[0],load("res://assets/world14/"+entry[1]+".png"))
	room_material=walls.duplicate()
	room_material.set_shader_parameter("indoor",true)
	foliage.shader=preload("res://scripts/foliage.gdshader")
	foliage.set_shader_parameter("leaf",preload("res://assets/surfaces/foliage.png"))
	bind_pbr(coat,"metal")
	bind_pbr(walls,"concrete")
	bind_pbr(room_material,"concrete")
	coat.set_shader_parameter("paint",1.0)
	coat.set_shader_parameter("horizon_tex",SKY)
	grass_mat.shader=preload("res://scripts/grass_wind.gdshader")
	make_grass()
	asphalt.shader=preload("res://scripts/avenue.gdshader")
	asphalt.set_shader_parameter("atlas",CITY_ATLAS)
	asphalt.set_shader_parameter("panorama",SKY)
	bind_pbr(asphalt,"asphalt")
	palette.vertex_color_use_as_albedo=true
	palette.vertex_color_is_srgb=true
	palette.roughness=0.86
	palette.metallic_specular=0.24
	shadow_mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	shadow_mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	shadow_mat.albedo_color=Color(0.03,0.061,0.085,0.51)
	var tex:=GradientTexture2D.new()
	tex.gradient=Gradient.new()
	tex.gradient.colors=PackedColorArray([Color.WHITE,Color.WHITE,Color(1,1,1,0)])
	tex.gradient.offsets=PackedFloat32Array([0,0.44,1])
	tex.fill=GradientTexture2D.FILL_RADIAL
	tex.fill_from=Vector2(0.5,0.5)
	tex.fill_to=Vector2(1,0.5)
	tex.width=64; tex.height=64
	shadow_mat.albedo_texture=tex
	terrain11.setup(layout,foliage)
	shop_registry.build(layout)
	terrain11.shop_registry=shop_registry
	# The analytic boundary is enforced for pedestrians and vehicles.

func bind_pbr(mat:ShaderMaterial,key:String):
	for label in ["albedo","normal","orm","detail"]:
		mat.set_shader_parameter("pbr_"+label,load("res://assets/pbr/"+key+"_"+label+".png"))

func apply_graphics(value:int):
	terrain11.detail_quality=value
	for material in [terrain11.surface_mat,terrain11.water_mat]:
		material.set_shader_parameter("detail_level",[.65,.0,1.,1.25][value])
	fabric.set_shader_parameter("detail_level",[.72,.0,1.,1.][value])
	for mat in [asphalt,walls,coat,room_material]:
		mat.set_shader_parameter("detail_level",[.65,.16,1.,1.][value])

func get_model(key:String)->Mesh:
	if not loaded.has(key): loaded[key]=load("res://models/"+key+".res")
	return loaded[key]

func shadow(parent:Node3D,w:float,d:float):
	var shade:=MeshInstance3D.new()
	shade.mesh=PlaneMesh.new()
	shade.mesh.size=Vector2(w,d)
	shade.material_override=shadow_mat
	shade.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	shade.position.y=0.046
	parent.add_child(shade)
	return shade

func model(parent:Node3D,key:String,pt:Vector3=Vector3.ZERO,letters:bool=true)->MeshInstance3D:
	var instance:=MeshInstance3D.new()
	instance.mesh=get_model(key)
	instance.material_override=room_material if key.begins_with("room") else palette
	if key.begins_with("torso") or key.begins_with("sleeve") or key.begins_with("thigh") or key.begins_with("calf") or key=="hand":instance.material_override=fabric
	instance.position=pt
	parent.add_child(instance)
	if letters and instance.mesh.has_meta("signs"): signs(instance)
	return instance

func signs(instance:MeshInstance3D):
	for item in instance.mesh.get_meta("signs"):
		if lite and item[3]<.61:continue
		var label:=Label3D.new()
		label.position=item[0]
		label.rotation.y=item[1]
		label.text=item[2]
		if instance.global_position.x>3600 and instance.global_position.z>1350:
			label.text=label.text.replace("MIRPUR   02","MADHABDI").replace("মিরপুর","মাধবদী")
		elif instance.global_position.length()>360:
			label.text=label.text.replace("MIRPUR   02","DHAKA")
		label.pixel_size=item[3]/56.0
		label.font=BN if item[5] else EN
		label.font_size=56
		label.outline_size=0
		label.modulate=Color(item[4])
		label.double_sided=false
		label.alpha_cut=Label3D.ALPHA_CUT_OPAQUE_PREPASS
		label.visibility_range_end=clampf(item[3]*81,12,125)
		instance.add_child(label)

func district(cell:Vector2i)->int:
	match cell:
		Vector2i(-1,-1):return 0
		Vector2i(-1,0):return 1
		Vector2i(0,-1):return 2
		Vector2i(0,0):return 3
	if LANDMARKS.has(cell):return LANDMARKS[cell]
	var a:=absi(cell.x*17+cell.y*37+cell.x*cell.y*3)
	if absi(cell.x)>76 or absi(cell.y)>76:
		if a%11==0:return 19
		return 20+a%4
	if cell.x>=21 and cell.x<=26 and cell.y%4!=0:return 19 if cell.x==24 else (20 if a%2==0 else 21)
	if cell.x>37 and cell.y>15:return 20+a%4
	if (cell.y+3)%18==0:return 24
	if a%25==13:return 23
	if a%19==0:return 1
	return 4+a%7

const MAX_ROAD_LAMPS := 5
var _lamp_pool: Array[OmniLight3D] = []

func _ensure_lamp_pool():
	if _lamp_pool.size() == MAX_ROAD_LAMPS:
		return
	for i in range(_lamp_pool.size(), MAX_ROAD_LAMPS):
		var light := OmniLight3D.new()
		light.name = "RoadLamp"
		light.light_color = Color("ffe2bd")
		light.light_energy = 0.0
		light.omni_range = 16.0
		light.omni_attenuation = 1.05
		light.shadow_enabled = false
		light.visible = false
		_lamp_pool.append(light)

func _detach_lamp_from(node: Node):
	if node == null:
		return
	var lamp := node.get_node_or_null("RoadLamp")
	if lamp and lamp in _lamp_pool:
		node.remove_child(lamp)

func _exit_tree():
	for lamp in _lamp_pool:
		if is_instance_valid(lamp):
			var p := lamp.get_parent()
			if p != null:
				p.remove_child(lamp)
			lamp.free()
	_lamp_pool.clear()

func sync_road_lamps(day: float):
	_ensure_lamp_pool()
	# Keep assigned nodes attached between lighting ticks.
	var candidates: Array = []
	if not lite and day < 0.82:
		for root in chunks.values():
			if root is Node3D and root.has_meta("lamp_pos"):
				var lp: Vector3 = root.get_meta("lamp_pos")
				if root.has_meta("avenue_lamp"):
					# Pick the nearest of nearby light pools in this 100 m block.
					var x := 5.92 if last.x < root.position.x + 50.0 else 94.08
					var z := 5.92 if last.y < root.position.z + 50.0 else 94.08
					var a := Vector2(x,36.0 if z < 50.0 else 64.0)
					var b := Vector2(36.0 if x < 50.0 else 64.0,z)
					var local := last - Vector2(root.position.x,root.position.z)
					var nearest := a if a.distance_squared_to(local) < b.distance_squared_to(local) else b
					lp = Vector3(nearest.x,lp.y,nearest.y)
				var wp: Vector3 = root.position + lp
				var d2 := Vector2(wp.x, wp.z).distance_squared_to(last)
				candidates.append([d2, root, lp])
	candidates.sort_custom(func(a, b): return a[0] < b[0])
	var energy := 2.65 * (1.0 - smoothstep(0.06, 0.82, day))
	var count := mini(MAX_ROAD_LAMPS, candidates.size())
	for i in MAX_ROAD_LAMPS:
		var lamp := _lamp_pool[i]
		var parent := lamp.get_parent()
		if parent != null and (i >= count or parent != candidates[i][1]):
			parent.remove_child(lamp)
		lamp.visible = i < count
		lamp.light_energy = energy if i < count else 0.0
	for i in count:
		var lamp := _lamp_pool[i]
		lamp.position = candidates[i][2]
		if lamp.get_parent() == null:
			candidates[i][1].add_child(lamp)

var _street_plane:PlaneMesh=null

func stream(pos:Vector3,force:bool=false):
	var cur:=Vector2(pos.x,pos.z)
	if not force and cur.distance_squared_to(last)<144.0:return
	var center:=layout.cell(cur)
	var needed:={}
	var pending:Array=[]
	var max_dist:float=335.0 if high else (201.0 if lite else 252.0)
	var near_in:float=133.0 if high else (94.0 if lite else 107.0)
	var near_out:float=near_in+18.0
	for x in range(maxi(-75,center.x-3),mini(75,center.x+4)):
		for z in range(maxi(-75,center.y-3),mini(75,center.y+4)):
			var k:=Vector2i(x,z)
			var dist:float=layout.warp(Vector2(k)*100+Vector2(50,50)).distance_to(cur)
			if dist>max_dist:continue
			var near:bool=dist<near_in
			if chunks.has(k):
				var old:Node3D=chunks[k]
				var was_near:bool=bool(old.get_meta("near"))
				if not force and was_near and dist<near_out:
					near=true
				needed[k]=near
				if near==was_near and lite==bool(old.get_meta("lite")):
					continue
			else:
				needed[k]=near
			pending.append({"k":k,"dist":dist,"near":near})
	if pending.size()>1 and not force:
		pending.sort_custom(func(a,b): return float(a.dist)<float(b.dist))
	if _street_plane==null:
		_street_plane=PlaneMesh.new()
		_street_plane.size=Vector2(100,100)
	var budget:int=999 if force else 2
	var built:int=0
	for item in pending:
		if built>=budget:break
		var k:Vector2i=item.k
		var near:bool=bool(item.near)
		if chunks.has(k):
			var old:Node3D=chunks[k]
			_detach_lamp_from(old)
			remove_child(old)
			old.queue_free()
		var root:=StaticBody3D.new()
		root.position=Vector3(k.x*100,0,k.y*100) if layout.legacy(k) else Vector3.ZERO
		root.set_meta("near",near)
		root.set_meta("lite",lite)
		var idx:=district(k)
		add_child(root)
		built+=1
		if not layout.legacy(k):
			terrain11.make(root,k,near)
			parcel_map[k]=terrain11.parcels.duplicate(true)
			chunks[k]=root
			continue
		# Legacy blocks have baked poles but no lamp metadata. Match the avenue light pools.
		if near and not lite and k!=Vector2i(4,-2):
			root.set_meta("avenue_lamp",true)
			root.set_meta("lamp_pos",Vector3(5.92,5.1,36.0))
		var street:=MeshInstance3D.new()
		street.mesh=_street_plane
		street.position=Vector3(50,-.02,50)
		street.material_override=asphalt
		street.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(street)
		if k==Vector2i(4,-2):
			preload("res://scripts/property23.gd").exterior(self,root)
			chunks[k]=root
			continue
		var geo:=model(root,("near_" if near else "far_")+str(idx))
		geo.material_override=walls
		if near and not lite and idx in [0,1,14,19,23]:
			var plants:=MultiMeshInstance3D.new()
			plants.multimesh=grass
			plants.material_override=grass_mat
			plants.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			root.add_child(plants)
		if geo.mesh.has_meta("leaves"):
			var canopy:=MeshInstance3D.new()
			canopy.mesh=geo.mesh.get_meta("leaves")
			canopy.material_override=foliage
			if not near or lite:canopy.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			root.add_child(canopy)
		if near:
			for entry in geo.mesh.get_meta("solids"):
				if entry[1].y>6. and minf(entry[1].x,entry[1].z)>7. and not lite:
					var occ:=OccluderInstance3D.new()
					var interior:=BoxOccluder3D.new()
					interior.size=entry[1]-Vector3(3.,.3,3.)
					occ.occluder=interior
					occ.position=entry[0]
					root.add_child(occ)
				var owner_id:=root.create_shape_owner(root)
				var shape:=BoxShape3D.new()
				shape.size=entry[1]
				root.shape_owner_set_transform(owner_id,Transform3D(Basis.IDENTITY,entry[0]))
				root.shape_owner_add_shape(owner_id,shape)
		else:geo.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		chunks[k]=root
	var freed:int=0
	var max_free:int=999 if force else 2
	for k in chunks.keys():
		if not needed.has(k):
			if freed>=max_free:break
			_detach_lamp_from(chunks[k])
			remove_child(chunks[k])
			chunks[k].queue_free()
			chunks.erase(k)
			parcel_map.erase(k)
			freed+=1
	if pending.size()<=budget and freed<max_free:
		last=cur
	sync_road_lamps(terrain11.daylight)

const LANDMARKS={
	Vector2i(-4,-11):28,Vector2i(-4,5):28,Vector2i(-4,13):28,
	Vector2i(-2,-1):11,Vector2i(-25,-18):12,Vector2i(53,39):13,Vector2i(53,40):1,Vector2i(54,39):2,Vector2i(52,40):14,
	Vector2i(0,-2):15,Vector2i(-2,0):14,Vector2i(-1,-2):16,Vector2i(24,-2):19,Vector2i(-7,-3):17,
	Vector2i(15,-19):18,Vector2i(1,-1):25,Vector2i(-3,-1):26,Vector2i(3,-2):27,Vector2i(-4,-3):28,Vector2i(72,54):28,Vector2i(2,-1):29,Vector2i(70,70):1
}
func time_of_day(day:float,cloud:float,clock:float,seconds:float):
	# Exact 0.0 dry (cloud<=0.55), subtle humid dampness on overcast, exact 1.0 in rain (cloud>0.94).
	var wet:=1.0 if cloud>0.94 else (smoothstep(0.55,0.94,cloud)*0.40)
	terrain11.daylight=day
	for mtl in [terrain11.surface_mat,terrain11.water_mat]:
		mtl.set_shader_parameter("wet",wet)
		mtl.set_shader_parameter("night",1.-day)
		mtl.set_shader_parameter("cloud",cloud)
	sync_road_lamps(day)
	var night:=1.-day
	var sunset:=maxf(smoothstep(15.33,17.85,clock)*(1.-smoothstep(17.83,19.16,clock)),smoothstep(5.2,6.1,clock)*(1.-smoothstep(6.6,8.,clock)))
	for mtl in [terrain11.surface_mat,terrain11.water_mat]:mtl.set_shader_parameter("sunset",sunset)
	foliage.set_shader_parameter("daylight",day)
	foliage.set_shader_parameter("sunset",sunset)
	foliage.set_shader_parameter("wet",wet)
	grass_mat.set_shader_parameter("daylight",day)
	grass_mat.set_shader_parameter("sunset",sunset)
	grass_mat.set_shader_parameter("wet",wet)
	grass_mat.set_shader_parameter("wind",0.22+cloud*1.15)
	for mat in [asphalt,walls,coat,room_material]:
		mat.set_shader_parameter("night",night)
		mat.set_shader_parameter("sunset",sunset)
	walls.set_shader_parameter("phase",fmod(seconds,20.)/20.)
	asphalt.set_shader_parameter("wet",maxf(0.04,wet))
	walls.set_shader_parameter("wet",wet)
	coat.set_shader_parameter("wet",wet)
	foliage.set_shader_parameter("wind",cloud*1.35)

# Cache actual tall collision footprints from the authored district geometry.
var footprints:Dictionary={}
func map_footprints(id:int)->Array:
	if not footprints.has(id):
		var out:Array=[]
		for item in get_model("near_"+str(id)).get_meta("solids",[]):
			var center:Vector3=item[0]
			var size:Vector3=item[1]
			if size.y>=2.4 and size.x>=2.5 and size.z>=2.5:
				out.append([Vector2(center.x-size.x*.5,center.z-size.z*.5),Vector2(size.x,size.z),size.y])
		footprints[id]=out
	return footprints[id]

func is_water(pt:Vector3)->bool:
	var q:=layout.logical(Vector2(pt.x,pt.z))
	var cell:=Vector2i((q/100.).floor())
	if not layout.legacy(cell):return layout.water_depth(q)>.52
	if district(cell)!=19:return false
	var local:=Vector2(fposmod(pt.x,100),fposmod(pt.z,100))
	return absf(local.x-50)<33.5 and absf(local.y-50)<30.5
