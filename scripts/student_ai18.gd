extends RefCounted
# Small persistent, needs-based campus population; distant residents are simulated as records.
const NAMES=["Nabil","Rafi","Mahir","Tuhin","Sami","Adnan","Riad","Fahim"]
const STYLES=[2,3,4,5,6,7,8,1]
const ACTIONS=["meal","rest","study","social","exercise","class","phone"]
var g
var people:Array=[]
var actors:Dictionary={}
var actor_props:Dictionary={}
var actor_paths:Dictionary={}
var actor_tasks:Dictionary={}
var tick_timer:=0.
var sim_timer:=0.
var last_time:=-1.
var active_room:=-1
var active_floor:=-1
var talk_id:=-1
var reply:=""
var study_plan:Dictionary={}
var study_run:Dictionary={}
var offered:Dictionary={}
var steering:=preload("res://scripts/npc_steering.gd").new()
var active_events:Array=[]
const PLAN_DURATION:=120.0
func notify_event(kind:String,pos:Vector3,radius:float):
	var k:=kind.to_lower()
	if k in ["alarm","storm","disturbance","crime","fight","crash","police_siren"]:
		steering.push_event(active_events,k,pos,radius,10.0)
func active_plan()->bool:
	return not study_plan.is_empty() and float(study_plan.get("until",0.))>now()
func plan_for(id:int)->bool:
	return active_plan() and int(study_plan.get("student",-1))==id
func persist_plan():
	g.plus.put("campus_study_plan_i",study_plan.duplicate(true))
	g.plus.put("campus_ai18_people",people.duplicate(true))
	g.save()
func clear_plan():
	if study_plan.is_empty():return
	var id:int=study_plan.get("student",-1)
	if id>=0 and id<people.size():people[id].until=now()
	study_plan.clear()
	study_run.clear()
	persist_plan()
func can_offer(id:int)->bool:
	if id<0 or id>=people.size() or active_plan() or g.story or g.jobs.active() or g.indoor not in [1,5]:return false
	var p:Dictionary=people[id]
	return int(p.get("trust",p.get("bond",0)))>=1 and p.action not in ["meal","rest","class"] and float(p.hunger)<74. and float(p.fatigue)<77. and int(p.get("study_meet_day",-1))!=int(g.life.state.day)
func invite_study(id:int)->bool:
	if not can_offer(id) or g.mode!="campus_chat18" or talk_id!=id or near()!=id:return false
	if g.indoor==5 and not g.plus.val("hostel"):return false
	var p:Dictionary=people[id]
	var place:int=g.indoor
	var floor_id:int=5 if place==5 else 0
	var moved:bool=p.place!=place or p.floor!=floor_id
	study_plan={"student":id,"player":g.player.identity,"place":place,"floor":floor_id,"until":now()+PLAN_DURATION,"arrive":now()+8. if moved else now()}
	p.action="study";p.place=place;p.floor=floor_id;p.arrive=study_plan.arrive;p.until=study_plan.until
	# For a resident in this room, retain their actual actor and walk from its current position.
	if not moved and actors.has(id):
		var n=actors[id]
		var target:=target_for(p,0)
		actor_paths[id]=g.campus.college_route(n.position,target,id%2) if place==1 else hostel_library_path(n.position,target)
		actor_tasks[id]="study"
		if is_instance_valid(actor_props.get(id)):actor_props[id].queue_free()
		actor_props[id]=make_prop(n,"study")
	persist_plan()
	g.switch("play")
	talk_id=-1
	g.toast("Study invitation accepted • "+str(p.name)+" / "+("Hostel library L6" if place==5 else "College library"))
	return true
func hostel_library_path(from:Vector3,dest:Vector3)->Array:
	# Use gaps between the library's desk rows rather than a direct crossing.
	return [Vector3(from.x,from.y,6.9),Vector3(-.6,from.y,6.9),Vector3(-.6,from.y,-.8),Vector3(dest.x,from.y,-.8),dest]
