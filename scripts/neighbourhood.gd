extends RefCounted
const stations=[20,24,25,26,21]
const meal_names=["সকালের নাশতা","দুপুরের খাবার","রাতের খাবার"]
const looks=["Navy / Denim","Sand / Indigo","Teal / Khaki","Maroon / Coal","Olive / Slate","Ivory / Navy"]
const prices=[0,120,120,145,160,180]
const fish=["রুই","কাতলা","তেলাপিয়া","শিং","পুঁটি"]
var g
var hint:=""
var greeting
var greeting_cd:=0.
var previous:=-1
var vendors:=[]
var server
var tray
var waiting_cups:=[]
var kettle
var called:=false
var meal_notice:=-1
var night_time:=0.
var robber
var robbery_left:=0.
var robber_hits:=0
var goodbye:=0.
var route_name
func setup(world):
	g=world
	greeting=g.life.person(g,1,"ALIF",Vector3.ZERO)
	greeting.visible=false
func meal_slot()->int:
	if g.clock>=7 and g.clock<10:return 0
	if g.clock>=12 and g.clock<15:return 1
	if g.clock>=18 and g.clock<22:return 2
	return -1
func meal():
	var slot:=meal_slot()
	if g.indoor!=7 or slot<0:
		g.toast("সময় • ৭–১০টা, ১২–৩টা, সন্ধ্যা ৬–১০টা")
		return
	var key:String=["breakfast98","lunch98","meal_day"][slot]
	if g.life.state.get(key,-1)==g.life.state.day:
		g.toast("এই বেলার খাবার খাওয়া হয়েছে")
		return
	if slot==2:g.life.routine("dinner",7)
	else:
		g.life.state[key]=g.life.state.day
		g.life.state.family=mini(100,g.life.state.family+6)
		g.life.state.food=100
		g.player.stamina=100.
	g.switch("play")
	g.toast(meal_names[slot]+" • পরিবারের সঙ্গে খাওয়া হলো")
	g.player.hero.eat=3.
	g.save()
func destination()->int:
	return int(g.inventory.get("dest98",20 if g.indoor!=20 else 21))
func counter():
	if g.rail97()!="BUY":return
	hint="কাউন্টার • কোথায় যাবেন? ভাড়া ৩০ টাকা।"
	g.switch("ticket98")
	g.sound.say("",hint,1)
func buy(id:int):
	if g.mode!="ticket98" or g.rail97()!="BUY" or id==g.indoor or not id in stations:return
	if g.coins<30:hint="ভাড়ার জন্য ৩০ টাকা লাগবে";return
	g.services11.spend(30)
	g.services11.store("fare97",g.indoor)
	g.services11.store("dest98",id)
	g.switch("play")
	if is_instance_valid(route_name):route_name.text="BOARD   /   "+g.DB.PLACES[id]
	g.toast("টিকিট • "+g.DB.BN[id]+" • সিঁড়ি দিয়ে BOARD-এ যান")
	g.sound.say("",g.DB.BN[id]+"। এই নিন টিকিট।",1)
	g.save()
func owned(i:int)->bool:
	return i==0 or g.inventory.get("cloth_%d_%d"%[g.player.identity,i],false) or g.wardrobes.get(g.player.identity,-1)==i
func dress(i:int):
	if i<0 or i>=looks.size() or g.mode!="shop98":return
	if not owned(i):
		if g.coins<prices[i]:hint="টাকা কম";return
		g.services11.spend(prices[i])
	g.services11.store("cloth_%d_%d"%[g.player.identity,i],true)
	g.kit=i
	g.wardrobes[g.player.identity]=i
	g.player.hero.change_kit(i)
	hint="পরে নিয়েছো • "+looks[i]
	g.save()
func menu(h):
	var ticket:bool=g.mode=="ticket98"
	var x:float=h.C.x-370
	var y:float=h.C.y-146
	h.header("METRO   /   TICKETS" if ticket else "CITY MALL   /   "+str(g.coins)+" TK",g.DB.PLACES[g.place],818,580)
	h.txt(hint,h.C.x,y,23,h.SEA,h.bn,1,735)
	if ticket:
		var n:=0
		for id in stations:
			if id==g.indoor:continue
			h.btn("stop98_"+str(id),g.DB.PLACES[id]+"   /   30 TK",x,y+35+n*64,740,53)
			n+=1
	else:
		for i in 6:
			h.btn("wear98_"+str(i),looks[i]+("   /   WEAR" if owned(i) else "   /   "+str(prices[i])+" TK"),x+(i%2)*375,y+32+floori(i/2.)*62,365,51,g.kit==i,20)
		for j in 2:
			var key:String=["bat","ball"][j]
			h.btn("gear98_"+key,["CRICKET BAT","FOOTBALL"][j]+("   /   OWNED" if g.inventory.has(key) else ["   /   80 TK","   /   70 TK"][j]),x+j*375,y+226,365,56,true,20)
	h.btn("resume","BACK",x,y+303,740,53)
