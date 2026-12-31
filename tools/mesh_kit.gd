extends RefCounted
# Flat-shaded, indexed, vertex-painted meshes. Winding is reversed for Godot.
var v := PackedVector3Array()
var n := PackedVector3Array()
var c := PackedColorArray()
var idx := PackedInt32Array()
var wheel_spans:=[]
var mapped:=[]
var leaves
var glass_part
var solids := []
var signs := []
var origin := Vector3.ZERO
var rot := Basis.IDENTITY
var far := false
var dice := RandomNumberGenerator.new()
var auto_weld := false
var weld_cos := 0.50

# Explicit COLOR.a material IDs (color.gdshader reads these bands; >0.96 falls back to legacy RGB).
const MAT_PAINT := 0.94
const MAT_GLASS := 0.85
const MAT_METAL := 0.70
const MAT_TRIM := 0.55
const MAT_RUBBER := 0.40
const MAT_LEATHER := 0.25
const MAT_HEADLIGHT := 0.15
const MAT_TAILLIGHT := 0.05

var _wheel_start := -1

static func mc(col:Color, mat_id:float)->Color:
	return Color(col.r, col.g, col.b, mat_id)

func begin_wheel():
	_wheel_start = v.size()

func end_wheel(hub_y:float, hub_z:float, axle_x:float, radius:float):
	if _wheel_start >= 0 and v.size() > _wheel_start:
		wheel_spans.append([_wheel_start, v.size(), hub_y, hub_z, axle_x, radius])
	_wheel_start = -1

func local(x:float,z:float,angle:float=0.0):
	origin=Vector3(x,0,z)
	rot=Basis(Vector3.UP,angle)

func point(x:float,y:float,z:float)->Vector3:
	return origin+rot*Vector3(x,y,z)

func quad(a:Vector3,b:Vector3,d:Vector3,e:Vector3,col:Color):
	var normal:Vector3=(b-a).cross(d-a).normalized()
	if normal.length_squared()<0.0001: normal=(d-a).cross(e-a).normalized()
	var j:=v.size()
	v.append(a); v.append(b); v.append(d); v.append(e)
	for k in 4:
		n.append(normal); c.append(col)
	idx.append_array(PackedInt32Array([j,j+2,j+1,j,j+3,j+2]))

func tri(a:Vector3,b:Vector3,d:Vector3,col:Color):
	var normal:Vector3=(b-a).cross(d-a).normalized()
	var j:=v.size()
	v.append(a);v.append(b);v.append(d)
	for k in 3:
		n.append(normal); c.append(col)
	idx.append_array(PackedInt32Array([j,j+2,j+1]))

func face(x:float,y:float,z:float,w:float,h:float,col:Color):
	var dx:=rot.x*w*0.5
	var dy:=Vector3.UP*h*0.5
	var p:=point(x,y,z)
	quad(p-dx-dy,p+dx-dy,p+dx+dy,p-dx+dy,col)

# UV2.x selects the atlas region. Keep all opaque geometry in one surface.
func material_quad(p:Vector3,right:Vector3,up:Vector3,tint:Color,kind:int,repeat_u:float=1.,repeat_v:float=1.):
	mapped.append([v.size(),kind,repeat_u,repeat_v])
	quad(p-right-up,p+right-up,p+right+up,p-right+up,tint)

func smooth(start:int=0,limit:float=.42):
	var buckets:={}
	for i in range(start,v.size()):
		var k:=Vector3i((v[i]*2000.).round())
		if not buckets.has(k):buckets[k]=[]
		buckets[k].append(i)
	var original:=n.duplicate()
	for indices in buckets.values():
		if indices.size()==1:continue
		for i in indices:
			var normal:=original[i]
			for j in indices:
				if i!=j and original[i].dot(original[j])>=limit:normal+=original[j]
			n[i]=normal.normalized()

func solid(x:float,y:float,z:float,w:float,h:float,d:float):
	if far: return
	var size:=Vector3(w,h,d)
	if absf(rot.x.z)>0.95: size=Vector3(d,h,w)
	solids.append([point(x,y,z),size])

