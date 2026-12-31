extends RefCounted
const Human=preload("res://scripts/human.gd")
const DAYS=["SUN","MON","TUE","WED","THU","FRI","SAT"]
var g
var state:={"ig":[],"fb":[],"family":0,"call_day":0,"meal_day":0,"work_day":0,"xp":[0,0,0],"job":0,"day":1,"food":90,"skill":0,"fitness":0,"cuts":{},"tree":0,"harvest":0,"visits":0,"posts":[],"study_day":0,"gym_day":0}
var guests:=[]
var civilian_i3:=preload("res://scripts/civilian_routine_i3.gd").new()
var scenery:Node3D
var activity_prop:Node3D
var activity_floor:=0
var clip:=""
var time:=0.
var duration:=0.
var target:=0
var route:=0
var route_from:=Vector3.ZERO
var route_to:=Vector3.ZERO
var route_path:=PackedVector3Array()
var route_length:=0.
var cabin:Node3D
var cast:=[]
var doors:=[]
var stations:={}
var line10:=[]
var leg10:=-1
var arrival10:=11.8
var fade10:=0.
func route10(origin:int,dest:int):
	line10.clear()
	var a:int=g.local98.stations.find(origin)
	var b:int=g.local98.stations.find(dest)
	var dir:=1 if b>a else -1
	for j in range(a,b+dir,dir):line10.append(g.local98.stations[j])
	leg10=-1
	arrival10=6.2+maxf(5.6,2.7*(line10.size()-1))
	duration=arrival10+6.2
func transit10():
	var f:=clampf((time-6.2)/(arrival10-6.2),0.,1.)*(line10.size()-1)
	var k:=mini(line10.size()-2,floori(f))
	var t:=smoothstep(.08,.92,f-k)
	var origin:=station_point(line10[k])
	var dest:=station_point(line10[k+1])
	var v:=Vector3(0,0,signf(dest.z-origin.z)*119.)
	cabin.position=origin+v*t*2. if t<.5 else dest-v*(1.-t)*2.
	fade10=1.-smoothstep(.0,.115,absf(.5-t))
	if k!=leg10:
		leg10=k
		g.sound.play("bell")
		g.sound.say("","পরবর্তী স্টেশন "+g.DB.BN[line10[k+1]],9)

var tree:Node3D
var pickup:MeshInstance3D
var step:=0
var hunt_id:=-1
var rendezvous:=Vector3.ZERO
var eta:=0.
var invited:=-1
var stop_at:=0.
var return_pos:=Vector3.ZERO
var return_rot:=0.
var book:Node3D
var turning_page:Node3D
var study_subject:="General"
var shop_study_flag:=""
var page:=0
var tip:=""
var shop:Node3D
func _notification(what:int):
	if what==NOTIFICATION_PREDELETE:g=null
func setup(game):
	g=game
	var loaded:Dictionary=g.pref("life94",{})
	for k in loaded:
		if not state.has(k) or typeof(loaded[k])==typeof(state[k]):state[k]=loaded[k]
	if state.xp.size()!=3:state.xp=[0,0,0]
	for i in 3:
		if not state.xp[i] is int:state.xp[i]=0
	state.day=maxi(1,state.day)
	state.food=clampi(state.food,0,100)
	g.clock=float(g.pref("clock94",17.08))
	refresh()
	garden()
	make_cats()
	for stop in g.local98.stations:station(stop)
	for point in [Vector3(-10.9,0,13),Vector3(5388,0,4013)]:
		var vendor=person(g,14,"Tea • USE",point)
		vendor.rotation.y=-PI*.5
		g.local98.vendors.append(vendor)
		var kettle=g.local98.cup(vendor.rig.body,Vector3(.14,1.03,-.34),.104,.2,"736451")
		block(vendor,Vector3(0,.85,-.4),Vector3(.96,.13,.5),"694a34")
		g.local98.cup(kettle,Vector3(0,.115,0),.097,.036,"383c42")
func refresh():
	g.player.hero.hair_length(length_now())
func length_now()->int:
	if g!=null and g.salon_j!=null:
		var hl:float=g.salon_j.hair_length(g.player.identity)
		return clampi(int(hl/28.0),0,3)
	return clampi(floori((state.day-int(state.cuts.get(g.player.identity,-1)))/2.),0,3)
func advance(hours:float):
	g.plus.refresh_hostel_due()
	g.plus.refresh_college_due()
	var prev:=int(g.clock)
	g.clock+=hours
	var spent:=int(g.clock)-prev
	if spent>0:state.food=maxi(0,state.food-spent*3)
	while g.clock>=24.:
		g.clock-=24.
		state.day+=1
		g.plus.fees_day_changed()
		if g.salon_j!=null:
			for actor_id in 12:
				g.salon_j.advance_day(actor_id,1)
		if g.get("commerce_empire_m")!=null:
			var emp_res:Dictionary=g.commerce_empire_m.advance_day(state.day)
			var ws:Dictionary=emp_res.get("weekly_supply",{})
			if bool(ws.get("triggered",false)) and int(ws.get("crates_shipped",0))>0:
				g.toast("সাপ্তাহিক মাল সরবরাহ সম্পন্ন! +%d TK"%int(ws.get("wholesale_tk",0)))
		if g.get("npc_relationship_s")!=null:
			g.npc_relationship_s.advance_day(state.day)
		if g.get("hr_payroll_m")!=null:
			var pr:Dictionary=g.hr_payroll_m.advance_day(state.day)
			var alert_txt:String=str(pr.get("alert",""))
			if not alert_txt.is_empty():
				g.toast(alert_txt)
		if g.get("stadium_sports_t")!=null:
			g.stadium_sports_t.advance_day(state.day)
			var sbn_m:Dictionary=g.stadium_sports_t.schedule_for_day("sbn_cricket",state.day)
			var nfs_m:Dictionary=g.stadium_sports_t.schedule_for_day("dhaka_national_football",state.day)
			if bool(sbn_m.get("is_national",false)):
				g.toast("আজ মিরপুরে জাতীয় ক্রিকেট: "+str(sbn_m.get("title_bn","")))
			elif bool(nfs_m.get("is_national",false)):
				g.toast("আজ গুলিস্তানে জাতীয় ফুটবল: "+str(nfs_m.get("title_bn","")))
		refresh()
		garden()
		g.save()
func sleep_in():
	advance(32.-g.clock)
	g.player.health=100
	g.player.stamina=100
	g.save()
func run_factor()->float:
	return (1.+minf(.12,state.fitness*.01))*(.76 if state.food<15 else 1.)
