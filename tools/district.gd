extends "res://tools/mesh_kit.gd"
# A block spans from one road centre to the next. Long facades face outwards.
const STEEL=Color("29394a")
const INK=Color("182936")
const GLASS=Color("27556b")
const SILVER=Color("879ba5")
const LIME=Color("97b74f")
const GOLD=Color("ffb239")
const WHITE=Color("f8efdb")
const RED=Color("d64d39")
const TEAL=Color("008b83")
const PAVE=Color("b9af9e")
const BRICK=Color("b95d40")
const WOOD=Color("794637")
const WALLS=["f6dab5","e1ac87","f3c76f","d3d9c7","b3cfd4","d19676","9bbdb1","efb0a0","bec5db","ecd7ab"]
const SHOPS=["মিরপুর বাজার","মেঘনা ফার্মেসি","চা ও আড্ডা","RIVER  •  CAFE","নগর বুকস","HPX   TECH","ঢাকা বেকারি","NOVA    MOBILE"]
const ACCENTS=["d94835","048277","ed8542","213849","036b91","31374e","c14360","208ab2"]
const TREE_COLORS=["4b8e53","52974e","70a850","4d9765","78a83e"]
const SIDES=[Vector3(0,100,0),Vector3(100,100,PI/2),Vector3(100,0,PI),Vector3(0,0,-PI/2)]

func side(i:int):
	var p:Vector3=SIDES[i]
	local(p.x,p.y,p.z)

# --- Local M3 smooth-indexed geometry, vertex AO & welding helpers ---
# Kept strictly inside district.gd (tools/mesh_kit.gd is owned by M2).

func ao_col(col:Color,y:float,max_h:float=2.6,strength:float=0.28)->Color:
	var t:=clampf(y/maxf(0.01,max_h),0.0,1.0)
	var k:=lerpf(1.0-strength,1.0,t*t*(3.0-2.0*t))
	return Color(col.r*k,col.g*k,col.b*k,col.a)

func ao_quad(a:Vector3,b:Vector3,d:Vector3,e:Vector3,col_bot:Color,col_top:Color):
	var normal:Vector3=(b-a).cross(d-a).normalized()
	var j:=v.size()
	v.append(a); v.append(b); v.append(d); v.append(e)
	for k in 4: n.append(normal)
	c.append(col_bot); c.append(col_bot); c.append(col_top); c.append(col_top)
	idx.append_array(PackedInt32Array([j,j+2,j+1,j,j+3,j+2]))

func cyl_smooth(a:Vector3,b:Vector3,r1:float,r2:float,col:Color,sides:int=8,cap_a:bool=false,cap_b:bool=false,col_top=null):
	var pa:=origin+rot*a
	var pb:=origin+rot*b
	var axis:=pb-pa
	var length:=axis.length()
	if length<0.0001:return
	var dir:=axis/length
	var ref:=Vector3.FORWARD if absf(dir.dot(Vector3.UP))>0.9 else Vector3.UP
	var tx:=dir.cross(ref).normalized()
	var ty:=dir.cross(tx).normalized()
	var c1:Color=col
	var c2:Color=col if col_top==null else col_top
	var slope:=(r1-r2)/length
	var start:=v.size()
	for i in sides:
		var ang:=TAU*float(i)/float(sides)
		var radial:=tx*cos(ang)+ty*sin(ang)
		var sn:=(radial+dir*slope).normalized()
		v.append(pa+radial*r1); n.append(sn); c.append(c1)
		v.append(pb+radial*r2); n.append(sn); c.append(c2)
	for i in sides:
		var j:=(i+1)%sides
		var i0:=start+i*2
		var j0:=start+j*2
		idx.append_array(PackedInt32Array([i0,j0,j0+1,i0,j0+1,i0+1]))
	if cap_a:
		var ci:=v.size()
		v.append(pa); n.append(-dir); c.append(c1.darkened(0.08))
		var rstart:=v.size()
		for i in sides:
			var ang:=TAU*float(i)/float(sides)
			var radial:=tx*cos(ang)+ty*sin(ang)
			v.append(pa+radial*r1); n.append(-dir); c.append(c1.darkened(0.08))
		for i in sides:
			var j:=(i+1)%sides
			idx.append_array(PackedInt32Array([ci,rstart+i,rstart+j]))
	if cap_b:
		var ci2:=v.size()
		v.append(pb); n.append(dir); c.append(c2.lightened(0.04))
		var rstart2:=v.size()
		for i in sides:
			var ang:=TAU*float(i)/float(sides)
			var radial:=tx*cos(ang)+ty*sin(ang)
			v.append(pb+radial*r2); n.append(dir); c.append(c2.lightened(0.04))
		for i in sides:
			var j:=(i+1)%sides
			idx.append_array(PackedInt32Array([ci2,rstart2+j,rstart2+i]))

func pipe_chain(pts:PackedVector3Array,r:float,col:Color,sides:int=6,r_end:float=-1.0):
	var count:=pts.size()
	if count<2:return
	var r2:=r if r_end<0.0 else r_end
	var wpts:=PackedVector3Array()
	wpts.resize(count)
	for i in count: wpts[i]=origin+rot*pts[i]
	var prev_t:=Vector3.ZERO
	var tx:=Vector3.RIGHT
	var start:=v.size()
	for i in count:
		var t:Vector3
		if i==0: t=(wpts[1]-wpts[0]).normalized()
		elif i==count-1: t=(wpts[count-1]-wpts[count-2]).normalized()
		else: t=((wpts[i]-wpts[i-1]).normalized()+(wpts[i+1]-wpts[i]).normalized()).normalized()
		if t.length_squared()<0.01: t=Vector3.UP
		if i==0:
			var ref:=Vector3.FORWARD if absf(t.dot(Vector3.UP))>0.9 else Vector3.UP
			tx=t.cross(ref).normalized()
		else:
			var q:=prev_t.cross(t)
			var d:=clampf(prev_t.dot(t),-1.0,1.0)
			if q.length_squared()>0.00001 and d<0.9999:
				tx=(tx*d+q.cross(tx)+q*(q.dot(tx)/(1.0+d))).normalized()
			tx=(tx-t*tx.dot(t)).normalized()
		prev_t=t
		var ty:=t.cross(tx).normalized()
		var frac:=float(i)/float(count-1)
		var rad:=lerpf(r,r2,frac)
		var col_i:=col.lightened(0.03*sin(frac*PI))
		for s in sides:
			var ang:=TAU*float(s)/float(sides)
			var radial:=tx*cos(ang)+ty*sin(ang)
			v.append(wpts[i]+radial*rad)
			n.append(radial)
			c.append(col_i)
	for i in count-1:
		var r0:=start+i*sides
		var r1:=start+(i+1)*sides
		for s in sides:
			var s2:=(s+1)%sides
			idx.append_array(PackedInt32Array([r0+s,r0+s2,r1+s2,r0+s,r1+s2,r1+s]))