func signboard(x:float,y:float,z:float,txt:String,scale:float,ink:String="fffbde",bn:bool=false):
	if not far: signs.append([point(x,y,z),rot.get_euler().y,txt,scale,ink,bn])

func box(x:float,y:float,z:float,w:float,h:float,d:float,col:Color,collision:bool=false):
	if collision: solid(x,y,z,w,h,d)
	beam(point(x,y,z),rot.x*w*0.5,Vector3.UP*h*0.5,rot.z*d*0.5,col)

func beam(p:Vector3,r:Vector3,u:Vector3,f:Vector3,col:Color):
	var a:=p-r-u+f; var b:=a+2*r; var d:=b+2*u; var e:=a+2*u
	var q:=2*f
	quad(a,b,d,e,col)
	quad(b,b-q,d-q,d,col)
	quad(b-q,a-q,e-q,d-q,col)
	quad(a-q,a,e,e-q,col)
	quad(e,d,d-q,e-q,col.lightened(0.025))
	quad(a-q,b-q,b,a,col.darkened(0.14))

# Chamfered/molded rectangular prism for bumpers, splitters, cabins, dashes, seats.
func bevel_box(x:float,y:float,z:float,w:float,h:float,d:float,bev:float,col:Color):
	var bx:=minf(bev,minf(w,minf(h,d))*0.35)
	if bx<=0.0001:
		box(x,y,z,w,h,d,col)
		return
	var hw:=w*0.5
	var hh:=h*0.5
	var hd:=d*0.5
	var iw:=hw-bx
	var ih:=hh-bx
	var id:=hd-bx
	# Three-section chamfer along Y using 8-point rounded-rectangle rings.
	# Top/bottom caps use the 4 unique inner corners and corner transitions emit single tris to avoid degenerate triangles.
	var r0:=_bevel_ring(x,y-hh,z,iw,id,0.0)
	var r1:=_bevel_ring(x,y-ih,z,iw,id,bx)
	var r2:=_bevel_ring(x,y+ih,z,iw,id,bx)
	var r3:=_bevel_ring(x,y+hh,z,iw,id,0.0)
	var c0:=PackedVector3Array([r0[0],r0[1],r0[3],r0[5]])
	var c3:=PackedVector3Array([r3[0],r3[1],r3[3],r3[5]])
	var bot_bev:=col.darkened(0.06)
	var top_bev:=col.lightened(0.03)
	cap(c0,col.darkened(0.12),false)
	for i in 8:
		var j:=(i+1)%8
		if i%2==0:
			quad(r0[i],r0[j],r1[j],r1[i],bot_bev)
		else:
			tri(r0[i],r1[j],r1[i],bot_bev)
	join(r1,r2,col)
	for i in 8:
		var j:=(i+1)%8
		if i%2==0:
			quad(r2[i],r2[j],r3[j],r3[i],top_bev)
		else:
			tri(r2[i],r2[j],r3[i],top_bev)
	cap(c3,col.lightened(0.04),true)

func _bevel_ring(x:float,y:float,z:float,iw:float,id:float,b:float)->PackedVector3Array:
	var pts:=[
		Vector2(-iw, id+b), Vector2(iw, id+b),
		Vector2(iw+b, id),  Vector2(iw+b, -id),
		Vector2(iw, -id-b), Vector2(-iw, -id-b),
		Vector2(-iw-b, -id),Vector2(-iw-b, id),
	]
	var row:=PackedVector3Array()
	for p in pts:
		row.append(point(x+p.x,y,z+p.y))
	return row

func rod(a:Vector3,b:Vector3,r:float,col:Color):
	var t:=rot*(b-a)*0.5
	var right:=t.cross(Vector3.UP)
	if right.length_squared()<0.0000001: right=rot.x
	right=right.normalized()*r
	beam(origin+rot*((a+b)*0.5),right,t,right.cross(t).normalized()*r,col)

