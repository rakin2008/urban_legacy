extends RefCounted
# Small procedural display models, assembled from inexpensive primitive meshes.
# Reuse meshes/materials between repeated visits; tiny shelf models do not cast dynamic shadows.
var mesh_cache:Dictionary={}
var material_cache:Dictionary={}
func part(parent:Node3D,p:Vector3,m:Mesh,c:Color)->MeshInstance3D:
	var item:=MeshInstance3D.new()
	item.mesh=m
	var key:=c.to_html()
	if not material_cache.has(key):
		var mat:=StandardMaterial3D.new()
		mat.albedo_color=c;mat.roughness=.77
		material_cache[key]=mat
	item.material_override=material_cache[key]
	item.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	item.visibility_range_end=19.
	item.visibility_range_end_margin=2.
	parent.add_child(item)
	item.position=p
	return item
func box(_g,parent,p:Vector3,s:Vector3,c:Color):
	var key:="box_"+str(s)
	if not mesh_cache.has(key):
		var m:=BoxMesh.new();m.size=s;mesh_cache[key]=m
	return part(parent,p,mesh_cache[key],c)
func round_part(_g,parent,p:Vector3,r:float,h:float,c:Color,ball:bool=false):
	var key:="%s_%.3f_%.3f"%[str(ball),r,h]
	if not mesh_cache.has(key):
		var m:Mesh
		if ball:
			var b:=SphereMesh.new()
			b.radius=r;b.height=h;b.radial_segments=10;b.rings=5;m=b
		else:
			var b:=CylinderMesh.new()
			b.top_radius=r;b.bottom_radius=r*.86;b.height=h;b.radial_segments=10;m=b
		mesh_cache[key]=m
	return part(parent,p,mesh_cache[key],c)
func display(g,parent,at:Vector3,kind:String,i:int,title:String)->Node3D:
	var n:=Node3D.new()
	parent.add_child(n)
	n.position=at
	n.name="Display_"+title.replace(" ","_")
	var col:=Color.from_hsv(fmod(i*.137+kind.length()*.071,1.),.55,.83)
	match kind:
		"Fruit":
			var colors=[Color("b64230"),Color("f1d050"),Color("e49c2d"),Color("f59a2c"),Color("83ad43"),Color("e79748"),Color("cdb14b"),Color("467841")]
			var r:=.08+float(i%3)*.014
			round_part(g,n,Vector3(0,r,0),r,r*(3.1 if i in [1,2,5,6] else 2.),colors[i%8],true)
			box(g,n,Vector3(0,r*2.3,0),Vector3(.022,.048,.025),Color("557139"))
		"Fast Food","Restaurant","Tea Shop":
			round_part(g,n,Vector3(0,.012,0),.16,.024,Color("f0e9dc"))
			if title in ["Tea","Lassi","Water","Juice"]:
				round_part(g,n,Vector3(0,.10,0),.065,.17,Color("c5dedc"))
				round_part(g,n,Vector3(0,.187,0),.055,.006,col)
			else:
				round_part(g,n,Vector3(0,.055,0),.12,.06,col)
				for j in 3:round_part(g,n,Vector3(-.07+j*.07,.105,0),.038,.05,Color("e3b567") if j%2 else Color("5d8e3b"),true)
		"Clothing":
			box(g,n,Vector3(0,.065,0),Vector3(.25,.12,.19),col)
			box(g,n,Vector3(0,.129,.025),Vector3(.22,.012,.11),col.lightened(.19))
		"Books":
			box(g,n,Vector3(0,.13,0),Vector3(.17,.25,.07),col)
			box(g,n,Vector3(.012,.13,.008),Vector3(.151,.23,.055),Color("f0e7cf"))
			box(g,n,Vector3(0,.18,.039),Vector3(.12,.032,.006),col.darkened(.3))
		"Electronics":
			box(g,n,Vector3(0,.10,0),Vector3(.23,.18,.05),Color("323c46"))
			box(g,n,Vector3(0,.11,.03),Vector3(.19,.12,.012),col.darkened(.38))
			box(g,n,Vector3(0,.009,0),Vector3(.12,.016,.12),Color("737d85"))
		"Sports":
			if "ball" in title.to_lower():
				round_part(g,n,Vector3(0,.10,0),.10,.2,col,true)
				round_part(g,n,Vector3(0,.1,0),.101,.016,Color("eae4db"))
			elif i in [0,4,6,9]:
				box(g,n,Vector3(0,.135,0),Vector3(.09,.24,.045),col)
				box(g,n,Vector3(0,.29,0),Vector3(.027,.09,.027),Color("5a4d41"))
			else:
				box(g,n,Vector3(0,.08,0),Vector3(.23,.15,.17),col)
		_:
			if title in ["Oil","Milk","Water","Yogurt"]:
				round_part(g,n,Vector3(0,.125,0),.073,.25,col)
				round_part(g,n,Vector3(0,.27,0),.036,.04,Color("ddd8c7"))
			else:
				box(g,n,Vector3(0,.12,0),Vector3(.19,.24,.13),col)
				box(g,n,Vector3(0,.13,.067),Vector3(.14,.08,.006),Color("e9e0c9"))
	return n