func lathe_local(x:float,z:float,profile:Array,col:Color,sides:int=10,cap_top:bool=true,ao_strength:float=0.22):
	if profile.size()<2:return
	var rings:=profile.size()
	var y_min:float=profile[0].y
	var y_max:float=maxf(y_min+0.01,profile[rings-1].y)
	var start:=v.size()
	for r_i in rings:
		var pr:Vector2=profile[r_i]
		var py:float=pr.y
		var rad:float=maxf(0.002,pr.x)
		var prev_p:Vector2=profile[maxi(0,r_i-1)]
		var next_p:Vector2=profile[mini(rings-1,r_i+1)]
		var dr:=next_p.x-prev_p.x
		var dy:=next_p.y-prev_p.y
		var col_i:=ao_col(col,py-y_min,y_max-y_min,ao_strength)
		for s in sides:
			var ang:=TAU*float(s)/float(sides)
			var rx:=sin(ang)
			var rz:=cos(ang)
			var local_n:=Vector3(rx*dy,-dr,rz*dy).normalized()
			if local_n.length_squared()<0.01: local_n=Vector3(rx,0.0,rz)
			v.append(point(x+rx*rad,py,z+rz*rad))
			n.append((rot*local_n).normalized())
			c.append(col_i)
	for r_i in rings-1:
		var a0:=start+r_i*sides
		var b0:=start+(r_i+1)*sides
		for s in sides:
			var s2:=(s+1)%sides
			idx.append_array(PackedInt32Array([a0+s,a0+s2,b0+s2,a0+s,b0+s2,b0+s]))
	if cap_top:
		var tp:Vector2=profile[rings-1]
		var ci:=v.size()
		v.append(point(x,tp.y,z)); n.append(Vector3.UP); c.append(col.lightened(0.04))
		var top_start:=v.size()
		for s in sides:
			var ang:=TAU*float(s)/float(sides)
			v.append(point(x+sin(ang)*maxf(0.002,tp.x),tp.y,z+cos(ang)*maxf(0.002,tp.x)))
			n.append(Vector3.UP); c.append(col.lightened(0.04))
		for s in sides:
			var s2:=(s+1)%sides
			idx.append_array(PackedInt32Array([ci,top_start+s,top_start+s2]))

# Override mesh() to weld identical-attribute vertices, preserving UVs, UV2s,
# hard edges, AO gradients, leaves, solids, and signs metadata.
func mesh()->ArrayMesh:
	var uv:=PackedVector2Array()
	var tag:=PackedVector2Array()
	var has_uv:=not mapped.is_empty()
	if has_uv:
		uv.resize(v.size())
		tag.resize(v.size())
		for item in mapped:
			var k:int=item[0]
			var rr:float=item[2]
			var tt:float=item[3]
			uv[k]=Vector2(0,tt)
			uv[k+1]=Vector2(rr,tt)
			uv[k+2]=Vector2(rr,0)
			uv[k+3]=Vector2.ZERO
			for ii in 4: tag[k+ii]=Vector2(item[1],0)
	# Fast spatial-bucket exact-attribute welding (1mm pos, preserves hard normals/colors/UV/UV2)
	var vcount:=v.size()
	var remap:=PackedInt32Array()
	remap.resize(vcount)
	var wv:=PackedVector3Array()
	var wn:=PackedVector3Array()
	var wc:=PackedColorArray()
	var wuv:=PackedVector2Array()
	var wtag:=PackedVector2Array()
	var buckets:Dictionary={}
	for i in vcount:
		var pv:=v[i]
		var nv:=n[i]
		var cv:=c[i]
		var bk:=Vector3i(roundi(pv.x*1000.0),roundi(pv.y*1000.0),roundi(pv.z*1000.0))
		var matched:=-1
		if buckets.has(bk):
			var list:Array=buckets[bk]
			for ci in list:
				if wn[ci].dot(nv)>0.999 and absf(wc[ci].r-cv.r)+absf(wc[ci].g-cv.g)+absf(wc[ci].b-cv.b)<0.008:
					if not has_uv or (wtag[ci].x==tag[i].x and wuv[ci].distance_squared_to(uv[i])<0.000004):
						matched=ci
						break
		if matched>=0:
			remap[i]=matched
		else:
			var ni:=wv.size()
			remap[i]=ni
			wv.append(pv); wn.append(nv); wc.append(cv)
			if has_uv: wuv.append(uv[i]); wtag.append(tag[i])
			if buckets.has(bk):
				buckets[bk].append(ni)
			else:
				buckets[bk]=[ni]
	var widx:=PackedInt32Array()
	widx.resize(idx.size())
	for i in idx.size():
		widx[i]=remap[idx[i]]
	var m:=ArrayMesh.new()
	var data:=[]
	data.resize(Mesh.ARRAY_MAX)
	data[Mesh.ARRAY_VERTEX]=wv; data[Mesh.ARRAY_NORMAL]=wn; data[Mesh.ARRAY_COLOR]=wc; data[Mesh.ARRAY_INDEX]=widx
	if has_uv:
		data[Mesh.ARRAY_TEX_UV]=wuv
		data[Mesh.ARRAY_TEX_UV2]=wtag
	if leaves and leaves.v.size()>0: m.set_meta("leaves",leaves.mesh())
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,data)
	if solids.size(): m.set_meta("solids",solids)
	if signs.size(): m.set_meta("signs",signs)
	return m

func envelope(x:float,z:float,w:float,h:float,d:float,id:int,tint:Color):
	# Recessed service spine, clipped corners, ground-to-wall AO gradient, and stepped roof silhouette.
	solid(x,h*.5,z,w,h,d)
	var a:=w*.5
	var b:=d*.5
	var c_cut:=minf(1.35,a*.14)
	var footprint:=[Vector2(-a+c_cut,b),Vector2(-a,b-c_cut),Vector2(-a,-b+c_cut),Vector2(-a+c_cut,-b),Vector2(a-c_cut,-b),Vector2(a,-b+c_cut),Vector2(a,b-c_cut),Vector2(a-c_cut,b)]
	var ao_band:=minf(3.2,h*0.45)
	for j in footprint.size():
		var u:Vector2=footprint[j]
		var v2:Vector2=footprint[(j+1)%8]
		var p:=point(x+u.x,0,z+u.y)
		var q:=point(x+v2.x,0,z+v2.y)
		var wall_c:=tint.darkened(.16 if j%2==0 else .035)
		var bot_c:=ao_col(wall_c,0.0,ao_band,0.34)
		# Lower AO skirt quad + clean upper facade quad
		ao_quad(q,p,p+Vector3.UP*ao_band,q+Vector3.UP*ao_band,bot_c,wall_c)
		if h>ao_band:
			quad(q+Vector3.UP*ao_band,p+Vector3.UP*ao_band,p+Vector3.UP*h,q+Vector3.UP*h,wall_c)
	# Rooftop parapet cap & stepped mechanical penthouse blocks
	for j in 3:
		var unit:=x+w*(.23-.22*j)
		var height:=.7+.37*((id+j)%4)
		box(unit,h+height*.5,z-d*.29,w*.17,height,d*.32,tint.darkened(.13))
		box(unit,h+height,z-d*.29,w*.18,.13,d*.33,STEEL)

