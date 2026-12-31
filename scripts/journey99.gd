extends RefCounted
const NAMES=["RANGAMATI","CHATTOGRAM","SYLHET","COX'S BAZAR","RELIEF BASE"]
const SUB=["Kaptai lake   /   Hanging bridge & ridge","Hill walk   /   Summit challenge","Tea estates   /   Harvest & hill walk","Sea beach   /   Surf, boat & seafood"]
const NPC=["Farida","Nabil","Salma","Rafi","Maya","Anis"]
var field:=preload("res://scripts/field10.gd").new()
var g
var land
var hero
var cam
var monsoon:=0
var level:=0.
var wind:=0.
var region:=0
var page:=""
var yaw:=0.
var pitch:=.31
var energy:=100.
var elapsed:=0.
var actors:=[]
var homes:=[]
var near:=-1
var info:=""
var remain:=0.
var step:=0
var water_mode:=0
var craft:=[]
var surf:=0.
var wave:=0.
var pick:=0
var haul:=[]
var old_clock:=0.
var old_weather:=0
var alerted:=0.
var rest:=false
var checkpoint:=Vector3.ZERO
var saved_fog:=0.
func open(game):
	g=game
	if g.cases.active() or g.local98.danger():g.toast("আগে চলতি কাজটা শেষ করো");return
	page="map"
	g.switch("journey99")
func say(t:String):
	info=t
	remain=4.2
func key(id:int)->String:return "trip99_%d_%d"%[region,id]
func actor(id:int,p:Vector3):
	var a=g.Human.new()
	land.add_child(a)
	a.setup(g.city,id)
	a.position=p
	return a
func start(i:int):
	region=i
	monsoon=0
	level=0.
	wind=0.
	old_clock=g.clock
	old_weather=g.weather
	saved_fog=g.env.fog_density
	g.clock=16.3
	g.weather=0
	g.lighting()
	g.env.fog_density=.005
	land=preload("res://scripts/land99.gd").new()
	g.add_child(land)
	land.position=Vector3(14800,0,0)
	land.build(i)
	hero=actor(g.player.identity,land.point(0,24))
	hero.change_kit(g.kit)
	var bounce:=OmniLight3D.new()
	bounce.omni_range=5.
	bounce.light_energy=.61
	bounce.light_color=Color("ffedd4")
	hero.add_child(bounce)
	bounce.position=Vector3(0,2.7,1.1)
	checkpoint=hero.position
	cam=Camera3D.new()
	land.add_child(cam)
	cam.current=true
	cam.far=340
	cam.fov=66
	page=""
	elapsed=0.
	yaw=0.
	pitch=.29
	energy=100.
	remain=0.
	surf=0.
	wave=0.
	pick=0
	step=0
	near=-1
	alerted=0.
	water_mode=0
	rest=false
	haul.clear()
	for j in (0 if i==4 else 6):
		var p:Vector2=[Vector2(-5,22),Vector2(3,21),Vector2(-4,16),Vector2(6,17),Vector2(4,26),Vector2(-7,27)][j]
		if i==2 and j in [2,3,4]:p=Vector2(land.path_x(13.-(j-2)*6)+(-4 if j%2 else 4),13.-(j-2)*6)
		if i==3 and j in [3,4]:p=Vector2(7 if j==3 else -8,12)
		var pos:Vector3=land.point(p.x,p.y)
		homes.append(pos)
		var a=actor([20,13,21,16,9,17][j],pos)
		a.badge(NPC[j]+"  /  "+("SHOP" if j==0 else ("TEA" if i==2 else ("FISHER" if i==3 else "GUIDE"))))
		actors.append(a)
	for j in 3:
		var z:=16.-j*6.
		var p:Vector3=land.point(land.path_x(z)+3.52,z)
		haul.append(p)
	if i==3:
		for j in 2:
			var b=land.launch_craft(j==0)
			b.position=Vector3(-4 if j==0 else 4,0,6)
			craft.append(b)
	field.start(self)
	camera()
	tick(.001)
func close():
	if land:
		if alerted>0:g.services11.charge_up_to(90);alerted=0.
		g.clock=old_clock
		g.weather=old_weather
		g.lighting()
		g.env.fog_density=saved_fog
		g.player.camera.current=true
		land.queue_free()
		land=null
		actors.clear()
		homes.clear()
		craft.clear()
		cam=null
		hero=null
	g.switch("play")
	g.save()