func study_ready()->bool:
	if not active_plan() or g.player.identity!=int(study_plan.player) or g.indoor!=int(study_plan.place) or not g.campus.near_library():return false
	if g.indoor==5 and g.campus.current!=int(study_plan.floor):return false
	var id:int=study_plan.student
	if not actors.has(id) or not is_instance_valid(actors[id]):return false
	return actor_tasks.get(id,"")=="study" and actor_paths.get(id,[]).is_empty() and actors[id].global_position.distance_to(g.player.position)<5.2
func arm_study():
	study_run.clear()
	if study_ready():study_run=study_plan.duplicate(true)
func finish_group_study(full:bool)->bool:
	var run:=study_run.duplicate(true)
	study_run.clear()
	if not full or run.is_empty() or not study_ready() or int(run.student)!=int(study_plan.student) or int(run.player)!=g.player.identity or float(run.until)!=float(study_plan.until):return false
	var p:Dictionary=people[int(run.student)]
	p["study_meet_day"]=int(g.life.state.day)
	p["group_studies"]=int(p.get("group_studies",0))+1
	p["trust"]=mini(100,int(p.get("trust",p.bond))+1)
	p.bond=mini(100,int(p.bond)+1)
	g.plus.put("campus_group_study_"+str(g.player.identity),int(g.plus.val("campus_group_study_"+str(g.player.identity)))+1)
	clear_plan()
	return true
func draw_plan(h):
	if not active_plan() or g.story or g.jobs.active() or g.player.identity!=int(study_plan.player):return
	var id:int=study_plan.student
	var dest:="Hostel library L6" if int(study_plan.place)==5 else "College library"
	h.panel(h.C.x-248,213,496,48,h.GLASS)
	h.txt(("STUDY READY  /  " if study_ready() else "MEET  /  ")+str(people[id].name)+" • "+dest,h.C.x-48,237,20,h.SEA,h.FONT,1,368)
	h.btn("cancel_study_i","CANCEL",h.C.x+144,216,100,42,false,18)

func init(world,_owner):
	g=world
	var stored:Array=g.plus.val("campus_ai18_people",[])
	if stored.size()==NAMES.size():
		people=stored.duplicate(true)
	else:
		for i in NAMES.size():
			people.append({"id":i,"name":NAMES[i],"home":3+i%2,"hunger":float(22+i*7),"fatigue":float(19+i*6),"study":float(35+i*4),"social":float(30+i*5),"fitness":float(20+i*5),"action":"rest","place":5,"floor":3+i%2,"bond":0,"until":0.,"arrive":0.,"minutes":0.})
	last_time=float(g.plus.val("campus_ai18_time",-1.))
	study_plan={}
	var saved=g.plus.val("campus_study_plan_i",{})
	if saved is Dictionary and saved.has("student") and saved.has("player") and saved.has("place") and saved.has("floor") and saved.has("until") and saved.has("arrive"):
		if int(saved.student)>=0 and int(saved.student)<people.size() and int(saved.player)>=0 and int(saved.player)<12 and int(saved.place) in [1,5] and int(saved.floor)==(5 if int(saved.place)==5 else 0):
			study_plan=saved.duplicate(true)
func now()->float:
	return float(g.life.state.day)*1440.+g.clock*60.
func choose(p:Dictionary,hour:float)->String:
	if float(p.hunger)>=74.:return "meal"
	if float(p.fatigue)>=77. or hour>=22. or hour<6.:return "rest"
	if float(p.hunger)>=56.:return "meal"
	if (hour>=8. and hour<12. or hour>=13. and hour<17.) and int(p.id)%3!=2 and float(p.study)>20.:return "class"
	if float(p.study)>62.:return "study"
	if float(p.social)>58.:return "social"
	if float(p.fitness)>57.:return "exercise"
	if float(p.fatigue)>53.:return "rest"
	var options:=["study","social","exercise","phone"]
	return options[posmod(int(p.id)+floori(hour/2.)+int(p.minutes/50.),options.size())]
