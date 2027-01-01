extends RefCounted
const PoissonScatter := preload("res://scripts/poisson_scatter_v.gd")
var layout
var shop_registry
var mat:=StandardMaterial3D.new()
var surface_mat:=ShaderMaterial.new()
var water_mat:=ShaderMaterial.new()
var rng:=RandomNumberGenerator.new()
var land:=SurfaceTool.new()
var structures:=SurfaceTool.new()
var flora:=SurfaceTool.new()
var leaf_cards:=SurfaceTool.new()
var leaf_count:=0
var leaf_mat:ShaderMaterial
var detail_quality:=0
var flora_vertices:=0
var daylight:=1.0
var solids:Array=[]
var parcels:Array=[]
var points:Dictionary={}
var facade_details:=0
var surface_props:=0
const GRID=[0.,3.75,7.5,10.,15.,20.,25.,30.,35.,40.,45.,50.,55.,60.,65.,70.,75.,80.,85.,90.,92.5,96.25,100.]

func setup(m,shared_foliage:ShaderMaterial=null):
	layout=m
	if shared_foliage:
		leaf_mat=shared_foliage
	else:
		leaf_mat=ShaderMaterial.new()
		leaf_mat.shader=preload("res://scripts/foliage.gdshader")
		leaf_mat.set_shader_parameter("leaf",preload("res://assets/surfaces/foliage.png"))
	mat.vertex_color_use_as_albedo=true
	mat.vertex_color_is_srgb=true
	mat.roughness=.88
	mat.cull_mode=BaseMaterial3D.CULL_DISABLED
	surface_mat.shader=preload("res://scripts/terrain_visual12.gdshader")
	water_mat.shader=surface_mat.shader
	water_mat.set_shader_parameter("water_surface",true)
	for mtl in [surface_mat,water_mat]:
		mtl.set_shader_parameter("world_albedo",preload("res://assets/world14/albedo.png"))
		mtl.set_shader_parameter("world_normal_map",preload("res://assets/world14/normal.png"))
		mtl.set_shader_parameter("world_orm",preload("res://assets/world14/orm.png"))
		mtl.set_shader_parameter("weathering",preload("res://assets/world13/weathering.png"))
		mtl.set_shader_parameter("reflection_sky",preload("res://assets/surfaces/horizon.png"))

# UV2.x is a material slot; UV2.y is a stable per-window variation.
func triangle(st:SurfaceTool,a:Vector3,b:Vector3,c:Vector3,color:Color,kind:float=2.0,variation:float=0.,smooth:bool=false):
	if (b-a).cross(c-a).length_squared()<.00000001:return
	if st==flora:flora_vertices+=3
	st.set_smooth_group(0 if smooth else -1)
	for v in [a,b,c]:
		st.set_color(color)
		st.set_uv2(Vector2(kind,variation))
		st.add_vertex(v)

func quad(st:SurfaceTool,a:Vector3,b:Vector3,c:Vector3,d:Vector3,color:Color,kind:float=2.0,variation:float=0.,smooth:bool=false):
	triangle(st,a,b,c,color,kind,variation,smooth)
	triangle(st,a,c,d,color,kind,variation,smooth)

func outward_quad(st:SurfaceTool,a:Vector3,b:Vector3,c:Vector3,d:Vector3,n:Vector3,color:Color,kind:float=2.0,variation:float=0.,smooth:bool=false):
	if (b-a).cross(c-a).dot(n)>0.:
		quad(st,a,d,c,b,color,kind,variation,smooth)
	else:quad(st,a,b,c,d,color,kind,variation,smooth)

func commit(parent:Node3D,st:SurfaceTool,tag:String,shadow:bool):
	if tag!="LeafCanopy":st.generate_normals()
	var m:=MeshInstance3D.new()
	m.name=tag
	st.index()
	m.mesh=st.commit()
	m.material_override=water_mat if tag=="Water" else (leaf_mat if tag=="LeafCanopy" else surface_mat)
	if not shadow:m.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(m)
	return m

func box(center:Vector3,size:Vector3,angle:float,color:Color,solid:bool=false,kind:float=2.,variation:float=0.):
	var b:=Basis(Vector3.UP,angle)
	var v:Array[Vector3]=[]
	for y in [-1.,1.]:
		for z in [-1.,1.]:
			for x in [-1.,1.]:v.append(center+b*(size*Vector3(x,y,z)*.5))
	# Clockwise fronts, flat normals and unchanged collision boxes.
	for face in [[0,2,3,1],[4,5,7,6],[0,1,5,4],[2,6,7,3],[0,4,6,2],[1,3,7,5]]:
		quad(structures,v[face[0]],v[face[1]],v[face[2]],v[face[3]],color,kind,variation)
	if solid:solids.append([Transform3D(b,center),size])

# --- Local M3 smooth cylinder, pipe, lathe & vertex-AO helpers ---
func cyl(st:SurfaceTool,a:Vector3,b:Vector3,r1:float,r2:float,col:Color,sides:int=8,kind:float=4.,variation:float=0.,smooth:bool=true,cap_top:bool=false):
	var axis:=b-a
	var length:=axis.length()
	if length<.0001:return
	var dir:=axis/length
	var ref:=Vector3.FORWARD if absf(dir.dot(Vector3.UP))>.9 else Vector3.UP
	var tx:=dir.cross(ref).normalized()
	var ty:=dir.cross(tx).normalized()
	for j in sides:
		var t:=TAU*float(j)/float(sides)
		var u:=TAU*float(j+1)/float(sides)
		var d1:=tx*cos(t)+ty*sin(t)
		var d2:=tx*cos(u)+ty*sin(u)
		outward_quad(st,a+d1*r1,a+d2*r1,b+d2*r2,b+d1*r2,d1+d2,col.lightened(.035*sin(t)),kind,variation,smooth)
		if cap_top:
			triangle(st,b,b+d1*r2,b+d2*r2,col.lightened(.05),kind,variation,false)

func pipe(st:SurfaceTool,pts:PackedVector3Array,r1:float,r2:float,col:Color,sides:int=6,kind:float=4.,variation:float=0.):
	var n:=pts.size()
	if n<2:return
	for i in n-1:
		var f0:=float(i)/float(n-1)
		var f1:=float(i+1)/float(n-1)
		cyl(st,pts[i],pts[i+1],lerpf(r1,r2,f0),lerpf(r1,r2,f1),col.lightened(.025*sin(f0*PI)),sides,kind,variation,true,false)

func lathe(st:SurfaceTool,center:Vector3,profile:Array,col:Color,sides:int=8,kind:float=7.,variation:float=0.,cap_top:bool=true):
	var rings:=profile.size()
	if rings<2:return
	for r_i in rings-1:
		var p0:Vector2=profile[r_i]
		var p1:Vector2=profile[r_i+1]
		var shade:=col.darkened(lerpf(.18,0.,float(r_i)/maxf(1.,float(rings-1))))
		cyl(st,center+Vector3.UP*p0.y,center+Vector3.UP*p1.y,maxf(.005,p0.x),maxf(.005,p1.x),shade,sides,kind,variation,true,cap_top and r_i==rings-2)

func ao_quad(st:SurfaceTool,a:Vector3,b:Vector3,c:Vector3,d:Vector3,col_bot:Color,col_top:Color,kind:float=2.,variation:float=0.):
	if (b-a).cross(c-a).length_squared()<.00000001:return
	st.set_smooth_group(-1)
	for pair in [[a,col_bot],[b,col_bot],[c,col_top],[a,col_bot],[c,col_top],[d,col_top]]:
		st.set_color(pair[1]); st.set_uv2(Vector2(kind,variation)); st.add_vertex(pair[0])