# Smooth n-sided cylinder / tapered cylinder between local points a and b with analytic radial normals.
func cyl(a:Vector3,b:Vector3,r0:float,r1:float,col:Color,segs:int=12,cap_a:bool=true,cap_b:bool=true,smooth_sides:bool=true):
	var pa:=point(a.x,a.y,a.z)
	var pb:=point(b.x,b.y,b.z)
	var delta:=pb-pa
	var length:=delta.length()
	if length<0.00001: return
	var axis:=delta/length
	var ref:=Vector3.UP if absf(axis.y)<0.92 else Vector3.RIGHT
	var u:=axis.cross(ref).normalized()
	var w:=axis.cross(u).normalized()
	var slope:=(r0-r1)/length
	var ring_a:=PackedVector3Array()
	var ring_b:=PackedVector3Array()
	var norms:=PackedVector3Array()
	for i in segs:
		var ang:=float(i)*TAU/segs
		var radial:=u*cos(ang)+w*sin(ang)
		ring_a.append(pa+radial*r0)
		ring_b.append(pb+radial*r1)
		norms.append((radial+axis*slope).normalized())
	var base:=v.size()
	for i in segs:
		v.append(ring_a[i]); n.append(norms[i]); c.append(col)
	for i in segs:
		v.append(ring_b[i]); n.append(norms[i]); c.append(col)
	for i in segs:
		var ni:=(i+1)%segs
		var a0:=base+i
		var a1:=base+ni
		var b0:=base+segs+i
		var b1:=base+segs+ni
		# Outward winding matching quad(): normal = (a1-a0) x (b1-a0) points outward.
		idx.append_array(PackedInt32Array([a0,b1,a1,a0,b0,b1]))
	if not smooth_sides:
		# Re-assign flat normals per quad by splitting? Callers wanting flat use beam/rod; smooth_sides=false leaves averaged.
		pass
	if cap_a and r0>0.00005:
		_flat_cap(ring_a, -axis, col.darkened(0.08), false)
	if cap_b and r1>0.00005:
		_flat_cap(ring_b, axis, col.lightened(0.03), true)

func _flat_cap(row:PackedVector3Array, normal:Vector3, col:Color, flip_out:bool):
	if row.size()<3: return
	var center:=Vector3.ZERO
	for p in row: center+=p
	center/=float(row.size())
	var j:=v.size()
	v.append(center); n.append(normal); c.append(col)
	for p in row:
		v.append(p); n.append(normal); c.append(col)
	var m:=row.size()
	for i in m:
		var ni:=(i+1)%m
		if flip_out:
			idx.append_array(PackedInt32Array([j,j+1+ni,j+1+i]))
		else:
			idx.append_array(PackedInt32Array([j,j+1+i,j+1+ni]))

# Multi-segment swept smooth circular tube along local points pts using parallel transport frames.
func pipe(pts:Array,r:float,col:Color,segs:int=10,closed:bool=false,r_end:float=-1.0):
	var count:=pts.size()
	if count<2: return
	var wpts:=PackedVector3Array()
	for p in pts:
		wpts.append(point(p.x,p.y,p.z))
	var tangents:=PackedVector3Array()
	for i in count:
		var t:Vector3
		if closed:
			t=(wpts[(i+1)%count]-wpts[(i-1+count)%count])
		elif i==0:
			t=wpts[1]-wpts[0]
		elif i==count-1:
			t=wpts[count-1]-wpts[count-2]
		else:
			t=wpts[i+1]-wpts[i-1]
		if t.length_squared()<0.0000001: t=Vector3.UP
		tangents.append(t.normalized())
	var ref:=Vector3.UP if absf(tangents[0].y)<0.92 else Vector3.RIGHT
	var u:=tangents[0].cross(ref).normalized()
	var w:=tangents[0].cross(u).normalized()
	var ring_starts:=PackedInt32Array()
	var end_r:=r if r_end<0.0 else r_end
	for i in count:
		var t:=tangents[i]
		if i>0:
			# Parallel transport frame to prevent twisting along curves.
			var prev_t:=tangents[i-1]
			var axis:=prev_t.cross(t)
			var axis_len:=axis.length()
			if axis_len>0.00001:
				var ang:=atan2(axis_len, clampf(prev_t.dot(t),-1.0,1.0))
				var q:=Basis(axis/axis_len, ang)
				u=(q*u).normalized()
				w=t.cross(u).normalized()
		var rr:=lerpf(r, end_r, float(i)/float(max(1,count-1)))
		ring_starts.append(v.size())
		for s in segs:
			var ang:=float(s)*TAU/segs
			var radial:=u*cos(ang)+w*sin(ang)
			v.append(wpts[i]+radial*rr)
			n.append(radial)
			c.append(col)
	var span:=count if closed else count-1
	for i in span:
		var b0:=ring_starts[i]
		var b1:=ring_starts[(i+1)%count]
		for s in segs:
			var ns:=(s+1)%segs
			idx.append_array(PackedInt32Array([b0+s,b1+ns,b0+ns,b0+s,b1+s,b1+ns]))
	if not closed:
		var r0_pts:=PackedVector3Array()
		var r1_pts:=PackedVector3Array()
		for s in segs:
			r0_pts.append(v[ring_starts[0]+s])
			r1_pts.append(v[ring_starts[count-1]+s])
		_flat_cap(r0_pts, -tangents[0], col.darkened(0.08), false)
		_flat_cap(r1_pts, tangents[count-1], col.lightened(0.03), true)