func roadside():
	for j in 8:
		var x:=15.+j*10.
		# Inset drain grate, slots and iron rim
		quad(point(x-.74,.023,-7.16),point(x+.74,.023,-7.16),point(x+.74,.023,-7.45),point(x-.74,.023,-7.45),INK)
		for k in 8:
			var xx:=x-.66+k*.185
			quad(point(xx,.026,-7.16),point(xx+.055,.026,-7.16),point(xx+.055,.026,-7.45),point(xx,.026,-7.45),Color("68685e"))
	# Tapered roadside waste bins with domed hooded lids
	for x in [25,75]:
		lathe_local(x,-10.93,[Vector2(0.24,0.0),Vector2(0.29,0.08),Vector2(0.32,0.80),Vector2(0.34,0.84),Vector2(0.33,0.90),Vector2(0.24,0.92)],Color("275347"),8,true,0.28)
		cyl_smooth(Vector3(x,0.85,-10.93),Vector3(x,0.91,-10.93),0.345,0.345,INK,8,false,true)
	# Red cast-iron fire hydrant with brass side nozzles near curb corner
	lathe_local(13.8,-8.82,[Vector2(0.16,0.0),Vector2(0.16,0.08),Vector2(0.125,0.12),Vector2(0.12,0.58),Vector2(0.155,0.62),Vector2(0.13,0.74),Vector2(0.08,0.84),Vector2(0.035,0.89)],Color("b82d24"),8,true,0.26)
	cyl_smooth(Vector3(13.66,0.50,-8.82),Vector3(13.94,0.50,-8.82),0.045,0.045,Color("c8a048"),6,true,true)
	cyl_smooth(Vector3(13.8,0.50,-8.82),Vector3(13.8,0.50,-8.68),0.048,0.048,Color("c8a048"),6,false,true)
	# Concrete/steel safety bollards near crosswalk
	for bx in [8.4,10.9,13.0]:
		lathe_local(bx,-8.22,[Vector2(0.11,0.0),Vector2(0.10,0.68),Vector2(0.085,0.74),Vector2(0.04,0.78)],Color("8d9194"),8,true,0.24)
		cyl_smooth(Vector3(bx,0.54,-8.22),Vector3(bx,0.63,-8.22),0.106,0.106,GOLD,8)
	# Concrete jersey barrier near mid-block curb edge (non-blocking visual)
	if dice.randf()<0.38:
		for j in 2:
			var jx:=41.0+j*2.4
			var bcol:=Color("a2a09a")
			var bz:=-8.85
			box(jx,0.14,bz,2.2,0.28,0.62,ao_col(bcol,0.0,0.5,0.25))
			box(jx,0.50,bz,2.2,0.44,0.34,bcol)
			box(jx,0.76,bz,2.2,0.12,0.22,GOLD if j%2==0 else Color("cfd1cd"))
	# Raised hump made of five rubber courses per segment
	for k in 10:
		for j in 5:
			var x1:=49.34+.264*j
			var z1:=-.32-k*.7
			var u:=.015+.095*sin(PI*j/5.)
			var v1:=.015+.095*sin(PI*(j+1)/5.)
			quad(point(x1,u,z1),point(x1+.264,v1,z1),point(x1+.264,v1,z1-.69),point(x1,u,z1-.69),Color("d7b05a") if k%2==0 else Color("303334"))

func base():
	local(0,0)
	box(50,-0.087,50,84,0.18,84,PAVE)
	box(50,-0.086,50,76.2,0.18,76.2,Color("c9b9a0"))
	for s in 4:
		side(s)
		box(50,0.008,-7.48,77,0.012,0.14,WHITE)
		box(50,0.008,-0.16,74,0.012,0.105,GOLD)
		if far: continue
		roadside()
		for k in 10:
			box(15+k*7.75,0.006,-3.81,3.6,0.011,0.12,WHITE)
		for k in 7:
			box(9.7,0.006,-0.7-k*1.02,2.45,0.012,0.55,WHITE)
		box(11.6,0.006,-4,0.24,0.012,7.1,WHITE)
		for k in 42:
			box(9.0+k*2.0,0.028,-8.11,2.0,0.08,0.24,Color("e7c583") if k%2 else STEEL)
		for k in 17:
			face_pavement(9.7+k*5.0,-10,0.045,3.69,Color("827970"))
		# Tapered gooseneck streetlights with curved LED luminaire head
		for k in 3:
			var x:=17+k*32 if k!=1 else 36
			lathe_local(x,-8.55,[Vector2(0.24,0.0),Vector2(0.24,0.12),Vector2(0.19,0.22),Vector2(0.16,0.88),Vector2(0.11,0.96)],STEEL,8,false,0.26)
			cyl_smooth(Vector3(x,0.92,-8.55),Vector3(x,7.15,-8.55),0.105,0.062,STEEL,8,false,false)
			cyl_smooth(Vector3(x,0.66,-8.55),Vector3(x,0.82,-8.55),0.175,0.17,GOLD,8)
			var arm_pts:=PackedVector3Array([
				Vector3(x,7.05,-8.55),
				Vector3(x,7.62,-8.35),
				Vector3(x,7.96,-7.75),
				Vector3(x,8.02,-7.10),
				Vector3(x,7.96,-6.58)
			])
			pipe_chain(arm_pts,0.052,STEEL,6,0.038)
			# Sleek aerodynamic LED luminaire housing + recessed glowing lens (y=7.87 triggers streets.gdshader night glow!)
			box(x,7.96,-6.42,0.38,0.12,1.08,INK)
			box(x,7.99,-6.44,0.30,0.07,0.84,SILVER)
			box(x,7.87,-6.42,0.34,0.05,0.94,Color("fff6bc"))
			solid(x,2,-8.55,0.25,4,0.25)
		# Tapered utility poles with ceramic insulators, finned transformer & catenary wires
		if s==3 or s==0:
			for x in [11,89]:
				lathe_local(x,-11.15,[Vector2(0.22,0.0),Vector2(0.20,0.35),Vector2(0.16,0.45)],STEEL,8,false,0.24)
				cyl_smooth(Vector3(x,0.4,-11.15),Vector3(x,8.95,-11.15),0.15,0.095,SILVER,8,false,true)
				box(x,8.15,-11.15,0.16,0.16,1.45,STEEL)
				for ins_z in [-11.67,-11.16,-10.65]:
					lathe_local(x,ins_z,[Vector2(0.055,8.22),Vector2(0.075,8.27),Vector2(0.045,8.32),Vector2(0.068,8.37),Vector2(0.035,8.42)],Color("b9c8c4"),6,true,0.1)
				# Pole-mounted transformer drum + cooling fins + hazard plate
				cyl_smooth(Vector3(x,5.15,-11.15),Vector3(x,6.05,-11.15),0.36,0.36,STEEL,10,true,true)
				box(x,5.61,-10.77,0.26,0.28,0.05,GOLD)
			for wire in 3:
				var wz:float=-11.67+wire*0.51
				var wh:float=8.38+wire*0.14
				var wpts:=PackedVector3Array()
				for seg in 9:
					var frac:=float(seg)/8.0
					var wx:=lerpf(11.0,89.0,frac)
					var sag:=absf(sin(frac*TAU))*1.25
					wpts.append(Vector3(wx,wh-sag,wz))
				pipe_chain(wpts,0.018,INK,5)
		# Cantilevered traffic light pole with hooded visors + pedestrian signal
		lathe_local(8.6,-8.6,[Vector2(0.24,0.0),Vector2(0.23,0.16),Vector2(0.16,0.24),Vector2(0.13,0.65)],STEEL,8,false,0.24)
		cyl_smooth(Vector3(8.6,0.6,-8.6),Vector3(8.6,4.55,-8.6),0.115,0.09,STEEL,8,false,true)
		# Cantilever mast arm holding signal head over lane
		pipe_chain(PackedVector3Array([Vector3(8.6,4.35,-8.6),Vector3(8.6,4.55,-8.35),Vector3(8.6,4.55,-7.95)]),0.06,STEEL,6,0.048)
		box(8.6,3.86,-8.6,0.54,1.46,0.44,INK)
		# Hooded signal lenses (exact red/green colors & y=3.29..4.51 band preserved for streets.gdshader!)
		for i in 3:
			var scol:Color=[Color("fa4835"),GOLD,Color("45edaa")][i]
			var sy:=4.31-i*0.45
			face(8.6,sy,-8.368,0.32,0.31,scol)
			cyl_smooth(Vector3(8.6,sy+0.02,-8.37),Vector3(8.6,sy+0.02,-8.15),0.19,0.175,STEEL,6,false,false)
		# Lower pedestrian walk/stop box
		box(8.6,2.45,-8.40,0.30,0.46,0.22,INK)
		face(8.6,2.55,-8.285,0.16,0.16,Color("fa4835"))
		face(8.6,2.35,-8.285,0.16,0.16,Color("45edaa"))
		if s%2==1:
			box(10.7,5.5,-8.55,4.95,1.15,0.14,Color("106653"))
			box(10.7,5.0,-8.55,4.94,0.055,0.17,WHITE)
			cyl_smooth(Vector3(8.6,3.85,-8.6),Vector3(8.6,6.12,-8.6),0.088,0.082,STEEL,8,false,true)
			signboard(10.7,5.55,-8.456,"MIRPUR   02    ›",0.59)

