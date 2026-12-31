extends Node
var fails:=0
func check(ok:bool,label:String):
	print("PASS " if ok else "FAIL ",label)
	if not ok:fails+=1

func _ready():
	var g=preload("res://scenes/Main.tscn").instantiate()
	add_child(g)
	await get_tree().process_frame
	g.begin(false)
	g.complete_load()
	g.switch("pause")
	var l=g.city.layout
	var t=g.city.terrain11
	for key in ["world_albedo","world_normal_map","world_orm"]:
		var tex:Texture2D=t.surface_mat.get_shader_parameter(key)
		check(tex!=null and tex.get_width()==1024 and tex.get_height()==768,"new 12-tile texture atlas: "+key)
	check(t.surface_mat.shader==t.water_mat.shader and t.water_mat.get_shader_parameter("water_surface"),"dedicated water surface mode")
	var q:=Vector2(1650,1450)
	var pos:Vector3=l.world(q)
	g.respawn(pos)
	for preset in [1,0,2]:
		g.quality_mode(preset)
		g.city.stream(pos,true)
		check(t.detail_quality==preset and is_equal_approx(float(t.surface_mat.get_shader_parameter("detail_level")),[.65,.0,1.][preset]),"terrain quality preset "+str(preset))
		check(is_equal_approx(g.get_viewport().scaling_3d_scale,[.84,.68,1.][preset]),"render scale preset "+str(preset))
		check(g.city.chunks.size()<=49 and g.city.chunks.size()>0,"streaming window preset "+str(preset))
		check(g.env.ssao_enabled==(preset==2 and g.forward_effects),"renderer-compatible AO setting "+str(preset))
		var tri:=0
		for root in g.city.chunks.values():
			if root.has_node("RoadLamp") and preset==1:check(false,"lite must not create road lamp")
			for node in root.get_children():
				if node is MeshInstance3D and node.mesh is ArrayMesh and node.material_override==t.surface_mat:
					var a:Array=node.mesh.surface_get_arrays(0)
					tri+=a[Mesh.ARRAY_INDEX].size()/3 if a[Mesh.ARRAY_INDEX]!=null else a[Mesh.ARRAY_VERTEX].size()/3
		print("Preset ",preset," streamed world-material triangles: ",tri)
		check(tri>0 and tri<600000,"streamed triangle budget preset "+str(preset))
	var kind_seen:={}
	var valid:=true
	var upward:=false
	var window_seen:=false
	var collision_count:=0
	for root in g.city.chunks.values():
		collision_count+=root.get_shape_owners().size()
		for node in root.get_children():
			if node is MeshInstance3D and node.mesh is ArrayMesh and node.material_override==t.surface_mat:
				var a:Array=node.mesh.surface_get_arrays(0)
				var vertices:PackedVector3Array=a[Mesh.ARRAY_VERTEX]
				var normals:PackedVector3Array=a[Mesh.ARRAY_NORMAL]
				var uv:PackedVector2Array=a[Mesh.ARRAY_TEX_UV2]
				valid=valid and vertices.size()==normals.size() and vertices.size()==uv.size()
				for i in vertices.size():
					if not vertices[i].is_finite() or not normals[i].is_finite():valid=false
					kind_seen[int(uv[i].x)]=true
					if node.name=="Terrain" and normals[i].y>.85:upward=true
					if node.name=="BuildingsAndLandmarks" and int(uv[i].x)==6:window_seen=true
	check(valid and kind_seen.size()>=4,"finite indexed mesh data and multiple assigned material slots")
	check(upward and window_seen,"upward terrain normals and actual glazed facade meshes")
	check(collision_count>0,"building collision shapes retained")
	g.clock=12.
	g.weather=0
	g.lighting()
	check(t.surface_mat.get_shader_parameter("wet")==0. and t.surface_mat.get_shader_parameter("night")<.05,"dry daylight materials")
	var day_power:float=g.sun.light_energy
	g.clock=23.
	g.weather=2
	g.lighting()
	check(t.surface_mat.get_shader_parameter("wet")==1. and t.surface_mat.get_shader_parameter("night")>.95,"rain and night linked to environment")
	check(g.sun.light_energy<day_power*.2,"day-night directional brightness")
	var lamp_count:=0
	var lamp_good:=true
	for root in g.city.chunks.values():
		var lamp:OmniLight3D=root.get_node_or_null("RoadLamp")
		if lamp:
			lamp_count+=1
			lamp_good=lamp_good and lamp.visible and lamp.light_energy>1.
	check(lamp_count>0 and lamp_good,"nearby night street lights actually assigned")
	g.clock=11.;g.weather=0;g.lighting()
	var off:=true
	for root in g.city.chunks.values():
		var lamp:OmniLight3D=root.get_node_or_null("RoadLamp")
		if lamp:off=off and lamp.light_energy<.05
	check(off,"street lights turn off in daylight")
	var forest:Vector3=l.world(Vector2(-5350,4750))
	g.respawn(forest);g.city.stream(forest,true)
	var tree_meshes:=0
	var leaf_meshes:=0
	var wood:=false
	var leaves:=false
	for root in g.city.chunks.values():
		var canopy:MeshInstance3D=root.get_node_or_null("LeafCanopy")
		if canopy and canopy.material_override==g.city.foliage:leaf_meshes+=1
		var veg:MeshInstance3D=root.get_node_or_null("Vegetation")
		if veg:
			tree_meshes+=1
			for uv in veg.mesh.surface_get_arrays(0)[Mesh.ARRAY_TEX_UV2]:
				wood=wood or int(uv.x)==4
				leaves=leaves or int(uv.x)==5
	check(tree_meshes>0 and wood and leaves,"actual woodland trunk and crown mesh slots")
	check(leaf_meshes>0,"textured alpha-cutout canopy batches")
	var sea:Vector3=l.world(Vector2(-4850,7250))
	g.respawn(sea);g.city.stream(sea,true)
	var water:=false
	for root in g.city.chunks.values():
		var node:MeshInstance3D=root.get_node_or_null("Water")
		if node:water=water or node.material_override==t.water_mat
	check(water,"coastal water uses new material")
	g.lighting()
	check(float(g.sky_mat.get_shader_parameter("rural_mix"))>.95,"rural horizon suppresses city panorama skyline")
	g.switch("pause")
	g.sound.finish_audio()
	print("FAILURES ",fails)
	await get_tree().create_timer(.25).timeout
	get_tree().quit(fails)