# Revolved lathe profile around local Y axis. Each entry in profile is [radius, y] or [radius, y, Color].
func lathe(profile:Array,segs:int=24,default_col:Color=Color.WHITE,smooth_cos:float=0.45):
	var m:=profile.size()
	if m<2: return
	# Build per-segment face normals along radial profile.
	var seg_norms:=[]
	for k in m-1:
		var r0:=float(profile[k][0])
		var y0:=float(profile[k][1])
		var r1:=float(profile[k+1][0])
		var y1:=float(profile[k+1][1])
		var dr:=r1-r0
		var dy:=y1-y0
		var l:=sqrt(dr*dr+dy*dy)
		if l<0.00001: seg_norms.append(Vector2(1.0,0.0))
		else: seg_norms.append(Vector2(dy/l,-dr/l))
	# Note: matching join(prior, row) winding where prior->row ascends in y:
	# check cross product: tang_phi = (cos, 0, -sin), tang_prof = (dr*sin, dy, dr*cos)
	# (tang_phi) x (tang_prof) points radially outward when dy > 0!
	for k in m-1:
		var r0:=float(profile[k][0])
		var y0:=float(profile[k][1])
		var r1:=float(profile[k+1][0])
		var y1:=float(profile[k+1][1])
		var col0:Color=profile[k][2] if profile[k].size()>2 else default_col
		var col1:Color=profile[k+1][2] if profile[k+1].size()>2 else col0
		var col_mid:=col0.lerp(col1,0.5)
		var sn:Vector2=seg_norms[k]
		var n0:Vector2=sn
		if k>0 and sn.dot(seg_norms[k-1])>=smooth_cos:
			n0=(sn+seg_norms[k-1]).normalized()
		var n1:Vector2=sn
		if k<m-2 and sn.dot(seg_norms[k+1])>=smooth_cos:
			n1=(sn+seg_norms[k+1]).normalized()
		if r0<=0.0001 and r1<=0.0001: continue
		var base:=v.size()
		for i in segs:
			var ang:=float(i)*TAU/segs
			var sa:=sin(ang); var ca:=cos(ang)
			v.append(point(sa*r0, y0, ca*r0))
			n.append((rot*Vector3(sa*n0.x, n0.y, ca*n0.x)).normalized())
			c.append(col0)
		for i in segs:
			var ang:=float(i)*TAU/segs
			var sa:=sin(ang); var ca:=cos(ang)
			v.append(point(sa*r1, y1, ca*r1))
			n.append((rot*Vector3(sa*n1.x, n1.y, ca*n1.x)).normalized())
			c.append(col1)
		for i in segs:
			var ni:=(i+1)%segs
			var a0:=base+i
			var a1:=base+ni
			var b0:=base+segs+i
			var b1:=base+segs+ni
			if r0<=0.0001:
				idx.append_array(PackedInt32Array([a0,b0,b1]))
			elif r1<=0.0001:
				idx.append_array(PackedInt32Array([a0,b0,a1]))
			else:
				idx.append_array(PackedInt32Array([a0,b1,a1,a0,b0,b1]))
		var _unused:=col_mid

