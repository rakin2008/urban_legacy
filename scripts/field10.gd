extends RefCounted
var hazards:=[]
var route:=[]
var objects:=[]
var troops:=[]
var phase:=0
var cargo
var buddy
var warning:=0.
const TASKS=["BRIEFING","SUPPLIES","RADIO","PATIENT","MEDIC","REPORT"]
const LINES=["ক্যাম্পে বন্যার খবর এসেছে। গুদাম থেকে ওষুধ নাও।","ওষুধ পেয়েছ। এখন রেডিও পোস্টে আলিফের সঙ্গে দেখা করো।","আলিফ সঙ্গে আছে। আহত স্বেচ্ছাসেবককে খুঁজে বের করো।","স্বেচ্ছাসেবককে নিয়ে চিকিৎসা শিবিরে ফেরো।","চিকিৎসা শেষ। ক্যাম্পে গিয়ে রিপোর্ট দাও।","উদ্ধার শেষ। ক্যাম্পের সবাই নিরাপদ।"]
func box(t,p:Vector3,sz:Vector3,c:String,parent=null):
	return t.g.life.block(t.land if parent==null else parent,p,sz,c)
func place(t,x:float,z:float)->Vector3:return t.land.point(x,z)
func start(t):
	hazards.clear()
	objects.clear()
	route.clear()
	troops.clear()
	phase=0
	cargo=null
	buddy=null
	warning=0.
	if t.region==3:return
	if t.region<3:
		for j in 3:
			var z:float=-41-j*28 if t.region==0 else -12-j*34
			var p:=place(t,t.land.path_x(z)+(4.1 if j%2==0 else -4.1),z)
			var animal:=Node3D.new()
			t.land.add_child(animal)
			animal.position=p
			for i in 14:
				var piece:=MeshInstance3D.new()
				var skin:=SphereMesh.new()
				skin.radial_segments=8
				skin.rings=4
				skin.radius=.095 if i==0 else .075*(1.-pow(i/14.,3.))
				skin.height=skin.radius*1.6
				piece.mesh=skin
				piece.scale.z=1.75
				var mat:=StandardMaterial3D.new()
				mat.albedo_color=Color("382e20") if i%3 else Color("b39143")
				piece.material_override=mat
				animal.add_child(piece)
			hazards.append([animal,p])
		return
	for pt in [Vector2(0,16),Vector2(-7,2),Vector2(8,-16),Vector2(-5,-43),Vector2(-8,-10),Vector2(0,16)]:
		route.append(place(t,pt.x,pt.y))
	for i in [0,2,3,4]:
		var actor=t.actor([15,1,1,16,20][i],route[i])
		actor.badge(["Duty officer","","ALIF","Volunteer","Medic"][i])
		actor.lying=i==3
		actor.rotation.y=PI
		troops.append(actor)
	for i in [1,2,4]:
		var p:Vector3=route[i]+Vector3(0,0,-2.65)
		var c:="ecebcd" if i==4 else "585d42"
		for s in [-1,1]:
			var roof=box(t,p+Vector3(1.25*s,2.52,0),Vector3(2.84,.09,4.6),c)
			roof.rotation.z=-.35*s
			box(t,p+Vector3(2.53*s,1.06,0),Vector3(.09,2.13,4.5),c)
		box(t,p+Vector3(0,1.1,-2.19),Vector3(5.,2.2,.09),c)
		if i==4:
			for size in [Vector3(.24,1.32,.08),Vector3(1.26,.24,.09)]:box(t,p+Vector3(0,1.43,-2.08),size,"ba332c")
		for n in 3:box(t,p+Vector3(n*.81-1,.34,-.41),Vector3(.75,.67,.69),"98673d")
	var antenna:Vector3=route[2]+Vector3.RIGHT*3
	for j in 3:box(t,antenna+Vector3(.25*j,4.1,0),Vector3(.09,8.2-j,.1),"575961")
	for i in 2:
		var p:=place(t,7 if i==0 else -9,9 if i==0 else -25)
		var truck=t.g.city.model(t.land,"truck",p)
		truck.material_override=t.g.city.coat
		truck.rotation.y=.11
	tracked(t,place(t,-6,11))
	for s in [-1.,1.]:
		for j in 17:
			var p:=place(t,16.*s,25.-j*4.)
			box(t,p+Vector3.UP*1.2,Vector3(.15,2.5,.15),"444838")
			for y in [.54,1.8,2.3]:box(t,p+Vector3(0,y,-2),Vector3(.045,.05,4.),"666453")
	t.say("বন্যার পর উদ্ধার অভিযান • অফিসারের সঙ্গে কথা বলো")
