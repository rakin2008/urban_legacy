extends Node
var failures:=0
func check(ok:bool,label:String):
	print("PASS " if ok else "FAIL ",label)
	if not ok:failures+=1
func _ready():
	var g=preload("res://scenes/Main.tscn").instantiate()
	add_child(g)
	await get_tree().physics_frame
	g.free_play();g.caller=-1
	g.set_physics_process(false)
	var signatures={}
	for id in 12:
		check(g.character_f.roster.select_character(id),"real character selection %d"%id)
		var rig=g.player.hero.rig
		check(rig.family==id and rig.get_bone_count()==17 and rig.body.skin.get_bind_count()==17,"identity-specific skin and rig %d"%id)
		var last:=100000
		for lod in 3:
			rig.set_detail(lod)
			var mesh:Mesh=rig.body.mesh
			var arrays=mesh.surface_get_arrays(0)
			var vertices:PackedVector3Array=arrays[Mesh.ARRAY_VERTEX]
			var weights:PackedFloat32Array=arrays[Mesh.ARRAY_WEIGHTS]
			var indices:PackedInt32Array=arrays[Mesh.ARRAY_INDEX]
			var bones:PackedInt32Array=arrays[Mesh.ARRAY_BONES]
			var valid:=true
			for j in range(0,weights.size(),4):
				if absf(weights[j]+weights[j+1]+weights[j+2]+weights[j+3]-1.)>.002:valid=false;break
			for bone in bones:
				if bone<0 or bone>=17:valid=false;break
			var triangles:=indices.size()/3.0
			var limit:float=[34000,7000,2500][lod]
			check(valid and vertices.size()<last and triangles<=limit and mesh.resource_path==("res://assets/cast/personas/persona%d_%d.res"%[id,lod]),"model %d LOD %d — %d tris"%[id,lod,int(triangles)])
			last=vertices.size()
			if lod==0:signatures[vertices.to_byte_array().hex_encode().sha256_text()]=true
		rig.set_detail(0)
		g.player.hero.pose(.15,3.2)
		check(rig.get_bone_global_pose(13).is_finite(),"animated new mesh %d"%id)
	check(signatures.size()==12,"12 different actual vertex datasets")
	check(g.player.hero.rig.near_cache.size()<=g.player.hero.rig.NEAR_CACHE_LIMIT,"bounded high-detail mesh cache")
	var t=g.city.terrain11
	var layout=g.city.layout
	var root=StaticBody3D.new()
	add_child(root)
	# Known non-legacy city sample, actual streamed chunk generator.
	var cell:=Vector2i(16,14)
	t.detail_quality=2
	t.make(root,cell,true)
	var props:MeshInstance3D=root.get_node("BuildingsAndLandmarks")
	var high_count:int=props.mesh.surface_get_array_len(0)
	var slots={}
	for uv in props.mesh.surface_get_arrays(0)[Mesh.ARRAY_TEX_UV2]:slots[int(uv.x)]=true
	check(root.get_meta("facade_detail_count",0)>0,"high detail has actual facade meshes")
	check(root.get_meta("surface_prop_count",0)>0,"near streets have actual drain meshes")
	check(root.get_shape_owners().size()>0,"collision shapes preserved")
	var low=StaticBody3D.new()
	add_child(low)
	t.detail_quality=1
	t.make(low,cell,true)
	check(low.get_meta("facade_detail_count",0)==0 and low.get_meta("surface_prop_count",0)==0,"low skips additional geometry")
	var low_props:MeshInstance3D=low.get_node("BuildingsAndLandmarks")
	check(high_count>low_props.mesh.surface_get_array_len(0),"actual vertex budget scales by preset")
	for key in ["world_albedo","world_normal_map","world_orm"]:
		var tex:Texture2D=t.surface_mat.get_shader_parameter(key)
		check(tex.get_size()==Vector2(1024,768),"expanded original PBR atlas "+key)
	check(g.city.walls.get_shader_parameter("surface14_albedo")==t.surface_mat.get_shader_parameter("world_albedo"),"legacy Mirpur walls share new atlas")
	check(g.city.room_material.get_shader_parameter("surface14_normal")!=null,"legacy interior material inherits atlas")
	var terrain:MeshInstance3D=root.get_node("Terrain")
	var pavement:=false
	for uv in terrain.mesh.surface_get_arrays(0)[Mesh.ARRAY_TEX_UV2]:
		if int(uv.x)==9:pavement=true;break
	check(pavement,"paver material mapped to actual footpath")
	var sample=StaticBody3D.new()
	add_child(sample)
	t.detail_quality=2
	t.structures.begin(Mesh.PRIMITIVE_TRIANGLES)
	t.land.begin(Mesh.PRIMITIVE_TRIANGLES)
	t.solids.clear();t.parcels.clear();t.points.clear()
	t.building(Vector2(1670,1470),4,0.,14.,12.,5.5,true)
	var decorated:MeshInstance3D=t.commit(sample,t.structures,"MaterialSample",false)
	var material_slots={}
	for uv in decorated.mesh.surface_get_arrays(0)[Mesh.ARRAY_TEX_UV2]:material_slots[int(uv.x)]=true
	check(material_slots.has(8) and material_slots.has(10) and material_slots.has(11),"actual generated brick, corrugated roof and timber door mesh slots")

	g.sound.finish_audio()
	print("ART DF failures=",failures)
	get_tree().quit(1 if failures else 0)