func bevel_box(center:Vector3,size:Vector3,angle:float,color:Color,bevel:float=0.08,kind:float=2.,variation:float=0.):
	var b:=Basis(Vector3.UP,angle)
	var bv:=minf(bevel,minf(size.x,minf(size.y,size.z))*0.28)
	var inset:=Vector3(maxf(0.02,size.x-bv*2.0),maxf(0.02,size.y-bv*2.0),maxf(0.02,size.z-bv*2.0))
	box(center,Vector3(size.x,inset.y,inset.z),angle,color,false,kind,variation)
	box(center,Vector3(inset.x,size.y,inset.z),angle,color.lightened(0.06),false,kind,variation)
	box(center,Vector3(inset.x,inset.y,size.z),angle,color.darkened(0.03),false,kind,variation)
	# Angled top chamfer rim so directional sunlight catches crisp cornice edges
	var ty:=size.y*0.5
	var ix:=inset.x*0.5; var iz:=inset.z*0.5
	var ox:=size.x*0.5; var oz:=size.z*0.5
	var c0:=center+b*Vector3(-ox,ty-bv,-oz); var c1:=center+b*Vector3(ox,ty-bv,-oz)
	var c2:=center+b*Vector3(ox,ty-bv,oz); var c3:=center+b*Vector3(-ox,ty-bv,oz)
	var t0:=center+b*Vector3(-ix,ty,-iz); var t1:=center+b*Vector3(ix,ty,-iz)
	var t2:=center+b*Vector3(ix,ty,iz); var t3:=center+b*Vector3(-ix,ty,iz)
	var rim:=color.lightened(0.11)
	outward_quad(structures,c0,c1,t1,t0,Vector3.UP-b.z,rim,kind,variation)
	outward_quad(structures,c1,c2,t2,t1,Vector3.UP+b.x,rim,kind,variation)
	outward_quad(structures,c2,c3,t3,t2,Vector3.UP+b.z,rim,kind,variation)
	outward_quad(structures,c3,c0,t0,t3,Vector3.UP-b.x,rim,kind,variation)

func surface_kind(p:Vector2)->float:
	var r:float=layout.round_distance(p)
	var lane:float=layout.lane(p)
	if r<7.:return 0.
	if r<19. or lane<7.5:return 1.
	if lane<10.:return 9.
	if layout.region(p)==4 or layout.water_depth(p)>.45:return 3.
	return 0.

func surface_color(p:Vector2)->Color:
	var lane:float=layout.lane(p)
	var r:float=layout.round_distance(p)
	if r<7.:return Color("78906a")
	if r<19.:return Color("4a5055")
	if lane<7.5:return Color("4a5055").lightened(.007*sin(p.x*.15+p.y*.21))
	if lane<10.:return Color("a6a496") # footpath
	var region:int=layout.region(p)
	if layout.water_depth(p)>.45:return Color("377b86")
	var v:=sin(p.x*.071+p.y*.034)*.055
	return [Color("777c65"),Color("7c9855"),Color("648653"),Color("426a50"),Color("c2b28b")][region].lightened(v)

func pt(p:Vector2,lift:float=0.)->Vector3:
	if not points.has(p):points[p]=layout.world(p)
	var v:Vector3=points[p]
	v.y+=lift
	return v

func ribbon(a:Vector2,b:Vector2,half:float,color:Color,lift:float=.035,kind:float=7.):
	var n:= (b-a).normalized().orthogonal()*half
	var steps:=maxi(1,ceili(a.distance_to(b)/4.))
	for i in steps:
		var q:=a.lerp(b,float(i)/steps)
		var r:=a.lerp(b,float(i+1)/steps)
		quad(land,pt(q+n,lift),pt(r+n,lift),pt(r-n,lift),pt(q-n,lift),color,kind)

func diagonal(k:Vector2i)->bool:
	return (posmod(k.x*11+k.y*7,7) in [1,2] and layout.region(Vector2(k)*100+Vector2(50,50))<2 and layout.river(Vector2(k)*100+Vector2(50,50))<.02 and (Vector2(k)*100+Vector2(50,50)).distance_to(layout.ROUND)>160 and (Vector2(k)*100+Vector2(50,50)).distance_to(layout.OVER)>260)

func diagonal_ends(k:Vector2i)->PackedVector2Array:
	var o:=Vector2(k)*100.
	return PackedVector2Array([o,o+Vector2(100,100)]) if posmod(k.x+k.y,2)==0 else PackedVector2Array([o+Vector2(0,100),o+Vector2(100,0)])

func panel(center:Vector3,tangent:Vector3,normal:Vector3,w:float,h:float,color:Color,kind:float,variation:float=0.):
	var x:=tangent*w*.5
	var y:=Vector3.UP*h*.5
	outward_quad(structures,center-x-y,center+x-y,center+x+y,center-x+y,normal,color,kind,variation)

func roof(origin:Vector3,b:Basis,w:float,d:float,h:float,typ:int):
	var rise:=1.15+float(typ%3)*.24
	var a:=origin+b*Vector3(-w*.53,h,-d*.54)
	var c:=origin+b*Vector3(w*.53,h,-d*.54)
	var e:=origin+b*Vector3(-w*.53,h,d*.54)
	var f:=origin+b*Vector3(w*.53,h,d*.54)
	var ridge1:=origin+b*Vector3(0,h+rise,-d*.54)
	var ridge2:=origin+b*Vector3(0,h+rise,d*.54)
	var tint:Color=[Color("5a6464"),Color("806b60"),Color("6b7981")][typ%3]
	outward_quad(structures,a,e,ridge2,ridge1,Vector3.UP,tint,10.)
	outward_quad(structures,c,ridge1,ridge2,f,Vector3.UP,tint.lightened(.05),10.)
	# Gable infill.
	outward_quad(structures,a,c,ridge1,ridge1,-b.z,tint.darkened(.11),2.)
	outward_quad(structures,e,f,ridge2,ridge2,b.z,tint.darkened(.11),2.)