func closed(id:int)->bool:
	if g.story and g.goal_id()==id:return false
	return (id in [1,16] and (g.clock<8 or g.clock>=18)) or (id in [2,9,22,27] and (g.clock<8 or g.clock>=22))
func block(parent,at:Vector3,size:Vector3,color:String):
	var mesh:=BoxMesh.new()
	mesh.size=size
	return g.prop(parent,mesh,at,Color(color))
func person(parent,i:int,label:String,at:Vector3):
	var n=Human.new()
	parent.add_child(n)
	n.setup(g.city,i)
	n.position=at
	n.rotation.y=PI
	if label:n.badge(label)
	return n
func staff(id:int):
	guests.clear()
	var names:Array={1:["Teacher","Student","Student"],2:["Barber","Books","Shopkeeper"],7:["Father","Mother"],6:["Father","Mother"],17:["Doctor","Nurse","Patient"],18:["Duty officer","Traffic police"],20:["Tickets","Passenger","Passenger","Guard"],21:["Tickets","Passenger","Passenger","Guard"],22:["Sports","Books","Fashion"]}.get(id,["Staff"])
	for j in names.size():
		var p:=Vector3([-1.75,1.8,-2.5,3.][j],0,[-2.,.4,3.,-3.][j])
		if id==2 and j==0:p=Vector3(-.77,0,-1.5)
		guests.append(person(g.room,[13,20,16,15][j],names[j],p))
		if g.indoor in civilian_i3.ROOMS:
			civilian_i3.attach(guests.back(),"legacy_%d_%d"%[g.indoor,j])
	if id==2:
		block(g.room,Vector3(0,.28,-1.2),Vector3(.64,.56,.66),"28252c")
		block(g.room,Vector3(0,.84,-1.52),Vector3(.63,.68,.1),"503631")
		for j in 9:block(g.room,Vector3(-1.4,.8+j*.14,-1.6),Vector3(.13,.14,.13),"aa3730" if j%2 else "faf6ea")
func garden():
	if tree:tree.queue_free()
	if not state.tree:return
	tree=Node3D.new()
	g.add_child(tree)
	tree.position=Vector3(-46,0,17)
	var age:int=state.day-state.tree
	tree.scale=Vector3.ONE*(.36+.19*mini(4,age))
	block(tree,Vector3.UP*1.26,Vector3(.19,2.52,.19),"695036")
	for i in 6:
		var d:=Vector3(sin(i*TAU/6),0,cos(i*TAU/6))
		var crown=g.prop(tree,SphereMesh.new(),d*.56+Vector3.UP*(2.38+.2*(i%2)),Color("436643").lightened(.032*(i%3)))
		crown.scale=Vector3(1.76,.82,1.76)
		if age>=3 and state.harvest!=state.day:
			var fruit=g.prop(tree,SphereMesh.new(),d*.98+Vector3.UP*1.91,Color("eaa340"))
			fruit.scale=Vector3(.18,.12,.18)
func invite(id:int):
	invited=id
	rendezvous=g.player.position
	eta=5./(.009*60.)
func hold(id:int)->bool:
	return id==invited and g.elapsed<stop_at
func scene(name:String,seconds:float):
	if name=="Study":g.campus.activity_ai.arm_study()
	clip=name
	duration=seconds
	time=0.
	return_pos=g.player.position
	return_rot=g.player.hero.rotation.y
	g.player.sprint=false
	g.player.hero.visible=true
	g.switch("scene94")
	scenery=Node3D.new()
	g.add_child(scenery)
func begin_floor_activity(floor_id:int):
	activity_floor=floor_id
	scene("Floor activity",4.5)
	activity_prop=Node3D.new()
	g.player.hero.torso.add_child(activity_prop)
	activity_prop.position=Vector3(0,1.1,-.42)
	g.player.hero.activity_pose=floor_id
	match floor_id:
		1:
			block(activity_prop,Vector3.ZERO,Vector3(.52,.04,.34),"87969c")
			for j in 3:block(activity_prop,Vector3(-.15+j*.15,.04,0),Vector3(.12,.05,.13),"eee7d5")
		2,3,5:
			block(activity_prop,Vector3.ZERO,Vector3(.36,.06,.25),"536f9b")
			block(activity_prop,Vector3(0,.04,0),Vector3(.33,.03,.23),"f2e8d0")
		4:
			block(activity_prop,Vector3.ZERO,Vector3(.36,.26,.26),"a88856")
			block(activity_prop,Vector3(0,.14,0),Vector3(.38,.035,.28),"d4b681")
		6:
			block(activity_prop,Vector3.ZERO,Vector3(.28,.28,.24),"3c827c")
			block(activity_prop,Vector3(.22,.07,0),Vector3(.25,.08,.08),"3c827c")
			block(activity_prop,Vector3(-.05,.18,0),Vector3(.22,.05,.10),"255e54")
func cleanup():
	if is_instance_valid(activity_prop):activity_prop.queue_free()
	activity_prop=null
	activity_floor=0
	g.player.hero.activity_pose=0
	if is_instance_valid(book):book.queue_free()
	book=null
	turning_page=null
	if scenery:scenery.queue_free()
	cast.clear()
	doors.clear()
	g.player.hero.read_book=false
	g.player.hero.workout=false
	g.player.hero.seated=false
	g.player.hero.sip=0.
	g.player.hero.rotation.y=return_rot
	g.player.position=return_pos
	g.player.view(0,true)
	clip=""
	study_subject="General"
	shop_study_flag=""