func camera():
	var target:Vector3=hero.position+Vector3.UP*(.68 if hero.swimming else 1.27)
	var eye:=target+Vector3(sin(yaw)*cos(pitch),sin(pitch),cos(yaw)*cos(pitch))*(7. if water_mode else 4.6)
	eye.y=maxf(eye.y,land.ground(eye.x,eye.z)+.83)
	cam.position=eye
	cam.look_at(land.position+target)
func look(d:Vector2):
	if page!="":return
	yaw-=d.x*.004*g.sensitivity
	pitch=clampf(pitch+d.y*.003,.02,1.)
func workers(dt:float):
	near=-1
	var best:=3.15
	for j in actors.size():
		var a=actors[j]
		var t:=elapsed+j
		var q:Vector3=homes[j]
		var scared:bool=alerted>0 and g.inventory.get(key(j),0)==-1
		if scared:q.x+=7.
		elif j>0:
			q.x+=sin(t*.66)*(1.1 if region==2 else 1.9)
			q.z+=cos(t*.63)*.65
		if level>.01 and level>homes[j].y+.3:
			q=land.point(j*1.4-3.5,34. if region==3 else (-43. if region==0 else 4.))
			a.position=a.position.move_toward(q,dt*3.5)
			a.position.y=maxf(level-1.1,land.ground(a.position.x,a.position.z))
			a.swimming=a.position.y<level-.75
			a.pose(dt,3.5)
			continue
		a.swimming=false
		var dist:float=hero.position.distance_to(a.position)
		if dist<best:
			near=j
			best=dist
		var work:bool=(j==0 or sin(t*1.1)>.14) and not scared and a.position.distance_to(homes[j])<3.
		var walk:=0.
		if dist<2.4 and not scared and work:
			a.rotation.y=atan2(a.position.x-hero.position.x,a.position.z-hero.position.z)
			a.speaking=remain>0
		elif not work:
			var prev:Vector3=a.position
			a.position=prev.move_toward(q,(4. if scared else 1.1)*dt)
			a.position.y=land.ground(a.position.x,a.position.z)
			walk=prev.distance_to(a.position)/dt
			if walk>.05:a.rotation.y=atan2(prev.x-a.position.x,prev.z-a.position.z)
		else:
			a.rotation.y=PI if j==0 else sin(t*.52)
			a.speaking=false
			a.punch=.17 if sin(t*5.)>.6 else 0.
		a.pose(dt,walk,work and j>0 and region==2)