func building(p:Vector2,typ:int,angle:float,w:float,d:float,h:float,near:bool):
	var origin:=pt(p)
	var wall:Color=[Color("c4b398"),Color("bcbcb2"),Color("9aabad"),Color("d6c8b2"),Color("a47d65")][typ%5]
	var wing:=Vector3(w,h,d)
	box(origin+Vector3(0,h*.5-.45,0),wing+Vector3(0,.9,0),angle,wall,true,8. if typ==4 else 2.,10000.+origin.y)
	var b:=Basis(Vector3.UP,angle)
	if typ%3==0:
		box(origin+b*Vector3(w*.35,h*.33,d*.37),Vector3(w*.54,h*.66,d*.7),angle,wall.darkened(.08),true,2.,10000.+origin.y)
	if h<8.:
		roof(origin,b,w,d,h,typ)
	else:
		box(origin+Vector3(0,h+.25,0),Vector3(w+.55,.5,d+.55),angle,Color("686f70"))
		if typ%2==1:box(origin+b*Vector3(0,h+1.1,-d*.14),Vector3(w*.46,1.7,d*.48),angle,wall.darkened(.16))
		if near:
			for side in [-1.,1.]:
				box(origin+b*Vector3(0,h+.66,side*d*.49),Vector3(w,.42,.21),angle,wall.darkened(.12))
				box(origin+b*Vector3(side*w*.49,h+.66,0),Vector3(.21,.42,d),angle,wall.darkened(.12))
			box(origin+b*Vector3(w*.16,h+.95,d*.18),Vector3(1.5,1.2,1.4),angle,Color("6d7779"),false,7.)
			if detail_quality!=1:
				# Chamfered cornice rim catches directional sunlight along the roofline
				bevel_box(origin+Vector3(0,h+.48,0),Vector3(w+.72,.22,d+.72),angle,wall.lightened(.08),0.06,2.)
				# Ribbed cylindrical rooftop water tank on 4 steel legs + outlet pipe
				# Keep the cistern clear of the rear stair room and the front condenser.
				var tk_c:=origin+b*Vector3(-w*.27,h+.52,d*.24)
				var tank_color:=Color("28383e") if typ%2==0 else Color("424944")
				box(tk_c+Vector3.UP*.56,Vector3(1.32,.09,1.32),angle,Color("596163"),false,7.)
				for lx in [-.42,.42]:
					for lz in [-.42,.42]:
						var lp:=tk_c+b*Vector3(lx,0,lz)
						cyl(structures,lp,lp+Vector3.UP*.58,.045,.045,Color("3c4448"),5,7.,0.,false)
				lathe(structures,tk_c+Vector3.UP*.58,[Vector2(.05,0.),Vector2(.58,.06),Vector2(.62,.38),Vector2(.58,.42),Vector2(.62,.46),Vector2(.62,.86),Vector2(.58,.90),Vector2(.62,.94),Vector2(.56,1.24),Vector2(.24,1.32),Vector2(.24,1.42)],tank_color,8,7.,0.,true)
				pipe(structures,PackedVector3Array([tk_c+b*Vector3(.58,.72,0),tk_c+b*Vector3(.92,.72,0),tk_c+b*Vector3(.92,.14,0),tk_c+b*Vector3(1.18,.08,0)]),.04,.04,Color("5a6368"),5,7.,0.)
				# Compact rooftop AC condenser box with dark louver face
				var ac_c:=origin+b*Vector3(w*.33,h+.82,-d*.24)
				box(ac_c,Vector3(.92,.62,.48),angle,Color("bfc4c2"),false,7.)
				panel(ac_c+b.z*.25,b.x,b.z,.44,.44,Color("252c30"),7.)
				facade_details+=1
	# Recess-effect window surrounds and glazing on all four elevations, including distant LODs.
	var floors:=maxi(1,int(h/3.15))
	var facade_accent:Color=[Color("827e66"),Color("959088"),Color("788d94"),Color("a49377"),Color("94725c")][typ%5]
	for face in 4:
		var side:=1. if face%2==0 else -1.
		var n:=b.z*side if face<2 else b.x*side
		var t:=b.x if face<2 else b.z
		var breadth:=w if face<2 else d
		var depth:=d if face<2 else w
		var columns:=maxi(2,int(breadth/3.))
		# Contrasting stone plinth, trim and vertical bays add depth without changing the collision volume.
		panel(origin+n*(depth*.5+.012)+Vector3.UP*.43,t,n,breadth,.86,facade_accent.darkened(.12),2.)
		if h>=8.:
			for f in range(1,floors):
				var band_y:=f*3.15-.12
				panel(origin+n*(depth*.5+.016)+Vector3.UP*band_y,t,n,breadth,.19,facade_accent.lightened(.21),2.)
			for sidebay in [-1.,1.]:
				panel(origin+n*(depth*.5+.018)+t*(breadth*.5-.28)+Vector3.UP*h*.5,t,n,.39,h,facade_accent,2.)
		if typ in [1,4] and h>=8.:
			panel(origin+n*(depth*.5+.013)+Vector3.UP*1.6,t,n,breadth-.95,2.58,facade_accent.darkened(.23),2.)
		for f in floors:
			var level:=minf(h-1.02,1.75+f*3.15)
			for column in columns:
				var u:float=(float(column)+.5-float(columns)*.5)*breadth/columns
				var c:=origin+n*(depth*.5+.024)+t*u+Vector3.UP*level
				var seed:=fposmod(p.x*.137+p.y*.287+face*.23+f*.413+column*.357,1.)
				panel(c,t,n,1.91,1.68,wall.darkened(.26),2.)
				panel(c+n*.028,t,n,1.56,1.33,Color("4d6873").lightened(seed*.13),6.,seed)
				if near and detail_quality!=1:
					panel(c+n*.055,t,n,.075,1.33,Color("b1b1a6"),7.)
					panel(c+n*.055,t,n,1.56,.065,Color("b1b1a6"),7.)
					panel(c-Vector3.UP*.77+n*.045,t,n,1.98,.11,wall.lightened(.12),2.)
			if near and detail_quality!=1 and f>0 and (typ==0 or typ==3):
				var ledge_y:=level-1.05
				var loc:=origin+n*(depth*.5+.11)+Vector3.UP*ledge_y
				panel(loc,t,n,breadth-.5,.18,wall.darkened(.19),2.)
				if face==0 and typ==3 and f>=6:
					var center:=origin+n*(depth*.5+.37)+Vector3.UP*ledge_y
					box(center,Vector3(breadth-.7,.19,.76),angle,wall.lightened(.08),false,2.)
					panel(center+n*.36+Vector3.UP*.46,t,n,breadth-.75,.63,Color("838e8c"),7.)
		if near and detail_quality!=1 and face==0:
			# Deep projecting window sills, awnings, contact AO strips, and satin balcony railings.
			var roof_tint:=facade_accent.darkened(.12)
			var outward_angle:=atan2(n.x,n.z)
			for floor_idx in range(1,mini(floors,6)):
				if typ in [0,3]:
					var yy:=minf(h-.9,1.75+floor_idx*3.15)-.92
					var balcony:=origin+n*(depth*.5+.49)+Vector3.UP*yy
					var rail:=Color("454c4c") if typ==0 else Color("4c595c")
					box(balcony,Vector3(breadth*.65,.16,1.04),outward_angle,wall.lightened(.1),false,2.)
					# Half-height plaster parapet, returned ends and a continuous handrail.
					var front_rail:=balcony+n*.46
					box(front_rail+Vector3.UP*.34,Vector3(breadth*.65,.54,.09),outward_angle,roof_tint,false,2.)
					box(front_rail+Vector3.UP*.96,Vector3(breadth*.65,.055,.06),outward_angle,rail,false,7.)
					for end in [-1.,1.]:
						var edge:Vector3=balcony+t*end*(breadth*.325-.045)
						box(edge+Vector3.UP*.51,Vector3(.09,.91,.95),outward_angle,roof_tint,false,2.)
					for j in 4:
						var along:float=(float(j)/5.-.3)*breadth*.65
						box(front_rail+t*along+Vector3.UP*.77,Vector3(.04,.36,.04),outward_angle,rail,false,7.)
					# Underside contact-shadow AO strip against wall
					var bw:=breadth*.325
					var ao_wall:=origin+n*(depth*.5+.022)+Vector3.UP*(yy-.08)
					ao_quad(structures,ao_wall-t*bw-Vector3.UP*.32,ao_wall+t*bw-Vector3.UP*.32,ao_wall+t*bw,ao_wall-t*bw,wall,wall.darkened(.52),2.)
					facade_details+=1
				elif typ in [1,2,4]:
					var yy:=minf(h-.9,1.75+floor_idx*3.15)-.78
					for col_idx in columns:
						var along:float=(float(col_idx)+.5-float(columns)*.5)*breadth/columns
						var sill:=origin+n*(depth*.5+.13)+t*along+Vector3.UP*yy
						# The wall already covers the rear of the sill. Keep only its lip and top.
						var lip:Vector3=sill+n*.17
						panel(lip,t,n,1.98,.12,wall.lightened(.15),2.)
						var rim:Vector3=lip+Vector3.UP*.06
						outward_quad(structures,rim-t*.99,rim+t*.99,rim+t*.99-n*.30,rim-t*.99-n*.30,Vector3.UP,wall.lightened(.19),2.)
						# Compact sloped window awning on alternating floors
						if floor_idx%2==1:
							var awn_top:=origin+n*(depth*.5+.03)+t*along+Vector3.UP*(yy+1.64)
							var awn_bot:=origin+n*(depth*.5+.72)+t*along+Vector3.UP*(yy+1.36)
							var canvas:=Color("326469") if typ==1 else (Color("b18a56") if typ==2 else Color("904a39"))
							panel(awn_bot-Vector3.UP*.075,t,n,2.06,.15,canvas.darkened(.18),2.)
							outward_quad(structures,awn_bot-t*1.03,awn_bot+t*1.03,awn_top+t*1.03,awn_top-t*1.03,n+Vector3.UP*.8,canvas,2.)
						facade_details+=1
			# Entry canopy and concrete step are kept tight to the facade.
			var entrance:=origin+n*(depth*.5+.42)
			box(entrance+Vector3.UP*2.46,Vector3(2.9,.17,.92),outward_angle,roof_tint,false,10. if typ==4 else 7.)
			box(entrance+Vector3.UP*.08,Vector3(2.25,.16,.88),outward_angle,wall.darkened(.15),false,9.)
			for sidepost in [-1.,1.]:
				box(entrance+t*sidepost*1.17+Vector3.UP*2.21,Vector3(.08,.42,.08),outward_angle,roof_tint,false,7.)
			facade_details+=1
		if face==0:
			var door:=origin+n*(depth*.5+.07)+Vector3.UP*1.12
			panel(door,t,n,1.6,2.15,wall.darkened(.32),2.)
			panel(door+n*.033,t,n,1.27,1.95,Color("6e6151") if typ==4 else Color("4b5857"),11. if typ==4 else 7.)
			panel(door+n*.06+t*.44,t,n,.09,.38,Color("aaa59a"),7.)
	var modp:=Vector2(fposmod(p.x,100.),fposmod(p.y,100.))
	var side_x:=modp.x<50.
	var side_z:=modp.y<50.
	var dx:=minf(modp.x,100.-modp.x)
	var dz:=minf(modp.y,100.-modp.y)
	var end:=p
	if dx<dz:end.x+=((10.7-dx) if side_x else (dx-10.7))
	else:end.y+=((10.7-dz) if side_z else (dz-10.7))
	if layout.water_depth(end)<.1 and p.distance_to(end)>4.:ribbon(p,end,1.55,Color("a39e92"),.041,2.)
	parcels.append([p,Vector2(w,d),h,angle])

