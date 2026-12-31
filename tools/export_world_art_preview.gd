extends SceneTree
# Offline geometry inspection. Exports the actual streamed mesh attribute arrays, not gameplay footage.
func _initialize():
	call_deferred("run")
func run():
	var city=preload("res://scripts/city.gd").new()
	root.add_child(city)
	var layout=city.layout
	var origin:Vector3=layout.world(Vector2(1600,1400))
	var output:=ProjectSettings.globalize_path("res://evidence/DFArt/preview/world_geometry")
	DirAccess.make_dir_recursive_absolute(output)
	var files=[]
	city.terrain11.detail_quality=2
	for cell in [Vector2i(15,13),Vector2i(16,13),Vector2i(15,14),Vector2i(16,14)]:
		var chunk:=StaticBody3D.new()
		root.add_child(chunk)
		city.terrain11.make(chunk,cell,true)
		for name in ["Terrain","BuildingsAndLandmarks","Vegetation"]:
			var node:MeshInstance3D=chunk.get_node_or_null(name)
			if node==null:continue
			var a=node.mesh.surface_get_arrays(0)
			var v:PackedVector3Array=a[Mesh.ARRAY_VERTEX]
			var n:PackedVector3Array=a[Mesh.ARRAY_NORMAL]
			var c:PackedColorArray=a[Mesh.ARRAY_COLOR]
			var m:PackedVector2Array=a[Mesh.ARRAY_TEX_UV2]
			var idx:PackedInt32Array=a[Mesh.ARRAY_INDEX]
			var filename:="%d_%d_%s.dat"%[cell.x,cell.y,name]
			var f=FileAccess.open(output+"/"+filename,FileAccess.WRITE)
			f.store_32(v.size());f.store_32(idx.size())
			var data:=PackedFloat32Array()
			data.resize(v.size()*10)
			for j in v.size():
				var p:Vector3=v[j]-origin
				var q:=j*10
				data[q]=p.x;data[q+1]=p.y;data[q+2]=p.z
				data[q+3]=n[j].x;data[q+4]=n[j].y;data[q+5]=n[j].z
				data[q+6]=c[j].r;data[q+7]=c[j].g;data[q+8]=c[j].b
				data[q+9]=m[j].x
			f.store_buffer(data.to_byte_array());f.store_buffer(idx.to_byte_array());f.close()
			files.append(filename)
		chunk.free()
	var f=FileAccess.open(output+"/manifest.json",FileAccess.WRITE)
	f.store_string(JSON.stringify({"files":files}));f.close()
	print("Exported ",files.size()," genuine streamed geometry mesh batches")
	quit()