func command(k:String)->bool:
	if k.begins_with("stop98_"):buy(int(k.substr(7)));return true
	if k=="shop98":
		if g.indoor not in [2,4,9,22] or g.life.closed(g.indoor):g.toast("দোকানে ঢুকে কিনতে হবে");return true
		hint="পছন্দের পোশাক কিনে পরো"
		g.switch("shop98")
		return true
	if k.begins_with("wear98_"):dress(int(k.substr(7)));return true
	if k.begins_with("gear98_") and g.mode=="shop98":
		g.life.command(k.substr(7))
		hint=g.life.tip
		return true
	if k=="meal98":meal();return true
	return false
func danger()->bool:
	return is_instance_valid(robber) and g.indoor<0 and not g.story and not g.player.ride and g.mode=="play" and not g.cases.active() and not g.jobs.active() and not g.tracking()
func end_night():
	if is_instance_valid(robber):robber.queue_free()
	robber=null
	robber_hits=0
	night_time=0.
func night(dt:float):
	if g.mode!="play":return
	var p=g.player
	if g.indoor>=0 or p.ride or g.story or g.cases.active() or g.jobs.active() or g.tracking() or g.caller>=0 or (g.clock>=5. and g.clock<21.):
		end_night()
		return
	if not danger():
		if g.inventory.get("night98",-1)==g.life.state.day:return
		night_time+=dt
		if night_time<24.:return
		var street:Vector3=p.position
		var dx:=roundf(street.x/100.)*100.-street.x
		var dz:=roundf(street.z/100.)*100.-street.z
		if minf(absf(dx),absf(dz))>10.:return
		if absf(dx)<absf(dz):
			street.x+=dx-signf(dx+.001)*9.
			street.z-=6.
		else:
			street.z+=dz-signf(dz+.001)*9.
			street.x+=6.
		street.y=0.
		robber=g.life.person(g,17,"Night encounter",street)
		g.services11.store("night98",g.life.state.day)
		robbery_left=18.
		g.save()
	var delta:Vector3=p.position-robber.position
	var gap:=delta.length()
	robbery_left-=dt
	if gap>23. or robbery_left<=0.:
		g.toast("ছিনতাইকারী চলে গেছে")
		end_night()
		return
	robber.rotation.y=atan2(-delta.x,-delta.z)
	if gap>1.7:
		robber.position=robber.position.move_toward(p.position,dt*2.36)
		robber.position.y=0.
	elif robber.punch<=0. and fmod(robbery_left,2.5)<dt:
		robber.punch=.37
		if not p.crouch:p.stamina=maxf(1.,p.stamina-8.)
	robber.pose(dt,2.36 if gap>1.7 else 0.)
func defend():
	if not danger() or robber.position.distance_to(g.player.position)>2.44:return
	robber_hits+=1
	robber.strain=.7
	if robber_hits>=3:
		end_night()
		g.toast("ছিনতাইকারী পালিয়েছে")
func tick(dt:float):
	night(dt)
	if g.mode=="meet_friend":return
	if g.mode!="play":
		greeting.visible=false
		return
	var slot:=meal_slot()
	if slot>=0 and meal_notice!=g.life.state.day*3+slot and g.indoor==7:
		meal_notice=g.life.state.day*3+slot
		g.toast("মা • র‍্যান, "+meal_names[slot]+" তৈরি। VISIT চাপো।")
	for j in vendors.size():
		var seller=vendors[j]
		seller.visible=g.indoor<0 and g.player.position.distance_squared_to(seller.position)<70.*70.
		if seller.visible:
			var row:Dictionary=g.life.civilian_i3.vendor_state(j,int(g.life.state.day)*1440+int(g.clock*60.))
			g.life.civilian_i3.apply(seller,row,dt,seller.position.distance_to(g.player.position)<2.8)
			if row.activity=="prepare" and seller.get_meta("civilian_i3_activity")=="prepare":
				seller.rig.rotate_joint(11,.71+.23*sin(g.elapsed*3.),.34,.04)
				seller.rig.rotate_joint(12,1.28+.29*cos(g.elapsed*3.),0.,0.)
	greeting_cd=maxf(0.,greeting_cd-dt)
	greeting.visible=false
	if danger() or g.cases.active() or g.indoor>=0 or g.story or g.friend>=0 or g.tracking() or g.player.ride:return
	for item in [[1,6],[4,4],[2,5],[9,3],[3,12],[10,23]]:
		if item[0]==g.player.identity:continue
		var pos:Vector3=g.SPOTS[item[1]]+Vector3(2.,0.,1.)
		var delta:Vector3=g.player.position-pos
		if delta.length()>29.:continue
		if item[0]!=previous:
			previous=item[0]
			greeting.free()
			greeting=g.life.person(g,previous,g.CP.NAMES[previous],pos)
		greeting.visible=true
		greeting.rotation.y=atan2(-delta.x,-delta.z)
		greeting.speaking=goodbye>g.elapsed
		greeting.pose(dt,0.)
		if delta.length()<10. and greeting_cd<=0. and g.caller<0:
			var text:String="র‍্যান, এই দিকে আয়!" if g.player.identity==0 else "এই, একটু শুনে যা!"
			g.sound.say("",text,previous)
			g.toast(g.CP.NAMES[previous]+" • "+text)
			greeting_cd=48.
			goodbye=g.elapsed+2.4
		return