func wood_segment(a:Vector3,b:Vector3,r1:float,r2:float,sides:int):
	var n:=(b-a).normalized()
	var tangent:=n.cross(Vector3.FORWARD).normalized()
	if tangent.length_squared()<.2:tangent=n.cross(Vector3.RIGHT).normalized()
	var bitangent:=n.cross(tangent).normalized()
	for j in sides:
		var t:=TAU*j/sides
		var u:=TAU*(j+1)/sides
		var d1:=tangent*cos(t)+bitangent*sin(t)
		var d2:=tangent*cos(u)+bitangent*sin(u)
		outward_quad(flora,a+d1*r1,a+d2*r1,b+d2*r2,b+d1*r2,d1+d2,Color("776045").lightened(.04*sin(j*2.)),4.,0.,true)

func curved_leaf_cluster(c:Vector3,r:Vector3,angle:float,near:bool,ao_base:float=0.68):
	# Dense crossed curved alpha-cutout foliage clusters (bent 2-segment cards) using foliage.png
	var count:=5 if near and detail_quality>=2 else (4 if near and detail_quality==0 else 3)
	for i in count:
		var a:=angle+float(i)*TAU/float(count)
		var axis:=Vector3(cos(a),0,sin(a))
		var normal:=Vector3(-sin(a),0,cos(a))
		var tilt:=.30*sin(a*2.1+float(i))
		var center:=c+normal*r.x*.18+Vector3.UP*r.y*.06*sin(a*2.7)
		var x:=axis*lerpf(r.x,r.z,absf(axis.z))*(1.15+.14*sin(a*3.1))
		var y:=Vector3.UP*r.y*.98+normal*r.y*tilt
		var bend:=normal*r.x*.24
		var top_col:=Color(minf(1.,ao_base+.18+.06*sin(a)),minf(1.,ao_base+.20),minf(1.,ao_base+.14))
		var mid_col:=Color(ao_base+.06,ao_base+.08,ao_base+.03)
		var bot_col:=Color(maxf(.36,ao_base-.18),maxf(.38,ao_base-.16),maxf(.34,ao_base-.20))
		var n_top:=(normal*.65+Vector3.UP*.75).normalized()
		var n_bot:=(normal*.85-Vector3.UP*.25).normalized()
		# Upper bent half
		for item in [
			[center-x+y,Vector2(0,0),top_col,n_top],
			[center+x+y,Vector2(1,0),top_col,n_top],
			[center+x+bend,Vector2(1,0.5),mid_col,normal],
			[center-x+y,Vector2(0,0),top_col,n_top],
			[center+x+bend,Vector2(1,0.5),mid_col,normal],
			[center-x+bend,Vector2(0,0.5),mid_col,normal],
			# Lower bent half
			[center-x+bend,Vector2(0,0.5),mid_col,normal],
			[center+x+bend,Vector2(1,0.5),mid_col,normal],
			[center+x-y,Vector2(1,1),bot_col,n_bot],
			[center-x+bend,Vector2(0,0.5),mid_col,normal],
			[center+x-y,Vector2(1,1),bot_col,n_bot],
			[center-x-y,Vector2(0,1),bot_col,n_bot]
		]:
			leaf_cards.set_uv(item[1])
			leaf_cards.set_color(item[2])
			leaf_cards.set_normal(item[3])
			leaf_cards.add_vertex(item[0])
			leaf_count+=1

func leaves(c:Vector3,r:Vector3,angle:float,near:bool):
	curved_leaf_cluster(c,r,angle,near,0.72)

# Coastal palm silhouettes with smoothly curved multi-segment trunks & arched ribbed fronds.
func palm(origin:Vector3,scale:float,seed:float,near:bool):
	var height:=scale*(6.0+.7*sin(seed))
	var lean_x:=.55*sin(seed)
	var lean_z:=.62*cos(seed)
	var segs:=5 if near else 3
	var pts:=PackedVector3Array()
	for s in segs+1:
		var t:=float(s)/float(segs)
		var curve:=t*t
		pts.append(origin+Vector3(lean_x*curve,height*t-.12*(1.-t),lean_z*curve))
	pipe(flora,pts,.21*scale,.085*scale,Color("7a6349"),7 if near else 5,4.,0.)
	var top:=pts[pts.size()-1]
	var fronds:=9 if near and detail_quality!=1 else 5
	var segments:=6 if near and detail_quality!=1 else 4
	for i in fronds:
		var azimuth:=seed+i*TAU/float(fronds)
		var direction:=Vector3(cos(azimuth),0,sin(azimuth))
		var tangent:=Vector3(-direction.z,0,direction.x)
		var length:=scale*(1.85+.35*sin(i*1.7+seed))
		for j in segments:
			var a:=float(j)/segments
			var b:=float(j+1)/segments
			var start:=top+direction*length*a+Vector3.UP*scale*(.52*sin(a*PI)-.76*a*a)
			var end:=top+direction*length*b+Vector3.UP*scale*(.52*sin(b*PI)-.76*b*b)
			var wa:=scale*.31*sin(a*PI)+.018
			var wb:=scale*.31*sin(b*PI)+.018
			var tone:=Color("4e6e3c").lightened(.07*sin(i*2.8+j)+.04*a)
			outward_quad(flora,start-tangent*wa-Vector3.UP*.04*a,start,end,end-tangent*wb-Vector3.UP*.04*b,Vector3.UP,tone,5.,0.,true)
			outward_quad(flora,start,start+tangent*wa-Vector3.UP*.04*a,end+tangent*wb-Vector3.UP*.04*b,end,Vector3.UP,tone.darkened(.16),5.,0.,true)