func finish():
	var action:=clip
	var completed_subject:=study_subject
	var shop_flag:=shop_study_flag
	var activity_finished:=action=="Floor activity" and time>=duration
	var study_finished:=action=="Study" and time>=duration
	if action.is_empty():return
	g.switch("play")
	match action:
		"Floor activity":
			if activity_finished:g.plus.complete_floor_activity()
			else:g.toast("Activity cancelled / no reward")
		"Metro":
			if target==21 and not g.story and g.inventory.get("signal97",0)==0:
				g.services11.store("signal97",1)
				g.update_targets97()
				g.save()
			g.travel(target)
			g.enter(target)
			if g.indoor==target:g.film.mark_arrival(target)
			g.toast("গন্তব্যে পৌঁছেছ • DOOR দিয়ে বের হও")
		"Taxi","CNG","Rickshaw":g.travel(target)
		"tea":
			if g.challenge=="tea":g.win()
			else:
				g.player.stamina=100
				g.toast("কাপ ফেরত দিয়েছো")
		"Study":
			if not study_finished:
				g.campus.activity_ai.finish_group_study(false)
				g.toast("Study cancelled / no reward")
				g.save()
				return
			var together:bool=g.campus.activity_ai.finish_group_study(true)
			if not shop_flag.is_empty():g.services11.store(shop_flag,int(state.day))
			state.study_day=state.day
			var who:=str(g.player.identity)
			var gain:=2 if g.inventory.get("book",false) or g.indoor in [1,5] else 1
			if g.character_f.boosted("knowledge") or g.character_f.boosted("study"):gain+=1
			state.skill+=gain
			var channel:="knowledge" if g.player.identity==2 else "study"
			g.character_f.finish_activity(channel,"study_"+str(state.day)+"_"+completed_subject,25)
			g.plus.put("study_day_"+who,int(state.day))
			g.plus.put("knowledge_"+who,int(g.plus.val("knowledge_"+who))+gain)
			if completed_subject!="General":
				var subject_key:="subject_"+who+"_"+completed_subject
				g.plus.put(subject_key,int(g.plus.val(subject_key))+1)
			if g.indoor in [1,5]:
				var key:="study_focus_"+who
				g.plus.put(key,int(g.plus.val(key))+1)
			study_subject="General"
			advance(1.)
			g.toast(("Group study complete • " if together else "পড়া শেষ • জ্ঞান ")+str(state.skill))
		"Class":
			var who:=str(g.player.identity)
			g.plus.put("class_day_"+who,int(state.day))
			g.plus.put("class_total_"+who,int(g.plus.val("class_total_"+who))+1)
			g.character_f.finish_activity("knowledge","class_"+str(state.day),25)
			var class_gain:=2 if g.character_f.boosted("knowledge") else 1
			g.plus.put("knowledge_"+who,int(g.plus.val("knowledge_"+who))+class_gain)
			state.skill+=class_gain
			advance(1.)
			g.toast("Class complete • +1 knowledge")
		"Gym":
			state.gym_day=state.day
			state.fitness+=1
			advance(1.)
			g.toast("ব্যায়াম শেষ • ফিটনেস "+str(state.fitness))
		"Salon":g.toast("চুল কাটা শেষ")
	g.save()
func journey(kind:String,id:int):
	target=id
	scene(kind,13. if kind=="Metro" else 9.)
	cabin=Node3D.new()
	scenery.add_child(cabin)
	var initial:Vector3=g.SPOTS[g.indoor] if kind=="Metro" else g.player.position
	route_from=road_point(initial)
	route_to=road_point(g.SPOTS[id])
	route_path=PackedVector3Array([route_from])
	if kind=="Metro":
		route_from=station_point(g.indoor)
		route_to=station_point(id)
		var direction:=signf(route_to.z-route_from.z)
		route_path=PackedVector3Array([route_from,route_from+Vector3(0,0,110*direction),route_to-Vector3(0,0,110*direction),route_to])
		route10(g.indoor,id)
	else:
		route_path=g.city.layout.map_route(route_from,route_to)
	route_length=0.
	for j in range(1,route_path.size()):route_length+=route_path[j-1].distance_to(route_path[j])
	if kind!="Metro":duration=clampf(route_length/12.,7.,25.)
	cabin.position=route_from
	if kind=="Metro":
		block(cabin,Vector3.ZERO,Vector3(3.5,.15,14),"515d64")
		block(cabin,Vector3.UP*2.66,Vector3(3.5,.14,14),"e5e2d9")
		for side in [-1,1]:
			for z in [-5.,0.,5.]:
				var length:=4.
				block(cabin,Vector3(side*1.66,.47,z),Vector3(.12,.94,length),"bfc9c3")
				block(cabin,Vector3(side*1.37,.35,z),Vector3(.58,.32,length-.25),"287672")
				block(cabin,Vector3(side*1.66,2.37,z),Vector3(.12,.36,length),"208575")
				for edge in [-1.,1.]:
					block(cabin,Vector3(side*1.66,1.58,z+edge*1.94),Vector3(.12,1.57,.10),"dee1dc")
			for z in [-2.5,2.5]:
				if side<0:block(cabin,Vector3(-1.66,1.3,z),Vector3(.1,2.48,1.),"829b99")
				else:
					for edge in [-1.,1.]:
						var door=block(cabin,Vector3(1.76,1.3,z+edge*.25),Vector3(.08,2.48,.5),"397d78")
						block(door,Vector3(.05,.38,0),Vector3(.02,.82,.39),"203944")
						doors.append([door,z,edge])
		for j in 6:
			var n=guests[1+j] if j<2 else person(cabin,12+j,"",Vector3.ZERO)
			if j<2:n.reparent(cabin,false)
			cast.append(n)
	else:
		g.city.model(cabin,{"Rickshaw":"rickshaw","Taxi":"car1","CNG":"cng"}[kind])
		var driver=person(cabin,15,"",Vector3(-.22,.02,-.48))
		driver.rotation.y=0.
		driver.seated=true
		cast.append(driver)
	var body=person(cabin,g.player.identity,"",Vector3(-1.2,.05,1.4) if kind=="Metro" else Vector3(.22,.08,.42))
	body.change_kit(g.kit)
	body.hair_length(length_now())
	body.rotation.y=-PI/2 if kind=="Metro" else 0.
	body.begin_interaction("board",1.8)
	body.seated=true
	cast.append(body)
	if g.friend>=1 and not g.story:
		var buddy=person(cabin,g.friend,"",Vector3(1.2,.05,1.4) if kind=="Metro" else Vector3(-.26,.08,.42))
		buddy.rotation.y=PI/2 if kind=="Metro" else 0.
		buddy.seated=true
		cast.append(buddy)
	if kind=="Metro":metro_people(0.)
	g.city.stream(cabin.position,true)