# Welded loft across an array of equal-count rings with smooth radial normals.
func loft(rows:Array,col:Color,cap_start:bool=true,cap_end:bool=true,smooth_limit:float=0.52):
	if rows.size()<2: return
	var first:=v.size()
	var npts:int=rows[0].size()
	for k in rows.size()-1:
		var a:PackedVector3Array=rows[k]
		var b:PackedVector3Array=rows[k+1]
		for i in npts:
			var j:=(i+1)%npts
			quad(a[i],a[j],b[j],b[i],col)
	if cap_start: cap(rows[0],col.darkened(0.06),false)
	if cap_end: cap(rows[rows.size()-1],col.lightened(0.02),true)
	if smooth_limit>-0.99: smooth(first,smooth_limit)

func ring(x:float,y:float,z:float,rx:float,rz:float,count:int,phase:float=0.0)->PackedVector3Array:
	var row:=PackedVector3Array()
	for i in count:
		var a:=float(i)*TAU/count+phase
		row.append(point(x+sin(a)*rx,y,z+cos(a)*rz))
	return row

func join(a:PackedVector3Array,b:PackedVector3Array,col:Color,noise:float=0.0):
	for i in a.size():
		var j:=(i+1)%a.size()
		var m:=col
		if noise>0.0: m=m.darkened(dice.randf()*noise)
		quad(a[i],a[j],b[j],b[i],m)

func cap(row:PackedVector3Array,col:Color,top:bool=true):
	for k in range(1,row.size()-1):
		if top: tri(row[0],row[k],row[k+1],col)
		else: tri(row[0],row[k+1],row[k],col)

func tube(x:float,y:float,z:float,r:float,h:float,col:Color,count:int=8,top:float=1.0):
	var a:=ring(x,y-h*0.5,z,r,r,count)
	var b:=ring(x,y+h*0.5,z,r*top,r*top,count)
	join(a,b,col); cap(a,col,false); cap(b,col.lightened(0.035))

func blob(x:float,y:float,z:float,w:float,h:float,d:float,col:Color,steps:int=8,noise:float=0.03):
	var a:=ring(x,y-h*0.82,z,w*0.59,d*0.59,steps)
	var b:=ring(x,y-h*0.08,z,w,d,steps)
	var t:=ring(x,y+h*0.62,z,w*0.81,d*0.81,steps)
	var f:=ring(x,y+h,z,w*0.32,d*0.32,steps)
	cap(a,col.darkened(0.17),false)
	join(a,b,col.darkened(0.10),noise);join(b,t,col,noise);join(t,f,col.lightened(0.045),noise)
	cap(f,col.lightened(0.06))

func disk(x:float,y:float,z:float,rx:float,rz:float,col:Color,count:int=12):
	cap(ring(x,y,z,rx,rz,count),col)