func destination(action:String,p:Dictionary)->Vector2i:
	match action:
		"meal":return Vector2i(5,1)
		"rest":return Vector2i(5,int(p.home))
		"study":return Vector2i(5,5 if int(p.id)%2==0 else 2)
		"social","phone":return Vector2i(5,4)
		"exercise":return Vector2i(5,6)
		"class":return Vector2i(1,0)
	return Vector2i(5,0)
func advance_to(time:float):
	if people.is_empty():return
	if not study_plan.is_empty() and not active_plan():clear_plan()
	if last_time<0.:
		last_time=time
		for p in people:p.until=0.
	# Simulate long absences in at most 144 ten-minute steps (one game day).
	var start:=maxf(last_time,time-1440.)
	if time<last_time:start=time
	var delta:=maxf(0.,time-start)
	var steps:=maxi(1,ceili(delta/10.))
	for j in steps:
		var dt:=delta/steps
		var t:=start+dt*(j+1)
		var hour:=fposmod(t,1440.)/60.
		for p in people:
			p.hunger=clampf(float(p.hunger)+dt*.16,0.,100.)
			p.fatigue=clampf(float(p.fatigue)+dt*.12,0.,100.)
			p.study=clampf(float(p.study)+dt*.10,0.,100.)
			p.social=clampf(float(p.social)+dt*.10,0.,100.)
			p.fitness=clampf(float(p.fitness)+dt*.07,0.,100.)
			if t>=float(p.arrive):
				match str(p.action):
					"meal":p.hunger=maxf(0.,float(p.hunger)-dt*1.8)
					"rest":p.fatigue=maxf(0.,float(p.fatigue)-dt*1.3)
					"study","class":p.study=maxf(0.,float(p.study)-dt*.85)
					"social","phone":p.social=maxf(0.,float(p.social)-dt*1.1)
					"exercise":p.fitness=maxf(0.,float(p.fitness)-dt*1.1)
				p.minutes=float(p.minutes)+dt
			if plan_for(int(p.id)):
				p.action="study";p.place=study_plan.place;p.floor=study_plan.floor;p.arrive=study_plan.arrive;p.until=study_plan.until
				continue
			if t>=float(p.until) or float(p.hunger)>=90. and p.action!="meal" or float(p.fatigue)>=93. and p.action!="rest":
				var action:=choose(p,hour)
				var dest:=destination(action,p)
				var moved:bool=p.place!=dest.x or p.floor!=dest.y
				p.action=action;p.place=dest.x;p.floor=dest.y
				p.arrive=t+8. if moved else t
				p.until=t+(70. if action=="class" or action=="rest" else 35.)+float(int(p.id)%3)*5.
	last_time=time
	g.plus.put("campus_ai18_people",people.duplicate(true))
	g.plus.put("campus_ai18_time",last_time)
func clear_actors():
	for n in actors.values():
		if is_instance_valid(n):n.queue_free()
	actors.clear();actor_props.clear();actor_paths.clear();actor_tasks.clear()
	active_room=-1;active_floor=-1;talk_id=-1
func target_for(p:Dictionary,slot:int)->Vector3:
	var y:float=g.campus.current*g.campus.HEIGHT if g.indoor==5 else 0.
	if plan_for(int(p.id)):
		return Vector3(4.3,0,-3.8) if g.indoor==1 else Vector3(-5.5,y,-1.2)
	if g.indoor==1:
		# Stand beside real classroom desks, rather than sitting in the corridor.
		return Vector3(-4.10 if int(p.id)%2==0 else 4.10,0,3.8)
	return Vector3(8.0+slot*2.3,y,8.35 if p.action=="rest" and g.campus.current==4 else 5.38)
func make_prop(n:Node3D,action:String)->Node3D:
	var holder:=Node3D.new();n.torso.add_child(holder);holder.position=Vector3(0,1.03,-.40)
	match action:
		"study","class":
			g.life.block(holder,Vector3.ZERO,Vector3(.30,.035,.21),"375575")
			g.life.block(holder,Vector3(0,.024,0),Vector3(.28,.014,.19),"e7e0c7")
		"meal":
			g.life.block(holder,Vector3.ZERO,Vector3(.32,.035,.24),"dfe3dc")
			g.life.block(holder,Vector3(0,.04,0),Vector3(.20,.06,.14),"b89a62")
		"phone":g.life.block(holder,Vector3.ZERO,Vector3(.09,.14,.015),"293e49")
		_:pass
	return holder