func tick(dt:float)->bool:
	if not g:return false
	if g.mode=="play":
		if stand_at!=Vector3.ZERO and not g.player.hero.seated:
			if g.player.position.distance_to(stand_at)<1.5:g.player.position=stand_at
			stand_at=Vector3.ZERO
		cats_tick(dt)
		crowd_tick(dt)
		if g.indoor>=0:
			for j in guests.size():
				var n=guests[j]
				if not is_instance_valid(n):continue
				if g.indoor in civilian_i3.ROOMS and not g.story:
					var row:=civilian_i3.state_at(g.indoor,j,int(state.day)*1440+int(g.clock*60.))
					civilian_i3.apply(n,row,dt,n.global_position.distance_to(g.player.position)<2.0)
				else:n.pose(dt,0)
		if is_instance_valid(pickup):
			if g.indoor!=g.episode.dest or not g.story or g.index!=hunt_id:clear_hunt()
			else:pickup.rotation.y+=dt
		if eta>0 and not g.story and g.player.position.distance_to(rendezvous)<32:
			eta-=dt
			if eta<=0:
				g.friend=invited
				g.arrange()
				if g.friends.has(invited):
					g.friends[invited].position=rendezvous+Vector3.RIGHT*3.
					stop_at=g.elapsed+1.
				g.toast("আমি এসে গেছি!")
		return false
	if g.mode!="scene94":return false
	time+=dt
	if is_instance_valid(activity_prop):
		activity_prop.rotation.z=sin(time*3.)*(.55 if activity_floor==6 else .17)
		activity_prop.position.y=1.1+.09*sin(time*3.)
	if is_instance_valid(turning_page):turning_page.rotation.z=PI*smoothstep(0.,1.,fposmod(time,2.4)/.85)
	var h=g.player.hero
	h.pose(dt,0)
	var cam=g.player.camera
	if clip in ["Metro","Taxi","CNG","Rickshaw"]:
		var train:=clip=="Metro"
		var fraction:=smoothstep(.09,.91,time/duration)
		if train:
			transit10()
		else:
			var travel:float=route_length*fraction
			for j in range(1,route_path.size()):
				var leg:=route_path[j]-route_path[j-1]
				if travel<=leg.length() or j==route_path.size()-1:
					cabin.position=route_path[j-1]+leg.normalized()*travel
					cabin.rotation.y=atan2(-leg.x,-leg.z)
					break
				travel-=leg.length()
		g.city.stream(cabin.position)
		if train:metro_people(dt)
		else:
			for n in cast:n.pose(dt,0)
		cam.position=cabin.position+cabin.basis*(Vector3(.38,1.54,3.24) if train else Vector3(2.5,2.45,5.1))
		cam.look_at(cabin.position+(Vector3(-1.7,1.28,.31) if train else Vector3.UP))
		if train and (time<6.2 or time>arrival10):
			cam.position=cabin.position+Vector3(5.65,2.23,.18)
			cam.look_at(cabin.position+Vector3(.7,1.1,0))
	elif clip=="tea":
		for n in g.friends.values():n.pose(dt,0)
		g.local98.tea_tick(time,dt)
	else:
		var point:Vector3=g.player.position+Vector3.UP*(1.52 if clip=="Salon" else 1.02)
		cam.position=point+Vector3(.5+.22*sin(time),.2,-1.24)*(1. if clip=="Salon" else 2.4)
		cam.look_at(point)
		if clip=="Salon":
			cam.position=point+Vector3(.47,.1,1.4)
			cam.look_at(point-Vector3.UP*.16)
		if clip=="Salon" and guests.size():
			guests[0].speaking=true
			guests[0].pose(dt,0)
	if time>=duration:finish()
	return true
func clear_hunt():
	if is_instance_valid(pickup):pickup.queue_free()
	pickup=null
	hunt_id=-1
func hunt(id:int):
	if is_instance_valid(pickup):return
	step=0
	hunt_id=id
	g.switch("play")
	pickup=block(g.room,Vector3.ZERO,Vector3(.48,.32,.08),"ffca50")
	set_item()
func set_item():
	pickup.position=[Vector3(-1.5,1,2),Vector3(1.45,1,-1),Vector3(-1.5,1,-5)][step]
	g.refresh_marker()
	g.toast(["হলুদ খামটি তুলে নাও","মঞ্চের জন্য কাপড় নাও","ব্যানার তুলে নাও","মাইক্রোফোন নাও"][0 if hunt_id==0 else step+1])
func near_item()->bool:
	return is_instance_valid(pickup) and g.player.position.distance_to(pickup.global_position)<2.35
func collect()->bool:
	if not near_item():return false
	step+=1
	if hunt_id==0 or step==3:
		clear_hunt()
		g.win()
	else:set_item()
	return true
func open(page_id:int=0):
	page=page_id
	feed_index=0
	tip=""
	g.switch("life")