func tick(dt:float):
	if page!="" or not land:return
	elapsed+=dt
	wind=sin(elapsed*2.4)*1.22 if monsoon else 0.
	level=move_toward(level,([3.4,7.,7.,2.65,4.5][region] if monsoon==2 else 0.),dt*.83)
	land.water.visible=region in [0,3] or level>.01
	land.water.position.y=level
	for j in craft.size():
		if j+1!=water_mode:craft[j].position.y=level
	if monsoon:
		g.sun.light_energy=1.47 if fmod(elapsed,9.4)<.14 else .24
	var day_j:=clampf(smoothstep(5.22,7.22,g.clock)*(1.-smoothstep(17.56,19.18,g.clock)),0.0,1.0)
	var sunset_j:=maxf(smoothstep(15.33,17.85,g.clock)*(1.-smoothstep(17.83,19.16,g.clock)),smoothstep(5.2,6.1,g.clock)*(1.-smoothstep(6.6,8.,g.clock)))
	var wet_j:=1.0 if monsoon>0 else 0.0
	var cloud_j:float=[0.04,0.75,1.0][clampi(monsoon,0,2)]
	var sdir_j:Vector3=g.sun.basis.z.normalized() if g.sun!=null else Vector3(-0.44,0.41,-0.80)
	if land.ridge_mat:
		land.ridge_mat.set_shader_parameter("sun_dir",sdir_j)
		land.ridge_mat.set_shader_parameter("sunset",sunset_j)
		land.ridge_mat.set_shader_parameter("night",1.0-day_j)
		land.ridge_mat.set_shader_parameter("wet",wet_j)
		land.ridge_mat.set_shader_parameter("cloud",cloud_j)
	if land.water_mat:
		land.water_mat.set_shader_parameter("sun_dir",sdir_j)
		land.water_mat.set_shader_parameter("sunset",sunset_j)
		land.water_mat.set_shader_parameter("night",1.0-day_j)
		land.water_mat.set_shader_parameter("cloud",cloud_j)
	for lm in land.leaf_materials:
		lm.set_shader_parameter("storm",1.0 if monsoon>0 else 0.0)
		lm.set_shader_parameter("sun_dir",sdir_j)
		lm.set_shader_parameter("daylight",day_j)
		lm.set_shader_parameter("sunset",sunset_j)
		lm.set_shader_parameter("wet",wet_j)
	remain-=dt
	if alerted>0:
		alerted-=dt
		if alerted<=0:
			g.services11.charge_up_to(90)
			say("অভিযোগের পর পুলিশ ৯০ টাকা জরিমানা করেছে।")
			g.save()
	var d:Vector2=g.hud.axis().rotated(-yaw)
	var p:Vector3=hero.position
	var speed:float=[4.55,6.2,8.8][water_mode]
	if rest or energy<=0:speed=0.
	if energy<=0:rest=true
	if rest and energy>=99.:rest=false
	var q:=p+Vector3(d.x,0,d.y)*speed*dt
	if monsoon and not rest and (region!=0 or q.z>13 or q.z< -33):q.x+=wind*dt*.52
	q.x=clampf(q.x,-81.,81.)
	q.z=clampf(q.z,-126.,35.)
	if region==0 and q.z<12 and q.z> -32:
		if absf(p.x)>1.59:q.z=12. if p.z>=12 else -32.
		else:q.x=clampf(q.x,-1.37,1.37)
	if region==4:
		q.x=clampf(q.x,-15.7,15.7)
		q.z=clampf(q.z,-53.,29.)
		for center in [Vector2(-6,11),Vector2(7,9),Vector2(-9,-25)]:
			if absf(q.x-center.x)<1.9 and absf(q.z-center.y)<3.2:q=p
	if absf(q.x+5.)<2.2 and absf(q.z-22.)<1.55:q=p
	var old:float=land.ground(p.x,p.z)
	var floor_y:float=land.ground(q.x,q.z)
	var slope:float=(floor_y-old)/maxf(.001,Vector2(p.x-q.x,p.z-q.z).length())
	if slope>1.22 or (region!=3 and floor_y<.3):
		q=p
		floor_y=old
	elif slope>.12:
		q=p.lerp(q,1./(1.+slope*1.9))
		floor_y=land.ground(q.x,q.z)
	energy=clampf(energy+((21.*dt if rest or d.length()<.05 else 0.)-maxf(0,floor_y-old)*2.9),0.,100.)
	if water_mode>0 and floor_y>level-.24:water_mode=0
	hero.swimming=(region==3 or level>.01) and floor_y<level-1.26 and water_mode==0
	hero.seated=water_mode==2
	q.y=maxf(floor_y,level-1.22) if region==3 or level>.01 else floor_y
	var bob:=level+.1*sin(q.z*1.14-elapsed*2.3)
	if water_mode:
		var b=craft[water_mode-1]
		b.position=Vector3(q.x,bob,q.z)
		b.rotation.y=hero.rotation.y
		b.rotation.z=.052*sin(elapsed*3.)
		q.y=bob+(.13 if water_mode==1 else .45)
		if water_mode==1:
			wave+=dt
			if wave>=2.5:
				wave=0.
				if absf(d.x)>.45:
					surf+=1.
					if int(surf)%3==0:g.services11.earn(45);say("তিনটি ঢেউ পার • ৪৫ টাকা পুরস্কার")
				else:say("ঢেউ এলে আড়াআড়ি চলো")
	if d.length()>.06:hero.rotation.y=lerp_angle(hero.rotation.y,atan2(-d.x,-d.y),minf(1.,dt*10.))
	hero.position=q
	hero.pose(dt,0. if water_mode else Vector2(q.x-p.x,q.z-p.z).length()/dt,rest or water_mode==1)
	if step<land.trail.size() and q.distance_to(land.trail[step])<3.6:
		checkpoint=land.trail[step]
		step+=1
		if step==land.trail.size():
			var flag:="summit99_"+str(region)
			if not g.inventory.has(flag):
				g.services11.earn(180)
				g.services11.store(flag,true)
				g.save()
				say("চূড়ায় পৌঁছেছ! ১৮০ টাকা পুরস্কার")
			else:say("আবার চূড়ায় পৌঁছেছ!")
	if field.tick(self,dt):return
	workers(dt)
	camera()