func tree(p:Vector2,scale:float,near:bool):
	var origin:=pt(p)
	var seed:=fposmod(p.x*.091+p.y*.131,TAU)
	var region:=int(layout.region(p))
	if region==4 and sin(seed)>.05:
		palm(origin,scale,seed,near)
		return
	var tall:=scale*(4.6+.6*sin(seed))*(1.22 if region==2 else 1.)
	var wide:=1.22 if region==1 else (.90 if region==2 else 1.05)
	var lean:=Vector3(.26*sin(seed),0,.22*cos(seed))*scale
	# Multi-segment tapered curved trunk
	var trunk_pts:=PackedVector3Array([
		origin-Vector3.UP*.18,
		origin+Vector3.UP*(tall*.38)+lean*.25,
		origin+Vector3.UP*(tall*.72)+lean*.65,
		origin+Vector3.UP*tall+lean
	])
	pipe(flora,trunk_pts,.32*scale,.09*scale,Color("6c563f"),7 if near else 5,4.,0.)
	# Flared root buttresses at base on near trees
	if near and detail_quality!=1:
		for r_i in 3:
			var ra:=seed+r_i*TAU/3.0
			var rdir:=Vector3(cos(ra),0,sin(ra))
			cyl(flora,origin+Vector3.UP*(.55*scale),origin+rdir*(.48*scale)-Vector3.UP*.06,.09*scale,.04*scale,Color("5e4a36"),5,4.,0.,true)
	var fork_base:=origin+Vector3.UP*(tall*.62)+lean*.52
	var count:=5 if near and detail_quality!=1 else 3
	for i in count:
		var a:=seed+i*TAU/float(count)
		var dir:=Vector3(cos(a),0,sin(a))
		var mid:=fork_base+dir*scale*(.55*wide)+Vector3.UP*scale*(.95+.25*sin(a*1.9))
		var tip:=origin+Vector3.UP*(tall+scale*(.68+.46*sin(a*2.3)))+dir*scale*(1.05*wide+.34*cos(a))
		if near:
			pipe(flora,PackedVector3Array([fork_base,mid,tip]),.11*scale,.036*scale,Color("6c563f"),5,4.,0.)
			# Secondary sub-fork branch for organic branching silhouette
			if detail_quality!=1:
				var sub_dir:=Vector3(cos(a+.62),0,sin(a+.62))
				var sub_tip:=mid+sub_dir*scale*.75+Vector3.UP*scale*.55
				cyl(flora,mid,sub_tip,.048*scale,.022*scale,Color("68523d"),4,4.,0.,true)
		# Small inner twig-leaf accent triangles (UV2.x = 5 keeps slot 5 present in Vegetation mesh!)
		var leaf_col:=Color("3b5c33").lightened(.05*sin(a))
		triangle(flora,tip-dir*.22*scale,tip+Vector3.UP*.32*scale,tip+dir*.28*scale,leaf_col,5.,0.,true)
		# Uneven growth around the sunward side, without extra leaf cards or RNG calls.
		var spread:=1.0+.14*sin(a*2.15+seed)
		var crown_size:=Vector3(1.52*wide*spread,1.22*(1.16 if region==2 else 1.)*(1.0+.12*cos(a)),1.42*wide)*scale
		curved_leaf_cluster(tip,crown_size,a,near,0.62+0.12*(float(i)/maxf(1.,float(count))))
	# Upper crown apex cluster for full volumetric canopy silhouette
	curved_leaf_cluster(origin+Vector3.UP*(tall+scale*1.55)+lean,Vector3(1.65*wide,1.22,1.58*wide)*scale,seed+.7,near,0.84)

func landscaping(o:Vector2,k:Vector2i,zone:int,near:bool):
	var r:=RandomNumberGenerator.new()
	r.seed=1327+k.x*2749+k.y*8059
	if zone==0:
		for offset in [Vector2(14.,45.),Vector2(45.,14.),Vector2(85.,55.),Vector2(55.,85.),Vector2(44.,44.)]:
			var p:Vector2=o+offset
			if layout.lane(p)<11. or layout.water_depth(p)>.1 or layout.round_distance(p)<30.:continue
			if diagonal(k) and Geometry2D.get_closest_point_to_segment(p,diagonal_ends(k)[0],diagonal_ends(k)[1]).distance_to(p)<10.:continue
			var clear:=true
			for parcel in parcels:
				if p.distance_to(parcel[0])<Vector2(parcel[1]).length()*.46+2.:clear=false
			if clear:tree(p,r.randf_range(.75,1.22),near)
		return
	# Organic Bridson Poisson-Disc scatter for non-urban biomes (eliminates rigid grid alignment)
	var min_sep:=13.5 if zone==3 else (18.0 if zone in [1,2] else 20.0)
	var max_pts:=14 if zone==3 else (8 if zone in [1,2] else 6)
	var tree_pts:=PoissonScatter.sample_rect(Rect2(o+Vector2(14.,14.),Vector2(72.,72.)),min_sep,1327+k.x*2749+k.y*8059,max_pts)
	for p in tree_pts:
		if layout.lane(p)<12. or layout.water_depth(p)>.12 or layout.round_distance(p)<30. or (layout.freedom(p)>.98 and layout.highway_distance(p)<17.):continue
		if diagonal(k) and Geometry2D.get_closest_point_to_segment(p,diagonal_ends(k)[0],diagonal_ends(k)[1]).distance_to(p)<9.:continue
		var clear:=true
		for parcel in parcels:
			if p.distance_to(parcel[0])<Vector2(parcel[1]).length()*.54+3.:clear=false
		if not clear:continue
		if zone==3 or (zone in [1,2] and r.randf()<.82):
			tree(p,r.randf_range(.68,1.5) if zone!=3 else r.randf_range(.9,1.86),near)
		elif zone==4 and r.randf()<.55:
			for blade in 5:
				var a:=r.randf_range(0.,TAU)
				var q:=pt(p+Vector2.from_angle(a)*r.randf_range(.1,.75))
				var axis:=Vector3(cos(a),0,sin(a))
				triangle(flora,q-axis*.07,q+Vector3.UP*r.randf_range(.35,.66)+axis*.18,q+axis*.07,Color("75915a"),5.)
	# Low-poly scattered boulders & fine grass tufts near vegetated roads (strictly capped for <600k tris).
	if near and detail_quality!=1 and zone in [1,2,3]:
		var rock_pts:=PoissonScatter.sample_rect(Rect2(o+Vector2(15.,15.),Vector2(70.,70.)),16.0,7331+k.x*1613+k.y*4817,4)
		for rp in rock_pts:
			if layout.lane(rp)<12.5 or layout.water_depth(rp)>.1 or layout.round_distance(rp)<30.:continue
			var r_clear:=true
			for parcel in parcels:
				if rp.distance_to(parcel[0])<Vector2(parcel[1]).length()*.55+2.:r_clear=false
			if not r_clear:continue
			var rq:=pt(rp)
			var rs:=r.randf_range(0.55,1.05)
			lathe(structures,rq,[Vector2(rs*.9,0.),Vector2(rs*.98,rs*.28),Vector2(rs*.72,rs*.58),Vector2(rs*.24,rs*.72)],Color("6e685f").darkened(r.randf_range(0.,0.14)),6,2.,0.,true)
		var tuft_pts:=PoissonScatter.sample_rect(Rect2(o+Vector2(13.,13.),Vector2(74.,74.)),11.5,4411+k.x*919+k.y*3571,22)
		for p in tuft_pts:
			if layout.lane(p)<11. or layout.water_depth(p)>.1:continue
			var clear:=true
			for parcel in parcels:
				if p.distance_to(parcel[0])<Vector2(parcel[1]).length()*.52:clear=false
			if not clear:continue
			for j in 3:
				var axis:=Vector3(cos(j*2.1),0,sin(j*2.1))
				var q:=pt(p)
				triangle(flora,q-axis*.085,q+Vector3.UP*r.randf_range(.24,.48)+axis*.16,q+axis*.085,Color("778c51"),5.)