func spawn_actor(p:Dictionary,slot:int):
	var id:int=p.id
	var dest:=target_for(p,slot)
	var point:=Vector3(8.0+slot*2.3,dest.y,6.9) if g.indoor==5 else Vector3(-1.3 if id%2==0 else 1.3,0,2.)
	var n=g.life.person(g.room,STYLES[id],str(p.name),point)
	actors[id]=n
	var path:Array=g.campus.college_route(point,dest,id%2) if g.indoor==1 else (hostel_library_path(point,dest) if plan_for(id) else [dest])
	actor_paths[id]=path
	actor_tasks[id]=str(p.action)
	actor_props[id]=make_prop(n,str(p.action))
func refresh_visible():
	if not is_instance_valid(g.room):return
	var floor_id:int=g.campus.current if g.indoor==5 else 0
	if active_room!=g.indoor or active_floor!=floor_id:
		clear_actors();active_room=g.indoor;active_floor=floor_id
	var desired:Array=[]
	if active_plan() and study_plan.place==g.indoor and study_plan.floor==floor_id and now()>=float(study_plan.arrive):
		desired.append(int(study_plan.student))
	for p in people:
		if int(p.id) in desired:continue
		if int(p.place)==g.indoor and int(p.floor)==floor_id and now()>=float(p.arrive):
			desired.append(int(p.id))
		if desired.size()>=2:break
	for id in actors.keys():
		if id not in desired or actor_tasks.get(id,"")!=str(people[id].action):
			if is_instance_valid(actors[id]):actors[id].queue_free()
			actors.erase(id);actor_paths.erase(id);actor_tasks.erase(id);actor_props.erase(id)
	for j in desired.size():
		var id:int=desired[j]
		if not actors.has(id):spawn_actor(people[id],j)
func background_tick(world,dt:float):
	if people.is_empty():init(world,world.campus)
	sim_timer+=dt
	if sim_timer>=1.:
		sim_timer=0.
		if last_time<0. or absf(now()-last_time)>=2.:advance_to(now())