func back():
	if page=="shop":page=""
	else:close()
func command(k:String):
	if k=="close" or k=="back99":back();return
	if page=="map":
		if k.begins_with("go99_"):start(int(k.get_slice("_",1)))
		return
	if page=="shop":
		if k.begins_with("buy99_"):
			var j:=int(k.get_slice("_",1))
			var price:int=[25,60,90,120][j]
			if g.coins<price:say("টাকা কম আছে")
			else:
				g.services11.spend(price)
				energy=100.
				g.player.health=minf(100.,g.player.health+10.+j*4)
				hero.eat=2.4
				g.services11.remember(key(0),g.services11.recall(key(0))+1)
				g.save()
				say("খাবার খেয়েছ • শক্তি ফিরে এসেছে")
			page=""
		return
	match k:
		"rescue10":field.action(self)
		"storm99":
			monsoon=(monsoon+1)%3
			for mat in land.leaf_materials:mat.set_shader_parameter("storm",float(monsoon>0))
			g.weather=2 if monsoon else 0
			g.lighting()
			g.env.fog_density=.014 if monsoon else .005
			say(["আকাশ পরিষ্কার হচ্ছে","ঝড় শুরু হয়েছে • বাতাসের দিকে খেয়াল রাখো","বন্যা • উঁচু জায়গায় যেতে SHELTER চাপো"][monsoon])
		"shelter99":
			hero.position=land.point(0,35. if region==3 else (-46. if region==0 else 4.))
			water_mode=0
			rest=false
			yaw=0.
			camera()
		"rest99":rest=not rest
		"reset99":
			hero.position=checkpoint
			yaw=0.
			water_mode=0
			camera()
		"talk99":
			if near<0:return
			var memory:int=g.services11.recall(key(near))
			if memory<0:
				say("আগের ঘটনাটা মনে আছে। আমি এখন কথা বলতে চাই না।")
				return
			g.services11.remember(key(near),memory+1)
			if near==0:page="shop"
			else:
				var line:String=["সেতু পার হয়ে কমলা পতাকা ধরো।","খাড়া ঢালে একটু করে বিশ্রাম নিও।","তিন সারি থেকে পাতা তুলে মজুরি নাও।","গভীর পানিতে বোর্ড আর নৌকা পাবে।"][region]
				say(("আবার এলে র‍্যান? " if memory else "স্বাগতম র‍্যান! ")+line)
			g.save()
		"fear99":
			if near<=0 or alerted>0:return
			if g.services11.recall(key(near))==-1:say("ও তোমাকে চিনেছে, সরে যাচ্ছে।");return
			g.services11.remember(key(near),-1)
			g.services11.earn(30)
			alerted=6.
			g.services11.store("reported99",true)
			say("ভয়ে ৩০ টাকা দিয়ে পালিয়েছে • পুলিশে অভিযোগ হয়েছে")
			g.save()
		"pick99":
			if region==2 and pick<3 and hero.position.distance_to(haul[pick])<3.:
				pick+=1
				hero.punch=.28
				if pick==3:g.services11.earn(85);g.save();say("চা পাতা তোলার মজুরি ৮৫ টাকা")
				else:say("পাতা নিয়েছ • পরের সারিতে যাও")
		"surf99","boat99","swim99":
			if region==3 and land.ground(hero.position.x,hero.position.z)<level-1.26:
				water_mode={"surf99":1,"boat99":2,"swim99":0}[k]
				wave=0.
