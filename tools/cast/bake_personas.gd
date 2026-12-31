extends SceneTree
func _init():
	for i in 12:
		for k in 3:
			var path:="res://assets/cast/personas/persona%d_%d"%[i,k]
			var file:=FileAccess.open(path+".dat",FileAccess.READ)
			var n:=file.get_32()
			var count:=file.get_32()
			var data:=file.get_buffer(n*18*4).to_float32_array()
			var indices:=file.get_buffer(count*4).to_int32_array()
			var vertex:=PackedVector3Array()
			var normal:=PackedVector3Array()
			var uv:=PackedVector2Array()
			var uv2:=PackedVector2Array()
			var bones:=PackedInt32Array()
			var weights:=PackedFloat32Array()
			for j in n:
				var a:=j*18
				vertex.append(Vector3(data[a],data[a+1],data[a+2]))
				normal.append(Vector3(data[a+3],data[a+4],data[a+5]).normalized())
				uv.append(Vector2(data[a+6],data[a+7]))
				uv2.append(Vector2(data[a+8],data[a+9]))
				for h in 4:
					bones.append(int(data[a+10+h]))
					weights.append(data[a+14+h])
			var arrays:=[]
			arrays.resize(Mesh.ARRAY_MAX)
			arrays[Mesh.ARRAY_VERTEX]=vertex
			arrays[Mesh.ARRAY_NORMAL]=normal
			arrays[Mesh.ARRAY_TEX_UV]=uv
			arrays[Mesh.ARRAY_TEX_UV2]=uv2
			arrays[Mesh.ARRAY_BONES]=bones
			arrays[Mesh.ARRAY_WEIGHTS]=weights
			arrays[Mesh.ARRAY_INDEX]=indices
			var mesh:=ArrayMesh.new()
			mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
			var err:=ResourceSaver.save(mesh,path+".res",ResourceSaver.FLAG_COMPRESS)
			print(path," vertices ",n," triangles ",count/3," save ",err)
	quit()