func draw(h):
	var x:float=h.C.x-369
	var y:float=h.C.y-144
	if g.mode=="scene94":
		h.panel(30,30,345,58,h.NIGHT,12)
		h.txt((study_subject.to_upper() if clip=="Study" else clip.to_upper())+"    /    "+str(ceili(duration-time))+"s",52,59,23,h.PAPER)
		if clip in ["Metro","Taxi","CNG","Rickshaw"]:
			h.panel(h.C.x-229,h.H-96,458,74,h.NIGHT,12)
			h.txt(g.DB.PLACES[target],h.C.x,h.H-68,23,h.PAPER,h.FONT,1,420)
			h.rect(h.C.x-204,h.H-47,408,4,h.SKY)
			h.rect(h.C.x-204,h.H-47,408*clampf(time/duration,0.,1.),4,h.SEA)
		if clip=="Metro" and line10.size()>1:
			if fade10>.01:h.rect(0,0,h.W,h.H,Color(.01,.025,.05,fade10))
			var next:=clampi(leg10+1,1,line10.size()-1)
			h.panel(h.C.x-270,22,540,93,h.NIGHT)
			h.txt(("BOARDING" if time<6.2 else ("ARRIVING" if time>=arrival10 else "NEXT STOP"))+"   /   "+g.DB.PLACES[line10[next]],h.C.x,52,23,h.PAPER,h.FONT,1)
			h.rect(h.C.x-195,89,390,3,h.SKY)
			for j in line10.size():h.draw_circle(Vector2(h.C.x-195+390.*j/(line10.size()-1),90),7,h.SUN if j==next else (h.SEA if j<next else h.PAPER))
		h.btn("l_skip","CANCEL" if clip=="Floor activity" else "SKIP",h.W-172,30,138,55,true)
		return
	if g.mode=="handoff":
		h.header("SHOOT COMPLETE","HYPER   /   FIELD RECORDING",800,390)
		h.bn_btn("l_send","হাইপারকে ভিডিও দাও",x+10,h.C.y-37,716,75,true)
		h.btn("l_redo","RETAKE",x+10,h.C.y+52,716,64)
		return
	if page in [7,8]:
		draw_network(h)
		return
	var titles:=["CITY LIFE","MIRPUR  /  SALON","LOCAL RIDES","CITY FEED","MARKET","TRAINING","FAMILY   /   CAREER"]
	h.header(titles[page],"DAY %d   •   %s   /   %02d:00    •    %d TK    /    FOOD %d    STUDY %d    FIT %d"%[state.day,DAYS[(state.day-1)%7],int(g.clock),g.coins,state.food,state.skill,state.fitness],820,570)
	if page==0:h.btn("l_path","FAMILY  /  CAREER",x+408,y-112,193,46,true,18)
	var options:Array
	match page:
		0:
			options=[["study","STUDY"],["gym","WORK OUT"],["salon","SALON   /   "+str(length_now())+" of 3"],["shop","SHOP"],["garden","PLANT  /  HARVEST"],["eat","EAT   /   "+str(g.inventory.get("fruit",0))],["ride","HAIL A RIDE"],["feed","CITY FEED"],["lay","LIE DOWN"],["train","TRAINING"]]
		1:
			options=[["short","SHORT   •   40 TK"],["medium","MEDIUM   •   30 TK"],["mirror","VIEW HAIR"],["home","CITY LIFE"]]
			h.bn_btn("l_mirror","চুলের দৈর্ঘ্য "+str(length_now())+" / ৩ • প্রতি দুই দিনে চুল বাড়ে",x,y+150,740,60)
		2:
			options=[["dest","TO   /   "+g.DB.PLACES[route]],["Rickshaw","RICKSHAW   •   25 TK"],["CNG","CNG   •   50 TK"],["Taxi","TAXI   •   80 TK"]]
		3:
			options=[["post","POST LATEST PHOTO"],["gallery","GALLERY"]]
			if state.posts.size():
				var last:int=state.posts.back()
				if not h.gallery_cache.has(last):
					var img:=Image.load_from_file("user://photo_"+str(last)+".png")
					if img and not img.is_empty():h.gallery_cache[last]=ImageTexture.create_from_image(img)
				if h.gallery_cache.has(last):h.draw_texture_rect(h.gallery_cache[last],Rect2(x,y+75,355,200),false)
				h.txt("ALIF   /   "+str(state.posts.size()*3)+" LIKES",x+381,y+132,21,h.SEA)
				h.txt("পরের বার আমাকেও ডাকিস!",x+381,y+182,21,h.PAPER,h.bn)
		4:
			options=[["book","STUDY BOOK   •   60 TK"],["fruit","FRUIT   •   25 TK"],["kit","CHANGE OUTFIT"],["bat","BAT   •   80 TK"],["ball","FOOTBALL   •   70 TK"],["home","CITY LIFE"]]
		5:
			options=[["batting","CRICKET"],["football","FOOTBALL"],["boxing","PUNCH PRACTICE"],["range","TARGET PRACTICE"]]
		6:
			var j:int=state.job
			options=[["callhome","CALL HOME"],["dinner","DINNER AT HOME"],["career",JOBS[j]+"   >"],["shift","WORK   /   2 HOURS"],["home","CITY LIFE"]]
			h.txt("FAMILY   %d / 100"%state.family,x+380,y+164,22,h.SEA)
			h.txt(RANKS[rank_now()]+"    /    %d XP"%state.xp[j],x,y+234,26,h.SUN)
			h.txt("WORK AT    /    "+g.DB.PLACES[SITES[j]],x,y+288,21,h.PAPER)
			h.txt("PAY   %d TK    •    NEXT RANK   %s"%[pay(),["30 XP","70 XP","MAX"][rank_now()]],x,y+323,19,h.SEA)
	for i in options.size():
		h.btn("l_"+options[i][0],options[i][1],x+379*(i%2),y+floori(i/2.)*68,361,57,i==0,20)
	h.txt(tip if tip else "শুক্রবার মাঠে ম্যাচ • সেলুন মিরপুর বাজারের ভেতরে",h.C.x,y+372,21,h.SEA,h.bn,1,730)
func attend_class():
	if not g.campus.near_class():
		tip="Go to classroom A";return
	if g.campus.class_session().is_empty():
		tip="Class hours: 08:00–12:00 / 13:00–17:00";return
	if int(g.plus.val("class_day_"+str(g.player.identity)))==int(state.day):
		tip="Already attended today";return
	scene("Class",8.)
	g.player.position=g.ROOM+Vector3(-5.3,0,4.01)
	g.player.hero.rotation.y=0.
	g.player.hero.seated=true
	g.player.hero.read_book=true
	make_study_book()
func make_study_book():
	book=Node3D.new()
	book.name="OpenBook"
	g.player.hero.torso.add_child(book)
	book.position=Vector3(0,1.21,-.39)
	book.rotation.x=.42
	for side in [-1,1]:
		block(book,Vector3(side*.116,-.025,0),Vector3(.23,.026,.285),"36566e")
		block(book,Vector3(side*.116,0,0),Vector3(.216,.026,.268),"fff2d1")
		for line in 5:
			block(book,Vector3(side*.116,.015,-.082+line*.038),Vector3(.151,.002,.004),"8b816e")
	turning_page=Node3D.new()
	turning_page.name="TurningPage"
	book.add_child(turning_page)
	turning_page.position.y=.017
	block(turning_page,Vector3(.108,.004,0),Vector3(.216,.008,.256),"fff9e8")
	for line in 5:
		block(turning_page,Vector3(.108,.009,-.08+line*.038),Vector3(.15,.002,.004),"8b816e")
func start_subject(subject:String):
	if not g.campus.near_library():
		tip="Go to a library desk";return
	study_subject=subject
	command("study")
	if g.mode!="scene94":study_subject="General"