func draw(h):
	var x:float=h.C.x
	var y:float=h.C.y
	var w:float=h.W
	var ht:float=h.H
	if page!="":
		h.header("BANGLADESH" if page=="map" else ("SEA KITCHEN" if region==3 else "TRAIL CAFE"),"FREE ROAM     /     TK "+str(g.coins),836,542)
		var items:=["Coconut water","Grilled prawns","Pomfret fry","Crab curry"] if region==3 else ["Lemon tea","Pitha","Khichuri","Chicken rice"]
		for i in 4:
			var row:=y-132.+i*94.
			if page=="map":
				h.btn("go99_"+str(i),NAMES[i],x-376,row,270,70,i==0,24)
				h.txt(SUB[i],x-76,row+35,22,h.PAPER,h.FONT,0,440)
			else:h.btn("buy99_"+str(i),items[i]+"     /     TK "+str([25,60,90,120][i]),x-360,row,720,69,i==0,25)
		return
	if monsoon:
		for i in 152:
			var v:=Vector2(fposmod(475.7*i+wind*32.-elapsed*280.,w),fposmod(173.78*i+elapsed*962.,ht))
			h.draw_line(v,v+Vector2(-7.+wind*3.,24.),Color(.78,.87,1.,.64),1.3)
		if fmod(elapsed,9.4)<.14:h.rect(0,0,w,ht,Color(.87,.94,1.,.21))
	h.btn("storm99",["WEATHER","STORM","FLOOD"][monsoon],26,130,174,55,monsoon>0,21)
	if monsoon==2 or level>.35:h.btn("shelter99","SHELTER",26,195,174,54,true,21)
	h.panel(22,22,324,96,h.NIGHT)
	h.txt(NAMES[region],42,51,28,h.SUN,h.ITALIC)
	h.txt("TK "+str(g.coins)+"     •     ENERGY "+str(int(energy)),42,82,18)
	h.rect(42,97,energy*2.72,6,h.SEA)
	h.btn("back99","DHAKA",w-166,23,144,55)
	h.btn("reset99","RETURN",w-166,88,144,49,false,20)
	var base:Vector2=h.place("stick",Vector2(150,ht-143),91)
	h.draw_circle(base,86,Color("071b28aa"))
	h.draw_circle(base+h.stick*58,34,Color("f0f7ffc0"))
	var msg:=""
	if region==4:
		field.draw(self,h)
		msg="RESCUE     /     "+str(field.phase)+" OF 6"
	elif region<3:
		msg="TRAIL   %d / %d       •       %d m"%[step,land.trail.size(),int(hero.position.y)]
		if step<land.trail.size():beacon(h,land.trail[step],"TRAIL",h.SUN)
		h.btn("rest99","WALK" if rest else "REST",w-178,ht-96,144,64,rest)
		if region==2 and pick<3:
			beacon(h,haul[pick],"TEA "+str(pick+1),h.SEA)
			if hero.position.distance_to(haul[pick])<3.:h.btn("pick99","PICK TEA",w-213,ht-177,180,66,true)
	else:
		msg="WAVES   %d     •     %s"%[int(surf),["SWIM","SURF","BOAT"][water_mode]] if hero.swimming or water_mode else "WALK INTO THE SEA"
		if hero.swimming or water_mode:
			for i in 3:h.btn(["swim99","surf99","boat99"][i],["SWIM","SURF","BOAT"][i],w-168,ht-246+i*76,140,64,i==water_mode)
	if near>=0:
		h.btn("talk99","SHOP" if near==0 else "TALK",w-211,ht-259,178,65,true)
		if near>0:h.btn("fear99","THREAT",w-211,ht-334,178,58,false,21)
	h.panel(x-204,24,408,51,h.NIGHT)
	h.txt(msg,x,50,21,h.PAPER,h.FONT,1)
	if remain>0:
		h.panel(x-330,ht-98,660,64,h.NIGHT)
		h.txt(info,x,ht-66,23,h.SUN,h.bn,1,632)
func beacon(h,p:Vector3,label:String,color:Color):
	var target:Vector3=land.position+p+Vector3.UP*1.9
	if cam.is_position_behind(target):return
	var pt:Vector2=cam.unproject_position(target)
	pt=pt.clamp(Vector2(82,127),Vector2(h.W-82,h.H-165))
	h.panel(pt.x-65,pt.y-20,130,40,h.NIGHT)
	h.txt(label+"  "+str(int(hero.position.distance_to(p)))+"m",pt.x,pt.y,17,color,h.FONT,1)