func face_pavement(x:float,z:float,w:float,d:float,col:Color):
	var a:=point(x-w/2,0.009,z+d/2)
	var dx:=rot.x*w
	var dz:=-rot.z*d
	quad(a,a+dx,a+dx+dz,a+dz,col)

func branch_card(p:Vector3,w:float,h:float,angle:float,slope:float,tone:float):
	var across:=Vector3(cos(angle),0,sin(angle))
	var up:=Vector3(-sin(angle)*slope,1,cos(angle)*slope).normalized()
	leaves.material_quad(p,across*w,up*h,Color(tone,tone,tone),1)
	# A leaf cluster shades as a small rounded canopy, independent of view side.
	for k in 4:
		leaves.n[leaves.n.size()-4+k]=(Vector3.UP*.78+across*(.47 if k in [1,2] else -.47)).normalized()

func tree(x:float,z:float,size:float=1.0,variant:int=0):
	if not leaves:leaves=preload("res://tools/mesh_kit.gd").new()
	var basepos:=point(x,0,z)
	if not far:
		for i in 4:
			var b:=i*1.57+variant*.28
			var r:=Vector3(sin(b),0,cos(b))
			cyl_smooth(Vector3(x,.48,z),Vector3(x,.03,z)+r*.48,.072,.048,Color("544838"),5,false,false)
			branch_card(basepos+r*.59+Vector3.UP*.29,.76,.59,b,.05,.76)
	var a:=float(variant)*1.75+z*.41+x*.09
	var s:=size*(1.1+.17*sin(a))
	var bark:=Color("564e42")
	if far:
		cyl_smooth(Vector3(x,0.0,z),Vector3(x,3.5*s,z),.15*s,.09*s,bark,5,false,false)
		for j in 3:
			branch_card(basepos+Vector3.UP*(4.18+.29*j)*s,s*3.02,s*2.34,a+j*1.047,.19,.89)
		return
	var centre:=Vector3(x,s*2.09,z)
	# Smooth flared multi-segment trunk
	pipe_chain(PackedVector3Array([
		Vector3(x,0.0,z),
		Vector3(x+.04*s,s*.95,z-.03*s),
		Vector3(x+.09*s,s*1.92,z-.08*s),
		centre+Vector3(.1,s*.73,-.12)
	]),.24*s,bark,7,.09*s)
	disk(x,.024,z,.84*s,.78*s,Color("4f5336"),10)
	solid(x,s*1.6,z,.39*s,3.2*s,.39*s)
	for j in 6:
		var ang:=a+j*2.4
		var axis:=Vector3(cos(ang),0,sin(ang))
		var tip:=centre+axis*s*(1.17+.25*sin(j*4.9))+Vector3.UP*s*(1.37+.36*j)
		var elbow:=centre.lerp(tip,.56)+Vector3(.07,-.34,.07)
		pipe_chain(PackedVector3Array([centre-Vector3.UP*.42,elbow,tip]),.068*s,bark,5,.026*s)
		cyl_smooth(elbow,tip-axis*.49+Vector3.UP*.34,.028*s,.016*s,bark,5)
		var mid:=origin+rot*tip+Vector3.UP*s*.27
		var tone:=.60+.055*j+.065*sin(a*7.)
		branch_card(mid,1.82*s,1.24*s,ang-rot.get_euler().y+1.57,-.48,tone)
		branch_card(mid+Vector3.UP*.31*s,1.58*s,1.32*s,ang-rot.get_euler().y+.21,.51,tone+.07)
		if j<3: cyl_smooth(Vector3(x,.58,z),Vector3(x,0,z)+axis*.49,.058,.032,bark,5)
	for j in 3:
		branch_card(basepos+Vector3.UP*s*(5.36+j*.23),s*1.92,s*1.22,a+j*1.078,.24,.94)
	if variant%3==0:
		for j in 3:branch_card(basepos+Vector3.UP*.34,.76,.49,a+j*1.09,-.34,.79)

func shop(x:float,z:float,w:float,id:int):
	var color:=Color(ACCENTS[id%8]).darkened(.13)
	var row:int=[1,1,0,0,3,2,1,2][id%8]
	box(x,3.62,z+.18,w-.073,1.01,.43,color)
	material_quad(point(x,1.53,z+.083),rot.x*(w*.493),Vector3.UP*1.451,Color.WHITE,3+row)
	if far:return
	# Roll-down security shutter drum housing above shopfront
	box(x,2.946,z+.56,w,.12,1.135,STEEL)
	cyl_smooth(Vector3(x-w*.46,3.02,z+.22),Vector3(x+w*.46,3.02,z+.22),0.13,0.13,Color("737b80"),6,true,true)
	for i in 8:
		var xx:=x-w*.5+w*i/8.
		var r:=rot.x*w/8.
		var p:=point(xx,3.13,z+.34)
		var q:=point(xx,2.68,z+1.52)
		var dye:=color if i%2 else Color("dacdb2")
		quad(q,q+r,p+r,p,dye)
		face(xx+w/16.,2.61,z+1.52,w/8.,.157,dye)
	for a in [-1.,1.]:
		box(x+a*(w/2-.139),1.54,z+.14,.248,3.06,.36,ao_col(Color("8e8c7a"),0.0,1.2,0.22))
		cyl_smooth(Vector3(x+a*(w*.41),3.07,z+.07),Vector3(x+a*(w*.41),2.83,z+1.06),.028,.024,INK,6)
		# Warm glowing night fascia lights (y=2.852 triggers streets.gdshader night glow!)
		box(x+a*w*.314,2.852,z+.69,1.37,.057,.11,Color("ffefc3"))
	box(x,.056,z+.252,w-.171,.09,.561,Color("6e6b62"))
	box(x,3.1,z+.412,w-.1,.076,.052,Color("cdc2ab"))
	signboard(x,3.64,z+.429,SHOPS[id%8],minf(.62,w*.082),"fff5dd",id%8 in [0,1,2,4,6])

func facade(x:float,z:float,w:float,d:float,h:float,skin:int,wall:Color,front:bool):
	var y:=(h+4.2)*.5
	var sy:=Vector3.UP*(h-4.2)*.5
	var vv:=maxf(.25,(h-4.2)/(12.32 if skin==1 else 16.))
	if front:material_quad(point(x,y,z+d*.5+.062),rot.x*(w*.5-.046),sy,wall,skin,roundf(w/12.1),vv)
	for i in [-1,1]:
		material_quad(point(x+(w*.5+.028)*i,y,z),-rot.z*(d*.5-.054)*i,sy,wall,skin,maxf(1,roundf(d/13.0)),vv)
	material_quad(point(x,y,z-d*.5-.028),-rot.x*(w*.5-.046),sy,wall,skin,maxf(1,roundf(w/13.0)),vv)

