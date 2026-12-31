extends Node3D
const PoissonScatter := preload("res://scripts/poisson_scatter_v.gd")
var leaf_materials:=[]
var ridge_mat:ShaderMaterial
var water_mat:ShaderMaterial
var water:MeshInstance3D
var region:int
var noise:=FastNoiseLite.new()
var rng:=RandomNumberGenerator.new()
var art:=SurfaceTool.new()
var trail:=[]
var trees:=[]
var tea:=[]
func path_x(z:float)->float:
	var d:=maxf(0.,( -32. if region==0 else 15.)-z)
	return sin(d*.089)*minf(15.,d*.39)
func deck(z:float)->float:
	return 5.-1.2*sin((12.-z)*PI/44.)
func base(x:float,z:float)->float:
	var n:=noise.get_noise_2d(x,z)
	if region==4:return 5.+smoothstep(18.,68.,maxf(absf(x),absf(z+13.)*.45))*(21.+n*31.)
	var side:=absf(x-path_x(z))
	if region==3:
		return (z-12.+1.35*sin(x*.11))*.16+maxf(0.,z-27.)*(.36+.4*n)
	var d:=maxf(0.,( -32. if region==0 else 15.)-z)
	var grade:=.56 if region==1 else (.34 if region==2 else .44)
	var h:=5.+minf(d,136.)*grade+sin(d*.16)*minf(1.7,d*.13)
	var hills:=smoothstep(2.,42.,side)*(17.+n*41.+11.*sin(x*.09+z*.07))
	if region==2:hills*=.52
	h+=hills+smoothstep(2.,10.,side)*n*3.
	if side>5.5:
		var strata:=absf(sin(x*.085+z*.065+n*2.1))
		h+=smoothstep(5.5,22.,side)*(1.-strata)*(2.4 if region!=2 else 1.25)
	if region==0 and z<12 and z> -32:
		h-=smoothstep(0.,6.,minf(12.-z,z+32.))*(12.+hills*.8)
	if z< -125.:h-=minf(23.,(-125.-z)*.77)
	return h
func ground(x:float,z:float)->float:
	if region==0 and absf(x)<=1.64 and z<=12 and z>=-32:return deck(z)
	var i:=floorf(x*.5)*2.
	var j:=floorf(z*.5)*2.
	var u:=(x-i)*.5
	var v:=(z-j)*.5
	var a:=base(i+2,j)
	var b:=base(i,j+2)
	if u+v<1.:return base(i,j)*(1.-u-v)+u*a+v*b
	return base(i+2,j+2)*(u+v-1.)+a*(1.-v)+b*(1.-u)
func point(x:float,z:float)->Vector3:
	return Vector3(x,ground(x,z),z)
func put(p:Vector3,c:Color):
	art.set_color(c)
	art.set_uv(Vector2(p.x+p.y*.28,p.z))
	art.add_vertex(p)
func tri(a:Vector3,b:Vector3,c:Vector3,t:Color):
	put(a,t);put(b,t);put(c,t)
func quad(a:Vector3,b:Vector3,c:Vector3,d:Vector3,t:Color):
	tri(a,b,c,t);tri(a,c,d,t)
func rod(a:Vector3,b:Vector3,r:float,t:Color,end:float=-1.):
	var w:=(b-a).normalized()
	var u:=w.cross(Vector3.RIGHT if absf(w.x)<.85 else Vector3.UP).normalized()
	var v:=w.cross(u)
	for i in 6:
		var p:=u*cos(i*PI/3.)+v*sin(i*PI/3.)
		var q:=u*cos((i+1)*PI/3.)+v*sin((i+1)*PI/3.)
		quad(a+p*r,a+q*r,b+q*(r if end<0 else end),b+p*(r if end<0 else end),t)
func finish_mesh(parent:Node3D)->MeshInstance3D:
	art.generate_normals()
	var m:=MeshInstance3D.new()
	m.mesh=art.commit()
	var mat:=StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo=true
	mat.cull_mode=BaseMaterial3D.CULL_DISABLED
	mat.roughness=.84
	m.material_override=mat
	parent.add_child(m)
	return m