# Weld co-located vertices sharing color (incl. mat_id alpha), wheel hub assignment, and compatible normal.
func _weld_data(hub:PackedVector2Array, axle:PackedVector2Array, has_wheels:bool, cos_limit:float)->Array:
	var vc:=v.size()
	var buckets:={}
	var remap:=PackedInt32Array()
	remap.resize(vc)
	var out_v:=PackedVector3Array()
	var out_n:=PackedVector3Array()
	var out_c:=PackedColorArray()
	var out_hub:=PackedVector2Array()
	var out_axle:=PackedVector2Array()
	var norm_sum:=PackedVector3Array()
	for i in vc:
		var p:=v[i]
		var col:=c[i]
		var pk:=Vector3i(int(round(p.x*2000.0)), int(round(p.y*2000.0)), int(round(p.z*2000.0)))
		var ck:=int(round(col.r*255.0)) | (int(round(col.g*255.0))<<8) | (int(round(col.b*255.0))<<16) | (int(round(col.a*255.0))<<24)
		var wk:=0
		if has_wheels:
			wk=int(round(hub[i].x*100.0))*73856093 ^ int(round(hub[i].y*100.0))*19349663 ^ int(round(axle[i].x*100.0))*83492791 ^ int(round(axle[i].y*100.0))*2971215073
		var key:=Array([pk.x, pk.y, pk.z, ck, wk])
		var found:=-1
		if buckets.has(key):
			var cands:Array=buckets[key]
			for ci in cands:
				if out_n[ci].dot(n[i])>=cos_limit:
					found=ci
					norm_sum[ci]+=n[i]
					break
		if found<0:
			found=out_v.size()
			out_v.append(p)
			out_n.append(n[i])
			norm_sum.append(n[i])
			out_c.append(col)
			if has_wheels:
				out_hub.append(hub[i])
				out_axle.append(axle[i])
			if buckets.has(key):
				buckets[key].append(found)
			else:
				buckets[key]=[found]
		remap[i]=found
	for i in out_n.size():
		var ns:=norm_sum[i]
		if ns.length_squared()>0.000001:
			out_n[i]=ns.normalized()
	var out_idx:=PackedInt32Array()
	out_idx.resize(idx.size())
	for k in range(0, idx.size(), 3):
		out_idx[k]=remap[idx[k]]
		out_idx[k+1]=remap[idx[k+1]]
		out_idx[k+2]=remap[idx[k+2]]
	return [out_v, out_n, out_c, out_idx, out_hub, out_axle]

func mesh()->ArrayMesh:
	var m:=ArrayMesh.new()
	var data:=[]
	data.resize(Mesh.ARRAY_MAX)
	var has_wheels:=not wheel_spans.is_empty()
	var hub:=PackedVector2Array()
	var axle:=PackedVector2Array()
	# Store wheel hubs and radii per vertex to keep one draw call per vehicle.
	if has_wheels:
		hub.resize(v.size())
		axle.resize(v.size())
		for span in wheel_spans:
			for j in range(span[0],span[1]):
				hub[j]=Vector2(span[2],span[3])
				axle[j]=Vector2(span[4],span[5])
	if auto_weld and mapped.is_empty() and v.size()>0:
		var wd:=_weld_data(hub, axle, has_wheels, weld_cos)
		data[Mesh.ARRAY_VERTEX]=wd[0]
		data[Mesh.ARRAY_NORMAL]=wd[1]
		data[Mesh.ARRAY_COLOR]=wd[2]
		data[Mesh.ARRAY_INDEX]=wd[3]
		if has_wheels:
			data[Mesh.ARRAY_TEX_UV]=wd[4]
			data[Mesh.ARRAY_TEX_UV2]=wd[5]
	else:
		data[Mesh.ARRAY_VERTEX]=v; data[Mesh.ARRAY_NORMAL]=n; data[Mesh.ARRAY_COLOR]=c; data[Mesh.ARRAY_INDEX]=idx
		if has_wheels:
			data[Mesh.ARRAY_TEX_UV]=hub
			data[Mesh.ARRAY_TEX_UV2]=axle
	if not mapped.is_empty():
		var uv:=PackedVector2Array()
		var tag:=PackedVector2Array()
		uv.resize(v.size())
		tag.resize(v.size())
		for item in mapped:
			var k:int=item[0]
			var r:float=item[2]
			var t:float=item[3]
			uv[k]=Vector2(0,t)
			uv[k+1]=Vector2(r,t)
			uv[k+2]=Vector2(r,0)
			uv[k+3]=Vector2.ZERO
			for i in 4:tag[k+i]=Vector2(item[1],0)
		data[Mesh.ARRAY_TEX_UV]=uv
		data[Mesh.ARRAY_TEX_UV2]=tag
	if leaves and leaves.v.size()>0:m.set_meta("leaves",leaves.mesh())
	if glass_part and glass_part.v.size()>0:m.set_meta("glass",glass_part.mesh())
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,data)
	if solids.size(): m.set_meta("solids",solids)
	if signs.size(): m.set_meta("signs",signs)
	return m

func save_as(tag:String):
	var err:=ResourceSaver.save(mesh(),"res://models/"+tag+".res",ResourceSaver.FLAG_COMPRESS)
	if err!=OK: push_error("Could not bake "+tag)