func command(key:String):
	var p=g.player
	var id:int=g.closest()
	if key.begins_with("net_"):
		network_action(key)
		return
	if key=="skip":finish();return
	if key=="send":g.win();return
	if key=="redo":g.open_camera(true);return
	if key=="home":open();return
	if p.ride:
		g.switch("play")
		g.toast("আগে গাড়ি থেকে নামো")
		return
	tip=""
	match key:
		"path":open(6)
		"career":state.job=(state.job+1)%3;g.save()
		"callhome","dinner","shift":routine(key,id)
		"salon":
			if g.indoor!=2:tip="মিরপুর বাজারে ঢুকে সেলুনে এসো"
			else:open(1)
		"short","medium":
			if g.indoor!=2:return
			var level:=0 if key=="short" else 1
			var fee:=40 if level==0 else 30
			if length_now()<=level:tip="চুল আরও বড় হলে এসো";return
			if g.coins<fee:tip="টাকা কম";return
			g.services11.spend(fee)
			state.cuts[p.identity]=state.day-2*level
			refresh()
			g.save()
			command("mirror")
		"mirror":
			scene("Salon",4.)
			p.position=g.ROOM+Vector3(0,0,-1.18)
			p.hero.rotation.y=PI
			p.hero.seated=true
		"study","gym":
			var study:=key=="study"
			if study and g.indoor==5 and (g.campus.current not in [2,5] or not g.campus.near_activity()):
				tip="Go to the hostel study lounge or library";return
			if study and g.indoor==1 and g.player.position.distance_to(g.ROOM+Vector3(5.8,0,-4.09))>4.:
				tip="Go to the college library";return
			if study and g.indoor not in [1,5,6,7] and not g.inventory.get("book",false):
				tip="কলেজে বা বাসায় পড়ো, অথবা বই কিনে নাও";return
			if not study and (g.indoor>=0 or id not in [3,10,12,23]):
				tip="পার্ক বা খেলার মাঠে যাও";return
			if (study and int(g.plus.val("study_day_"+str(p.identity)))==int(state.day)) or (not study and state.gym_day==state.day):tip="আজ হয়ে গেছে • কাল এসো";return
			scene("Study" if study else "Gym",6.)
			p.hero.rotation.y=0.
			p.hero.read_book=study
			p.hero.workout=not study
			if study:
				if g.indoor==1:
					p.position=g.ROOM+Vector3(5.8,0,-4.09)
					p.hero.seated=true
				elif g.indoor==5:
					p.position=g.ROOM+Vector3(-3,g.campus.current*4.2,-2.09)
					p.hero.seated=true
				make_study_book()
		"garden":
			if p.position.distance_to(Vector3(-46,0,17))>10:tip="সেন্ট্রাল পার্কের গেটে এসো";return
			if not state.tree:
				state.tree=state.day
				tip="চারা লাগানো হয়েছে • তিন দিন পর ফল ধরবে"
			elif state.day-state.tree>=3 and state.harvest!=state.day:
				state.harvest=state.day
				g.services11.store("fruit",int(g.inventory.get("fruit",0))+2)
				tip="দুটি ফল পেয়েছো"
			else:tip="ফল পাকলে আবার এসো"
			garden()
			g.save()
		"eat":
			if g.inventory.get("fruit",0)>0:g.eat_fruit()
			else:tip="আগে ফল সংগ্রহ করো"
		"ride":
			if g.indoor>=0 or g.story or g.jobs.active():tip="ফ্রি রোমে রাস্তায় এসে ডাকো";return
			open(2)
		"dest":route=(route+1)%g.SPOTS.size()
		"Taxi","CNG","Rickshaw":
			var fare:int={"Taxi":80,"CNG":50,"Rickshaw":25}[key]
			if g.coins<fare:tip="ভাড়ার টাকা কম";return
			if id==route:tip="অন্য গন্তব্য বেছে নাও";return
			g.services11.spend(fare)
			journey(key,route)
			g.save()
		"shop":
			if id not in [2,9,22] or closed(id):tip="সকাল ৮টা থেকে রাত ১০টার মধ্যে বাজার বা মলে এসো"
			else:open(4)
		"fruit","book","bat","ball":
			var price:int={"fruit":25,"book":60,"bat":80,"ball":70}[key]
			if key!="fruit" and g.inventory.has(key):tip="এটি আগেই কিনেছো";return
			if g.coins<price:tip="টাকা কম";return
			g.services11.spend(price)
			g.services11.store(key,int(g.inventory.get(key,0))+1)
			tip="কেনাকাটা সম্পন্ন"
			g.save()
		"kit","gallery":g.hud.command(key)
		"feed":open(3)
		"post":
			if g.gallery_count<=0:tip="ক্যামেরা দিয়ে আগে ছবি তোলো";return
			if g.gallery_count in state.posts:tip="ছবিটি পোস্ট করা আছে";return
			state.posts.append(g.gallery_count)
			if g.character_f.boosted("creativity"):g.plus.put("creative_points_"+str(g.player.identity),int(g.plus.val("creative_points_"+str(g.player.identity)))+5)
			g.character_f.finish_activity("creativity","photo_post_"+str(g.gallery_count),20)
			g.save()
		"lay":
			g.switch("play")
			p.sprint=false
			p.hero.lying=true
		"train":open(5)
		"boxing":
			g.switch("play")
			p.hero.punch=.38
		"range":g.launch("aim",true)
		"batting","football":
			var item:="bat" if key=="batting" else "ball"
			if id not in [10,12] and not g.inventory.has(item):tip="মাঠে যাও বা নিজের সরঞ্জাম কিনে নাও";return
			g.launch("bat" if item=="bat" else "goal",true)

var bench_cache:={}
var stand_at:=Vector3.ZERO
func seats()->Array:
	var pt:Vector3=g.player.position
	var cell:=Vector2i(floori(pt.x*.01),floori(pt.z*.01))
	var id:int=g.city.district(cell)
	if not bench_cache.has(id):
		var rows:=[]
		for box in g.city.get_model("near_"+str(id)).get_meta("solids"):
			var size:Vector3=box[1]
			if absf(size.y-1.03)>.001 or absf(maxf(size.x,size.z)-2.52)>.001 or absf(minf(size.x,size.z)-.67)>.001:continue
			var at:Vector3=box[0]
			var front:=Vector3.BACK if size.x>size.z else Vector3.RIGHT
			if id==19:front=Vector3.FORWARD
			if id==1 or id in [2,3,4,5,6,7,8,9,10]:
				if (at-Vector3(50,0,50)).dot(front)<0:front=-front
			rows.append([Vector3(at.x,.045,at.z)+front*.18,front])
		bench_cache[id]=rows
	return bench_cache[id]
func bench(use:bool=true,limit:float=2.65)->bool:
	if not g or g.player.ride or g.indoor>=0 or g.player.hero.seated:return false
	var pt:Vector3=g.player.position
	var base:=Vector3(floorf(pt.x*.01)*100.,0,floorf(pt.z*.01)*100.)
	var best:=[]
	for row in seats():
		var distance:=pt.distance_to(base+row[0])
		if distance<limit:
			best=row
			limit=distance
	if best.is_empty():return false
	if use:
		var front:Vector3=best[1]
		g.player.sprint=false
		g.player.crouch=false
		g.player.hero.lying=false
		g.player.position=base+best[0]
		stand_at=g.player.position+front*.92
		g.player.hero.rotation.y=atan2(-front.x,-front.z)
		g.player.hero.seated=true
		g.player.velocity=Vector3.ZERO
		g.toast("উঠতে STAND বা জয়স্টিক চাপো")
	return true
func stand():
	if stand_at!=Vector3.ZERO and g.player.position.distance_to(stand_at)<1.5:g.player.position=stand_at
	stand_at=Vector3.ZERO
	g.player.hero.seated=false
	g.player.hero.lying=false