func terrain():
	art.begin(Mesh.PRIMITIVE_TRIANGLES)
	var mat:=ShaderMaterial.new()
	mat.shader=preload("res://scripts/ridge99.gdshader")
	mat.set_shader_parameter("grain",preload("res://assets/pbr/concrete_albedo.png"))
	mat.set_shader_parameter("detail",preload("res://assets/pbr/concrete_normal.png"))
	ridge_mat=mat
	for j in range(-184,66,2):
		for i in range(-130,132,2):
			var x:=float(i)
			var z:=float(j)
			var y:=base(x,z)
			var n:=noise.get_noise_2d(x,z)
			var c:=Color("426438").lerp(Color("a09051"),clampf(.25+n,.0,1.))
			if absf(x-path_x(z))<2.5:c=Color("b0875b")
			if absf(y-base(x+2.,z))>2.3:c=Color("816b51")
			if y<1.4:c=Color("a88f68")
			if region==3:c=Color("d6b787").lerp(Color("526733"),smoothstep(27.,38.,z+n*6.))
			put(Vector3(x,y,z),c)
			if i<130 and j<64:
				var k:=((j+184)>>1)*131+((i+130)>>1)
				for idx in [0,1,131,132,131,1]:art.add_index(k+idx)
	art.generate_normals()
	art.generate_tangents()
	var land:=MeshInstance3D.new()
	land.mesh=art.commit()
	land.material_override=mat
	add_child(land)
	if region>=0:
		water=MeshInstance3D.new()
		water.visible=region in [0,3]
		var mesh:=PlaneMesh.new()
		mesh.size=Vector2(440,440)
		mesh.subdivide_width=70
		mesh.subdivide_depth=200
		water.mesh=mesh
		var sea:=ShaderMaterial.new()
		sea.shader=preload("res://scripts/coast99.gdshader")
		sea.set_shader_parameter("coast",float(region==3))
		sea.set_shader_parameter("reflection_sky",preload("res://assets/surfaces/horizon.png"))
		water_mat=sea
		water.material_override=sea
		water.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(water)
func bridge():
	var red:=Color("be4931")
	var cream:=Color("ffce75")
	for k in 88:
		var z:=12.-k*.5
		var p:=Vector3(0,deck(z),z)
		var q:=Vector3(0,deck(z-.49),z-.49)
		var w:=Vector3.RIGHT*1.65
		quad(p-w,p+w,q+w,q-w,Color("95643f").lightened(rng.randf()*.17))
	for s in [-1.,1.]:
		var x:float=s*1.59
		for z in [12.,-32.]:
			var p:=Vector3(x,5,z)
			rod(p-Vector3.UP*6,p+Vector3.UP*7,.26,red,.18)
			if s>0:rod(p+Vector3.UP*6.6,p+Vector3.UP*6.6-Vector3.RIGHT*3.18,.22,cream)
		for i in 44:
			var z:=12.-i
			var a:=Vector3(x,deck(z),z)
			var b:=Vector3(x,deck(z-1),z-1)
			var p:=Vector3(x,5.35+6.4*pow((z+10.)/22.,2.),z)
			var q:=Vector3(x,5.35+6.4*pow((z+9.)/22.,2.),z-1)
			rod(p,q,.066,red)
			rod(a,p,.024,cream)
			rod(a,b,.105,red)
			for y in [.48,1.03]:rod(a+Vector3.UP*y,b+Vector3.UP*y,.046,red)
func stall():
	var a:=point(-5,22)
	var brown:=Color("704329")
	for x in [-2,2]:
		for z in [-1,1]:
			var p:=a+Vector3(x,0,z)
			rod(p-Vector3.UP,p+Vector3.UP*2.7,.068,brown)
	quad(a+Vector3(-2,0,-1),a+Vector3(2,0,-1),a+Vector3(2,2.6,-1),a+Vector3(-2,2.6,-1),brown)
	for j in 15:
		var x:float=-2.55+j*.34
		var p:=a+Vector3(x,2.92,-1.55)
		var q:=p+Vector3(0,-.49,3.16)
		var w:=Vector3.RIGHT*.34
		quad(p,p+w,q+w,q,Color("176966") if j%2 else Color("e3c381"))
		quad(q,q+w,q+w-Vector3.UP*.23,q-Vector3.UP*.23,Color("a34529"))
	for i in 11:
		var p:=a+Vector3(-1.98,.07+i*.083,1.)
		rod(p,p+Vector3.RIGHT*3.96,.056,brown.lightened(i*.017))
	for i in 5:
		var p:=a+Vector3(-1.9,.97,.56+i*.16)
		rod(p,p+Vector3.RIGHT*3.8,.105,Color("b48250"))
	for i in 14:
		var p:=a+Vector3(rng.randf_range(-1.6,1.6),1.06,rng.randf_range(.7,1.23))
		rod(p,p+Vector3.UP*.18,.12,Color("e89328") if i%2 else Color("91b347"),.04)
