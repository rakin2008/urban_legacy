extends SceneTree
## Split original painted meshes offline, preserving all vertex channels. No runtime mesh slicing.
## Cut left front door only. Cars in the existing original fleet share two hull patterns.
const SPECS={
 "car0":[-.72,-.91,.32,.26,.94], "car1":[-.72,-.91,.32,.26,.94],
 "car2":[-.72,-.91,.32,.26,.94], "car3":[-.72,-.91,.32,.26,.94],
 "metro_exec":[-.74,-.94,.33,.26,.95],
 "storm":[-.64,-.81,.48,.24,1.16], "rosso":[-.64,-.81,.48,.24,1.16], "eclipse":[-.64,-.81,.48,.24,1.16],
 "solaris":[-.64,-.81,.48,.24,1.16], "mirpur_gtr":[-.64,-.81,.48,.24,1.16], "bengal_legacy":[-.64,-.81,.48,.24,1.16],
 "suv":[-.89,-1.35,-.23,.78,1.86], "hill_explorer":[-.91,-1.35,-.23,.80,1.92], "pickup":[-.89,-1.73,-.47,.78,1.82],
 "van":[-.90,-2.14,-.98,.79,2.15], "medic":[-.90,-2.14,-.98,.79,2.15],
 "truck":[-1.01,-3.59,-2.40,.91,2.70],"bus":[-1.07,-4.40,-3.20,.93,2.80]}
func item(a:Array,i:int)->Array:
	return [a[Mesh.ARRAY_VERTEX][i],a[Mesh.ARRAY_NORMAL][i],a[Mesh.ARRAY_COLOR][i],a[Mesh.ARRAY_TEX_UV][i],a[Mesh.ARRAY_TEX_UV2][i]]
func mix(a:Array,b:Array,t:float)->Array:
	return [a[0].lerp(b[0],t),a[1].lerp(b[1],t).normalized(),a[2].lerp(b[2],t),a[3].lerp(b[3],t),a[4].lerp(b[4],t)]
func cut(poly:Array,plane:Plane,inside:bool)->Array:
	var result:=[]
	if poly.is_empty():return result
	for k in poly.size():
		var a:Array=poly[k]
		var b:Array=poly[(k+1)%poly.size()]
		var da:=plane.distance_to(a[0])
		var db:=plane.distance_to(b[0])
		var ina:=da<=.000001 if inside else da>=-.000001
		var inb:=db<=.000001 if inside else db>=-.000001
		if ina:result.append(a)
		if ina!=inb and absf(da-db)>.000001:result.append(mix(a,b,clampf(da/(da-db),0.,1.)))
	return result
func fan(out:Array,poly:Array,back:bool=false):
	if poly.size()<3:return
	for i in range(1,poly.size()-1):
		out.append(poly[0]);out.append(poly[i]);out.append(poly[i+1])
		if back:
			for j in [0,i+1,i]:
				var a:Array=poly[j].duplicate()
				a[1]=-a[1]
				out.append(a)
func build(src:ArrayMesh,output:Array,signs:bool)->ArrayMesh:
	var v:=PackedVector3Array();var n:=PackedVector3Array();var c:=PackedColorArray()
	var u:=PackedVector2Array();var u2:=PackedVector2Array()
	for a in output:
		v.append(a[0]);n.append(a[1]);c.append(a[2]);u.append(a[3]);u2.append(a[4])
	var data:=[];data.resize(Mesh.ARRAY_MAX)
	data[Mesh.ARRAY_VERTEX]=v;data[Mesh.ARRAY_NORMAL]=n;data[Mesh.ARRAY_COLOR]=c;data[Mesh.ARRAY_TEX_UV]=u;data[Mesh.ARRAY_TEX_UV2]=u2
	var mesh:=ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,data)
	if signs and src.has_meta("signs"):mesh.set_meta("signs",src.get_meta("signs"))
	return mesh
func _init():
	for key in SPECS:
		var src:=load("res://models/"+key+".res") as ArrayMesh
		var a:=src.surface_get_arrays(0)
		var indices:PackedInt32Array=a[Mesh.ARRAY_INDEX]
		var spec:Array=SPECS[key]
		var planes:Array[Plane]=[Plane(Vector3.RIGHT,float(spec[0])),Plane(Vector3.FORWARD,-float(spec[1])),Plane(Vector3.BACK,float(spec[2])),Plane(Vector3.DOWN,-float(spec[3])),Plane(Vector3.UP,float(spec[4]))]
		var body:=[]
		var door:=[]
		for k in range(0,indices.size(),3):
			var poly:=[item(a,indices[k]),item(a,indices[k+1]),item(a,indices[k+2])]
			# Wheels must not be cut, and untouched triangles retain original channels.
			if float(poly[0][4].y)>.01 or float(poly[1][4].y)>.01 or float(poly[2][4].y)>.01:
				fan(body,poly);continue
			var intersects:=true
			for plane in planes:
				if plane.distance_to(poly[0][0])>0 and plane.distance_to(poly[1][0])>0 and plane.distance_to(poly[2][0])>0:
					intersects=false;break
			if not intersects:
				fan(body,poly);continue
			for plane in planes:
				fan(body,cut(poly,plane,false))
				poly=cut(poly,plane,true)
				if poly.is_empty():break
			fan(door,poly,true)
		assert(door.size()>12)
		var b:=build(src,body,true)
		var d:=build(src,door,false)
		d.set_meta("hinge",Vector3(float(spec[0])-.16,0,float(spec[1])))
		assert(ResourceSaver.save(b,"res://models/"+key+"_g_body.res",ResourceSaver.FLAG_COMPRESS)==OK)
		assert(ResourceSaver.save(d,"res://models/"+key+"_g_door.res",ResourceSaver.FLAG_COMPRESS)==OK)
		print("BAKED ",key," body ",body.size()," door ",door.size()," hinge ",d.get_meta("hinge"))
	quit()