func building(x:float,z:float,w:float,d:float,floors:int,id:int,retail:bool=true):
	var wall:=Color(WALLS[id%10]).lerp(Color("bbae9d"),.69)
	var h:=floors*3.08+4.3
	var f:=z+d*0.5
	envelope(x,z,w,h,d,id,wall)
	if not far:
		# Sleek smooth corner bays (cut square rod bloat dramatically!)
		var edge:=x-w*.5+.85
		for corner in 2:
			var bay:=edge+corner*(w-1.7)
			for k in floors:
				var by:=5.8+k*3.08
				var last:=Vector3(bay+.82,by,f+.05)
				for q in range(1,5):
					var a:=q*PI/4.
					var cur:=Vector3(bay+.82*cos(a),by,f+.05+.81*sin(a))
					var rise:=Vector3.UP*1.06
					quad(origin+rot*(last-rise),origin+rot*(cur-rise),origin+rot*(cur+rise),origin+rot*(last+rise),GLASS if id%3 else STEEL)
					cyl_smooth(last-rise,cur-rise,.052,.052,wall,5)
					cyl_smooth(last+rise,cur+rise,.052,.052,wall,5)
					if q==2: cyl_smooth(cur-rise,cur+rise,.026,.026,SILVER,5)
					last=cur
		# Ribbed rooftop overhead water tank (smooth lathe silhouette + domed lid + feed pipe)
		lathe_local(x+w*.21,z-2.1,[
			Vector2(1.18,h+.18),Vector2(1.22,h+.24),Vector2(1.16,h+.52),Vector2(1.21,h+.57),
			Vector2(1.16,h+1.16),Vector2(1.21,h+1.21),Vector2(1.16,h+1.82),Vector2(1.21,h+1.88),
			Vector2(1.12,h+2.18),Vector2(0.84,h+2.28),Vector2(0.82,h+2.36)
		],Color("324252"),10,true,0.18)
		cyl_smooth(Vector3(x+w*.21,h+.15,z-1.0),Vector3(x+w*.21,h+.95,z-1.0),0.045,0.045,SILVER,6)
		# Stairwell louver vents on roof core
		for j in 4:
			box(x-w*.23,h+2.1+j*.20,z+2+d*.155+.03,w*.21,.08,.15,STEEL)
		# Rooftop TV/cell antenna mast + dipole arms
		cyl_smooth(Vector3(x-w*.23,h+2.5,z+2),Vector3(x-w*.23,h+5.25,z+2),0.042,0.022,SILVER,6,false,true)
		for ay in [h+4.55,h+4.92]:
			cyl_smooth(Vector3(x-w*.23-.58,ay,z+2),Vector3(x-w*.23+.58,ay,z+2),0.015,0.015,SILVER,5)
		if not retail:
			for s in [-1,1]:
				for j in 3:
					var wx:float=x+s*(2.7+(j+.5)*(w*.5-3.)/3.)
					face(wx,1.99,f+.074,(w*.5-3.2)/3.,2.41,GLASS)
					box(wx,1.99,f+.15,.064,2.41,.1,SILVER)
				cyl_smooth(Vector3(x+s*2.43,0.0,f+.93),Vector3(x+s*2.43,3.56,f+.93),.165,.15,STEEL,8,false,true)
			box(x,3.6,f+.83,5.92,.22,2.37,wall)
	# Parapet cornice & stairwell core
	box(x,h+0.19,z,w+0.46,0.4,d+0.48,wall.darkened(0.23))
	box(x-w*0.23,h+1.35,z+2,w*0.32,2.57,d*0.31,wall.darkened(0.05))
	# Projecting stairwell, shaded balconies and smooth rainwater pipes
	if not far:
		var side_x:=x+w*(.31 if id%2 else -.31)
		var trim:=Color("585553") if id%3 else Color("85604d")
		box(side_x,h*.5+1.65,f+.29,w*.17,h-3.25,.66,ao_col(trim,0.0,2.5,0.22))
		for level in floors:
			var cy:=5.73+level*3.08
			face(side_x,cy,f+.64,w*.113,2.11,GLASS)
			box(side_x,cy+.99,f+.78,w*.15,.105,.52,wall)
			if level%2==id%2:
				var bx:=2*x-side_x
				box(bx,cy-.93,f+.67,w*.28,.175,1.42,wall)
				cyl_smooth(Vector3(bx-w*.14,cy-.04,f+1.32),Vector3(bx+w*.14,cy-.04,f+1.32),.032,.032,STEEL,6)
				for rail in 2:
					cyl_smooth(Vector3(bx-w*.14,cy-.62+rail*.32,f+1.32),Vector3(bx+w*.14,cy-.62+rail*.32,f+1.32),.02,.02,STEEL,5)
				for post in 4:
					var px:=bx+(float(post)-1.5)*w*.082
					cyl_smooth(Vector3(px,cy-.86,f+1.32),Vector3(px,cy-.02,f+1.32),.022,.022,STEEL,5)
		cyl_smooth(Vector3(x-w*.458,0.0,f+.41),Vector3(x-w*.458,h,f+.41),.082,.082,trim,7)
		box(side_x,h+.83,f-1.7,w*.2,1.6,3.9,trim)
	var cols:=maxi(2,roundi(w/3.5))
	var paneled:=id%4!=0
	var skin:=2 if id%7 in [0,3] else 1
	facade(x,z,w,d,h,skin,wall,paneled)
	if retail:
		shop(x-w*0.25,f,w/2,id)
		shop(x+w*0.25,f,w/2,id+1)
	else:
		face(x,1.52,f+0.06,3.4,3.04,INK)
	for floor_i in floors:
		var y:=5.75+3.08*floor_i
		if paneled:
			if far:continue
			if skin==2:
				box(x,y-1.49,f+.19,w,.087,.4,STEEL)
			else:
				box(x,y-1.44,f+.199,w,.141,.42,wall.darkened(.33))
				if floor_i%3==0:
					# AC condenser unit with recessed circular fan grille + drain pipe
					var unit:=x+w*.215
					box(unit,y-.55,f+.201,.969,.658,.44,Color("bcb6a5"))
					cyl_smooth(Vector3(unit-.14,y-.55,f+.422),Vector3(unit-.14,y-.55,f+.44),0.22,0.22,INK,8,false,true)
					for blade in 3:
						face(unit+.24,y-.69+blade*.11,f+.427,.26,.042,STEEL)
			continue
		if far:
			face(x,y,f+0.05,w*0.9,1.65,GLASS)
			continue
		if id%3==1: box(x,y-1.22,z,w+0.41,0.18,d+0.38,WHITE)
		for j in cols:
			var b:float=x+w*((j+0.5)/cols-0.5)
			var ww:float=w*0.66/cols
			var ink:=GLASS.lightened(0.049*((j+floor_i+id)%4))
			face(b,y,f+0.021,ww+0.22,1.98,wall.darkened(0.32))
			face(b,y,f+0.041,ww,1.78,ink)
			face(b,y+0.54,f+0.049,ww,0.35,ink.lightened(0.11))
			face(b,y,f+0.062,0.081,1.8,WHITE)
			if (j+id)%3==0:
				box(b,y-0.91,f+0.45,ww+0.62,0.22,1.19,WHITE)
				box(b,y-0.38,f+0.95,ww+0.60,0.91,0.10,wall.darkened(0.12))
				box(b,y+0.12,f+0.95,ww+0.69,0.11,0.15,STEEL)
				if (id+floor_i)%3==0: face(b-0.17,y-0.23,f+1.03,0.77,0.79,Color(ACCENTS[(id+floor_i)%8]))
			else: box(b,y-0.97,f+0.12,ww+0.33,0.115,0.36,WHITE)
	for s in [-1,1]:
		box(x+s*(w/2-0.31),h*0.5,f+0.12,0.62,h,0.42,ao_col(wall.darkened(0.16),0.0,2.5,0.25))
	face(x,h*0.5,z-d/2+0.03,0.1,h,wall)