func can_meet()->bool:
	return is_instance_valid(greeting) and greeting.visible and previous>=1 and previous!=g.player.identity and g.indoor<0 and not g.player.ride and not g.story and not g.jobs.active() and not g.tracking() and g.caller<0 and not danger() and not g.cases.active() and g.player.position.distance_to(greeting.position)<4.0

func cup(parent,pos:Vector3,rad:float,ht:float,col:String):
	var m:=CylinderMesh.new()
	m.top_radius=rad
	m.bottom_radius=rad*.83
	m.height=ht
	return g.prop(parent,m,pos,Color(col))
func tea_setup():
	for vendor in vendors:vendor.visible=false
	server=g.life.person(g.stage,14,"",Vector3(-2.7,0,-1.6))
	server.rotation.y=-1.99
	server.begin_interaction("tea_prepare",1.45)
	tray=Node3D.new()
	server.add_child(tray)
	tray.position=Vector3(0,1.02,-.41)
	cup(tray,Vector3.ZERO,.314,.026,"989289")
	kettle=cup(tray,Vector3(.095,.142,0),.1,.248,"606975")
	cup(kettle,Vector3(0,.134,0),.112,.025,"293541")
	cup(kettle,Vector3(0,.169,0),.038,.051,"332922")
	var spout=cup(kettle,Vector3(-.133,.021,0),.033,.17,"9d9f9a")
	spout.rotation.z=1.17
	waiting_cups.clear()
	var people:Array=[g.player.hero]+g.friends.values()
	for j in people.size():
		people[j].sip=0.
		var a:=TAU*j/people.size()
		var unit=cup(g.stage,Vector3.ZERO,.067,.126,"d4b48c")
		cup(unit,Vector3.UP*.063,.058,.005,"643411")
		waiting_cups.append([unit,Vector3(.51*cos(a),.927,.51*sin(a)),people[j]])
	called=false
func tea_tick(t:float,dt:float):
	if not is_instance_valid(server):return
	var u:=smoothstep(1.45,3.38,t)
	server.position=Vector3(-2.7,0,-1.6).lerp(Vector3(-.79,0,-.82),u)
	server.read_book=true
	if t>=1.45 and t-dt<1.45:server.begin_interaction("serve",2.7)
	server.pose(dt,1.3 if t>1.45 and t<3.38 else 0.)
	kettle.rotation.z=sin(PI*minf(t/1.45,1.))*.83
	tray.position.y=1.02-.135*smoothstep(3.25,3.88,t)
	if t>=4.38 and not called:
		called=true
		g.sound.play("cup")
		for pair in waiting_cups:
			pair[2].sip=3.87
			pair[2].begin_interaction("drink",3.87)
	for j in waiting_cups.size():
		var pair:Array=waiting_cups[j]
		var start:Vector3=server.position+server.basis*(tray.position+Vector3(-.16,.081,(j-2)*.096))
		pair[0].position=start.lerp(pair[1],smoothstep(3.25,4.15,t))
		pair[0].visible=t<4.38 or t>8.25
	if t>4.38:server.position+=Vector3(-.47,0,-.55)*minf(1.,t-4.38)
	var cam=g.player.camera
	if t<1.55:
		cam.position=g.stage.position+server.position+Vector3(1.41,1.58,.31)
		if is_instance_valid(tray) and tray.is_inside_tree():cam.look_at(tray.global_position)
	else:
		cam.position=g.stage.position+Vector3(2.5+sin(t*.45),2.47,3.2)
		cam.look_at(g.stage.position+Vector3(-.23,.86,0))

const emitters=["Pulse • Amber","Prism • Cyan","Orion • Violet"]
const beams=["ffaf40","4cffff","ad7bff"]
func arcade_menu(h):
	h.header("ARCADE GUN SHOP","CITY MALL    /    TARGET SPORT    •    "+str(g.coins)+" TK",814,535)
	h.txt("টার্গেট অনুশীলনের জন্য লাইট গান বেছে নাও",h.C.x,h.C.y-111,24,h.SEA,h.bn,1)
	for i in 3:
		var have:bool=i==0 or g.inventory.has("light98_"+str(i))
		h.btn("arc98_"+str(i),emitters[i]+("     /     EQUIP" if have else "     /     "+str(i*100)+" TK"),h.C.x-286,h.C.y-69+i*68,572,55,i==g.inventory.get("light98",0))
		h.draw_circle(Vector2(h.C.x-318,h.C.y-42+i*68),14,Color(beams[i]))
	h.btn("range98","TARGET PRACTICE",h.C.x-285,h.C.y+151,370,58,true)
	h.btn("resume","EXIT",h.C.x+99,h.C.y+151,185,58)
func equip(id:int):
	if g.mode!="arcade98" or id<0 or id>2:return
	var key:="light98_"+str(id)
	if not g.inventory.has(key):
		if g.coins<id*100:g.toast("টাকা কম");return
		g.services11.spend(id*100)
		g.services11.store(key,true)
	g.services11.store("light98",id)
	g.save()