func tracked(t,p:Vector3):
	var root:=Node3D.new()
	t.land.add_child(root)
	root.position=p
	root.rotation.y=-.55
	var l=t.land
	l.art.begin(Mesh.PRIMITIVE_TRIANGLES)
	for s in [-1.,1.]:
		for j in 7:
			var a:=Vector3(1.12*s,.52,-2.25+j*.75)
			l.rod(a,a+Vector3(.39*s,0,0),.44,Color("242923"))
			l.rod(a,a+Vector3(.42*s,0,0),.31,Color("66684d"))
			l.rod(a,a+Vector3(.47*s,0,0),.14,Color("353e32"))
		for j in 24:
			for y in [.094,.93]:
				box(t,Vector3(1.32*s,y,-2.54+.22*j),Vector3(.53,.11,.185),"2b2e28",root)
		var c:=Color("656e45")
		l.quad(Vector3(1.43*s,.59,2.58),Vector3(1.43*s,.59,-2.79),Vector3(1.18*s,1.55,-1.85),Vector3(1.18*s,1.55,2.14),c)
	box(t,Vector3(0,1.01,0),Vector3(2.41,.98,4.88),"5e654b",root)
	l.rod(Vector3(0,1.42,0),Vector3(0,2.13,0),1.25,Color("525d3b"),.95)
	l.rod(Vector3(0,2.08,0),Vector3(0,2.33,0),.58,Color("414833"))
	l.rod(Vector3(0,1.89,-.62),Vector3(0,2.19,-4.87),.156,Color("404830"),.097)
	l.finish_mesh(root)
func tick(t,dt:float)->bool:
	warning-=dt
	for pair in hazards:
		var a=pair[0]
		var p:Vector3=pair[1]
		a.position=t.land.point(p.x+sin(t.elapsed*.65)*.81,p.z+cos(t.elapsed*.6)*.72)
		for i in 14:
			var x:=.23*sin(i*.83+t.elapsed*4.)
			var z:=i*.111
			a.get_child(i).position=Vector3(x,t.land.ground(a.position.x+x,a.position.z+z)-a.position.y+.081,z)
		var d:float=t.hero.position.distance_to(a.position)
		if d<.84:
			var g=t.g
			t.close()
			g.player.health=minf(g.player.health,36.)
			g.plus.checkin()
			return true
		if d<3. and warning<0:
			warning=4.
			t.say("সামনে সাপ! চিহ্নিত পথে ফিরে যাও।")
	if t.region!=4:return false
	for i in troops.size():
		var a=troops[i]
		var walk:=0.
		if i in [1,2] and phase>=i+2 and phase<5:
			var pos:Vector3=a.position
			var q:Vector3=t.hero.position+Vector3(-1.3 if i==1 else 1.3,0,1.6)
			a.position=pos.move_toward(q,dt*5.3)
			a.position.y=t.land.ground(a.position.x,a.position.z)
			walk=pos.distance_to(a.position)/dt
			if walk>.1:a.rotation.y=atan2(pos.x-a.position.x,pos.z-a.position.z)
		a.pose(dt,walk)
	return false
func action(t):
	if phase>=6 or t.hero.position.distance_to(route[phase])>3:return
	if phase==1:
		cargo=box(t,Vector3(0,-.12,-.12),Vector3(.26,.27,.36),"d99536",t.hero.rig.wrist)
	if phase==3:troops[2].lying=false
	if phase==4 and cargo:cargo.queue_free()
	if phase==5:
		t.g.services11.earn(80 if t.g.plus.val("rescue") else 420)
		t.g.plus.put("rescue",true)
		t.g.save()
	t.say(LINES[phase])
	t.g.sound.say("",LINES[phase],1)
	phase+=1
func draw(t,h):
	if phase>=6:return
	var q:Vector3=route[phase]
	t.beacon(h,q,TASKS[phase],h.SUN)
	var offset:Vector3=(q-t.hero.position).rotated(Vector3.UP,-t.yaw)
	var direction:=Vector2(offset.x,offset.z).normalized()
	var c:=Vector2(h.C.x,127)
	h.draw_circle(c,36,h.NIGHT)
	h.draw_line(c,c+direction*24,h.SUN,4)
	h.draw_circle(c+direction*23,5,h.SUN)
	if offset.length()<3.:h.btn("rescue10",TASKS[phase],h.W-237,h.H-132,198,72,true)