func leaves(p:Vector3,r:float,palm:bool):
	for j in (9 if palm else 4):
		var angle:=j*(TAU/9. if palm else PI*.25)
		var v:=Vector3(cos(angle),0,sin(angle))*r
		var w:=v.cross(Vector3.UP)*(.245 if palm else 1.14)
		var a:=p if palm else p+v*.58+Vector3.UP*r*.65
		var b:=p+v-Vector3.UP*r*.47 if palm else p-v*.58-Vector3.UP*r*.69
		var tint:=rng.randf_range(.72,.98)
		var pts:=[a-w,a+w,b+w,b-w]
		for k in [0,1,2,0,2,3]:
			art.set_uv([Vector2.ZERO,Vector2.RIGHT,Vector2.ONE,Vector2.DOWN][k])
			art.set_color(Color(tint,tint,.89,.5))
			art.add_vertex(pts[k])
func forest(bush:bool):
	art.begin(Mesh.PRIMITIVE_TRIANGLES)
	if bush:
		for j in 4:leaves(Vector3(.23*cos(j*1.6),.68+.07*j,.22*sin(j*1.6)),.6,false)
	else:
		var top:=Vector3(.56,5.9,.14)
		rod(Vector3(0,-1,0),top,.25,Color("69503d"),.105)
		if region==3:leaves(top,3.45,true)
		else:
			for i in 7:
				var p:=top+Vector3(cos(i*2.4)*1.32,i*.55-2.2,sin(i*2.4)*1.32)
				rod(top-Vector3.UP*3,p,.105,Color("624b35"),.032)
				leaves(p,1.9,false)
	art.generate_normals()
	var inst:=MultiMeshInstance3D.new()
	var mm:=MultiMesh.new()
	mm.transform_format=MultiMesh.TRANSFORM_3D
	mm.mesh=art.commit()
	var mat:=ShaderMaterial.new()
	mat.shader=preload("res://scripts/canopy99.gdshader")
	mat.set_shader_parameter("leaves",preload("res://assets/surfaces/foliage.png"))
	leaf_materials.append(mat)
	inst.material_override=mat
	inst.multimesh=mm
	var list:=tea if bush else trees
	mm.instance_count=list.size()
	for i in list.size():
		var r:=rng.randf_range(.85,1.2) if bush else rng.randf_range(.69,1.66)
		mm.set_instance_transform(i,Transform3D(Basis(Vector3.UP,rng.randf()*TAU).scaled(Vector3.ONE*r),list[i]))
	add_child(inst)
func launch_craft(surf:bool)->Node3D:
	var body:=Node3D.new()
	add_child(body)
	art.begin(Mesh.PRIMITIVE_TRIANGLES)
	var l:=1.38 if surf else 2.55
	var w:=.35 if surf else .86
	for i in 24:
		var a:=PI*i/24.
		var b:=PI*(i+1)/24.
		var y:=.12 if surf else .45
		var p:=Vector3(w*sin(a),y+.19*pow(cos(a),4.),l*cos(a))
		var q:=Vector3(w*sin(b),y+.19*pow(cos(b),4.),l*cos(b))
		var mirror:=Vector3(-1,1,1)
		quad(p,q,q*mirror,p*mirror,Color("ffaf32") if surf else Color("9c6142").lightened(.06*(i%2)))
		for s in [Vector3.ONE,mirror]:
			var u:Vector3=p*s
			var v:Vector3=q*s
			quad(u,v,Vector3(0,-.28,v.z),Vector3(0,-.28,u.z),Color("19525b"))
			if not surf:rod(u,v,.06,Color("e4c478"))
	if not surf:
		for z in [-1.14,.22,1.22]:
			for x in [-.48,.48]:rod(Vector3(x,.43,z),Vector3(x,.78,z),.045,Color("583625"))
			quad(Vector3(-.59,.78,z-.13),Vector3(.59,.78,z-.13),Vector3(.59,.78,z+.13),Vector3(-.59,.78,z+.13),Color("644631"))
		for x in [-.65,.65]:
			for z in [-1.16,1.05]:rod(Vector3(x,.45,z),Vector3(x,2.43,z),.031,Color("694224"))
		for i in 10:
			var x:float=-.83+i*.166
			var a:=Vector3(x,2.54-x*x*.29,-1.24)
			var b:=Vector3(x+.166,2.54-pow(x+.166,2.)*.29,-1.24)
			quad(a,b,b+Vector3.BACK*2.48,a+Vector3.BACK*2.48,Color("b55036") if i%2 else Color("e9c473"))
	finish_mesh(body)
	return body