var fans:Node3D
var crowd_timer:=0.
func crowd_tick(dt:float):
	crowd_timer-=dt
	if crowd_timer>0:return
	crowd_timer=.15
	passenger_tick(crowd_timer)
	var match_day:bool=state.day%7==6 and g.clock>=14. and g.clock<19.
	var nearby:bool=g.indoor<0 and g.player.position.distance_to(g.SPOTS[12])<95
	if not nearby:
		if fans:fans.queue_free();fans=null
		return
	if not fans:
		fans=Node3D.new()
		g.add_child(fans)
		for i in (10 if g.city.lite else 18):
			person(fans,12+i%9,"",Vector3(-180+(i%2)*60,0,27+floori(i/2.)*4.5))
	for i in fans.get_child_count():
		var n=fans.get_child(i)
		n.visible=match_day or i<4
		if not n.visible:continue
		var t_min:int=posmod(int(roundf(g.clock*60.))+i*17,1440)
		var fan_act:String="cheer" if match_day else (["watch","chat","phone","rest"][posmod(floori(float(t_min)/20.),4)])
		if not n.has_meta("civilian_i3_key"):n.set_meta("civilian_i3_key","spectator_%d"%i)
		n.set_meta("civilian_i3_activity",fan_act)
		n.set_meta("civilian_i3_role","Spectator")
		n.rotation.y=-PI/2 if i%2==0 else PI/2
		n.speaking=match_day or fan_act=="chat"
		n.phone_mode=1 if (not match_day and fan_act=="phone") else 0
		n.pose(.15,0.)
		if match_day:
			n.arms[0].rotation.x=2.48+.34*sin(g.elapsed*4+i)
			n.arms[1].rotation.x=2.48+.34*cos(g.elapsed*4+i)

func passenger_tick(dt:float):
	var t_base:int=posmod(int(roundf(g.clock*60.)),1440)
	for sid in stations:
		var platform=stations[sid]
		if not is_instance_valid(platform):continue
		var j:=0
		for n in platform.get_children():
			if not n.has_method("pose"):continue
			var act:String=["waiting","phone","chat","check_board"][posmod(floori(float(t_base+sid*11+j*19)/18.),4)]
			if not n.has_meta("civilian_i3_key"):n.set_meta("civilian_i3_key","passenger_%d_%d"%[sid,j])
			n.set_meta("civilian_i3_activity",act)
			n.set_meta("civilian_i3_role","Passenger")
			if n.is_visible_in_tree() and n.global_position.distance_squared_to(g.player.position)<76.*76.:
				n.speaking=act=="chat"
				n.phone_mode=1 if act=="phone" else 0
				n.pose(dt,0.)
			j+=1

func road_point(pt:Vector3)->Vector3:
	return g.city.layout.road_point(pt)

func station_point(id:int)->Vector3:
	var pt:Vector3=g.SPOTS[id]
	return Vector3(roundf(pt.x/100.)*100.,9.,pt.z)

func station(id:int):
	var platform:=Node3D.new()
	stations[id]=platform
	g.add_child(platform)
	platform.position=station_point(id)
	block(platform,Vector3(0,-.49,0),Vector3(4.6,.72,270),"7c817e")
	for side in [-1.,1.]:
		block(platform,Vector3(side*.81,-.09,0),Vector3(.12,.15,270),"434848")
		block(platform,Vector3(side*3.82,-.25,0),Vector3(4.,.53,26),"c6c6bc")
		block(platform,Vector3(side*2.1,.035,0),Vector3(.18,.02,26),"e9ad39")
		block(platform,Vector3(side*3.82,3.6,0),Vector3(4.6,.19,26),"367073")
		for z in [-11.,-4.,4.,11.]:
			block(platform,Vector3(side*5.,1.8,z),Vector3(.21,3.6,.21),"728481")
	for n in range(-6,7):
		block(platform,Vector3(0,-4.8,n*21),Vector3(1.18,8.4,1.56),"89847e")
	for j in 5:
		var rider=person(platform,12+j,"",Vector3(-3.1,.035,-5+j*2.4))
		rider.rotation.y=-PI*.5
		rider.set_meta("civilian_i3_key","passenger_%d_%d"%[id,j])
		rider.set_meta("civilian_i3_role","Passenger")
		rider.set_meta("civilian_i3_activity","waiting")

const JOBS=["MECHANIC","VIDEO EDITOR","ESPORTS"]
const SITES=[11,4,13]
const RANKS=["TRAINEE","JUNIOR","PRO"]
const FAMILY=["কী রে বাবা, খেয়েছিস? তোর পছন্দের ডাল রান্না করেছি।","আজ তোর খেলার খবর শুনলাম। খুব ভালো লাগল রে।","আয়, একসাথে খাই। কতদিন তোর সাথে বসে গল্প করি না।"]
func rank_now()->int:
	var xp:int=state.xp[state.job]
	return 2 if xp>=70 else (1 if xp>=30 else 0)
func pay()->int:
	return 80+60*rank_now()+mini(20,state.skill*2)
func routine(key:String,id:int):
	var field:String={"callhome":"call_day","dinner":"meal_day","shift":"work_day"}[key]
	if state[field]==state.day:
		tip="আজ হয়ে গেছে। কাল আবার এসো।"
		return
	if key=="shift":
		var j:int=state.job
		if id!=SITES[j]:tip="কাজের জন্য যাও • "+g.DB.BN[SITES[j]];return
		if g.clock<8 or g.clock>18:tip="সকাল ৮টা থেকে সন্ধ্যা ৬টার মধ্যে শিফট শুরু করো";return
		if state.food<15:tip="কাজের আগে কিছু খেয়ে নাও";return
		var wage:=pay()
		g.services11.earn(wage)
		state.xp[j]+=10
		state[field]=state.day
		advance(2.)
		tip="কাজ শেষ • "+str(wage)+" টাকা পেলে। অভিজ্ঞতা বাড়ল ১০।"
	else:
		var meal:=key=="dinner"
		if meal and id!=7:tip="মাধবদীর বাড়িতে এসো";return
		if meal and (g.clock<18 or g.clock>=22):tip="সন্ধ্যা ৬টার পর সবাই একসাথে খাবে";return
		var line:=2 if meal else (1 if g.cleared.has(5) or state.xp[2]>0 else 0)
		state[field]=state.day
		state.family=mini(100,state.family+(15 if meal else 5))
		if meal:
			state.food=100
			g.player.stamina=100
		tip=FAMILY[line]
		g.sound.say("home"+str(line),tip,10)
	g.save()

var cats:=[]
var cat_clock:=0.
func make_cats():
	for i in [3,7,12]:
		var cat:=Node3D.new()
		g.add_child(cat)
		cat.visible=false
		var fur:String={3:"bf713d",7:"594e48",12:"ac9d8c"}[i]
		block(cat,Vector3(0,.26,0),Vector3(.19,.19,.39),fur)
		block(cat,Vector3(0,.38,-.2),Vector3(.205,.18,.17),fur)
		block(cat,Vector3(0,.345,-.284),Vector3(.11,.065,.04),"f3e7ce")
		var legs:=[]
		for s in [-1,1]:
			block(cat,Vector3(.061*s,.485,-.2),Vector3(.052,.075,.06),fur).rotation.z=-.28*s
			block(cat,Vector3(.049*s,.397,-.288),Vector3(.023,.024,.012),"182226")
			for z in [-1,1]:
				legs.append(block(cat,Vector3(.065*s,.12,.14*z),Vector3(.055,.23,.064),fur))
		var tail=block(cat,Vector3(0,.394,.23),Vector3(.047,.29,.047),fur)
		tail.rotation.x=.45
		cats.append([cat,g.DB.SPOTS[i]+Vector3(0,.09,1.7),legs,tail])