func bench(x:float,z:float):
	if far:return
	# Cast-iron curved side frames + armrests + slatted hardwood seat & backrest
	for s in [-1.0,1.0]:
		var sx:float=x+0.96*float(s)
		cyl_smooth(Vector3(sx,0.0,z+0.25),Vector3(sx,0.46,z+0.22),0.042,0.036,INK,6,true,true)
		cyl_smooth(Vector3(sx,0.0,z-0.25),Vector3(sx,0.98,z-0.32),0.042,0.034,INK,6,true,true)
		pipe_chain(PackedVector3Array([Vector3(sx,0.46,z+0.24),Vector3(sx,0.62,z+0.22),Vector3(sx,0.66,z-0.26)]),0.028,INK,5)
	for slat in 3:
		var sz:=z-0.18+slat*0.18
		box(x,0.49,sz,2.52,0.055,0.14,WOOD.lightened(slat*0.03))
	for slat in 3:
		var sy:=0.67+slat*0.15
		box(x,sy,z-0.31-slat*0.02,2.52,0.11,0.055,WOOD.lightened(0.02+slat*0.025))
	solid(x,0.51,z,2.52,1.03,0.67)

func park():
	local(0,0)
	box(50,0,50,76,0.018,76,Color("697c50"))
	for s in 4:
		side(s)
		box(50,0.007,-18,65,0.012,3.5,Color("dfb884"))
		box(50,0.008,-31,3.5,0.015,40,Color("e4bf89"))
		for j in 6:
			tree(20+12*j,-14,0.88+0.125*((j+2*s)%4),j+s)
		for j in 4: tree(22+18*j,-23,0.75+0.1*((j+s)%4),j)
		for x in [32,66]:
			bench(x,-20.5)
			box(x,0.48,-12.3,27,0.97,0.57,ao_col(Color("e0b99d"),0.0,1.0,0.22),true)
			box(x,1.26,-12.36,26.9,1.0,0.68,Color("448446"))
		for x in [45,55]: box(x,1.28,-12.32,0.91,2.56,0.91,BRICK,true)
		box(50,2.8,-12.35,11.34,0.97,0.72,STEEL)
		signboard(50,2.8,-11.957,"মিরপুর উদ্যান",0.72,"ffdb83",true)
	local(0,0)
	disk(50,0.035,50,11.2,11.2,Color("cd9661"),24)
	cyl_smooth(Vector3(50,0.0,50),Vector3(50,0.63,50),6.0,6.0,WHITE,24,false,true)
	disk(50,0.64,50,5.63,5.63,Color("53bbc2"),24)
	solid(50,0.27,50,10.1,0.55,10.1)
	lathe_local(50,50,[Vector2(0.85,0.6),Vector2(0.72,1.5),Vector2(0.95,2.1),Vector2(2.45,2.45),Vector2(2.2,2.55),Vector2(0.45,2.5),Vector2(0.42,3.45)],WHITE,16,true,0.16)
	blob(50,3.62,50,0.72,0.74,0.72,GOLD,10)
	for j in 4:
		var a:=PI/2*j+PI/4
		tree(50+cos(a)*20,50+sin(a)*20,1.51,j)
	# Tea kiosk at the north-east corner — corrugated tarp, tubular posts, kettle & stools
	local(83,14,PI/2)
	box(0,1.38,0,6.6,2.76,3.3,TEAL,true)
	material_quad(point(0,1.856,1.69),rot.x*3.153,Vector3.UP*.926,Color.WHITE,3)
	for a in [-1.,1.]:
		cyl_smooth(Vector3(a*3.15,0.0,1.75),Vector3(a*3.15,2.92,1.75),.085,.075,WOOD,8,true,true)
		cyl_smooth(Vector3(a*2.39,2.75,1.65),Vector3(a*2.39,2.59,2.41),.028,.025,STEEL,6)
	# Corrugated tarp awning sheet
	for j in 24:
		box(-3.41+j*.296,2.928,.35,.065,.029,4.52,Color("923b2a"))
	for j in 18: box(-3.1+j*.365,.493,1.68,.333,.935,.06,Color("68442c").lightened((j%4)*.023))
	box(0,2.669,1.92,2.906,.084,.21,Color("ffefc3"))
	box(0,1.02,1.99,6.4,0.17,1.11,WOOD)
	box(0,2.81,0.35,7.16,0.22,4.54,RED)
	box(0,3.23,1.89,6.7,0.9,0.32,RED)
	signboard(0,3.22,2.085,"রানার টি স্টল",0.61,"fff5c6",true)
	# Clay/ceramic tea cups on counter
	for j in 6:
		lathe_local(j*.201-1.64,2.24,[Vector2(0.048,1.10),Vector2(0.064,1.27),Vector2(0.061,1.28)],Color("caa577"),8,true,0.1)
	# Smooth metal tea kettle with curved spout & arched handle
	lathe_local(1.6,2.178,[Vector2(0.18,1.10),Vector2(0.22,1.22),Vector2(0.18,1.38),Vector2(0.14,1.43),Vector2(0.04,1.48)],Color("adb4b9"),10,true,0.15)
	pipe_chain(PackedVector3Array([Vector3(1.42,1.22,2.178),Vector3(1.24,1.34,2.178),Vector3(1.16,1.47,2.178)]),0.028,Color("c0c6cb"),6,0.018)
	pipe_chain(PackedVector3Array([Vector3(1.6,1.42,2.04),Vector3(1.6,1.62,2.178),Vector3(1.6,1.42,2.31)]),0.018,INK,5)
	# Round wooden-top stools in front of tea stall
	for stx in [-2.1,-0.7,0.7,2.1]:
		cyl_smooth(Vector3(stx,0.48,2.95),Vector3(stx,0.54,2.95),0.21,0.21,WOOD,8,true,true)
		for leg in 3:
			var la:=leg*TAU/3.0+0.3
			cyl_smooth(Vector3(stx+cos(la)*0.12,0.48,2.95+sin(la)*0.12),Vector3(stx+cos(la)*0.18,0.0,2.95+sin(la)*0.18),0.024,0.02,STEEL,5)