func tick(dt:float):
	if not g or g.indoor not in [1,5] or g.campus.travelling:return
	if people.is_empty():init(g,g.campus)
	tick_timer+=dt
	if tick_timer>.65 or active_room!=g.indoor or active_floor!=(g.campus.current if g.indoor==5 else 0):
		tick_timer=0.
		advance_to(now());refresh_visible()
	steering.tick_events(active_events,dt)
	var actor_list:Array=actors.values()
	for id in actors.keys():
		var n=actors[id]
		if not is_instance_valid(n):continue
		var path:Array=actor_paths[id]
		while not path.is_empty() and n.position.distance_to(path[0])<.12:path.pop_front()
		var ev:Dictionary=steering.strongest_event(active_events,n.global_position,["alarm","storm","disturbance","crime","fight","crash","police_siren"])
		var alarmed:bool=not ev.is_empty()
		var walking:=not path.is_empty() and not alarmed
		var action:String=actor_tasks[id]
		n.read_book=false;n.seated=false;n.lying=false;n.speaking=false;n.activity_pose=0;n.lifestyle_pose=""
		n.set_meta("has_look_target",false)
		if alarmed:
			var ev_kind:String=str(ev.get("kind",""))
			var away:Vector3=n.global_position-Vector3(ev.get("pos",n.global_position))
			away.y=0.
			if away.length_squared()>.04 and ev_kind in ["alarm","disturbance","crime","fight","crash"]:
				n.rotation.y=lerp_angle(n.rotation.y,atan2(away.x,away.z),minf(1.,dt*5.))
			n.lifestyle_pose="dodge"
			n.set_meta("look_target",ev.get("pos",n.global_position))
			n.set_meta("has_look_target",true)
		elif walking:
			var delta:Vector3=path[0]-n.position
			n.position=n.position.move_toward(path[0],dt*.96)
			n.rotation.y=atan2(-delta.x,-delta.z)
		else:
			n.rotation.y=0.
			match action:
				"study","class":
					n.read_book=true;n.lifestyle_pose="write";n.seated=g.indoor==5 and not plan_for(int(id))
				"meal":
					n.seated=true
					if n.eat<=0.:n.eat=1.5
				"rest":
					n.lying=true;n.position.y=g.campus.current*g.campus.HEIGHT+.54
				"social":
					n.seated=true;n.speaking=true;n.lifestyle_pose="chat"
					# Natural social clustering: orient toward another nearby student in conversation.
					for peer in actor_list:
						if peer==n or not is_instance_valid(peer):continue
						if n.position.distance_squared_to(peer.position)<16.:
							var face_vec:Vector3=peer.position-n.position
							if face_vec.length_squared()>.04:
								n.rotation.y=lerp_angle(n.rotation.y,atan2(-face_vec.x,-face_vec.z),minf(1.,dt*4.))
							n.set_meta("look_target",peer.global_position+Vector3.UP*1.5)
							n.set_meta("has_look_target",true)
							break
				"phone":n.seated=true
				"exercise":n.lifestyle_pose="stretch"
		if is_instance_valid(actor_props[id]):actor_props[id].visible=not walking and not alarmed
		n.pose(dt,.96 if walking else 0.)
	var nearby:=near()
	if g.mode=="play" and nearby>=0 and can_offer(nearby) and int(offered.get(nearby,-1))!=int(g.life.state.day):
		offered[nearby]=int(g.life.state.day)
		g.toast(str(people[nearby].name)+" • Let's study together? CHAT")
func near()->int:
	if not g or g.indoor not in [1,5]:return -1
	for id in actors:
		var n=actors[id]
		if is_instance_valid(n) and g.player.position.distance_to(n.global_position)<1.65:return id
	return -1
func begin_chat(id:int):
	if id!=near() or id<0:return
	talk_id=id;reply="Hi! I am "+str(people[id].action)+ " right now."
	if can_offer(id):reply="Want to meet at the library for a study session?"
	g.switch("campus_chat18")
	g.player.hero.begin_interaction("greet",1.5)
func command(k:String):
	if k=="close":g.switch("play");talk_id=-1;return
	if talk_id<0 or talk_id>=people.size():return
	var p:Dictionary=people[talk_id]
	if k=="chat_invite":
		if not invite_study(talk_id):reply="I am busy right now. Try again later."
		return
	match k:
		"chat_how":reply="Today I am "+str(p.action)+". Thanks for asking."
		"chat_study":reply="Let's study at the library after class."
		"chat_bye":g.switch("play");talk_id=-1;return
		_:return
	var today:int=g.life.state.day
	if int(p.get("reply_day",-1))!=today:
		p["trust"]=mini(100,int(p.get("trust",p.bond))+1)
		p["reply_day"]=today
	p.bond=mini(100,int(p.bond)+1)
	p.social=maxf(0.,float(p.social)-4.)
	p["last_reply"]=k
	g.plus.put("campus_ai18_people",people.duplicate(true))
	g.save()
func draw(h):
	if talk_id<0:return
	var x:float=h.C.x
	var y:float=h.C.y
	h.header(str(people[talk_id].name),"CAMPUS / FRIENDLY CHAT",750,470)
	h.txt(reply,x,y-43,24,h.PAPER,h.FONT,1,650)
	h.btn("chat_how","How are you?",x-310,y+2,300,58,true)
	h.btn("chat_study","Study together?",x+10,y+2,300,58)
	if can_offer(talk_id):h.btn("chat_invite","Plan library meetup",x-310,y+84,300,58,true)
	else:h.txt("Study meetup needs trust / free time",x-160,y+112,20,h.SKY,h.FONT,1,300)
	h.btn("chat_bye","See you",x+10,y+84,300,58)