func cats_tick(dt:float):
	cat_clock+=dt
	for row in cats:
		var cat:Node3D=row[0]
		var base:Vector3=row[1]
		cat.visible=g.indoor<0 and g.player.position.distance_squared_to(base)<1600.
		if not cat.visible:continue
		var a:=cat_clock*.48+base.x
		cat.position=base+Vector3(2.*sin(a),0,.72*cos(a))
		cat.rotation.y=atan2(-2.*cos(a),.72*sin(a))
		row[3].rotation.z=sin(a*4.)*.29
		for n in 4:row[2][n].rotation.x=sin(a*19.)*(.46 if n in [0,3] else -.46)

func metro_people(dt:float):
	var open_amount:=smoothstep(0.,.57,time)-smoothstep(5.55,6.1,time)+smoothstep(arrival10+.05,arrival10+.6,time)
	for d in doors:d[0].position.z=d[1]+d[2]*(.25+.55*open_amount)
	for i in cast.size():
		var rider=cast[i]
		var side:=1. if i%2==0 else -1.
		var slot:=floori(i*.5)
		var z:=side*2.5
		var out:=time>arrival10
		var t:=time-arrival10-.65-(3-slot)*.71 if out else time-.6-slot*.71
		var line:=Vector3(2.54+.72*slot,.075,z)
		var gate:=Vector3(.35,.075,z)
		var seat:=Vector3(-1.135 if slot<2 else 1.135,.075,side*[4.28,1.04,4.28,1.04][slot])
		var prev:Vector3=rider.position
		if out:
			var exit_pt:=Vector3(3.78,.075,z+side*(3-slot)*1.24)
			rider.position=seat.lerp(gate,clampf(t/1.12,0.,1.)).lerp(Vector3(2.3,.075,z),clampf((t-1.12)/.93,0.,1.)).lerp(exit_pt,clampf((t-2.05)/1.19,0.,1.))
			rider.seated=t<0
		else:
			var entry:=1.1+.21*slot
			rider.position=line.lerp(gate,clampf(t/entry,0.,1.)).lerp(seat,clampf((t-entry)/1.06,0.,1.))
			rider.seated=t>=entry+1.06
		var step:Vector3=rider.position-prev
		if rider.seated:rider.rotation.y=signf(seat.x)*PI/2
		elif step.length()>.001:rider.rotation.y=atan2(-step.x,-step.z)
		else:rider.rotation.y=-PI/2 if out else PI/2
		rider.pose(dt,minf(2.4,step.length()/maxf(.001,dt)))

var feed_index:=0
const CAPTIONS=["মিরপুরে বন্ধুদের সঙ্গে।","আজকের দিনটা মনে থাকবে।","মাঠে আবার দেখা হবে!","ঢাকার এক টুকরো বিকেল।"]
var caption_index:=0
func network_action(key:String):
	if page not in [7,8]:return
	var posts:Array=state.ig if page==7 else state.fb
	match key:
		"net_back":g.open_phone()
		"net_caption":caption_index=(caption_index+1)%CAPTIONS.size()
		"net_next":feed_index=(feed_index+1)%(posts.size()+1)
		"net_like":
			if feed_index<posts.size():
				posts[feed_index].liked=not posts[feed_index].liked
				g.save()
		"net_photo","net_status":
			if key=="net_photo" and g.gallery_count<1:
				tip="আগে ফোনের ক্যামেরায় ছবি তোলো"
				return
			posts.push_front({"pic":g.gallery_count if key=="net_photo" else 0,"text":CAPTIONS[caption_index],"liked":false,"day":state.day})
			if posts.size()>32:posts.pop_back()
			feed_index=0
			tip="গেমের ফিডে পোস্ট হয়েছে"
			g.save()
func draw_network(h):
	var ig:=page==7
	var posts:Array=state.ig if ig else state.fb
	var x:float=h.C.x-422
	var y:float=h.C.y-152
	var accent:=Color("fa83b7") if ig else Color("70baff")
	h.header("Instagram" if ig else "Facebook","RAN    /    IN-GAME ONLY    •    %d POSTS"%posts.size(),926,612)
	h.panel(x,y,433,414,Color("142638"),16,accent)
	var post:Dictionary=posts[feed_index] if feed_index<posts.size() else {"pic":-1,"text":"মিরপুরে স্বাগতম!","day":1,"liked":false}
	var id:int=post.pic
	h.portrait(0,Rect2(x+16,y+10,43,51))
	h.txt("RAN    /    DAY "+str(post.day),x+78,y+35,23,accent)
	var area:=Rect2(x+15,y+75,403,226)
	if id>0 and not h.gallery_cache.has(id):
		var path:="user://photo_"+str(id)+".png"
		if FileAccess.file_exists(path):
			var img:=Image.load_from_file(path)
			if img and not img.is_empty():h.gallery_cache[id]=ImageTexture.create_from_image(img)
	if id>0 and h.gallery_cache.has(id):h.draw_texture_rect(h.gallery_cache[id],area,false)
	elif id<0:h.draw_texture_rect(h.LOBBY,area,false)
	else:h.txt(post.text,x+216,y+186,28,h.PAPER,h.bn,1,388)
	if id!=0:h.txt(post.text,x+18,y+322,21,h.PAPER,h.bn,0,388)
	if id>=0:h.btn("l_net_like","LIKED" if post.liked else "LIKE",x+16,y+349,180,49,post.liked,20)
	h.btn("l_net_next","NEXT POST",x+212,y+349,203,49,false,20)
	x+=467
	h.txt("CREATE POST",x,y+25,32,accent,h.ITALIC)
	h.txt(CAPTIONS[caption_index],x,y+72,21,h.PAPER,h.bn,0,370)
	h.btn("l_net_caption","CHANGE CAPTION",x,y+103,373,54,false,20)
	h.btn("l_net_photo","POST LATEST PHOTO",x,y+168,373,55,true,22)
	if not ig:h.btn("l_net_status","POST STATUS",x,y+234,373,54,false,20)
	h.txt(tip,x,y+316,19,accent,h.bn,0,374)
	h.btn("l_net_back","PHONE",x,y+349,373,50,false,20)