func scatter_rocks_and_reeds(id:int):
	# Instanced boulders and coastal/river reeds via PoissonScatter
	var rock_pts:=PoissonScatter.sample_rect(Rect2(Vector2(-88.,-132.),Vector2(176.,168.)),16.5,4100+id*311,34)
	var valid_rocks:Array[Vector3]=[]
	for q in rock_pts:
		var p:=point(q.x,q.y)
		if id==4 and absf(q.x)<18.:continue
		if p.y<.45 or absf(q.x-path_x(q.y))<4.8 or (q.y>16 and absf(q.x)<11):continue
		valid_rocks.append(p)
	if not valid_rocks.is_empty():
		var rmesh:=SphereMesh.new()
		rmesh.radius=0.55; rmesh.height=0.72; rmesh.radial_segments=7; rmesh.rings=4
		var rmat:=StandardMaterial3D.new()
		rmat.albedo_color=Color("6e685f"); rmat.roughness=0.92
		rmesh.material=rmat
		var rmm:=MultiMesh.new()
		rmm.transform_format=MultiMesh.TRANSFORM_3D
		rmm.mesh=rmesh
		rmm.instance_count=valid_rocks.size()
		for i in valid_rocks.size():
			var sc:=Vector3(rng.randf_range(0.85,1.85),rng.randf_range(0.55,1.05),rng.randf_range(0.85,1.65))
			rmm.set_instance_transform(i,Transform3D(Basis(Vector3.UP,rng.randf()*TAU).scaled(sc),valid_rocks[i]-Vector3.UP*0.14))
		var rinst:=MultiMeshInstance3D.new()
		rinst.name="InstancedBoulders"
		rinst.multimesh=rmm
		rinst.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(rinst)
	if id in [0,3]:
		var reed_pts:=PoissonScatter.sample_rect(Rect2(Vector2(-78.,-28.),Vector2(156.,64.)),6.2,5200+id*179,42)
		var valid_reeds:Array[Vector3]=[]
		for q in reed_pts:
			var p:=point(q.x,q.y)
			if p.y>=-0.35 and p.y<=1.65 and absf(q.x-path_x(q.y))>3.5:
				valid_reeds.append(p)
		if not valid_reeds.is_empty():
			var reed_m:=CylinderMesh.new()
			reed_m.top_radius=0.02; reed_m.bottom_radius=0.055; reed_m.height=1.15; reed_m.radial_segments=5
			var reed_mat:=StandardMaterial3D.new()
			reed_mat.albedo_color=Color("587242"); reed_mat.roughness=0.86
			reed_m.material=reed_mat
			var rd_mm:=MultiMesh.new()
			rd_mm.transform_format=MultiMesh.TRANSFORM_3D
			rd_mm.mesh=reed_m
			rd_mm.instance_count=valid_reeds.size()
			for i in valid_reeds.size():
				var sc:=rng.randf_range(0.7,1.45)
				rd_mm.set_instance_transform(i,Transform3D(Basis(Vector3.UP,rng.randf()*TAU).scaled(Vector3(1.0,sc,1.0)),valid_reeds[i]+Vector3.UP*0.42*sc))
			var rd_inst:=MultiMeshInstance3D.new()
			rd_inst.name="InstancedReeds"
			rd_inst.multimesh=rd_mm
			rd_inst.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			add_child(rd_inst)

func build(id:int):
	region=id
	rng.seed=901+id
	noise.seed=718+id
	noise.frequency=.029
	noise.fractal_octaves=5
	terrain()
	art.begin(Mesh.PRIMITIVE_TRIANGLES)
	if id==0:bridge()
	stall()
	if id<3:
		for z in range(-38 if id==0 else 8,-124,-12):
			var p:=point(path_x(z),z)
			trail.append(p)
			var a:=p+Vector3(1.64,0,0)
			a.y=ground(a.x,a.z)
			rod(a,a+Vector3.UP*2.4,.058,Color("6c3925"))
			tri(a+Vector3.UP*2.4,a+Vector3.UP*1.85,a+Vector3(.92,2.17,0),Color("ff781c"))
	finish_mesh(self)
	var z_min:=21.5 if id==3 else -159.0
	var tree_pts:=PoissonScatter.sample_rect(Rect2(Vector2(-109.0,z_min),Vector2(218.0,47.0-z_min)),5.2,9010+id*733,96 if id==3 else 420)
	var idx_t:=0
	for q in tree_pts:
		idx_t+=1
		var x:float=q.x
		var z:float=q.y
		var p:=point(x,z)
		if id==4 and absf(x)<18.:continue
		if p.y<.9 or absf(x-path_x(z))<4.2 or (z>17 and absf(x)<10):continue
		if id==2 and absf(x-path_x(z))<23 and idx_t%9!=0:continue
		trees.append(p)
	forest(false)
	scatter_rocks_and_reeds(id)
	if id==2:
		for j in range(-66,17,3):
			for i in range(-18,19):
				if abs(i)<3:continue
				var z:=j+sin(i*.3)
				tea.append(point(path_x(z)+i*1.18,z))
		forest(true)