func road_details(o:Vector2,zone:int,near:bool):
	if zone>1:return
	# Thin curb lips follow the same warped road edges, with breaks at intersections.
	for offset in [7.7,92.3]:
		ribbon(o+Vector2(13.,offset),o+Vector2(87.,offset),.14,Color("a09e92"),.073,2.)
		ribbon(o+Vector2(offset,13.),o+Vector2(offset,87.),.14,Color("a09e92"),.073,2.)
	if near and detail_quality!=1:
		# Grates fit into the sidewalk edge, below the walking/road surface.
		for loc in [Vector2(8.7,29),Vector2(71,8.7),Vector2(91.3,63),Vector2(38,91.3)]:
			var logical:Vector2=o+loc
			if layout.round_distance(logical)<32. or layout.water_depth(logical)>.1:continue
			var pos:=pt(logical,.05)
			var a:=0. if loc.x<10. or loc.x>90. else PI/2.
			box(pos,Vector3(.47,.025,1.0),a,Color("444c4b"),false,7.)
			for bar in 6:
				box(pos+Basis(Vector3.UP,a)*Vector3(0,.018,-.40+bar*.16),Vector3(.43,.02,.038),a,Color("a2a5a0"),false,7.)
			surface_props+=1
	if zone!=0:return
	for edge in [0.,100.]:
		var inner:=7.1 if edge==0. else -7.1
		for mark in [12.5,14.0,15.5,17.0]:
			var a:=o+Vector2(mark,edge)
			var b:=o+Vector2(edge,mark)
			if layout.round_distance(a)>30. and layout.highway_distance(a)>12.:
				ribbon(a,a+Vector2(0,inner),.26,Color("cfcac1"),.052,7.)
			if layout.round_distance(b)>30. and layout.highway_distance(b)>12.:
				ribbon(b,b+Vector2(inner,0),.26,Color("cfcac1"),.052,7.)

func street_detail(root:StaticBody3D,o:Vector2,zone:int,near:bool):
	# Tapered gooseneck streetlights with curved LED luminaire head;
	# OmniLight3D nodes are strictly pooled (max 5 nearest) by city.gd!
	if zone>1:return
	for side in [0,1]:
		var p:=o+Vector2(11.3,35.) if side==0 else o+Vector2(65.,11.3)
		if layout.round_distance(p)<30 or layout.highway_distance(p)<15 or layout.water_depth(p)>.1 or (zone==1 and side==1):continue
		var clear:=true
		for parcel in parcels:
			if p.distance_to(parcel[0])<Vector2(parcel[1]).length()*.52:clear=false
		if not clear:continue
		var q:=pt(p)
		var arm_dir:=Vector3(-1.,0.,0.) if side==0 else Vector3(0.,0.,-1.)
		if near and detail_quality!=1:
			# Bolted plinth + tapered smooth pole + swept gooseneck arm
			lathe(structures,q,[Vector2(.20,0.),Vector2(.20,.14),Vector2(.14,.26),Vector2(.11,.85),Vector2(.08,.92)],Color("4d5558"),8,7.,0.,false)
			cyl(structures,q+Vector3.UP*.88,q+Vector3.UP*4.82,.082,.052,Color("687175"),8,7.,0.,true)
			cyl(structures,q+Vector3.UP*.58,q+Vector3.UP*.72,.135,.13,Color("e8b948"),8,7.,0.,true)
			pipe(structures,PackedVector3Array([
				q+Vector3.UP*4.75,
				q+Vector3.UP*5.18+arm_dir*.22,
				q+Vector3.UP*5.34+arm_dir*.68,
				q+Vector3.UP*5.26+arm_dir*1.08
			]),.048,.034,Color("5c6569"),6,7.,0.)
			var head_pos:=q+Vector3.UP*5.22+arm_dir*1.20
			var head_size:=Vector3(.62,.11,.28) if side==0 else Vector3(.28,.11,.62)
			box(head_pos,head_size,0.,Color("2b3338"),false,7.)
			var lens:=head_pos-Vector3.UP*.062
			quad(structures,lens+Vector3(-.18,0,-.10),lens+Vector3(-.18,0,.10),lens+Vector3(.18,0,.10),lens+Vector3(.18,0,-.10),Color("ffe4ad"),7.,2.)
			surface_props+=1
			if side==0:
				root.set_meta("lamp_pos",lens-Vector3.UP*.1)
		else:
			cyl(structures,q,q+Vector3.UP*5.1,.085,.055,Color("6f787a"),6,7.,0.,true)
			var arm:=arm_dir*.72
			box(q+Vector3.UP*5.08+arm*.5,Vector3(1.15,.11,.11) if side==0 else Vector3(.11,.11,1.15),0.,Color("687175"),false,7.)
			var lens:=q+Vector3.UP*4.98+arm
			quad(structures,lens+Vector3(-.14,0,-.09),lens+Vector3(-.14,0,.09),lens+Vector3(.14,0,.09),lens+Vector3(.14,0,-.09),Color("d0c4a3"),7.,2.)
	# Slim corner bollards & sagging overhead utility wires on urban blocks (non-blocking)
	if zone==0 and near and detail_quality!=1:
		for bp in [o+Vector2(9.6,13.2),o+Vector2(13.2,9.6)]:
			if layout.round_distance(bp)<30 or layout.water_depth(bp)>.1:continue
			var bq:=pt(bp)
			lathe(structures,bq,[Vector2(.10,0.),Vector2(.09,.65),Vector2(.05,.74)],Color("7f8488"),6,7.,0.,true)
			cyl(structures,bq+Vector3.UP*.52,bq+Vector3.UP*.61,.095,.095,Color("e8b948"),6,7.,0.,true)
		var wp0:=o+Vector2(11.3,35.)
		var wp1:=o+Vector2(11.3,63.)
		if layout.round_distance(wp0)>=32 and layout.round_distance(wp1)>=32 and layout.water_depth(wp0)<=.1 and layout.water_depth(wp1)<=.1:
			var a3:=pt(wp0)+Vector3.UP*5.15
			var b3:=pt(wp1)+Vector3.UP*5.15
			var mid3:=(a3+b3)*0.5
			var q1:=a3.lerp(b3,0.25)-Vector3.UP*0.24
			var q3:=a3.lerp(b3,0.75)-Vector3.UP*0.24
			var wire_pts:=PackedVector3Array([a3,q1,mid3-Vector3.UP*0.33,q3,b3])
			pipe(structures,wire_pts,0.022,0.022,Color("1e2326"),4,7.,0.)
			surface_props+=1