func college():
	local(0,0)
	box(50,0.01,50,75.5,0.01,76.0,Color("d2ba9e"))
	box(50,0.017,66,31,0.01,28,Color("8fa754"))
	box(50,0.027,71,7,0.014,37,Color("e3d7bc"))
	for x in [21,79]:
		building(x,54,15,44,4,3,false)
		for z in [80,22]:tree(x,z,1.45,2)
	building(50,30,38,29,5,2,false)
	box(50,9.4,46,12.5,18.8,3.4,BRICK,true)
	for x in [44.8,47.4,50,52.6,55.2]:
		box(x,10.0,47.8,1.48,16,0.21,GLASS)
		for y in [6,9,12,15]: box(x,y,47.94,1.56,0.15,0.1,WHITE)
	box(50,2.09,47.9,7.9,4.16,0.43,INK)
	box(50,4.4,49.2,13,0.45,4.6,WHITE)
	for x in [44.6,55.4]: cyl_smooth(Vector3(x,0.0,51),Vector3(x,4.52,51),0.22,0.20,WHITE,10,false,true)
	box(50,17.2,48.14,15,1.99,0.39,Color("17394b"))
	signboard(50,17.2,48.39,"COMMERCE   COLLEGE",1.3)
	for x in [27.5,72.5]:
		box(x,1.1,86,29.6,2.2,0.76,BRICK,true)
		box(x,2.21,86,29.9,0.22,0.88,WHITE)
		for offset in [-13,-8,-3,2,7,12]:
			box(x+offset,1.38,86.2,0.5,2.76,1.03,Color("d5a48a"))
	for x in [40,60]:
		box(x,2.77,86,4.96,5.54,2.44,BRICK,true)
		box(x,2.97,87.24,2.96,3.9,0.16,Color("183646"))
		box(x,3.12,87.36,1.24,1.16,0.12,GOLD)
		signboard(x,3.1,87.49,"UL",0.77,"193549")
		for z in [56,68,79]: tree(x+signf(x-50)*7,z,1.14,3)
	box(50,5.86,86,27.2,1.8,2.7,Color("113b42"))
	box(50,6.85,86,27.8,0.25,2.97,GOLD)
	signboard(50,5.88,87.41,"DHAKA   COMMERCE   COLLEGE",1.25)
	if not far:
		for j in 12:
			var az:=j*PI/6.
			face(50+sin(az)*1.19,17.91+cos(az)*1.19,47.99,.132,.18,WHITE)
		cyl_smooth(Vector3(50,17.91,48),Vector3(50.7,18.4,48),.042,.032,GOLD,6)
		cyl_smooth(Vector3(50,17.91,48),Vector3(49.9,18.94,48),.035,.026,GOLD,6)
		signboard(50,4.79,47.96,"ঢাকা কমার্স কলেজ",.87,"ffffff",true)
		for j in 9:
			cyl_smooth(Vector3(41.2+j*2.2,0.0,49),Vector3(41.2+j*2.2,3.57,49),.188,.172,WHITE,10,false,true)
		box(50,3.64,48.8,19,.237,3.11,BRICK)
	cyl_smooth(Vector3(36.4,0.0,60),Vector3(36.4,12.4,60),0.11,0.065,WHITE,8,false,true)
	box(38.68,11.42,60,4.65,2.51,0.07,Color("006242"))
	blob(38.42,11.42,60,0.86,0.86,0.09,Color("ec3845"),14)

func ordinary(id:int):
	local(0,0)
	if not far and id in [5,7,9]:
		for row in 3:
			for col in 5:
				var x:=42.+col*4.
				var z:=45.+row*5.
				cyl_smooth(Vector3(x,0.0,z),Vector3(x,10.0,z),.185,.175,Color("89847a"),8,false,true)
				for k in 3:box(x,2.76+k*3.,z,4.01,.21,5.01,Color("9e9285"))
				for i in [-1,1]:cyl_smooth(Vector3(x+i*.089,9.9,z),Vector3(x+i*.089,10.9,z),.019,.019,BRICK,5)
		signboard(50,3.22,57.54,"নির্মাণাধীন",.63,"ffffff",true)
	for s in 4:
		side(s)
		for j in 3:
			var t:=id*17+s*5+j*3
			var h:=2+(t%6) if id!=2 else 1+t%2
			if id==3 and (s==3 or s==2): h=4
			if id==2 and s==3: h=1
			var x:=23.0+26*j
			var d:=16.0 if j==1 else 14.0
			if s%2==1:
				if j==0: x=36.5
				elif j==1: x=63.5
				else: continue
			var wid:=19.5 if s%2==0 else 13.4
			building(x,-14.5-d/2,wid,d,h,t,true)
		for j in 3: tree(34.5+16*j,-10.62,0.76+0.11*((s+j)%4),s+j)
		if s%2==0: bench(60,-11)
		if id==2 and s==3:
			box(76,9.22,-13.9,20.3,2.31,0.55,Color("153d46"))
			signboard(76,9.25,-13.57,"মিরপুর  ২   •   মার্কেট",1.39,"ffda79",true)
			for j in 3:
				var x:=70+j*6
				box(x,0.51,-12,4.25,1.03,1.51,WOOD,true)
				box(x,1.09,-12,4.22,0.16,1.55,Color(ACCENTS[j]))
				for k in 5:
					blob(x+0.75*k-1.5,1.32,-12,0.43,0.32,0.64,[GOLD,LIME,RED][(k+j)%3],5)
				for k in [-1,1]:cyl_smooth(Vector3(x+k*1.88,0.0,-12),Vector3(x+k*1.88,2.8,-12),0.049,0.044,STEEL,6)
				box(x,2.74,-12,4.75,0.18,2.48,Color(ACCENTS[j]))
		if id==3 and s==3:
			box(50,7.2,-12.8,17.4,2.45,0.57,INK)
			signboard(50,7.2,-12.44,"MIRPUR    PLAZA",1.62,"7effe8")
			box(50,4.13,-13,15.6,0.2,3.5,TEAL)
		if s==2 or s==0: tree(84,-11,1.04,1)
	local(0,0)
	if id==3:
		building(50,46,35,30,8,8,false)
	elif id%2==0:
		for x in [40,60]:building(x,49,14,22,3+id%5,id,false)
	else:
		for x in [37,64]:
			for z in [37,64]: tree(x,z,1.53,id)
		box(50,0.018,50,21,0.014,37,Color("88a466"))

func bake(id:int,low:bool):
	far=low
	dice.seed=421+id
	base()
	match id:
		0: college()
		1: park()
		11,12,13,15,16,17,18,25,26,27,28,29: landmark(id)
		14: field()
		19: waterside()
		20,21,22: suburb(id)
		23: field()
		24: overpass()
		_: ordinary(id)
	save_as(("far_" if low else "near_")+str(id))

func bus_shelter(x:float,z:float):
	if far:return
	# Curved steel & tinted glass commuter bus shelter
	for sx in [-2.6,0.0,2.6]:
		cyl_smooth(Vector3(x+sx,0.0,z-0.85),Vector3(x+sx,2.52,z-0.85),0.06,0.055,INK,8,true,true)
		pipe_chain(PackedVector3Array([
			Vector3(x+sx,2.45,z-0.85),
			Vector3(x+sx,2.78,z-0.25),
			Vector3(x+sx,2.72,z+0.65),
			Vector3(x+sx,2.48,z+1.15)
		]),0.045,INK,6)
	# Back & side tinted glass panels
	face(x,1.35,z-0.85,5.15,2.05,GLASS)
	box(x,0.32,z-0.85,5.2,0.12,0.1,STEEL)
	# Curved cantilevered roof slats
	for rs in 5:
		var t:=float(rs)/4.0
		var rz:=lerpf(z-0.9,z+1.15,t)
		var ry:=2.55+sin(t*PI)*0.26
		box(x,ry,rz,5.8,0.06,0.54,Color("2e5266") if rs%2==0 else Color("3c667c"))
	# Integrated waiting bench
	for slat in 2:
		box(x,0.48,z-0.48+slat*0.20,4.2,0.05,0.15,WOOD)
	for lx in [-1.7,0.0,1.7]:
		cyl_smooth(Vector3(x+lx,0.0,z-0.40),Vector3(x+lx,0.47,z-0.40),0.032,0.032,STEEL,6)