func shop_front(root:StaticBody3D,id:String,near:bool):
	var row:Dictionary=shop_registry.shops[id]
	var center:Vector3=row.center
	var angle:float=row.angle
	var basis:=Basis(Vector3.UP,angle)
	var tint:=Color.from_hsv(float(posmod(int(id.substr(5))*17,100))/100.,.31,.72)
	var height:=4.4 if row.region in ["dhaka","madhabdi"] else 3.5
	var style:String=row.region
	var facade:Color={"dhaka":Color("657d87"),"madhabdi":Color("ad895d"),"village":Color("a98a62"),"hill":Color("71836b"),"coast":Color("82aeb0")}[style]
	var awning_a:Color={"dhaka":Color("1c6c78"),"madhabdi":Color("9e3d2e"),"village":Color("2c6b4f"),"hill":Color("3e5b73"),"coast":Color("187d8c")}[style]
	var awning_b:=Color("e8dfcb")
	tint=tint.lerp(facade,.65)
	root.set_meta("shop_facade",style)
	box(center+Vector3.UP*(height*.5-.7),Vector3(12.,height+1.4,10.),angle,tint,true,2.,10000.+center.y)
	box(center+Vector3.UP*(height+.15),Vector3(12.5,.3,10.5),angle,tint.darkened(.26),false,7.)
	var front:=center+basis.z*5.05
	# Regional silhouettes, all inside the established parcel.
	if style in ["village","hill"]:
		for side in [-1.,1.]:
			for step in 5:
				box(center+basis.x*side*(1.1+step*1.1)+Vector3.UP*(height+1.05-step*.19),Vector3(2.25,.18,10.5),angle,facade.darkened(.32),false,10.)
	elif style=="coast":
		for x in [-5.3,5.3]:
			cyl(structures,front+basis.x*x,front+basis.x*x+Vector3.UP*3.6,.11,.10,Color("e3e0cf"),8,7.,0.,true)
		box(front+basis.z*.52+Vector3.UP*2.85,Vector3(12.,.18,2.0),angle,facade.darkened(.24),false,10.)
	elif style=="madhabdi":
		for x in [-4.,-2.,2.,4.]:
			box(front+basis.x*x+Vector3.UP*3.6,Vector3(.14,.95,.18),angle,facade.lightened(.28),false,8.)
	else:
		box(front+Vector3.UP*3.55,Vector3(11.8,.16,.52),angle,Color("c2dce0"),false,7.)
	# Sloped striped awning + glowing night fascia strip
	box(front+basis.z*.32+Vector3.UP*2.72,Vector3(11.7,.36,.72),angle,tint.darkened(.38),false,7.)
	panel(front+basis.z*.69+Vector3.UP*2.70,basis.x,basis.z,10.8,.16,Color("ffdf9c"),7.,2.)
	if near and detail_quality!=1:
		for s_i in 8:
			var ax:=-5.6+(float(s_i)+.5)*1.4
			var p_top:=front+basis.x*ax+basis.z*.15+Vector3.UP*2.78
			var p_bot:=front+basis.x*ax+basis.z*1.32+Vector3.UP*2.32
			var dye:=awning_a if s_i%2==0 else awning_b
			outward_quad(structures,p_bot-basis.x*.69,p_bot+basis.x*.69,p_top+basis.x*.69,p_top-basis.x*.69,basis.z+Vector3.UP*.8,dye,2.)
			panel(p_bot-Vector3.UP*.08,basis.x,basis.z,1.38,.16,dye,2.)
		# Roll-down shutter drum housing above central entry door
		cyl(structures,front-basis.x*1.05+basis.z*.18+Vector3.UP*2.42,front+basis.x*1.05+basis.z*.18+Vector3.UP*2.42,.12,.12,Color("687075"),6,7.,0.,true)
		# Doorstep concrete curb & flank planters (leaving center doorway wide open for Access Fix!)
		box(front+basis.z*.45+Vector3.UP*.07,Vector3(3.1,.14,.92),angle,Color("9e9a90"),false,9.)
		for side in [-1.,1.]:
			var pot_pos:Vector3=front+basis.x*(float(side)*5.15)+basis.z*.48
			lathe(structures,pot_pos,[Vector2(.28,0.),Vector2(.36,.42),Vector2(.38,.48)],Color("8b5a3c"),7,8.,0.,true)
			curved_leaf_cluster(pot_pos+Vector3.UP*.72,Vector3(.38,.36,.38),angle+float(side),false,0.68)
		# Street props tucked safely at far corners (zero door obstruction, non-blocking)
		var crate_c:Vector3=front-basis.x*4.25+basis.z*.78
		box(crate_c+Vector3.UP*.22,Vector3(.54,.44,.44),angle+.08,Color("9e7448"),false,2.)
		box(crate_c+basis.x*.34+Vector3.UP*.18,Vector3(.42,.36,.38),angle-.12,Color("855e36"),false,2.)
		# Two compact tea stools on right side
		for s_idx in 2:
			var sp:Vector3=front+basis.x*(3.85+float(s_idx)*0.68)+basis.z*(0.92+float(s_idx)*0.18)
			cyl(structures,sp,sp+Vector3.UP*.42,.04,.04,Color("5c422c"),5,7.,0.,false)
			cyl(structures,sp+Vector3.UP*.42,sp+Vector3.UP*.47,.19,.19,Color("9c3d2d") if s_idx==0 else Color("346e78"),8,7.,0.,true)
		# Compact parked street scooter angled at far left curb corner
		var sc_pos:Vector3=front-basis.x*5.05+basis.z*1.75
		var sc_ang:float=angle+0.42
		var sc_b:=Basis(Vector3.UP,sc_ang)
		box(sc_pos+Vector3.UP*.42,Vector3(.52,.36,1.38),sc_ang,Color("256b7a") if posmod(int(id.substr(5)),2)==0 else Color("a83b2e"),false,7.)
		box(sc_pos+sc_b*Vector3(0,.68,-.18),Vector3(.38,.12,.68),sc_ang,Color("23272b"),false,2.)
		cyl(structures,sc_pos+sc_b*Vector3(0,.52,.52),sc_pos+sc_b*Vector3(0,1.02,.44),.05,.045,Color("525a5e"),6,7.,0.,true)
		box(sc_pos+sc_b*Vector3(0,1.02,.44),Vector3(.62,.06,.06),sc_ang,Color("2c3236"),false,7.)
		for wz in [-.48,.48]:
			var wp:Vector3=sc_pos+sc_b*Vector3(-.12,.22,wz)
			cyl(structures,wp,wp+sc_b*Vector3(.24,0,0),.22,.22,Color("1b1f22"),8,2.,0.,true)
		surface_props+=1
		facade_details+=1
	# Central entry door + framed dual glass display windows on both flanks
	panel(front+Vector3.UP*1.18,basis.x,basis.z,2.15,2.42,Color("242b2e"),2.)
	panel(front+basis.z*.025+Vector3.UP*1.18,basis.x,basis.z,1.9,2.30,Color("35454a"),6.)
	for side in [-1.,1.]:
		var wx:Vector3=front+basis.x*(float(side)*3.55)+Vector3.UP*1.4
		panel(wx,basis.x,basis.z,3.75,2.12,Color("2f363a"),7.)
		panel(wx+basis.z*.026,basis.x,basis.z,3.48,1.88,Color("7da5a9"),6.,fposmod(float(posmod(int(id.substr(5))*31+int(side),100))/100.,.99))
		if near and detail_quality!=1:
			panel(wx+basis.z*.05,basis.x,basis.z,.075,1.88,Color("b7bcbe"),7.)
			box(wx+basis.z*.12-Vector3.UP*1.02,Vector3(3.85,.12,.26),angle,Color("9c9a92"),false,2.)
	var a:Vector2=row.logical
	ribbon(a-Vector2(0,5),a-Vector2(0,15.5),1.8,Color("aaa69b"),.08,2.)
	parcels.append([a,Vector2(12,10),height,angle])
	var label:=Label3D.new()
	label.text=shop_registry.title(id);label.font_size=56;label.pixel_size=.009;label.outline_size=7
	label.position=front+basis.z*.13+Vector3.UP*(height-.55)
	label.rotation.y=angle
	label.visibility_range_end=120. if near else 160.
	root.add_child(label)
	if near and detail_quality!=1 and posmod(int(id.substr(5)),5)==0:
		var gs:=Label3D.new()
		gs.text="GENERAL STORE";gs.font_size=34;gs.pixel_size=.0075;gs.outline_size=5
		gs.modulate=Color("f4e6c1")
		gs.position=front+basis.z*.74+Vector3.UP*2.72
		gs.rotation.y=angle
		gs.visibility_range_end=75.
		root.add_child(gs)
	root.set_meta("shop_id",id)