func landmark(id:int):
	local(0,0)
	var title:String={11:"COMMERCE   HOSTEL",12:"ট্রাস্ট আবাসন",13:"মাধবদী   •   বাড়ি",15:"JARIF   /   GARAGE",16:"HPX    ESPORTS",17:"সিটি বাস টার্মিনাল",18:"ADMISSION   CENTRE",25:"CITY   HOSPITAL",26:"MIRPUR   POLICE",27:"CITY   COURT",28:"METRO   STATION",29:"CITY   MALL"}[id]
	var ink:Color={11:INK,12:TEAL,13:Color("943e2b"),15:STEEL,16:Color("132031"),17:TEAL,18:Color("14546c"),25:Color("18798d"),26:Color("26394e"),27:Color("8c745b"),28:Color("2d806e"),29:Color("465b77")}[id]
	var h:int={11:6,12:3,13:1,15:1,16:4,17:1,18:4,25:6,26:3,27:4,28:2,29:5}[id]
	box(50,.009,50,74,.014,74,Color("88a855") if id in [13,12] else Color("b4b0a5"))
	box(50,.018,77,11,.012,24,Color("dfc294"))
	building(50,52,34,30,h,id,false)
	if not far:
		for side_x in [36,64]:
			for k in 5:
				var offset:float=side_x+(k-2)*1.42
				box(offset,.025,76,.083,.018,4.87,WHITE)
			box(side_x,.025,73.55,5.8,.018,.065,WHITE)
		if id in [25,26,29,27]:
			for j in 15:
				var a:=PI*(j/14.-.5)
				var xp:=50.+sin(a)*8.
				var zp:=67.+cos(a)*3.2
				cyl_smooth(Vector3(xp,4.78,zp),Vector3(xp,5.89+cos(a)*.44,zp),.082,.075,SILVER,7,false,true)
				box(xp,4.84,zp,.06,.081,2.4,ink)
			signboard(50,5.54,70.51,{25:"জরুরি বিভাগ",26:"মিরপুর থানা",29:"বিপণি বিতান",27:"আদালত"}[id],.49,"ffffff",true)
	if id==13:
		box(50,8.14,52,36,1.04,32,Color("8e442e"))
		for j in 8:box(50,8.64+j*.33,52,35-j*2,.42,30-j*2,BRICK)
	for x in [20,80]:
		if id in [13,17,15]:
			for k in 4:tree(x,22+k*14,1.3,k)
		else:building(x,42,14,43,h,id+2,false)
		for z in [74,84]:tree(x,z,1.15,id)
		bench(x+7,79)
	if id==17:
		bus_shelter(34,76)
		bus_shelter(66,76)
	for x in [34,66]:
		box(x,2.89,86,1.68,5.78,1.62,ao_col(ink,0.0,2.2,0.24),true)
		box(x,5.82,86,2.06,.17,1.94,GOLD)
		box(x+signf(x-50)*9,.71,86,17,1.42,.58,BRICK,true)
	box(50,5.27,86,32.71,1.87,1.17,ink)
	box(50,6.27,86,32.71,.156,1.28,GOLD)
	signboard(50,5.31,86.61,title,1.45,"fff3ce",id in [12,13,17])
	box(50,1.79,67.16,6.19,3.58,.56,GLASS)
	box(50,3.96,67.47,19,1.62,1.19,ink)
	signboard(50,3.95,68.08,title,1.01,"ffda84",id in [12,13,17])
	if id==16:
		box(50,11,67.53,22,9.73,.56,INK)
		signboard(50,11.42,67.87,"H P X",6.1,"ffb73a")
	if id==25:
		box(50,11,67.53,6,1.64,.72,RED)
		box(50,11,67.53,1.69,6,.72,RED)
	for x in [40,60]:
		for z in [71,80]:
			cyl_smooth(Vector3(x,0.0,z),Vector3(x,0.85,z),1.53,1.53,WHITE,10,false,true)
			blob(x,1.21,z,1.31,.99,1.33,LIME,8)
		if id in [17,15]:box(x,2.31,72,5.45,4.57,.41,STEEL,true)

func field():
	local(0,0)
	for j in 12:box(50,.001,17+j*6,72,.029,6,Color("57975c") if j%2 else Color("619f58"))
	for x in [19,81]:box(x,.026,50,.18,.016,62,WHITE)
	for z in [19,81]:box(50,.026,z,62,.016,.19,WHITE)
	box(50,.026,50,62,.019,.18,WHITE)
	var ring_pts:=PackedVector3Array()
	for i in 29:
		var a:=TAU*float(i)/28.0
		ring_pts.append(Vector3(50+8*sin(a),.045,50+8*cos(a)))
	pipe_chain(ring_pts,.065,WHITE,5)
	for z in [19,81]:
		for x in [45,55]:box(x,1.55,z,.18,3.1,.17,WHITE,true)
		box(50,3.11,z,10.2,.19,.18,WHITE)
		for i in 11:box(45+i,1.55,z+signf(z-50)*1.26,.025,3.1,.026,WHITE)
	for x in [14,86]:
		for j in 4:box(x+signf(50-x)*j,.5*(4-j),50,1.26,4-j,46,TEAL if j%2 else GOLD,true)
		for z in [18,82]:
			cyl_smooth(Vector3(x,0.0,z),Vector3(x,16.0,z),0.32,0.18,STEEL,8,false,true)
			box(x,16,z,5,2,.43,WHITE)
	box(34,3.22,13,16.1,2.15,.77,INK)
	local(34,12.56,PI)
	signboard(0,3.26,.012,"HPX  /  SPORTS   PARK",1.07,"ffe791")

func waterside():
	local(0,0)
	box(50,.001,50,77,.028,77,Color("77a353"))
	box(50,.018,50,67,.015,61,Color("298599"))
	 # Water has no blocking collision; player uses designated swimming movement.
	for j in 72:
		box(dice.randf_range(20,80),.035,dice.randf_range(22,79),dice.randf_range(.6,5),.017,.24,Color("71bcb7"))
	for x in [22,31,42,61,68,79]:
		tree(x,85,1.11,int(x))
		tree(x,14,1.16,int(x))
	for x in [39,61]:
		local(x,82,PI)
		bench(0,0)
	local(0,0)
	for j in 12:
		box(50,.026,81.2+j*.86,9,.029,.82,WOOD.lightened(.125*(j%3)))
	cyl_smooth(Vector3(45,1.08,80.8),Vector3(55,1.08,80.8),0.068,0.068,WHITE,8,true,true)
	for j in 6: cyl_smooth(Vector3(45+2*j,0.0,80.8),Vector3(45+2*j,1.12,80.8),.085,.075,WHITE,8,false,true)

func suburb(id:int):
	local(0,0)
	box(50,0,50,76,.024,76,Color("84a84b") if id==20 else Color("72a565"))
	for x in [25,54,76]:
		for z in [28,69]:
			if z==69 or id==21:
				building(x,z,15,13,1+(int(x)+id)%2,id+int(x),false)
				box(x,3.69,z+7,16,.22,2.39,Color("416d61"))
			tree(x-9,z+9,1.17,id+int(z))
			tree(x+4,z-11,1.42,id+int(x))
	box(50,.019,46,72,.019,5,Color("be9a61"))
	for j in 12:blob(15+j*6,.52,87,2,.91,1.219,LIME,6)

func overpass():
	ordinary(6)
	local(0,0)
	box(50,8.72,0,100,.77,11,Color("9b9a92"))
	for z in [-5.19,5.19]:
		box(50,9.52,z,100,.94,.34,SILVER)
		for j in 12:box(j*8.33+4.165,9.64,z,8.32,.124,.39,GOLD if j%2==0 else STEEL)
	for x in [22,51,78]:
		box(x,3.95,0,1.2,7.91,1.19,SILVER,true)
		box(x,7.93,0,1.8,1.14,10,SILVER)
	for z in [-2.4,2.4]:box(50,9.231,z,100,.3,.23,STEEL)