func make(root:StaticBody3D,k:Vector2i,near:bool):
	rng.seed=7711+k.x*907+k.y*1907
	solids.clear();parcels.clear();points.clear();facade_details=0;surface_props=0
	land.begin(Mesh.PRIMITIVE_TRIANGLES)
	structures.begin(Mesh.PRIMITIVE_TRIANGLES)
	flora.begin(Mesh.PRIMITIVE_TRIANGLES)
	leaf_cards.begin(Mesh.PRIMITIVE_TRIANGLES)
	leaf_count=0
	flora_vertices=0
	var o:=Vector2(k)*100.
	for i in range(GRID.size()-1):
		for j in range(GRID.size()-1):
			var a:=o+Vector2(GRID[i],GRID[j])
			var b:=o+Vector2(GRID[i+1],GRID[j+1])
			quad(land,pt(a),pt(Vector2(b.x,a.y)),pt(b),pt(Vector2(a.x,b.y)),surface_color((a+b)*.5),surface_kind((a+b)*.5),0.,true)
	# Paint follows the same curved roads used by the routing logic.
	for offset in [0.,100.]:
		for t in range(16,85,12):
			var a:=o+Vector2(t,offset)
			var b:=o+Vector2(offset,t)
			if layout.round_distance(a)>24.:ribbon(a,a+Vector2(5,0),.095,Color("e2dcb5"),.055)
			if layout.round_distance(b)>24.:ribbon(b,b+Vector2(0,5),.095,Color("e2dcb5"),.055)
	if diagonal(k):
		var ends:=diagonal_ends(k)
		ribbon(ends[0],ends[1],3.1,Color("4b5155"),.17,1.)
	if not diagonal(k) and layout.region(o+Vector2(50,50))==0:
		ribbon(o+Vector2(50,8),o+Vector2(50,92),1.6,Color("777d7b"),.12,2.)
	# Roundabout island and circular markings share the same logical coordinates in adjacent cells.
	for i in 48:
		var a:Vector2=layout.ROUND+Vector2.from_angle(i*TAU/48.)*12.5
		var b:Vector2=layout.ROUND+Vector2.from_angle((i+1)*TAU/48.)*12.5
		if Vector2i((((a+b)*.5)/100.).floor())==k:ribbon(a,b,.15,Color("f3dca3"),.19)
	# A genuine road deck with ramps. Another road passes below the central span.
	if k.y in [11,12] and k.x>=10 and k.x<=13:
		var za:float=maxf(o.y,layout.OVER.y-6.7)
		var zb:float=minf(o.y+100.,layout.OVER.y+6.7)
		for t in range(0,100,5):
			var a:=o.x+t
			var b:=a+5.
			var ca:=Vector2(a,layout.OVER.y)
			var cb:=Vector2(b,layout.OVER.y)
			var ha:float=layout.deck(ca)
			var hb:float=layout.deck(cb)
			quad(structures,layout.world(Vector2(a,za),ha),layout.world(Vector2(b,za),hb),layout.world(Vector2(b,zb),hb),layout.world(Vector2(a,zb),ha),Color("484f55"),1.)
			for zz in [za,zb]:
				if absf(zz-layout.OVER.y)<.5:continue
				var v1:Vector3=layout.world(Vector2(a,zz),ha)
				var v2:Vector3=layout.world(Vector2(b,zz),hb)
				quad(structures,v1,v2,v2+Vector3.UP*.7,v1+Vector3.UP*.7,Color("a2a6a4"))
				# Collision follows each sloping deck edge, not the lower road.
				var delta:=v2-v1
				var axis:=delta.normalized()
				var cross:=axis.cross(Vector3.UP).normalized()
				var up:=cross.cross(axis).normalized()
				solids.append([Transform3D(Basis(axis,up,cross),(v1+v2)*.5+up*.35),Vector3(delta.length()+.05,.7,.16)])
				root.set_meta("flyover_rail_segments",int(root.get_meta("flyover_rail_segments",0))+1)
		if absf(o.x+50.-layout.OVER.x)>35. and k.y==12:
			var p:=Vector2(o.x+50.,layout.OVER.y+4.)
			var h:float=layout.deck(p)-layout.ground(p)
			if h>1.5:box(pt(p)+Vector3.UP*h*.5,Vector3(2,h,2),0.,Color("91918c"),true)
	var zone:int=layout.region(o+Vector2(50,50))
	var shop_id:String=shop_registry.by_cell.get(k,"") if shop_registry!=null else ""
	if not shop_id.is_empty():
		shop_front(root,shop_id,near)
	else:
		for x in [26.,74.]:
			for z in [26.,74.]:
				var p:=o+Vector2(x+rng.randf_range(-4.,4.),z+rng.randf_range(-4.,4.))
				if maxf(layout.river(p),layout.coast_water(p))>.12 or (layout.freedom(p)>.98 and layout.highway_distance(p)<30) or layout.round_distance(p)<28 or (diagonal(k) and Geometry2D.get_closest_point_to_segment(p,diagonal_ends(k)[0],diagonal_ends(k)[1]).distance_to(p)<23):continue
				if zone==0 or (zone==1 and rng.randf()<.43):
					building(p,rng.randi_range(0,4),rng.randf_range(-.29,.29),rng.randf_range(12.,19.),rng.randf_range(13.,19.),rng.randf_range(8.,32.) if zone==0 else rng.randf_range(3.5,7.8),near)
				elif zone!=4:tree(p,rng.randf_range(.8,1.65),near)
		landscaping(o,k,zone,near)
	road_details(o,zone,near)
	street_detail(root,o,zone,near)
	if shop_id.is_empty() and zone in [1,2] and layout.river(o+Vector2(50,50))<.05:
		for i in 7:
			var p:=o+Vector2(17+i*10,47)
			if not diagonal(k):ribbon(p,p+Vector2(0,22),.9,Color("9cad63"),.09,0.)
	# Keep a nonempty batch when the district contains only open land.
	box(pt(o+Vector2(12,12))+Vector3.UP*.11,Vector3(.3,.22,.3),0.,Color("77776b"))
	# Water spans the river bed. Elevated road surfaces remain exposed.
	var water:=SurfaceTool.new()
	water.begin(Mesh.PRIMITIVE_TRIANGLES)
	var count:=0
	var water_points:Dictionary={}
	for i in (range(0,100,5) if (o.y>=-3000 and o.y<=-2400) or (o.y>=6900 and o.x<1500) else []):
		for j in range(0,100,5):
			var a:=o+Vector2(i,j)
			var b:=a+Vector2(5,5)
			var m:=(a+b)*.5
			if maxf(layout.river(m),layout.coast_water(m))<.5:continue
			var c:=Vector2(b.x,a.y)
			var d:=Vector2(a.x,b.y)
			# Bake normalized depth once for each grid point. Geometry and winding stay intact.
			water.set_smooth_group(0)
			water.set_color(Color("387f8b"))
			for point in [a,c,b,a,b,d]:
				if not water_points.has(point):
					water_points[point]=[layout.world(point,layout.water_level(point)),Vector2(6.,layout.water_depth(point))]
				var sample_data:Array=water_points[point]
				water.set_uv2(sample_data[1])
				water.add_vertex(sample_data[0])
			count+=1
	if count>0:commit(root,water,"Water",false)
	if k==Vector2i(8,10):
		var island:=MeshInstance3D.new()
		var cylinder:=CylinderMesh.new()
		cylinder.top_radius=6.8;cylinder.bottom_radius=7.;cylinder.height=.48
		island.mesh=cylinder
		island.material_override=mat
		island.position=pt(layout.ROUND,.24)
		root.add_child(island)
		if near:
			var owner:=root.create_shape_owner(root)
			var cylinder_shape:=CylinderShape3D.new()
			cylinder_shape.radius=6.8;cylinder_shape.height=.54
			root.shape_owner_set_transform(owner,Transform3D(Basis.IDENTITY,island.position))
			root.shape_owner_add_shape(owner,cylinder_shape)
	root.set_meta("facade_detail_count",facade_details)
	root.set_meta("surface_prop_count",surface_props)
	var terrain=commit(root,land,"Terrain",false)
	var props=commit(root,structures,"BuildingsAndLandmarks",near and detail_quality!=1)
	if flora_vertices>0:commit(root,flora,"Vegetation",near and detail_quality!=1)
	if leaf_count>0:commit(root,leaf_cards,"LeafCanopy",near and detail_quality!=1)
	if near:
		for entry in solids:
			var owner:=root.create_shape_owner(root)
			var shape:=BoxShape3D.new();shape.size=entry[1]
			root.shape_owner_set_transform(owner,entry[0])
			root.shape_owner_add_shape(owner,shape)
